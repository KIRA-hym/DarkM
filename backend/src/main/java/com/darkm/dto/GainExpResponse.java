package com.darkm.dto;

public class GainExpResponse {

    public boolean success;
    public long charId;
    public int level;
    public long exp;
    public int hp;
    public int maxHp;
    public int mp;
    public int maxMp;
    public boolean leveledUp;
    public int levelsGained;
    public String message;

    public GainExpResponse() {
    }

    public static GainExpResponse ok(long charId, int level, long exp,
                                   int hp, int maxHp, int mp, int maxMp,
                                   boolean leveledUp, int levelsGained) {
        GainExpResponse res = new GainExpResponse();
        res.success = true;
        res.charId = charId;
        res.level = level;
        res.exp = exp;
        res.hp = hp;
        res.maxHp = maxHp;
        res.mp = mp;
        res.maxMp = maxMp;
        res.leveledUp = leveledUp;
        res.levelsGained = levelsGained;
        res.message = leveledUp ? "LEVEL UP!" : "OK";
        return res;
    }

    public static GainExpResponse fail(String message) {
        GainExpResponse res = new GainExpResponse();
        res.success = false;
        res.message = message;
        return res;
    }
}
