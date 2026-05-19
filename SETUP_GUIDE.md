# DarkM 적용 가이드

어둠의전설 스타일 2D 타일 RPG — Java Tomcat + Unity 2D 연동

---

## 1. Java Tomcat API (`CharacterController`)

### 프로젝트 위치

```
backend/
  pom.xml
  src/main/java/com/darkm/
    DarkMApplication.java
    controller/CharacterController.java
    dto/CharacterResponse.java
```

### 로컬 실행 (내장 Tomcat)

```bash
cd backend
mvn spring-boot:run
```

브라우저 확인:

```
http://localhost:8080/api/character?id=testuser
```

예상 JSON:

```json
{
  "charId": 1,
  "loginId": "testuser",
  "name": "데모전사",
  "jobClass": 0,
  "level": 11,
  "hp": 150,
  "maxHp": 150,
  "mp": 60,
  "maxMp": 60,
  "exp": 12500
}
```

### 외장 Tomcat 9/10 WAR 배포

```bash
cd backend
mvn clean package -DskipTests
```

생성된 `target/darkm-server-0.1.0-SNAPSHOT.war` 를 Tomcat `webapps/` 에 복사 후 기동.

- URL: `http://localhost:8080/darkm-server-0.1.0-SNAPSHOT/api/character?id=testuser`
- Unity `baseUrl` 을 WAR 컨텍스트 경로에 맞게 수정

### Oracle 연동 시

`CharacterController.buildStub()` 를 JDBC/MyBatis Repository 호출로 교체.  
DB 컬럼 매핑: `char_level` → `level`, `job` → `jobClass`, `exp` → `exp`.

---

## 2. Unity — NetworkManager

### 스크립트

| 파일 | 역할 |
|---|---|
| `Assets/Scripts/Network/CharacterDto.cs` | JSON DTO |
| `Assets/Scripts/Network/NetworkManager.cs` | UnityWebRequest + UI 갱신 |

### 에디터 씬 구성 (단계별)

#### Step 1 — Canvas UI

1. **GameObject → UI → Canvas** (Screen Space - Overlay)
2. Canvas 하위에 Panel `StatusPanel` 생성
3. Panel 안에 UI 배치:
   - **Text - TextMeshPro** × 6: `NameText`, `LevelText`, `JobText`, `HpText`, `MpText`, `ExpText`
   - **Slider** × 2: `HpSlider`, `MpSlider` (Min=0, Max=100 — 런타임에 maxHp/maxMp로 덮어씀)
   - **Text** 1개: `StatusText` (연결 상태 메시지)

> TMP 미설치 시: Window → TextMeshPro → Import TMP Essential Resources  
> Legacy Text만 쓸 경우 Inspector의 Legacy Text 필드 사용

#### Step 2 — NetworkManager 오브젝트

1. Hierarchy 빈 GameObject `NetworkManager` 생성
2. **Add Component → NetworkManager**
3. Inspector 설정:

| 필드 | 값 |
|---|---|
| Base Url | `http://127.0.0.1:8080` (에디터) |
| Login Id | `testuser` |
| Name Text | NameText 드래그 |
| Level Text | LevelText 드래그 |
| … | 나머지 UI 동일 |
| Hp Slider / Mp Slider | 각 Slider 드래그 |
| Status Text | StatusText 드래그 |

#### Step 3 — 새로고침 버튼 (선택)

1. Button `BtnReload` 생성
2. On Click → `NetworkManager.LoadCharacter`

#### Step 4 — Play 테스트

1. Tomcat/Spring Boot 서버 기동
2. Unity Play → Start() 에서 자동 `LoadCharacter()` 호출
3. StatusPanel에 Lv.11, HP 150/150 등 표시 확인

### 실제 Android/iOS 기기 테스트

- PC와 폰이 **같은 Wi-Fi**
- Windows 방화벽에서 **8080 인바운드 허용**
- Unity Base Url: `http://<PC의 LAN IP>:8080` (예: `http://192.168.0.10:8080`)
- `127.0.0.1` 은 기기 자신을 가리키므로 실기기에서 동작하지 않음

---

## 3. Unity — MobileController (격자 이동)

### 스크립트

| 파일 | 역할 |
|---|---|
| `Assets/Scripts/Player/MobileController.cs` | 4방향 타일 이동 |
| `Assets/Scripts/Player/VirtualJoystick.cs` | (선택) 터치 조이스틱 |

### 에디터 씬 구성

