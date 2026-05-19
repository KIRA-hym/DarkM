-- DarkM: 모바일 2D RPG — Oracle Database 19c 스키마
-- users → characters → inventory, items/monsters(마스터)
-- 실행: sqlplus user/pass@db @schema.sql

-- ── 기존 객체 정리 (재실행용) ─────────────────────
BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_inventory_bi';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -4080 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_characters_bi';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -4080 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_users_bi';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -4080 THEN RAISE; END IF;
END;
/

BEGIN EXECUTE IMMEDIATE 'DROP TABLE inventory CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE characters CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE users CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE items CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE monsters CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/

BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_inventory'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -2289 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_characters'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -2289 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_users'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -2289 THEN RAISE; END IF; END;
/

-- ── 시퀀스 (AUTO INCREMENT 대체) ──────────────────
CREATE SEQUENCE seq_users
  START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_characters
  START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_inventory
  START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

-- ── 회원 ──────────────────────────────────────────
CREATE TABLE users (
    id            NUMBER(19)     NOT NULL,
    login_id      VARCHAR2(100)  NOT NULL,
    password_hash VARCHAR2(256) NOT NULL,
    created_at    TIMESTAMP      DEFAULT SYSTIMESTAMP NOT NULL,
    last_login_at TIMESTAMP,
    CONSTRAINT pk_users PRIMARY KEY (id),
    CONSTRAINT uk_users_login_id UNIQUE (login_id)
);

-- ── 캐릭터 ────────────────────────────────────────
CREATE TABLE characters (
    id          NUMBER(19)    NOT NULL,
    user_id     NUMBER(19)    NOT NULL,
    name        VARCHAR2(50)  NOT NULL,
    job         NUMBER(3)     DEFAULT 0 NOT NULL,       -- 0=전사, 1=도적, 2=마법사 …
    char_level  NUMBER(5)     DEFAULT 1 NOT NULL,       -- LEVEL 예약어 회피
    exp         NUMBER(19)    DEFAULT 0 NOT NULL,
    hp          NUMBER(10)    DEFAULT 100 NOT NULL,
    max_hp      NUMBER(10)    DEFAULT 100 NOT NULL,
    mp          NUMBER(10)    DEFAULT 50 NOT NULL,
    max_mp      NUMBER(10)    DEFAULT 50 NOT NULL,
    str         NUMBER(5)     DEFAULT 10 NOT NULL,      -- 힘
    dex         NUMBER(5)     DEFAULT 10 NOT NULL,      -- 민첩
    intel       NUMBER(5)     DEFAULT 10 NOT NULL,      -- 지능
    vit         NUMBER(5)     DEFAULT 10 NOT NULL,      -- 체력
    gold        NUMBER(19)    DEFAULT 0 NOT NULL,
    map_id      NUMBER(10)    DEFAULT 1 NOT NULL,
    pos_x       NUMBER(10)    DEFAULT 0 NOT NULL,
    pos_y       NUMBER(10)    DEFAULT 0 NOT NULL,
    created_at  TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
    updated_at  TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT pk_characters PRIMARY KEY (id),
    CONSTRAINT uk_characters_user_name UNIQUE (user_id, name),
    CONSTRAINT fk_characters_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON DELETE CASCADE
);

-- ── 아이템 (마스터) ───────────────────────────────
CREATE TABLE items (
    id         NUMBER(10)    NOT NULL,
    name       VARCHAR2(100) NOT NULL,
    type       NUMBER(3)     NOT NULL,                  -- 0=소모,1=무기,2=방어,3=악세,4=퀘스트
    equip_slot NUMBER(3),                               -- 0~7 (무기~벨트)
    atk        NUMBER(10)    DEFAULT 0 NOT NULL,
    def        NUMBER(10)    DEFAULT 0 NOT NULL,
    hp_bonus   NUMBER(10)    DEFAULT 0 NOT NULL,
    mp_bonus   NUMBER(10)    DEFAULT 0 NOT NULL,
    price      NUMBER(19)    DEFAULT 0 NOT NULL,
    max_stack  NUMBER(5)     DEFAULT 1 NOT NULL,
    usable     NUMBER(1)     DEFAULT 0 NOT NULL,        -- 0=불가, 1=사용 가능
    CONSTRAINT pk_items PRIMARY KEY (id),
    CONSTRAINT ck_items_usable CHECK (usable IN (0, 1))
);

