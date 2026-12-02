package br.edu.toolrent.api.service;

public class GestaoClientesNaoPermitidaException extends RuntimeException {
    public GestaoClientesNaoPermitidaException() {
        super("Apenas atendentes podem gerenciar clientes");
    }
}
