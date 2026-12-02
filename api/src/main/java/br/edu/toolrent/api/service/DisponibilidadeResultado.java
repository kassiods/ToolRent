package br.edu.toolrent.api.service;

import java.util.UUID;

/**
 * Resultado da consulta de disponibilidade (UC05): quantas unidades estao
 * livres no periodo e, quando nenhuma esta, por que (RN02, RN03).
 *
 * @param motivo nulo quando ha unidade disponivel
 */
public record DisponibilidadeResultado(
        UUID ferramentaId,
        int quantidadeTotal,
        int quantidadeDisponivel,
        String motivo) {
}
