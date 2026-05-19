using System;
using System.Collections;
using System.Text;
using UnityEngine;
using UnityEngine.Networking;
using UnityEngine.UI;
using TMPro;

public class NetworkManager : MonoBehaviour
{
    [Header("Server")]
    [SerializeField] private string baseUrl = "http://127.0.0.1:8080";
    [SerializeField] private string loginId = "testuser";

    [Header("UI - Text (TMP)")]
    [SerializeField] private TMP_Text nameText;
    [SerializeField] private TMP_Text levelText;
    [SerializeField] private TMP_Text jobText;
    [SerializeField] private TMP_Text hpText;
    [SerializeField] private TMP_Text mpText;
    [SerializeField] private TMP_Text expText;
    [SerializeField] private TMP_Text statusText;

    [Header("UI - Legacy Text")]
    [SerializeField] private Text nameTextLegacy;
    [SerializeField] private Text levelTextLegacy;

    [Header("UI - Slider")]
    [SerializeField] private Slider hpSlider;
    [SerializeField] private Slider mpSlider;
    [SerializeField] private Slider expSlider;

    [Header("Level Up (optional)")]
    [SerializeField] private TMP_Text levelUpText;

    private CharacterDto _current;

    /// <summary>캐릭터 로드 완료 시 (MobileController 위치 동기화용)</summary>
    public event Action<CharacterDto> OnCharacterLoaded;

    public CharacterDto CurrentCharacter => _current;

    private void Start()
    {
        LoadCharacter();
    }

    public void LoadCharacter()
    {
        StartCoroutine(FetchCharacterCoroutine(loginId));
    }

    public void LoadCharacter(string id)
    {
        loginId = id;
        LoadCharacter();
    }

    /// <summary>
    /// 1칸 이동 완료 후 호출. 이동 중에는 MobileController에서 호출하지 않음.
    /// </summary>
    public void SavePosition(int posX, int posY)
    {
        if (_current == null || _current.charId <= 0)
        {
            Debug.LogWarning("[NetworkManager] SavePosition: 캐릭터 미로드");
            return;
        }

        StartCoroutine(SavePositionCoroutine(_current.charId, posX, posY));
    }

    /// <summary>몬스터 처치 후 서버에 경험치 반영 요청</summary>
    public void RequestGainExp(long gainedExp)
    {
        if (_current == null || _current.charId <= 0)
        {
            Debug.LogWarning("[NetworkManager] RequestGainExp: 캐릭터 미로드");
            return;
        }

        StartCoroutine(GainExpCoroutine(_current.charId, gainedExp));
    }

    private IEnumerator FetchCharacterCoroutine(string id)
    {
        SetStatus("서버 연결 중…");
        string url = $"{baseUrl.TrimEnd('/')}/api/character?id={UnityWebRequest.EscapeURL(id)}";

        using (UnityWebRequest request = UnityWebRequest.Get(url))
        {
            request.timeout = 10;
            yield return request.SendWebRequest();

#if UNITY_2020_1_OR_NEWER
            if (request.result != UnityWebRequest.Result.Success)
#else
            if (request.isNetworkError || request.isHttpError)
#endif
            {
                SetStatus($"오류: {request.error}");
                Debug.LogError($"[NetworkManager] GET {url}\n{request.downloadHandler.text}");
                yield break;
            }

            if (request.responseCode == 404)
            {
                SetStatus($"캐릭터 없음: {id}");
                yield break;
            }

            string json = request.downloadHandler.text;
            Debug.Log($"[NetworkManager] GET Response: {json}");

            CharacterDto dto = JsonUtility.FromJson<CharacterDto>(json);
            if (dto == null)
            {
                SetStatus("JSON 파싱 실패");
                yield break;
            }

            _current = dto;
            _current.posX = dto.posX;
            _current.posY = dto.posY;
            ApplyToUi(dto);
            SetStatus("로드 완료");
            OnCharacterLoaded?.Invoke(dto);
        }
    }

    private IEnumerator SavePositionCoroutine(long charId, int posX, int posY)
    {
        string url = $"{baseUrl.TrimEnd('/')}/api/character/move";

        var body = new CharacterMoveRequestDto
        {
            charId = charId,
            posX = posX,
            posY = posY
        };

        string json = JsonUtility.ToJson(body);
        byte[] raw = Encoding.UTF8.GetBytes(json);

        using (UnityWebRequest request = new UnityWebRequest(url, UnityWebRequest.kHttpVerbPOST))
        {
            request.uploadHandler = new UploadHandlerRaw(raw);
            request.downloadHandler = new DownloadHandlerBuffer();
            request.SetRequestHeader("Content-Type", "application/json");
            request.timeout = 10;

            yield return request.SendWebRequest();

#if UNITY_2020_1_OR_NEWER
            if (request.result != UnityWebRequest.Result.Success)
#else
            if (request.isNetworkError || request.isHttpError)
#endif
            {
                Debug.LogWarning($"[NetworkManager] POST move 실패: {request.error}");
                yield break;
            }

            Debug.Log($"[NetworkManager] 위치 저장 OK ({posX}, {posY}) → {request.downloadHandler.text}");

            if (_current != null)
            {
                _current.posX = posX;
                _current.posY = posY;
            }
        }
    }

