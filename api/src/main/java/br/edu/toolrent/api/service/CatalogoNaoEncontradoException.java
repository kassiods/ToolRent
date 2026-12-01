package br.edu.toolrent.api.service;

public class CatalogoNaoEncontradoException extends RuntimeException {

    public CatalogoNaoEncontradoException(String registro, Object id) {
        super(registro + " não encontrado: " + id);
    }
}
