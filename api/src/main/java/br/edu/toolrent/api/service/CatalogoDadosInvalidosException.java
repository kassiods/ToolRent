package br.edu.toolrent.api.service;

public class CatalogoDadosInvalidosException extends RuntimeException {

    public CatalogoDadosInvalidosException(String mensagem) {
        super(mensagem);
    }
}
