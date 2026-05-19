package com.darkm.service;

import org.springframework.stereotype.Service;

/**
 * 레벨업 규칙: 누적 EXP(exp 컬럼)가 (현재 레벨 × 100)을 초과하면 레벨+1, max_hp/max_mp +50
 */
@Service
public class LevelUpService {

    public static final class LevelUpResult {
        public final int level;
        public final long exp;
        public final int maxHp;
        public final int maxMp;
        public final int levelsGained;

        public LevelUpResult(int level, long exp, int maxHp, int maxMp, int levelsGained) {
            this.level = level;
            this.exp = exp;
            this.maxHp = maxHp;
            this.maxMp = maxMp;
            this.levelsGained = levelsGained;
        }
    }

    public LevelUpResult apply(long currentExp, int currentLevel, int currentMaxHp, int currentMaxMp,
                               long gainedExp) {
        long exp = currentExp + gainedExp;
        int level = currentLevel;
        int maxHp = currentMaxHp;
        int maxMp = currentMaxMp;
        int levelsGained = 0;

        while (exp > (long) level * 100L) {
            exp -= (long) level * 100L;
            level++;
            maxHp += 50;
            maxMp += 50;
            levelsGained++;
        }

        return new LevelUpResult(level, exp, maxHp, maxMp, levelsGained);
    }
}
