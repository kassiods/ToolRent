package br.edu.toolrent.api.web;

import jakarta.validation.constraints.NotBlank;

public record CategoriaRequest(
        @NotBlank(message = "Informe o nome da categoria.")
        String nome,
        String descricao) {
}