-- ── 인벤토리 ──────────────────────────────────────
-- slot: 0~99=가방, 100~107=장착 (100=무기 … 107=벨트)
CREATE TABLE inventory (
    id           NUMBER(19)  NOT NULL,
    character_id NUMBER(19)  NOT NULL,
    item_id      NUMBER(10)  NOT NULL,
    quantity     NUMBER(10)  DEFAULT 1 NOT NULL,
    slot         NUMBER(5)   NOT NULL,
    CONSTRAINT pk_inventory PRIMARY KEY (id),
    CONSTRAINT uk_inventory_char_slot UNIQUE (character_id, slot),
    CONSTRAINT ck_inventory_quantity CHECK (quantity > 0),
    CONSTRAINT ck_inventory_slot CHECK (slot >= 0),
    CONSTRAINT fk_inventory_character FOREIGN KEY (character_id)
        REFERENCES characters (id) ON DELETE CASCADE,
    CONSTRAINT fk_inventory_item FOREIGN KEY (item_id)
        REFERENCES items (id)
);

-- ── 몬스터 (마스터) ───────────────────────────────
CREATE TABLE monsters (
    id            NUMBER(10)     NOT NULL,
    name          VARCHAR2(100)  NOT NULL,
    map_id        NUMBER(10)     DEFAULT 1 NOT NULL,
    monster_level NUMBER(5)      DEFAULT 1 NOT NULL,   -- LEVEL 예약어 회피
    hp            NUMBER(10)     DEFAULT 50 NOT NULL,
    mp            NUMBER(10)     DEFAULT 0 NOT NULL,
    atk           NUMBER(10)     DEFAULT 5 NOT NULL,
    def           NUMBER(10)     DEFAULT 0 NOT NULL,
    exp_reward    NUMBER(19)     DEFAULT 10 NOT NULL,  -- EXP 함수명 회피
    gold_min      NUMBER(10)     DEFAULT 0 NOT NULL,
    gold_max      NUMBER(10)     DEFAULT 5 NOT NULL,
    aggro         NUMBER(1)      DEFAULT 0 NOT NULL,   -- 0=선공X, 1=선공
    notes         VARCHAR2(500),
    CONSTRAINT pk_monsters PRIMARY KEY (id),
    CONSTRAINT ck_monsters_aggro CHECK (aggro IN (0, 1))
);

-- ── BEFORE INSERT 트리거 (시퀀스 자동 채번) ───────
CREATE OR REPLACE TRIGGER trg_users_bi
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
    IF :NEW.id IS NULL THEN
        :NEW.id := seq_users.NEXTVAL;
    END IF;
    IF :NEW.created_at IS NULL THEN
        :NEW.created_at := SYSTIMESTAMP;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_characters_bi
BEFORE INSERT ON characters
FOR EACH ROW
BEGIN
    IF :NEW.id IS NULL THEN
        :NEW.id := seq_characters.NEXTVAL;
    END IF;
    IF :NEW.created_at IS NULL THEN
        :NEW.created_at := SYSTIMESTAMP;
    END IF;
    IF :NEW.updated_at IS NULL THEN
        :NEW.updated_at := SYSTIMESTAMP;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_inventory_bi
BEFORE INSERT ON inventory
FOR EACH ROW
BEGIN
    IF :NEW.id IS NULL THEN
        :NEW.id := seq_inventory.NEXTVAL;
    END IF;
END;
/

-- ── 인덱스 ────────────────────────────────────────
CREATE INDEX idx_characters_user    ON characters (user_id);
CREATE INDEX idx_inventory_char     ON inventory (character_id);
CREATE INDEX idx_inventory_item     ON inventory (item_id);
CREATE INDEX idx_monsters_map       ON monsters (map_id);
