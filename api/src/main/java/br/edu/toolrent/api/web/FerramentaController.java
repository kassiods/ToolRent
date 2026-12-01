package br.edu.toolrent.api.web;

import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import br.edu.toolrent.api.service.FerramentaService;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/ferramentas")
public class FerramentaController {

    private final FerramentaService ferramentaService;

    public FerramentaController(FerramentaService ferramentaService) {
        this.ferramentaService = ferramentaService;
    }

    @GetMapping
    public List<FerramentaResponse> listar(@AuthenticationPrincipal Jwt jwt) {
        return ferramentaService.listar(authUserId(jwt)).stream()
                .map(FerramentaResponse::de)
                .toList();
    }

    @PostMapping
    public ResponseEntity<FerramentaResponse> cadastrar(
            @AuthenticationPrincipal Jwt jwt,
            @Valid @RequestBody FerramentaRequest request) {
        var criada = ferramentaService.cadastrar(
                authUserId(jwt), request.codigo(), request.nome(),
                request.descricao(), request.categoriaId(),
                request.tarifaDiaria(), request.quantidade());
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(FerramentaResponse.de(criada));
    }

    @PutMapping("/{id}")
    public FerramentaResponse editar(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable UUID id,
            @Valid @RequestBody FerramentaRequest request) {
        return FerramentaResponse.de(ferramentaService.editar(
                authUserId(jwt), id, request.codigo(), request.nome(),
                request.descricao(), request.categoriaId(),
                request.tarifaDiaria(), request.quantidade()));
    }

    @DeleteMapping("/{id}")
    public FerramentaResponse inativar(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable UUID id) {
        return FerramentaResponse.de(
                ferramentaService.inativar(authUserId(jwt), id));
    }

    private static UUID authUserId(Jwt jwt) {
        return UUID.fromString(jwt.getSubject());
    }
}
