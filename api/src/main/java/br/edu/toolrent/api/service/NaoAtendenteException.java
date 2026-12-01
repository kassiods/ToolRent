package br.edu.toolrent.api.service;

public class NaoAtendenteException extends RuntimeException {

    public NaoAtendenteException() {
        super("Apenas atendentes podem gerenciar o catálogo");
    }
}
