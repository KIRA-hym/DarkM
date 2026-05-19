# Oracle JDBC 연동 가이드 (DarkM / Oracle 19c)

## 1. DB 준비

```bash
sqlplus darkm/darkm@localhost:1521/XEPDB1
@schema.sql
@init_data.sql
@sql/alter_tb_character_position.sql
```

`alter_tb_character_position.sql` 은 `users` → `tb_users`, `characters` → `tb_character` 로 이름을 바꾸고  
`pos_x`, `pos_y` 컬럼이 없으면 추가합니다.

## 2. Maven 의존성 (pom.xml에 이미 포함)

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
<dependency>
    <groupId>com.oracle.database.jdbc</groupId>
    <artifactId>ojdbc11</artifactId>
    <scope>runtime</scope>
</dependency>
```

Maven Central에서 **ojdbc11** (Java 11+, Oracle 19c 권장) 또는 **ojdbc8** (Java 8) 을 자동 다운로드합니다.  
**ojdbc8.jar 수동 배치는 불필요**합니다.

### 외장 Tomcat에 수동 배치가 필요한 경우 (레거시)

1. [Oracle JDBC Downloads](https://www.oracle.com/database/technologies/appdev/jdbc-downloads.html) 에서 `ojdbc8.jar` 또는 `ojdbc11.jar` 다운로드
2. `$TOMCAT_HOME/lib/` 에 복사
3. Tomcat 재기동

Spring Boot WAR는 보통 `WEB-INF/lib`에 Maven이 jar를 포함하므로 별도 작업 없음.

## 3. application.properties

```properties
spring.datasource.url=jdbc:oracle:thin:@호스트:1521/서비스명
spring.datasource.username=darkm
spring.datasource.password=비밀번호
spring.datasource.driver-class-name=oracle.jdbc.OracleDriver
```

## 4. API 테스트

```bash
# 조회
curl "http://localhost:8080/api/character?id=testuser"

# 위치 저장
curl -X POST http://localhost:8080/api/character/move \
  -H "Content-Type: application/json" \
  -d "{\"charId\":1,\"posX\":12,\"posY\":10}"
```

## 5. Unity 연동

- `NetworkManager`: 로드 후 `OnCharacterLoaded` → Player 위치 동기화
- `MobileController`: **1칸 이동 완료 후** `SavePosition(gridX, gridY)` 1회만 호출

## 6. 트러블슈팅

| 오류 | 조치 |
|---|---|
| ORA-12541 TNS | listener/포트/서비스명 확인 |
| ORA-00942 table not found | `alter_tb_character_position.sql` 실행 |
| ORA-01017 invalid username | DB 계정·비밀번호 확인 |
| 404 GET character | `init_data`의 login_id=`testuser` 확인 |
