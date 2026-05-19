package com.darkm.dto;

public class CharacterMoveResponse {

    public boolean success;
    public long charId;
    public int posX;
    public int posY;
    public String message;

    public CharacterMoveResponse() {
    }

    public static CharacterMoveResponse ok(long charId, int posX, int posY) {
        CharacterMoveResponse res = new CharacterMoveResponse();
        res.success = true;
        res.charId = charId;
        res.posX = posX;
        res.posY = posY;
        res.message = "OK";
        return res;
    }

    public static CharacterMoveResponse fail(String message) {
        CharacterMoveResponse res = new CharacterMoveResponse();
        res.success = false;
        res.message = message;
        return res;
    }
}
