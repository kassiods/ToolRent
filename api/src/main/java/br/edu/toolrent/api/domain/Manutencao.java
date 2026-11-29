package br.edu.toolrent.api.domain;

import java.time.OffsetDateTime;
import java.util.UUID;

public class Manutencao {

    private UUID id;
    private Ferramenta ferramenta;
    private String motivo;
    private String descricao;
    private EstadoManutencao estado;
    private String resultado;
    private OffsetDateTime abertaEm;
    private OffsetDateTime concluidaEm;
    private Usuario responsavel;

    public Manutencao() {
    }

    public Manutencao(UUID id, Ferramenta ferramenta, String motivo, String descricao,
                      EstadoManutencao estado, String resultado,
                      OffsetDateTime abertaEm, OffsetDateTime concluidaEm,
                      Usuario responsavel) {
        this.id = id;
        this.ferramenta = ferramenta;
        this.motivo = motivo;
        this.descricao = descricao;
        this.estado = estado;
        this.resultado = resultado;
        this.abertaEm = abertaEm;
        this.concluidaEm = concluidaEm;
        this.responsavel = responsavel;
    }

    public UUID getId() {
        return id;
    }

    public void setId(UUID id) {
        this.id = id;
    }

    public Ferramenta getFerramenta() {
        return ferramenta;
    }

    public void setFerramenta(Ferramenta ferramenta) {
        this.ferramenta = ferramenta;
    }

    public String getMotivo() {
        return motivo;
    }

    public void setMotivo(String motivo) {
        this.motivo = motivo;
    }

    public String getDescricao() {
        return descricao;
    }

    public void setDescricao(String descricao) {
        this.descricao = descricao;
    }

    public EstadoManutencao getEstado() {
        return estado;
    }

    public void setEstado(EstadoManutencao estado) {
        this.estado = estado;
    }

    public String getResultado() {
        return resultado;
    }

    public void setResultado(String resultado) {
        this.resultado = resultado;
    }

    public OffsetDateTime getAbertaEm() {
        return abertaEm;
    }

    public void setAbertaEm(OffsetDateTime abertaEm) {
        this.abertaEm = abertaEm;
    }

    public OffsetDateTime getConcluidaEm() {
        return concluidaEm;
    }

    public void setConcluidaEm(OffsetDateTime concluidaEm) {
        this.concluidaEm = concluidaEm;
    }

    public Usuario getResponsavel() {
        return responsavel;
    }

    public void setResponsavel(Usuario responsavel) {
        this.responsavel = responsavel;
    }
}
