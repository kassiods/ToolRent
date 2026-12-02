package br.edu.toolrent.api.service;

/**
 * RN01 — o periodo da consulta precisa ter inicio anterior ao fim. Vale para
 * UC05, UC07, UC09 e UC15.
 */
public class PeriodoInvalidoException extends RuntimeException {

    public PeriodoInvalidoException(String mensagem) {
        super(mensagem);
    }
}
