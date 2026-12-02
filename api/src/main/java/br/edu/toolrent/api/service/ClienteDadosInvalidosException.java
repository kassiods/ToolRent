package br.edu.toolrent.api.service;

public class ClienteDadosInvalidosException extends RuntimeException {
    public ClienteDadosInvalidosException(String mensagem) {
        super(mensagem);
    }
}
