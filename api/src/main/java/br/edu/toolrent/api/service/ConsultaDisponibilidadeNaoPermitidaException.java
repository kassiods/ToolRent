package br.edu.toolrent.api.service;

/**
 * RN09 — a consulta de disponibilidade (UC05) e do atendente; o cliente nao
 * tem acesso a ela.
 */
public class ConsultaDisponibilidadeNaoPermitidaException extends RuntimeException {

    public ConsultaDisponibilidadeNaoPermitidaException() {
        super("Apenas atendentes e administradores podem consultar a disponibilidade");
    }
}
