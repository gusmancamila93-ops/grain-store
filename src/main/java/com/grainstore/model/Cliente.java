package com.grainstore.model;

import java.time.LocalDateTime;

public class Cliente {
    private int id;
    private String nombre;
    private String telefono;
    private String correo;
    private String tipo;      // nuevo | ocasional | frecuente
    private String direccion;
    private String notas;
    private boolean activo;
    private LocalDateTime fechaRegistro;

    public String getInicial() {
        return nombre != null && !nombre.isEmpty()
            ? String.valueOf(nombre.charAt(0)).toUpperCase()
            : "?";
    }

    // Getters y Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }
    public String getTelefono() { return telefono; }
    public void setTelefono(String telefono) { this.telefono = telefono; }
    public String getCorreo() { return correo; }
    public void setCorreo(String correo) { this.correo = correo; }
    public String getTipo() { return tipo; }
    public void setTipo(String tipo) { this.tipo = tipo; }
    public String getDireccion() { return direccion; }
    public void setDireccion(String direccion) { this.direccion = direccion; }
    public String getNotas() { return notas; }
    public void setNotas(String notas) { this.notas = notas; }
    public boolean isActivo() { return activo; }
    public void setActivo(boolean activo) { this.activo = activo; }
    public LocalDateTime getFechaRegistro() { return fechaRegistro; }
    public String getFechaRegistroStr() {
        if (fechaRegistro == null) return "-";
        return fechaRegistro.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yy"));
    }
    public void setFechaRegistro(LocalDateTime fechaRegistro) { this.fechaRegistro = fechaRegistro; }
}
