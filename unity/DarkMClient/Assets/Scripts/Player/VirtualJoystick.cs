using UnityEngine;
using UnityEngine.EventSystems;

/// <summary>
/// 간단한 온스크린 조이스틱 (선택).
/// MobileController.SetJoystickInput 에 연결.
///
/// [연결]
/// 1. Canvas → UI → Image "JoystickBackground" (반투명 원)
/// 2. 자식 Image "JoystickHandle"
/// 3. JoystickBackground에 이 스크립트 + MobileController 참조
/// </summary>
public class VirtualJoystick : MonoBehaviour, IDragHandler, IPointerUpHandler, IPointerDownHandler
{
    [SerializeField] private RectTransform background;
    [SerializeField] private RectTransform handle;
    [SerializeField] private float handleRange = 60f;
    [SerializeField] private MobileController player;

    private Vector2 _input;

    private void Reset()
    {
        background = GetComponent<RectTransform>();
    }

    public void OnPointerDown(PointerEventData eventData) => OnDrag(eventData);

    public void OnDrag(PointerEventData eventData)
    {
        if (background == null || handle == null) return;

        RectTransformUtility.ScreenPointToLocalPointInRectangle(
            background, eventData.position, eventData.pressEventCamera, out Vector2 local);

        Vector2 clamped = Vector2.ClampMagnitude(local, handleRange);
        handle.anchoredPosition = clamped;
        _input = clamped / handleRange;

        if (player != null)
            player.SetJoystickInput(_input);
    }

    public void OnPointerUp(PointerEventData eventData)
    {
        _input = Vector2.zero;
        if (handle != null) handle.anchoredPosition = Vector2.zero;
        if (player != null) player.SetJoystickInput(Vector2.zero);
    }
}
