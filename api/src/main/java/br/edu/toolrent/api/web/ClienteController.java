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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import br.edu.toolrent.api.service.ClienteService;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/clientes")
public class ClienteController {
    private final ClienteService clientes;

    public ClienteController(ClienteService clientes) {
        this.clientes = clientes;
    }

    @GetMapping
    public List<ClienteResponse> buscar(@AuthenticationPrincipal Jwt jwt,
                                       @RequestParam(defaultValue = "") String busca) {
        return clientes.buscar(UUID.fromString(jwt.getSubject()), busca).stream()
                .map(ClienteResponse::de).toList();
    }

    @GetMapping("/{id}")
    public ClienteResponse buscarPorId(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id) {
        return ClienteResponse.de(clientes.buscarPorId(UUID.fromString(jwt.getSubject()), id));
    }

    @PostMapping
    public ResponseEntity<ClienteResponse> cadastrar(@AuthenticationPrincipal Jwt jwt,
                                                    @Valid @RequestBody ClienteRequest dados) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ClienteResponse.de(
                clientes.cadastrar(UUID.fromString(jwt.getSubject()), dados.nome(),
                        dados.documento(), dados.telefone(), dados.email(), dados.endereco())));
    }

    @PutMapping("/{id}")
    public ClienteResponse editar(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id,
                                  @Valid @RequestBody ClienteRequest dados) {
        return ClienteResponse.de(clientes.editar(UUID.fromString(jwt.getSubject()), id,
                dados.nome(), dados.documento(), dados.telefone(), dados.email(), dados.endereco()));
    }

    @DeleteMapping("/{id}")
    public ClienteResponse inativar(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id) {
        return ClienteResponse.de(clientes.inativar(UUID.fromString(jwt.getSubject()), id));
    }
}
