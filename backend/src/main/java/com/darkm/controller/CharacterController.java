package com.darkm.controller;

import com.darkm.dto.CharacterMoveRequest;
import com.darkm.dto.CharacterMoveResponse;
import com.darkm.dto.CharacterResponse;
import com.darkm.dto.GainExpRequest;
import com.darkm.dto.GainExpResponse;
import com.darkm.repository.CharacterRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * GET  /api/character?id={loginId}
 * POST /api/character/move     { charId, posX, posY }
 * POST /api/character/gain-exp { charId, gainedExp }
 */
@RestController
@CrossOrigin(origins = "*")
public class CharacterController {

    private final CharacterRepository characterRepository;

    public CharacterController(CharacterRepository characterRepository) {
        this.characterRepository = characterRepository;
    }

    @GetMapping("/api/character")
    public ResponseEntity<CharacterResponse> getCharacter(@RequestParam("id") String loginId) {
        return characterRepository.findByLoginId(loginId)
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.status(HttpStatus.NOT_FOUND).build());
    }

    @PostMapping("/api/character/move")
    public ResponseEntity<CharacterMoveResponse> move(@RequestBody CharacterMoveRequest request) {
        if (request == null || request.charId <= 0) {
            return ResponseEntity.badRequest()
                    .body(CharacterMoveResponse.fail("charId가 유효하지 않습니다."));
        }

        boolean updated = characterRepository.updatePosition(
                request.charId, request.posX, request.posY);

        if (!updated) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(CharacterMoveResponse.fail("캐릭터를 찾을 수 없습니다."));
        }

        return ResponseEntity.ok(
                CharacterMoveResponse.ok(request.charId, request.posX, request.posY));
    }

    @PostMapping("/api/character/gain-exp")
    public ResponseEntity<GainExpResponse> gainExp(@RequestBody GainExpRequest request) {
        if (request == null || request.charId <= 0 || request.gainedExp <= 0) {
            return ResponseEntity.badRequest()
                    .body(GainExpResponse.fail("charId 또는 gainedExp가 유효하지 않습니다."));
        }

        return characterRepository.gainExp(request.charId, request.gainedExp)
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(GainExpResponse.fail("캐릭터를 찾을 수 없습니다.")));
    }
}
