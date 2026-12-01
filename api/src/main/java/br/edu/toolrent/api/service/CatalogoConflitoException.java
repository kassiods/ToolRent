package br.edu.toolrent.api.service;

public class CatalogoConflitoException extends RuntimeException {

    public CatalogoConflitoException(String mensagem) {
        super(mensagem);
    }
}
