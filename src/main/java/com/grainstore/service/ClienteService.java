package com.grainstore.service;

import com.grainstore.dao.ClienteDao;
import com.grainstore.model.Cliente;

import java.util.List;
import java.util.Optional;

public class ClienteService {
    private final ClienteDao clienteDao = new ClienteDao();

    public List<Cliente> listarTodos()   { return clienteDao.findAll(); }
    public List<Cliente> listarActivos() { return clienteDao.findActivos(); }
    public Optional<Cliente> buscarPorId(int id) { return clienteDao.findById(id); }
    public List<Cliente> buscar(String term) { return clienteDao.search(term); }
    public int contarTodos()   { return clienteDao.countAll(); }
    public int contarActivos() { return clienteDao.countActivos(); }

    public Cliente guardar(String nombre, String telefono, String correo,
                           String tipo, String direccion, String notas) {
        if (nombre == null || nombre.isBlank())
            throw new IllegalArgumentException("El nombre del cliente es obligatorio");
        Cliente c = new Cliente();
        c.setNombre(nombre.trim());
        c.setTelefono(telefono);
        c.setCorreo(correo);
        c.setTipo(tipo != null ? tipo : "nuevo");
        c.setDireccion(direccion);
        c.setNotas(notas);
        c.setActivo(true);
        clienteDao.create(c);
        return c;
    }

    public void actualizar(int id, String nombre, String telefono, String correo,
                           String tipo, String direccion, String notas) {
        Cliente c = clienteDao.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Cliente no encontrado"));
        if (nombre == null || nombre.isBlank())
            throw new IllegalArgumentException("El nombre es obligatorio");
        c.setNombre(nombre.trim());
        c.setTelefono(telefono);
        c.setCorreo(correo);
        c.setTipo(tipo);
        c.setDireccion(direccion);
        c.setNotas(notas);
        clienteDao.update(c);
    }

    public void toggleActivo(int id) {
        Cliente c = clienteDao.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Cliente no encontrado"));
        clienteDao.toggleActivo(id, !c.isActivo());
    }
}
