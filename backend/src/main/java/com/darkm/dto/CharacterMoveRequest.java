package com.darkm.dto;

/**
 * POST /api/character/move 요청 본문 (Unity JsonUtility 호환).
 */
public class CharacterMoveRequest {

    public long charId;
    public int posX;
    public int posY;

    public CharacterMoveRequest() {
    }
}
