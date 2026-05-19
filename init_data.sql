-- DarkM 초기 더미 데이터 — Oracle Database 19c
-- schema.sql 실행 후 적용: sqlplus user/pass@db @init_data.sql
-- 출처: lod.nexon.com, GG게임/minimob 공략, 커뮤니티 자료

SET DEFINE OFF;

-- ═══════════════════════════════════════════════════
-- 아이템 (items)
-- type: 0=소모 1=무기 2=방어 3=악세 4=퀘스트
-- equip_slot: 0=무기 1=방패 2=투구 3=갑옷 4=장갑 5=신발 6=목걸이 7=벨트
-- ═══════════════════════════════════════════════════

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1001, '동목도', 1, 0, 5, 0, 0, 0, 0, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1002, '가죽갑옷', 2, 3, 0, 3, 10, 0, 0, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1003, '가죽장갑', 2, 4, 0, 1, 0, 0, 0, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1004, '가죽신발', 2, 5, 0, 1, 0, 0, 0, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1005, '나무 방패', 2, 1, 0, 2, 0, 0, 0, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1010, '에페', 1, 0, 10, 0, 0, 0, 500, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1011, '11제 에페', 1, 0, 18, 0, 0, 0, 3000, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1012, '26제 에페', 1, 0, 30, 0, 0, 0, 12000, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1013, '홀리완드', 1, 0, 15, 0, 0, 0, 5000, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1020, '천 갑옷', 2, 3, 0, 5, 0, 0, 2000, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1021, '가죽 투구', 2, 2, 0, 2, 0, 0, 1500, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1022, '철 방패', 2, 1, 0, 5, 0, 0, 2500, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1030, '화염의목걸이', 3, 6, 0, 0, 0, 0, 5000, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1031, '대지의목걸이', 3, 6, 0, 0, 0, 0, 10000, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1032, '바다의목걸이', 3, 6, 0, 0, 0, 0, 10000, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1033, '바람의목걸이', 3, 6, 0, 0, 0, 0, 10000, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1034, '대지의벨트', 3, 7, 0, 0, 20, 0, 10000, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1040, '강력한연필', 1, 0, 160, 0, 0, 0, 7000000, 1, 0);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1041, '보라색물약', 0, NULL, 0, 0, 30, 30, 0, 99, 1);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1042, '소형체력물약', 0, NULL, 0, 0, 50, 0, 200, 99, 1);

INSERT INTO items (id, name, type, equip_slot, atk, def, hp_bonus, mp_bonus, price, max_stack, usable)
VALUES (1043, '소형마력물약', 0, NULL, 0, 0, 0, 30, 200, 99, 1);

-- ═══════════════════════════════════════════════════
-- 몬스터 (monsters)
-- map_id: 1=튜토리얼 2=노비스 3=밀레스던전 4=포테의숲
-- ═══════════════════════════════════════════════════

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2001, '팜펫', 1, 3, 35, 0, 6, 0, 500, 5, 20, 0, '튜토리얼 첫 몬스터. Lv3까지 사냥 [GG게임]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2002, '갈색생쥐', 2, 5, 40, 0, 7, 0, 800, 10, 30, 0, '노비스 지하던전 B3/A3 [dcinside]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2003, '브라운맨티스', 2, 6, 55, 0, 10, 1, 1200, 15, 40, 0, '노비스 지하던전 [dcinside]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2010, '주황색쥐', 3, 4, 30, 0, 5, 0, 600, 8, 25, 0, '밀던 1~2층 [minimob]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2011, '지네', 3, 5, 45, 0, 8, 0, 900, 10, 30, 0, '밀던 1~2층 [minimob]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2012, '거미', 3, 6, 50, 0, 9, 1, 1100, 12, 35, 0, '밀던 1~2층 [minimob]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2013, '다크스켈레톤', 3, 8, 90, 20, 18, 3, 2500, 30, 80, 0, '밀던 3층+ 언데드. 마법공격 [minimob]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2014, '밀레스해골지네', 3, 45, 800, 50, 45, 8, 150000, 200, 500, 0, '밀던 10층+. 언데드의증거 드랍 [lod.nexon.com]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2020, '팜펫', 4, 15, 80, 30, 14, 2, 10000, 20, 60, 0, '포테 1존. 저주+마법 [minimob]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2021, '보라팜펫', 4, 18, 100, 40, 16, 3, 12000, 25, 70, 0, '포테 2-R [minimob]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2022, '실버팜펫', 4, 20, 120, 40, 20, 4, 15000, 30, 80, 1, '포테 2-R 선공 [minimob]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2023, '놀', 4, 30, 200, 0, 25, 5, 7040, 50, 120, 0, '포테 4존 [lod.nexon.com 2006]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2024, '앤트자이언트', 4, 35, 350, 60, 35, 8, 36420, 80, 200, 0, '포테 4존 [lod.nexon.com 2006]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2025, '울프라이더', 4, 38, 420, 0, 42, 10, 45955, 100, 250, 0, '포테 4존 [lod.nexon.com 2006]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2026, '은빛늑대', 4, 40, 500, 0, 48, 12, 59293, 120, 300, 0, '포테 4존 [lod.nexon.com 2006]');

