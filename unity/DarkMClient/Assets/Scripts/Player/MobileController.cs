using System.Collections;
using UnityEngine;

[RequireComponent(typeof(Rigidbody2D))]
public class MobileController : MonoBehaviour
{
    [Header("Grid")]
    [SerializeField] private float tileSize = 1f;
    [SerializeField] private float moveDuration = 0.12f;

    [Header("Network")]
    [Tooltip("Hierarchy의 NetworkManager 연결 — 이동 완료 시 좌표 POST")]
    [SerializeField] private NetworkManager networkManager;

    [Header("Input")]
    [SerializeField] private float joystickDeadZone = 0.35f;
    [SerializeField] private bool enableKeyboardDebug = true;

    private Vector2Int _gridPos;
    private Vector2Int _facing = Vector2Int.down;
    private bool _isMoving;
    private Vector2 _joystickInput;
    private Rigidbody2D _rb;

    public Vector2Int GridPosition => _gridPos;
    public Vector2Int FacingDirection => _facing;
    public float TileSize => tileSize;
    public bool IsMoving => _isMoving;

    private void Awake()
    {
        _rb = GetComponent<Rigidbody2D>();
        _rb.bodyType = RigidbodyType2D.Kinematic;
        _rb.gravityScale = 0f;
    }

    private void OnEnable()
    {
        if (networkManager != null)
            networkManager.OnCharacterLoaded += ApplyServerPosition;
    }

    private void OnDisable()
    {
        if (networkManager != null)
            networkManager.OnCharacterLoaded -= ApplyServerPosition;
    }

    private void Start()
    {
        if (networkManager == null)
            networkManager = FindObjectOfType<NetworkManager>();

        SnapToNearestGrid();
    }

    private void Update()
    {
        if (_isMoving) return;

        Vector2Int? direction = ReadKeyboardDirection();
        if (direction == null)
            direction = ReadJoystickDirection();

        if (direction.HasValue)
            StartCoroutine(MoveOneTileCoroutine(direction.Value));
    }

    public void OnMoveUp()    => TryMove(Vector2Int.up);
    public void OnMoveDown()  => TryMove(Vector2Int.down);
    public void OnMoveLeft()  => TryMove(Vector2Int.left);
    public void OnMoveRight() => TryMove(Vector2Int.right);

    public void SetJoystickInput(Vector2 input) => _joystickInput = input;

    /// <summary>서버 GET /api/character 응답 좌표로 플레이어 위치 동기화</summary>
    public void ApplyServerPosition(CharacterDto dto)
    {
        if (dto == null || _isMoving) return;

        _gridPos = new Vector2Int(dto.posX, dto.posY);
        Vector3 world = GridToWorld(_gridPos);
        transform.position = world;
        _rb.position = new Vector2(world.x, world.y);
        Debug.Log($"[MobileController] 서버 좌표 적용 ({dto.posX}, {dto.posY})");
    }

    public Vector2Int WorldToGrid(Vector3 world)
    {
        return new Vector2Int(
            Mathf.RoundToInt(world.x / tileSize),
            Mathf.RoundToInt(world.y / tileSize)
        );
    }

    public Vector3 GridToWorld(Vector2Int grid)
    {
        return new Vector3(grid.x * tileSize, grid.y * tileSize, transform.position.z);
    }

    private void SnapToNearestGrid()
    {
        _gridPos = WorldToGrid(transform.position);
        Vector3 snapped = GridToWorld(_gridPos);
        transform.position = snapped;
        _rb.position = new Vector2(snapped.x, snapped.y);
    }

    private void TryMove(Vector2Int direction)
    {
        if (_isMoving) return;
        StartCoroutine(MoveOneTileCoroutine(direction));
    }

    private Vector2Int? ReadKeyboardDirection()
    {
        if (!enableKeyboardDebug) return null;

        if (Input.GetKeyDown(KeyCode.UpArrow) || Input.GetKeyDown(KeyCode.W))
            return Vector2Int.up;
        if (Input.GetKeyDown(KeyCode.DownArrow) || Input.GetKeyDown(KeyCode.S))
            return Vector2Int.down;
        if (Input.GetKeyDown(KeyCode.LeftArrow) || Input.GetKeyDown(KeyCode.A))
            return Vector2Int.left;
        if (Input.GetKeyDown(KeyCode.RightArrow) || Input.GetKeyDown(KeyCode.D))
            return Vector2Int.right;

        return null;
    }

    private Vector2Int? ReadJoystickDirection()
    {
        if (_joystickInput.sqrMagnitude < joystickDeadZone * joystickDeadZone)
            return null;

        Vector2 v = _joystickInput.normalized;
        if (Mathf.Abs(v.x) > Mathf.Abs(v.y))
            return v.x > 0 ? Vector2Int.right : Vector2Int.left;

        return v.y > 0 ? Vector2Int.up : Vector2Int.down;
    }

    private IEnumerator MoveOneTileCoroutine(Vector2Int direction)
    {
        _isMoving = true;
        _facing = direction;

        Vector2Int targetGrid = _gridPos + direction;
        Vector3 start = transform.position;
        Vector3 end = GridToWorld(targetGrid);

        if (moveDuration <= 0f)
        {
            transform.position = end;
            _rb.position = new Vector2(end.x, end.y);
        }
        else
        {
            float elapsed = 0f;
            while (elapsed < moveDuration)
            {
                elapsed += Time.deltaTime;
                float t = Mathf.Clamp01(elapsed / moveDuration);
                Vector3 pos = Vector3.Lerp(start, end, t);
                transform.position = pos;
                _rb.position = new Vector2(pos.x, pos.y);
                yield return null;
            }

            transform.position = end;
            _rb.position = new Vector2(end.x, end.y);
        }

        _gridPos = targetGrid;
        _isMoving = false;

        // 1칸 이동이 완전히 끝난 뒤에만 서버 저장 (이동 중 POST 방지)
        if (networkManager != null)
            networkManager.SavePosition(_gridPos.x, _gridPos.y);
    }

#if UNITY_EDITOR
    private void OnDrawGizmosSelected()
    {
        Gizmos.color = Color.cyan;
        Vector2Int g = Application.isPlaying ? _gridPos : WorldToGrid(transform.position);
        Vector3 center = GridToWorld(g);
        Gizmos.DrawWireCube(center, new Vector3(tileSize * 0.9f, tileSize * 0.9f, 0.1f));
    }
#endif
}
