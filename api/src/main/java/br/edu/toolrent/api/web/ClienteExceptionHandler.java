package br.edu.toolrent.api.web;

import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import br.edu.toolrent.api.service.ClienteDadosInvalidosException;
import br.edu.toolrent.api.service.ClienteNaoEncontradoException;
import br.edu.toolrent.api.service.DocumentoJaCadastradoException;
import br.edu.toolrent.api.service.GestaoClientesNaoPermitidaException;

@RestControllerAdvice
public class ClienteExceptionHandler {

    @ExceptionHandler(DocumentoJaCadastradoException.class)
    public ResponseEntity<Map<String, Object>> documentoDuplicado(
            DocumentoJaCadastradoException excecao) {
        return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of(
                "mensagem", excecao.getMessage(),
                "clienteExistente", ClienteResponse.de(excecao.getCliente())));
    }

    @ExceptionHandler(ClienteDadosInvalidosException.class)
    public ResponseEntity<Map<String, String>> dadosInvalidos(ClienteDadosInvalidosException erro) {
        return ResponseEntity.badRequest().body(Map.of("mensagem", erro.getMessage()));
    }

    @ExceptionHandler(ClienteNaoEncontradoException.class)
    public ResponseEntity<Map<String, String>> naoEncontrado(ClienteNaoEncontradoException erro) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("mensagem", erro.getMessage()));
    }

    @ExceptionHandler(GestaoClientesNaoPermitidaException.class)
    public ResponseEntity<Map<String, String>> semPermissao(GestaoClientesNaoPermitidaException erro) {
        return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("mensagem", erro.getMessage()));
    }
}