INSERT INTO monsters (id, name, map_id, monster_level, hp, mp, atk, def, exp_reward, gold_min, gold_max, aggro, notes)
VALUES (2027, '강력한사슴', 4, 25, 1200, 0, 60, 15, 80000, 500, 2000, 1, '포테 보스급. 초보 단독 비권장 [minimob]');

-- ═══════════════════════════════════════════════════
-- 데모 계정 (개발/테스트용)
-- ═══════════════════════════════════════════════════

INSERT INTO users (id, login_id, password_hash)
VALUES (1, 'testuser', 'demo_hash_placeholder');

INSERT INTO characters (id, user_id, name, job, char_level, hp, max_hp, mp, max_mp,
                        str, dex, intel, vit, gold, map_id, pos_x, pos_y)
VALUES (1, 1, '데모전사', 0, 11, 150, 150, 60, 60, 14, 10, 10, 12, 25000, 3, 10, 10);

INSERT INTO inventory (id, character_id, item_id, quantity, slot) VALUES (1, 1, 1011, 1, 100);
INSERT INTO inventory (id, character_id, item_id, quantity, slot) VALUES (2, 1, 1020, 1, 103);
INSERT INTO inventory (id, character_id, item_id, quantity, slot) VALUES (3, 1, 1022, 1, 101);
INSERT INTO inventory (id, character_id, item_id, quantity, slot) VALUES (4, 1, 1030, 1, 106);
INSERT INTO inventory (id, character_id, item_id, quantity, slot) VALUES (5, 1, 1034, 1, 107);
INSERT INTO inventory (id, character_id, item_id, quantity, slot) VALUES (6, 1, 1042, 5, 0);
INSERT INTO inventory (id, character_id, item_id, quantity, slot) VALUES (7, 1, 1043, 3, 1);

-- ── 시퀀스 동기화 (수동 ID 삽입 후 NEXTVAL 충돌 방지) ──
DECLARE
    v_next_users      NUMBER;
    v_next_characters NUMBER;
    v_next_inventory  NUMBER;
BEGIN
    SELECT NVL(MAX(id), 0) + 1 INTO v_next_users      FROM users;
    SELECT NVL(MAX(id), 0) + 1 INTO v_next_characters FROM characters;
    SELECT NVL(MAX(id), 0) + 1 INTO v_next_inventory  FROM inventory;

    EXECUTE IMMEDIATE 'DROP SEQUENCE seq_users';
    EXECUTE IMMEDIATE 'CREATE SEQUENCE seq_users START WITH ' || v_next_users
        || ' INCREMENT BY 1 NOCACHE NOCYCLE';

    EXECUTE IMMEDIATE 'DROP SEQUENCE seq_characters';
    EXECUTE IMMEDIATE 'CREATE SEQUENCE seq_characters START WITH ' || v_next_characters
        || ' INCREMENT BY 1 NOCACHE NOCYCLE';

    EXECUTE IMMEDIATE 'DROP SEQUENCE seq_inventory';
    EXECUTE IMMEDIATE 'CREATE SEQUENCE seq_inventory START WITH ' || v_next_inventory
        || ' INCREMENT BY 1 NOCACHE NOCYCLE';
END;
/

COMMIT;
