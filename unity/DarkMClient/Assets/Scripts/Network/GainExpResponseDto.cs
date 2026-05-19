using System;

[Serializable]
public class GainExpResponseDto
{
    public bool success;
    public long charId;
    public int level;
    public long exp;
    public int hp;
    public int maxHp;
    public int mp;
    public int maxMp;
    public bool leveledUp;
    public int levelsGained;
    public string message;
}
