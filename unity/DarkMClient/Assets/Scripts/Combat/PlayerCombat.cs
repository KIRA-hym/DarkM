using UnityEngine;

/// <summary>
/// 바라보는 방향 앞 1칸(Grid)의 Monster 공격.
/// 공격 버튼 OnClick → PlayerCombat.OnAttackButton()
/// </summary>
[RequireComponent(typeof(MobileController))]
public class PlayerCombat : MonoBehaviour
{
    [Header("Combat")]
    [SerializeField] private int attackDamage = 15;
    [SerializeField] private float attackCooldown = 0.35f;
    [SerializeField] private float detectRadius = 0.35f;

    [Header("Layer")]
    [Tooltip("Project Settings → Tags and Layers → Monster 레이어 생성 후 할당")]
    [SerializeField] private LayerMask monsterLayerMask;

    private MobileController _movement;
    private float _lastAttackTime;

    private void Awake()
    {
        _movement = GetComponent<MobileController>();
    }

    /// <summary>UI 공격 버튼 OnClick</summary>
    public void OnAttackButton()
    {
        TryAttack();
    }

    /// <summary>에디터 테스트: Space 키</summary>
    private void Update()
    {
        if (Input.GetKeyDown(KeyCode.Space))
            TryAttack();
    }

    public void TryAttack()
    {
        if (_movement == null || _movement.IsMoving) return;
        if (Time.time - _lastAttackTime < attackCooldown) return;

        Vector2Int targetGrid = _movement.GridPosition + _movement.FacingDirection;
        Vector3 targetWorld = _movement.GridToWorld(targetGrid);
        Vector2 detectCenter = new Vector2(targetWorld.x, targetWorld.y);

        Collider2D hit = Physics2D.OverlapCircle(detectCenter, detectRadius, monsterLayerMask);

        if (hit == null)
        {
            Debug.Log($"[PlayerCombat] 공격 빗나감 — 타일 ({targetGrid.x}, {targetGrid.y})");
            return;
        }

        Monster monster = hit.GetComponent<Monster>();
        if (monster == null)
            monster = hit.GetComponentInParent<Monster>();

        if (monster == null)
        {
            Debug.LogWarning($"[PlayerCombat] Monster 컴포넌트 없음: {hit.name}");
            return;
        }

        _lastAttackTime = Time.time;
        monster.TakeDamage(attackDamage);
        Debug.Log($"[PlayerCombat] {monster.name} 공격! 데미지 {attackDamage}");
    }

#if UNITY_EDITOR
    private void OnDrawGizmosSelected()
    {
        MobileController move = _movement != null ? _movement : GetComponent<MobileController>();
        if (move == null) return;

        Vector2Int targetGrid = move.GridPosition + move.FacingDirection;
        Vector3 center = move.GridToWorld(targetGrid);
        Gizmos.color = Color.red;
        Gizmos.DrawWireSphere(center, detectRadius);
    }
#endif
}
