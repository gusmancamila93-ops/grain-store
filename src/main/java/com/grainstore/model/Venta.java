package com.grainstore.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class Venta {
    private int id;
    private Cliente cliente;
    private Usuario vendedor;
    private String tipoVenta;      // contado | credito
    private BigDecimal total;
    private BigDecimal abonoInicial;
    private BigDecimal deudaRestante;
    private String estado;         // pagado | pendiente | anulado
    private LocalDateTime fechaVenta;
    private List<DetalleVenta> detalles = new ArrayList<>();

    // Getters y Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public Cliente getCliente() { return cliente; }
    public void setCliente(Cliente cliente) { this.cliente = cliente; }
    public Usuario getVendedor() { return vendedor; }
    public void setVendedor(Usuario vendedor) { this.vendedor = vendedor; }
    public String getTipoVenta() { return tipoVenta; }
    public void setTipoVenta(String tipoVenta) { this.tipoVenta = tipoVenta; }
    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }
    public BigDecimal getAbonoInicial() { return abonoInicial; }
    public void setAbonoInicial(BigDecimal abonoInicial) { this.abonoInicial = abonoInicial; }
    public BigDecimal getDeudaRestante() { return deudaRestante; }
    public void setDeudaRestante(BigDecimal deudaRestante) { this.deudaRestante = deudaRestante; }
    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }
    public LocalDateTime getFechaVenta() { return fechaVenta; }
    public String getFechaVentaStr() {
        if (fechaVenta == null) return "-";
        return fechaVenta.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yy HH:mm"));
    }
    public String getFechaVentaDiaStr() {
        if (fechaVenta == null) return "-";
        return fechaVenta.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM"));
    }
    public void setFechaVenta(LocalDateTime fechaVenta) { this.fechaVenta = fechaVenta; }
    public List<DetalleVenta> getDetalles() { return detalles; }
    public void setDetalles(List<DetalleVenta> detalles) { this.detalles = detalles; }
}
