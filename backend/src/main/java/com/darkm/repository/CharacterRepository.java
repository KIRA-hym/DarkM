package com.darkm.repository;

import com.darkm.db.DBConnection;
import com.darkm.dto.CharacterResponse;
import com.darkm.dto.GainExpResponse;
import com.darkm.service.LevelUpService;
import org.springframework.stereotype.Repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Optional;

@Repository
public class CharacterRepository {

    private static final String SQL_FIND_BY_LOGIN = """
            SELECT c.id,
                   u.login_id,
                   c.name,
                   c.job,
                   c.char_level,
                   c.hp,
                   c.max_hp,
                   c.mp,
                   c.max_mp,
                   c.exp,
                   c.map_id,
                   c.pos_x,
                   c.pos_y
              FROM tb_character c
              INNER JOIN tb_users u ON u.id = c.user_id
             WHERE LOWER(u.login_id) = LOWER(?)
            """;

    private static final String SQL_FIND_BY_ID = """
            SELECT id,
                   char_level,
                   hp,
                   max_hp,
                   mp,
                   max_mp,
                   exp
              FROM tb_character
             WHERE id = ?
            """;

    private static final String SQL_UPDATE_POSITION = """
            UPDATE tb_character
               SET pos_x = ?,
                   pos_y = ?,
                   updated_at = SYSTIMESTAMP
             WHERE id = ?
            """;

    private static final String SQL_UPDATE_EXP = """
            UPDATE tb_character
               SET exp = ?,
                   char_level = ?,
                   max_hp = ?,
                   max_mp = ?,
                   hp = LEAST(hp, ?),
                   mp = LEAST(mp, ?),
                   updated_at = SYSTIMESTAMP
             WHERE id = ?
            """;

    private final DBConnection dbConnection;
    private final LevelUpService levelUpService;

    public CharacterRepository(DBConnection dbConnection, LevelUpService levelUpService) {
        this.dbConnection = dbConnection;
        this.levelUpService = levelUpService;
    }

    public Optional<CharacterResponse> findByLoginId(String loginId) {
        try (Connection conn = dbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_LOGIN)) {

            ps.setString(1, loginId);

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return Optional.empty();
                }
                return Optional.of(mapCharacter(rs));
            }
        } catch (SQLException e) {
            throw new RepositoryException("캐릭터 조회 실패: loginId=" + loginId, e);
        }
    }

    public boolean updatePosition(long charId, int posX, int posY) {
        try (Connection conn = dbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_UPDATE_POSITION)) {

            ps.setInt(1, posX);
            ps.setInt(2, posY);
            ps.setLong(3, charId);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RepositoryException("위치 저장 실패: charId=" + charId, e);
        }
    }

    /**
     * exp 컬럼(누적 경험치, exp_point) 갱신 + 레벨업 처리.
     */
    public Optional<GainExpResponse> gainExp(long charId, long gainedExp) {
        if (gainedExp <= 0) {
            return Optional.empty();
        }

        try (Connection conn = dbConnection.getConnection()) {
            int level;
            int hp;
            int maxHp;
            int mp;
            int maxMp;
            long exp;

            try (PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_ID)) {
                ps.setLong(1, charId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return Optional.empty();
                    }
                    level = rs.getInt("CHAR_LEVEL");
                    hp = rs.getInt("HP");
                    maxHp = rs.getInt("MAX_HP");
                    mp = rs.getInt("MP");
                    maxMp = rs.getInt("MAX_MP");
                    exp = rs.getLong("EXP");
                }
            }

            LevelUpService.LevelUpResult result = levelUpService.apply(
                    exp, level, maxHp, maxMp, gainedExp);

            try (PreparedStatement ps = conn.prepareStatement(SQL_UPDATE_EXP)) {
                ps.setLong(1, result.exp);
                ps.setInt(2, result.level);
                ps.setInt(3, result.maxHp);
                ps.setInt(4, result.maxMp);
                ps.setInt(5, result.maxHp);
                ps.setInt(6, result.maxMp);
                ps.setLong(7, charId);

                if (ps.executeUpdate() <= 0) {
                    return Optional.empty();
                }
            }

            hp = Math.min(hp, result.maxHp);
            mp = Math.min(mp, result.maxMp);

            return Optional.of(GainExpResponse.ok(
                    charId,
                    result.level,
                    result.exp,
                    hp,
                    result.maxHp,
                    mp,
                    result.maxMp,
                    result.levelsGained > 0,
                    result.levelsGained
            ));
        } catch (SQLException e) {
            throw new RepositoryException("경험치 갱신 실패: charId=" + charId, e);
        }
    }

    private static CharacterResponse mapCharacter(ResultSet rs) throws SQLException {
        CharacterResponse dto = new CharacterResponse();
        dto.charId = rs.getLong("ID");
        dto.loginId = rs.getString("LOGIN_ID");
        dto.name = rs.getString("NAME");
        dto.jobClass = rs.getInt("JOB");
        dto.level = rs.getInt("CHAR_LEVEL");
        dto.hp = rs.getInt("HP");
        dto.maxHp = rs.getInt("MAX_HP");
        dto.mp = rs.getInt("MP");
        dto.maxMp = rs.getInt("MAX_MP");
        dto.exp = rs.getLong("EXP");
        dto.mapId = rs.getInt("MAP_ID");
        dto.posX = rs.getInt("POS_X");
        dto.posY = rs.getInt("POS_Y");
        return dto;
    }
}
