package com.grainstore.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class Producto {
    private int id;
    private String nombre;
    private String descripcion;
    private Categoria categoria;
    private String unidadCompra;
    private BigDecimal cantidad;
    private BigDecimal precioArroba;
    private BigDecimal precioLibra;
    private BigDecimal precioKilo;
    private BigDecimal precioUnidad;
    private BigDecimal precioDocena;
    private BigDecimal precioDecena;
    private BigDecimal precioBulto;
    private BigDecimal precioLitro;
    private BigDecimal precioPaquete;
    private Integer dulcesPaquete;
    private BigDecimal stockMinimo;
    private boolean activo;
    private LocalDateTime fechaCreacion;

    /** Estado de stock basado en cantidad vs mínimo */
    public String getEstadoStock() {
        if (cantidad == null || cantidad.compareTo(BigDecimal.ZERO) <= 0) return "agotado";
        if (stockMinimo != null && cantidad.compareTo(stockMinimo) <= 0) return "bajo";
        return "normal";
    }

    /** Precio principal para mostrar en listados */
    public BigDecimal getPrecioBase() {
        if (precioLibra  != null) return precioLibra;
        if (precioKilo   != null) return precioKilo;
        if (precioUnidad != null) return precioUnidad;
        if (precioArroba != null) return precioArroba;
        if (precioPaquete!= null) return precioPaquete;
        return BigDecimal.ZERO;
    }

    /** Unidad del precio base */
    public String getUnidadBase() {
        if (precioLibra  != null) return "libra";
        if (precioKilo   != null) return "kilo";
        if (precioUnidad != null) return "unidad";
        if (precioArroba != null) return "arroba";
        if (precioPaquete!= null) return "paquete";
        return unidadCompra;
    }

    // Getters y Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }
    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }
    public Categoria getCategoria() { return categoria; }
    public void setCategoria(Categoria categoria) { this.categoria = categoria; }
    public String getUnidadCompra() { return unidadCompra; }
    public void setUnidadCompra(String unidadCompra) { this.unidadCompra = unidadCompra; }
    public BigDecimal getCantidad() { return cantidad; }
    public void setCantidad(BigDecimal cantidad) { this.cantidad = cantidad; }
    public BigDecimal getPrecioArroba() { return precioArroba; }
    public void setPrecioArroba(BigDecimal precioArroba) { this.precioArroba = precioArroba; }
    public BigDecimal getPrecioLibra() { return precioLibra; }
    public void setPrecioLibra(BigDecimal precioLibra) { this.precioLibra = precioLibra; }
    public BigDecimal getPrecioKilo() { return precioKilo; }
    public void setPrecioKilo(BigDecimal precioKilo) { this.precioKilo = precioKilo; }
    public BigDecimal getPrecioUnidad() { return precioUnidad; }
    public void setPrecioUnidad(BigDecimal precioUnidad) { this.precioUnidad = precioUnidad; }
    public BigDecimal getPrecioDocena() { return precioDocena; }
    public void setPrecioDocena(BigDecimal precioDocena) { this.precioDocena = precioDocena; }
    public BigDecimal getPrecioDecena() { return precioDecena; }
    public void setPrecioDecena(BigDecimal precioDecena) { this.precioDecena = precioDecena; }
    public BigDecimal getPrecioBulto() { return precioBulto; }
    public void setPrecioBulto(BigDecimal precioBulto) { this.precioBulto = precioBulto; }
    public BigDecimal getPrecioLitro() { return precioLitro; }
    public void setPrecioLitro(BigDecimal precioLitro) { this.precioLitro = precioLitro; }
    public BigDecimal getPrecioPaquete() { return precioPaquete; }
    public void setPrecioPaquete(BigDecimal precioPaquete) { this.precioPaquete = precioPaquete; }
    public Integer getDulcesPaquete() { return dulcesPaquete; }
    public void setDulcesPaquete(Integer dulcesPaquete) { this.dulcesPaquete = dulcesPaquete; }
    public BigDecimal getStockMinimo() { return stockMinimo; }
    public void setStockMinimo(BigDecimal stockMinimo) { this.stockMinimo = stockMinimo; }
    public boolean isActivo() { return activo; }
    public void setActivo(boolean activo) { this.activo = activo; }
    public LocalDateTime getFechaCreacion() { return fechaCreacion; }
    public void setFechaCreacion(LocalDateTime fechaCreacion) { this.fechaCreacion = fechaCreacion; }
}
