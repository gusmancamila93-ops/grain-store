package com.grainstore.dao;

import com.grainstore.model.Cliente;
import com.grainstore.util.ConnectionManager;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class ClienteDao {

    private static final String BASE_SELECT =
        "SELECT id, nombre, telefono, correo, tipo, direccion, notas, activo, fecha_registro FROM clientes";

    public List<Cliente> findAll() {
        return query(BASE_SELECT + " ORDER BY nombre");
    }

    public List<Cliente> findActivos() {
        return query(BASE_SELECT + " WHERE activo = TRUE ORDER BY nombre");
    }

    public Optional<Cliente> findById(int id) {
        List<Cliente> r = query(BASE_SELECT + " WHERE id = ?", id);
        return r.isEmpty() ? Optional.empty() : Optional.of(r.get(0));
    }

    public List<Cliente> search(String term) {
        if (term == null || term.isBlank()) return findAll();
        String like = "%" + term.trim().toLowerCase() + "%";
        return query(BASE_SELECT +
            " WHERE LOWER(nombre) LIKE ? OR telefono LIKE ? OR LOWER(correo) LIKE ? ORDER BY nombre",
            like, like, like);
    }

    public void create(Cliente c) {
        String sql = "INSERT INTO clientes (nombre, telefono, correo, tipo, direccion, notas, activo) VALUES (?,?,?,?,?,?,?)";
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            fill(ps, c);
            ps.executeUpdate();
            ResultSet keys = ps.getGeneratedKeys();
            if (keys.next()) c.setId(keys.getInt(1));
        } catch (SQLException e) {
            throw new IllegalStateException("Error al crear cliente", e);
        }
    }

    public void update(Cliente c) {
        String sql = "UPDATE clientes SET nombre=?, telefono=?, correo=?, tipo=?, direccion=?, notas=?, activo=? WHERE id=?";
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            fill(ps, c);
            ps.setInt(8, c.getId());
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new IllegalStateException("Error al actualizar cliente", e);
        }
    }

    public void toggleActivo(int id, boolean activo) {
        String sql = "UPDATE clientes SET activo = ? WHERE id = ?";
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, activo);
            ps.setInt(2, id);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new IllegalStateException("Error al cambiar estado del cliente", e);
        }
    }

    public int countAll() {
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement("SELECT COUNT(*) FROM clientes");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) { return 0; }
    }

    public int countActivos() {
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement("SELECT COUNT(*) FROM clientes WHERE activo=TRUE");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) { return 0; }
    }

    private void fill(PreparedStatement ps, Cliente c) throws SQLException {
        ps.setString(1, c.getNombre());
        ps.setString(2, c.getTelefono());
        ps.setString(3, c.getCorreo());
        ps.setString(4, c.getTipo() != null ? c.getTipo() : "nuevo");
        ps.setString(5, c.getDireccion());
        ps.setString(6, c.getNotas());
        ps.setBoolean(7, c.isActivo());
    }

    private List<Cliente> query(String sql, Object... params) {
        List<Cliente> list = new ArrayList<>();
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) ps.setObject(i + 1, params[i]);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(map(rs));
            return list;
        } catch (SQLException e) {
            throw new IllegalStateException("Error al consultar clientes", e);
        }
    }

    private Cliente map(ResultSet rs) throws SQLException {
        Cliente c = new Cliente();
        c.setId(rs.getInt("id"));
        c.setNombre(rs.getString("nombre"));
        c.setTelefono(rs.getString("telefono"));
        c.setCorreo(rs.getString("correo"));
        c.setTipo(rs.getString("tipo"));
        c.setDireccion(rs.getString("direccion"));
        c.setNotas(rs.getString("notas"));
        c.setActivo(rs.getBoolean("activo"));
        Timestamp ts = rs.getTimestamp("fecha_registro");
        if (ts != null) c.setFechaRegistro(ts.toLocalDateTime());
        return c;
    }
}
