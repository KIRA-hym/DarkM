-- TB_CHARACTER 위치 컬럼 추가 (Oracle 19c)
-- 이미 schema.sql 전체 적용 시 pos_x/pos_y 가 있으면 ORA-01430 무시됨
-- sqlplus darkm/darkm@XEPDB1 @alter_tb_character_position.sql

-- 기존 characters 테이블 사용 중이면 TB_ 접두어로 변경 (1회)
BEGIN
  EXECUTE IMMEDIATE 'ALTER TABLE users RENAME TO tb_users';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE NOT IN (-942, -955) THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'ALTER TABLE characters RENAME TO tb_character';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE NOT IN (-942, -955) THEN RAISE; END IF;
END;
/

-- pos_x 추가
BEGIN
  EXECUTE IMMEDIATE '
    ALTER TABLE tb_character ADD (
      pos_x NUMBER(10) DEFAULT 0 NOT NULL
    )';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1430 THEN RAISE; END IF;
END;
/

-- pos_y 추가
BEGIN
  EXECUTE IMMEDIATE '
    ALTER TABLE tb_character ADD (
      pos_y NUMBER(10) DEFAULT 0 NOT NULL
    )';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1430 THEN RAISE; END IF;
END;
/

COMMIT;
