using UnityEngine;

/// <summary>
/// 필드 몬스터. 체력 0 시 파괴 + 서버 경험치 요청.
/// Layer: Monster / Collider2D: IsTrigger=false 권장
/// </summary>
[RequireComponent(typeof(Collider2D))]
public class Monster : MonoBehaviour
{
    [SerializeField] private int maxHp = 50;
    [SerializeField] private long expReward = 100;
    [SerializeField] private NetworkManager networkManager;

    private int _currentHp;
    private bool _isDead;

    public int CurrentHp => _currentHp;
    public long ExpReward => expReward;

    private void Awake()
    {
        _currentHp = maxHp;
        if (networkManager == null)
            networkManager = FindObjectOfType<NetworkManager>();
    }

    public void TakeDamage(int damage)
    {
        if (_isDead || damage <= 0) return;

        _currentHp -= damage;
        Debug.Log($"[Monster] {name} -{damage} HP ({_currentHp}/{maxHp})");

        if (_currentHp > 0) return;

        Die();
    }

    private void Die()
    {
        if (_isDead) return;
        _isDead = true;

        if (networkManager != null)
            networkManager.RequestGainExp(expReward);
        else
            Debug.LogWarning("[Monster] NetworkManager 없음 — EXP 미전송");

        Destroy(gameObject);
    }
}
