package com.grainstore.model;

public class Rol {
    private int id;
    private RolTipo nombre;

    public Rol() {}

    public Rol(int id, RolTipo nombre) {
        this.id = id;
        this.nombre = nombre;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public RolTipo getNombre() { return nombre; }
    public void setNombre(RolTipo nombre) { this.nombre = nombre; }
    public String getCodigo() { return nombre == null ? "" : nombre.name(); }
}