#### Step 1 — Tilemap (없을 경우)

1. **GameObject → 2D Object → Tilemap → Rectangular**
2. `Grid` 오브젝트 선택 → Cell Size **(1, 1, 0)** 확인
3. `MobileController.tileSize = 1` 과 일치시킬 것

#### Step 2 — Player

1. 스프라이트 또는 Placeholder Sprite 로 `Player` GameObject 생성
2. Position을 격자 위에 배치 (예: 0, 0, 0)
3. 컴포넌트 추가:
   - **Rigidbody2D** — Body Type: Kinematic, Gravity Scale: 0
   - **BoxCollider2D** (선택, 추후 벽 충돌용)
   - **MobileController**
4. Inspector:

| 필드 | 권장값 |
|---|---|
| Tile Size | 1 (Grid Cell Size와 동일) |
| Move Duration | 0.12 |
| Enable Keyboard Debug | ✓ (에디터 WASD 테스트) |

#### Step 3 — 방향 버튼 (모바일 UI)

Canvas 하위에 Button 4개: `BtnUp`, `BtnDown`, `BtnLeft`, `BtnRight`

각 Button **On Click ()**:

| 버튼 | Target | Function |
|---|---|---|
| BtnUp | Player (MobileController) | `MobileController.OnMoveUp` |
| BtnDown | Player | `OnMoveDown` |
| BtnLeft | Player | `OnMoveLeft` |
| BtnRight | Player | `OnMoveRight` |

#### Step 4 — 가상 조이스틱 (선택)

1. Canvas → UI → Image `JoystickBG` (Anchor: 좌하단, 150×150)
2. JoystickBG 자식 Image `JoystickHandle` (50×50, 중앙)
3. JoystickBG에 **VirtualJoystick** 추가
4. Player 참조, Background/Handle RectTransform 연결

#### Step 5 — 동작 확인

- **에디터**: 방향키/WASD → 1칸씩 이동, 이동 중 추가 입력 무시
- **Scene 뷰**: Player 선택 시 청색 와이어 큐브 = 현재 점유 타일
- **모바일**: 버튼 또는 조이스틱

### 격자 이동 수학 요약

```
gridX = round(worldX / tileSize)
gridY = round(worldY / tileSize)
worldX = gridX * tileSize
worldY = gridY * tileSize
```

한 번 입력 → `targetGrid = currentGrid + direction(±1,0 or 0,±1)` → `moveDuration` 동안 Lerp.

---

## 4. 전체 테스트 순서

```
1. backend: mvn spring-boot:run
2. 브라우저 JSON 확인
3. Unity: StatusPanel + NetworkManager 연결 → Play → UI 갱신
4. Unity: Player + MobileController → WASD/버튼 이동
5. (선택) Android 빌드 → LAN IP로 API 호출
```

---

## 5. 트러블슈팅

| 증상 | 해결 |
|---|---|
| Unity `Connection refused` | 서버 미기동, 포트/URL 오류 |
| JSON 파싱 실패 | Java 필드명과 CharacterDto 불일치 확인 |
| 실기기 API 실패 | 127.0.0.1 → PC LAN IP, 방화벽 확인 |
| 캐릭터가 타일 중간에 있음 | Play 시작 시 SnapToNearestGrid 호출됨 — tileSize 확인 |
| 이동이 대각선 | MobileController는 4방향만 — 조이스틱 dead zone 조정 |

---

## 6. Oracle JDBC 연동 (위치 저장)

상세: [backend/ORACLE_JDBC.md](backend/ORACLE_JDBC.md)

```bash
sqlplus darkm/darkm@XEPDB1 @schema.sql @init_data.sql @sql/alter_tb_character_position.sql
cd backend && mvn spring-boot:run
```

- GET `/api/character?id=testuser` → Oracle `tb_character` + `tb_users` 조회
- POST `/api/character/move` → `{ "charId": 1, "posX": 11, "posY": 10 }`
- Unity `MobileController` → Network Manager 필드 연결 필수

---

## 7. 다음 단계 (Oracle 연동)

1. `schema.sql` / `init_data.sql` Oracle에 적용
2. Spring `spring-boot-starter-jdbc` + Oracle JDBC 추가
3. `CharacterController` 에서 `SELECT ... FROM characters c JOIN users u ... WHERE u.login_id = ?`
4. 이동 완료 시 `UPDATE characters SET pos_x=?, pos_y=?, map_id=?` API 추가
