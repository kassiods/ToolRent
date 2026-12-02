package br.edu.toolrent.api.web;

import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import br.edu.toolrent.api.service.ConsultaDisponibilidadeNaoPermitidaException;
import br.edu.toolrent.api.service.PeriodoInvalidoException;

@RestControllerAdvice
public class DisponibilidadeExceptionHandler {

    @ExceptionHandler(PeriodoInvalidoException.class)
    public ResponseEntity<Map<String, String>> periodoInvalido(
            PeriodoInvalidoException excecao) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(Map.of("mensagem", excecao.getMessage()));
    }

    @ExceptionHandler(ConsultaDisponibilidadeNaoPermitidaException.class)
    public ResponseEntity<Map<String, String>> semPermissao(
            ConsultaDisponibilidadeNaoPermitidaException excecao) {
        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                .body(Map.of("mensagem", excecao.getMessage()));
    }
}
