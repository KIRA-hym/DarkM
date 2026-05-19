# 전투 시스템 Unity 설정 가이드

인접 타일 공격 + 몬스터 + 경험치/레벨업 연동

---

## 1. Layer 설정 (필수)

1. **Edit → Project Settings → Tags and Layers**
2. **Layers** 에 빈 슬롯에 `Monster` 추가 (예: User Layer 6)
3. **Player** 레이어 추가 (선택, Player 오브젝트용)

| 오브젝트 | Layer |
|---|---|
| Player | Default 또는 Player |
| 몬스터 프리팹 | **Monster** |

`PlayerCombat` Inspector → **Monster Layer Mask** 에 **Monster** 레이어만 체크.

---

## 2. Monster 오브젝트 구성

1. Hierarchy → 2D Object → Sprite → 이름 `Slime` (예)
2. **Layer** = `Monster`
3. 컴포넌트:
   - **Sprite Renderer** — 몬스터 스프라이트
   - **BoxCollider2D** (또는 CircleCollider2D)
     - **Is Trigger** = OFF (OverlapCircle 감지용 solid collider)
     - Size: 타일 1칸에 맞게 (약 0.8 × 0.8)
   - **Monster** 스크립트
     - Max Hp: 50
     - Exp Reward: 100 (서버 gain-exp로 전달)
     - Network Manager: Hierarchy의 NetworkManager 드래그
4. Position을 **격자 정수 좌표**에 배치 (예: 12, 10)

### Collider 권장값

```
BoxCollider2D
  Size: (0.9, 0.9)
  Offset: (0, 0)
  Is Trigger: false
```

타일 중심에 몬스터 pivot이 있어야 `OverlapCircle`이 정확히 맞습니다.

---

## 3. Player 전투 설정

Player GameObject에 추가:

| 컴포넌트 | 설정 |
|---|---|
| MobileController | (기존) |
| **PlayerCombat** | Attack Damage: 15, Detect Radius: 0.35 |
| | Monster Layer Mask: **Monster** 만 선택 |

**Detect Radius** 는 `Tile Size(1) × 0.35` 정도 — 앞 1칸 중심에서 몬스터 Collider와 겹치도록 조정.

---

## 4. 공격 버튼 UI

1. Canvas → Button `BtnAttack` (우하단 등)
2. On Click → **Player** → `PlayerCombat.OnAttackButton`

에디터 테스트: **Space** 키로도 공격 가능.

---

## 5. 경험치 UI (선택)

StatusPanel에 **Slider** `ExpSlider` 추가:

- NetworkManager → **Exp Slider** 연결
- 표시: `현재 exp / (레벨 × 100)`

레벨업 팝업용 TMP Text → **Level Up Text** 연결.

---

## 6. 동작 흐름

```
1. Player 이동 → FacingDirection 갱신 (MobileController)
2. 공격 버튼 → PlayerCombat이 (GridPos + Facing) 타일 OverlapCircle
3. Monster.TakeDamage → HP 0 → Destroy + NetworkManager.RequestGainExp
4. POST /api/character/gain-exp → DB exp 갱신 + 레벨업
5. 응답 JSON → UI (레벨, HP/MP 바, EXP 바) 즉시 갱신
```

---

## 7. Raycast vs OverlapCircle

본 프로젝트는 **OverlapCircle**(타일 중심) 방식을 사용합니다.

- 고전 RPG처럼 **정확히 앞 1칸**만 검사
- Raycast는 Collider 경계에 따라 빗나갈 수 있어 격자 게임에는 OverlapCircle이 더 안정적

Scene 뷰에서 Player 선택 → **PlayerCombat** Gizmo(빨간 원)로 공격 판정 위치 확인.

---

## 8. API 테스트

```bash
curl -X POST http://localhost:8080/api/character/gain-exp \
  -H "Content-Type: application/json" \
  -d "{\"charId\":1,\"gainedExp\":500}"
```

레벨업 조건: `누적 exp > (현재 레벨 × 100)` 반복 시 레벨+1, max_hp/max_mp +50.

---

## 9. 트러블슈팅

| 증상 | 해결 |
|---|---|
| 공격이 항상 빗나감 | Monster Layer/Mask 확인, Collider 크기·위치 확인 |
| EXP 안 오름 | NetworkManager 연결, 서버 기동, charId 로드 여부 |
| 이동 중 공격됨 | PlayerCombat이 IsMoving 체크 — 정상 차단 |
| 레벨업 UI 안 뜸 | Level Up Text 필드 연결 |
