package br.edu.toolrent.api.web;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public record ClienteRequest(
        @NotBlank(message = "Informe o nome do cliente.") String nome,
        @NotBlank(message = "Informe o documento do cliente.") String documento,
        String telefone,
        @Email(message = "Informe um e-mail válido.") String email,
        String endereco) {
}
