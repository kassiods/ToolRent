package br.edu.toolrent.api.web;

import java.util.UUID;

import br.edu.toolrent.api.service.DisponibilidadeResultado;

/**
 * Resposta da consulta de disponibilidade (UC05).
 *
 * @param motivo nulo quando ha unidade disponivel
 */
public record DisponibilidadeResponse(
        UUID ferramentaId,
        int quantidadeTotal,
        int quantidadeDisponivel,
        String motivo) {

    public static DisponibilidadeResponse de(DisponibilidadeResultado resultado) {
        return new DisponibilidadeResponse(
                resultado.ferramentaId(),
                resultado.quantidadeTotal(),
                resultado.quantidadeDisponivel(),
                resultado.motivo());
    }
}
