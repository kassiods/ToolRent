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

import br.edu.toolrent.api.service.CategoriaService;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/categorias")
public class CategoriaController {

    private final CategoriaService categoriaService;

    public CategoriaController(CategoriaService categoriaService) {
        this.categoriaService = categoriaService;
    }

    @GetMapping
    public List<CategoriaResponse> listar(@AuthenticationPrincipal Jwt jwt) {
        return categoriaService.listar(authUserId(jwt)).stream()
                .map(CategoriaResponse::de)
                .toList();
    }

    @PostMapping
    public ResponseEntity<CategoriaResponse> cadastrar(
            @AuthenticationPrincipal Jwt jwt,
            @Valid @RequestBody CategoriaRequest request) {
        var criada = categoriaService.cadastrar(
                authUserId(jwt), request.nome(), request.descricao());
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(CategoriaResponse.de(criada));
    }

    @PutMapping("/{id}")
    public CategoriaResponse editar(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable UUID id,
            @Valid @RequestBody CategoriaRequest request) {
        return CategoriaResponse.de(categoriaService.editar(
                authUserId(jwt), id, request.nome(), request.descricao()));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> excluir(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable UUID id) {
        categoriaService.excluir(authUserId(jwt), id);
        return ResponseEntity.noContent().build();
    }

    private static UUID authUserId(Jwt jwt) {
        return UUID.fromString(jwt.getSubject());
    }
}
