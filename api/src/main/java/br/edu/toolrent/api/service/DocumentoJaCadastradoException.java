package br.edu.toolrent.api.service;

import br.edu.toolrent.api.domain.Cliente;

public class DocumentoJaCadastradoException extends RuntimeException {
    private final Cliente cliente;

    public DocumentoJaCadastradoException(Cliente cliente) {
        super("Documento já cadastrado. Abra o cadastro existente.");
        this.cliente = cliente;
    }

    public Cliente getCliente() {
        return cliente;
    }
}
