package com.grainstore.dao;

import com.grainstore.model.Categoria;
import com.grainstore.util.ConnectionManager;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class CategoriaDao {
    public List<Categoria> findAll() {
        String sql = "SELECT id, nombre FROM categorias ORDER BY nombre";
        List<Categoria> list = new ArrayList<>();
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(new Categoria(rs.getInt("id"), rs.getString("nombre")));
            return list;
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar categorías", e);
        }
    }

    public Optional<Categoria> findById(int id) {
        String sql = "SELECT id, nombre FROM categorias WHERE id = ?";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? Optional.of(new Categoria(rs.getInt("id"), rs.getString("nombre"))) : Optional.empty();
        } catch (SQLException e) {
            throw new IllegalStateException("Error al buscar categoría", e);
        }
    }
}
