-- TB_CHARACTER 에 pos_x, pos_y 만 추가 (테이블명이 이미 TB_CHARACTER 인 경우)
-- sqlplus darkm/darkm@XEPDB1 @sql/alter_tb_character_add_position_only.sql

ALTER TABLE tb_character ADD (pos_x NUMBER(10) DEFAULT 0 NOT NULL);
ALTER TABLE tb_character ADD (pos_y NUMBER(10) DEFAULT 0 NOT NULL);

COMMIT;
