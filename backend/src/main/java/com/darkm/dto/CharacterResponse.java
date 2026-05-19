package com.darkm.dto;

/**
 * Unity 클라이언트와 공유하는 캐릭터 JSON 스키마.
 */
public class CharacterResponse {

    public long charId;
    public String loginId;
    public String name;
    public int jobClass;
    public int level;
    public int hp;
    public int maxHp;
    public int mp;
    public int maxMp;
    public long exp;
    public int mapId;
    public int posX;
    public int posY;

    public CharacterResponse() {
    }
}
