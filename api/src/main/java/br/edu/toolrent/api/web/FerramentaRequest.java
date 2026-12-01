package br.edu.toolrent.api.web;

import java.math.BigDecimal;
import java.util.UUID;

import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record FerramentaRequest(
        @NotBlank(message = "Informe o código da ferramenta.")
        String codigo,
        @NotBlank(message = "Informe o nome da ferramenta.")
        String nome,
        String descricao,
        @NotNull(message = "Selecione uma categoria.")
        UUID categoriaId,
        @NotNull(message = "Informe a tarifa diária.")
        @Digits(integer = 10, fraction = 2,
                message = "A tarifa diária deve ter no máximo duas casas decimais.")
        BigDecimal tarifaDiaria,
        int quantidade) {
}
