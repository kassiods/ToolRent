package br.edu.toolrent.api.web;

import java.time.OffsetDateTime;
import java.util.UUID;

import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import br.edu.toolrent.api.service.DisponibilidadeService;

/**
 * Consulta de disponibilidade por periodo — US05 / UC05.
 *
 * <p>Somente leitura: {@code GET /api/disponibilidade}. O filtro JWT
 * autentica (401 sem token) e a autorizacao por perfil e do servico (RN09).
 */
@RestController
@RequestMapping("/api/disponibilidade")
public class DisponibilidadeController {

    private final DisponibilidadeService disponibilidadeService;

    public DisponibilidadeController(DisponibilidadeService disponibilidadeService) {
        this.disponibilidadeService = disponibilidadeService;
    }

    @GetMapping
    public DisponibilidadeResponse consultar(
            @AuthenticationPrincipal Jwt jwt,
            @RequestParam UUID ferramentaId,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME)
            OffsetDateTime inicio,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME)
            OffsetDateTime fim) {
        return DisponibilidadeResponse.de(disponibilidadeService.consultar(
                UUID.fromString(jwt.getSubject()), ferramentaId, inicio, fim));
    }
}