    private IEnumerator GainExpCoroutine(long charId, long gainedExp)
    {
        string url = $"{baseUrl.TrimEnd('/')}/api/character/gain-exp";

        var body = new GainExpRequestDto { charId = charId, gainedExp = gainedExp };
        string json = JsonUtility.ToJson(body);
        byte[] raw = Encoding.UTF8.GetBytes(json);

        using (UnityWebRequest request = new UnityWebRequest(url, UnityWebRequest.kHttpVerbPOST))
        {
            request.uploadHandler = new UploadHandlerRaw(raw);
            request.downloadHandler = new DownloadHandlerBuffer();
            request.SetRequestHeader("Content-Type", "application/json");
            request.timeout = 10;

            yield return request.SendWebRequest();

#if UNITY_2020_1_OR_NEWER
            if (request.result != UnityWebRequest.Result.Success)
#else
            if (request.isNetworkError || request.isHttpError)
#endif
            {
                Debug.LogWarning($"[NetworkManager] gain-exp 실패: {request.error}");
                yield break;
            }

            GainExpResponseDto res = JsonUtility.FromJson<GainExpResponseDto>(request.downloadHandler.text);
            if (res == null || !res.success)
            {
                Debug.LogWarning("[NetworkManager] gain-exp 응답 실패");
                yield break;
            }

            ApplyGainExpResult(res);
            Debug.Log($"[NetworkManager] EXP +{gainedExp} → Lv.{res.level} ({res.exp}/{res.level * 100})");
        }
    }

    private void ApplyGainExpResult(GainExpResponseDto res)
    {
        if (_current == null) return;

        _current.level = res.level;
        _current.exp = res.exp;
        _current.hp = res.hp;
        _current.maxHp = res.maxHp;
        _current.mp = res.mp;
        _current.maxMp = res.maxMp;

        ApplyToUi(_current);

        if (res.leveledUp && levelUpText != null)
        {
            levelUpText.text = res.levelsGained > 1
                ? $"LEVEL UP x{res.levelsGained}!"
                : "LEVEL UP!";
            StartCoroutine(ClearLevelUpTextAfter(2f));
        }

        SetStatus(res.leveledUp ? "레벨 업!" : "경험치 획득");
    }

    private IEnumerator ClearLevelUpTextAfter(float seconds)
    {
        yield return new WaitForSeconds(seconds);
        if (levelUpText != null) levelUpText.text = string.Empty;
    }

    private void ApplyToUi(CharacterDto dto)
    {
        SetText(nameText, nameTextLegacy, dto.name);
        SetText(levelText, levelTextLegacy, $"Lv.{dto.level}");
        SetText(jobText, null, JobName(dto.jobClass));
        SetText(hpText, null, $"{dto.hp} / {dto.maxHp}");
        SetText(mpText, null, $"{dto.mp} / {dto.maxMp}");
        SetText(expText, null, $"{dto.exp} / {dto.level * 100}");

        if (hpSlider != null)
        {
            hpSlider.minValue = 0;
            hpSlider.maxValue = dto.maxHp;
            hpSlider.value = dto.hp;
        }

        if (mpSlider != null)
        {
            mpSlider.minValue = 0;
            mpSlider.maxValue = dto.maxMp;
            mpSlider.value = dto.mp;
        }

        if (expSlider != null)
        {
            int expToLevel = Mathf.Max(1, dto.level * 100);
            expSlider.minValue = 0;
            expSlider.maxValue = expToLevel;
            expSlider.value = Mathf.Clamp(dto.exp, 0, expToLevel);
        }
    }

    private static void SetText(TMP_Text tmp, Text legacy, string value)
    {
        if (tmp != null) tmp.text = value;
        if (legacy != null) legacy.text = value;
    }

    private static string JobName(int jobClass)
    {
        return jobClass switch
        {
            0 => "전사",
            1 => "도적",
            2 => "마법사",
            3 => "성직자",
            4 => "무도가",
            _ => $"직업 {jobClass}"
        };
    }

    private void SetStatus(string message)
    {
        if (statusText != null) statusText.text = message;
        Debug.Log($"[NetworkManager] {message}");
    }
}
