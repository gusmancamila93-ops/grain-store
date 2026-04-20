package com.grainstore.dao;

import com.grainstore.model.Rol;
import com.grainstore.model.RolTipo;
import com.grainstore.model.Usuario;
import com.grainstore.util.ConnectionManager;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class UsuarioDao {
    private static final String BASE_SELECT = """
        SELECT u.id, u.nombre, u.apellido, u.cedula, u.correo, u.password_hash,
               u.telefono, u.direccion, u.genero, u.fecha_nac, u.activo, u.fecha_creacion,
               r.id AS rol_id, r.nombre AS rol_nombre
        FROM usuarios u
        INNER JOIN roles r ON r.id = u.rol_id
        """;

    public Optional<Usuario> findByCorreo(String correo) {
        String sql = BASE_SELECT + " WHERE u.correo = ?";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, correo.trim().toLowerCase());
            ResultSet rs = ps.executeQuery();
            return rs.next() ? Optional.of(map(rs)) : Optional.empty();
        } catch (SQLException e) {
            throw new IllegalStateException("Error al buscar usuario por correo", e);
        }
    }

    public Optional<Usuario> findByCedula(String cedula) {
        String sql = BASE_SELECT + " WHERE u.cedula = ?";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, cedula.trim());
            ResultSet rs = ps.executeQuery();
            return rs.next() ? Optional.of(map(rs)) : Optional.empty();
        } catch (SQLException e) {
            throw new IllegalStateException("Error al buscar usuario por cédula", e);
        }
    }

    public Optional<Usuario> findById(int id) {
        String sql = BASE_SELECT + " WHERE u.id = ?";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? Optional.of(map(rs)) : Optional.empty();
        } catch (SQLException e) {
            throw new IllegalStateException("Error al buscar usuario por ID", e);
        }
    }

    public List<Usuario> findAll() {
        String sql = BASE_SELECT + " ORDER BY u.nombre";
        List<Usuario> list = new ArrayList<>();
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(map(rs));
            return list;
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar usuarios", e);
        }
    }

    public List<Usuario> findVendedores() {
        String sql = BASE_SELECT + " WHERE r.nombre IN ('ADMINISTRADOR','VENDEDOR') AND u.activo = TRUE ORDER BY u.nombre";
        List<Usuario> list = new ArrayList<>();
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(map(rs));
            return list;
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar vendedores", e);
        }
    }

    public void create(Usuario u) {
        String sql = "INSERT INTO usuarios (nombre,apellido,cedula,correo,password_hash,telefono,direccion,genero,fecha_nac,rol_id,activo) VALUES (?,?,?,?,?,?,?,?,?,?,?)";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, u.getNombre());
            ps.setString(2, u.getApellido() != null ? u.getApellido() : "");
            ps.setString(3, u.getCedula());
            ps.setString(4, u.getCorreo().toLowerCase());
            ps.setString(5, u.getPasswordHash());
            ps.setString(6, u.getTelefono());
            ps.setString(7, u.getDireccion());
            ps.setString(8, u.getGenero());
            if (u.getFechaNac() != null) ps.setDate(9, Date.valueOf(u.getFechaNac()));
            else ps.setNull(9, Types.DATE);
            ps.setInt(10, u.getRol().getId());
            ps.setBoolean(11, u.isActivo());
            ps.executeUpdate();
            ResultSet keys = ps.getGeneratedKeys();
            if (keys.next()) u.setId(keys.getInt(1));
        } catch (SQLException e) {
            throw new IllegalStateException("Error al crear usuario", e);
        }
    }

    public void updatePassword(int id, String newHash) {
        String sql = "UPDATE usuarios SET password_hash = ? WHERE id = ?";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, newHash);
            ps.setInt(2, id);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new IllegalStateException("Error al actualizar contraseña", e);
        }
    }

    public void toggleActivo(int id, boolean activo) {
        String sql = "UPDATE usuarios SET activo = ? WHERE id = ?";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setBoolean(1, activo);
            ps.setInt(2, id);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new IllegalStateException("Error al cambiar estado de usuario", e);
        }
    }

    public Rol findRolByNombre(RolTipo tipo) {
        String sql = "SELECT id, nombre FROM roles WHERE nombre = ?";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, tipo.name());
            ResultSet rs = ps.executeQuery();
            if (!rs.next()) throw new IllegalStateException("Rol no encontrado: " + tipo);
            return new Rol(rs.getInt("id"), RolTipo.valueOf(rs.getString("nombre")));
        } catch (SQLException e) {
            throw new IllegalStateException("Error al buscar rol", e);
        }
    }

    public int countAll() {
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement("SELECT COUNT(*) FROM usuarios");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) { return 0; }
    }

    private Usuario map(ResultSet rs) throws SQLException {
        Rol rol = new Rol(rs.getInt("rol_id"), RolTipo.valueOf(rs.getString("rol_nombre")));
        Usuario u = new Usuario();
        u.setId(rs.getInt("id"));
        u.setNombre(rs.getString("nombre"));
        u.setApellido(rs.getString("apellido"));
        u.setCedula(rs.getString("cedula"));
        u.setCorreo(rs.getString("correo"));
        u.setPasswordHash(rs.getString("password_hash"));
        u.setTelefono(rs.getString("telefono"));
        u.setDireccion(rs.getString("direccion"));
        u.setGenero(rs.getString("genero"));
        Date fn = rs.getDate("fecha_nac");
        if (fn != null) u.setFechaNac(fn.toLocalDate());
        u.setActivo(rs.getBoolean("activo"));
        Timestamp ts = rs.getTimestamp("fecha_creacion");
        if (ts != null) u.setFechaCreacion(ts.toLocalDateTime());
        u.setRol(rol);
        return u;
    }
}
