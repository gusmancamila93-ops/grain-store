package com.grainstore.dao;

import com.grainstore.model.Categoria;
import com.grainstore.model.Producto;
import com.grainstore.util.ConnectionManager;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class ProductoDao {

    private static final String BASE_SELECT = """
        SELECT p.id, p.nombre, p.descripcion, p.unidad_compra, p.cantidad,
               p.precio_arroba, p.precio_libra, p.precio_kilo, p.precio_unidad,
               p.precio_docena, p.precio_decena, p.precio_bulto, p.precio_litro,
               p.precio_paquete, p.dulces_paquete, p.stock_minimo, p.activo, p.fecha_creacion,
               c.id AS cat_id, c.nombre AS cat_nombre
        FROM productos p
        INNER JOIN categorias c ON c.id = p.categoria_id
        """;

    public List<Producto> findAll() {
        return query(BASE_SELECT + " ORDER BY p.fecha_creacion DESC");
    }

    public List<Producto> findActivos() {
        return query(BASE_SELECT + " WHERE p.activo = TRUE ORDER BY p.nombre");
    }

    public List<Producto> search(String term, Integer catId) {
        StringBuilder sql = new StringBuilder(BASE_SELECT + " WHERE p.activo = TRUE");
        List<Object> params = new ArrayList<>();
        if (term != null && !term.isBlank()) {
            sql.append(" AND (LOWER(p.nombre) LIKE ? OR LOWER(p.descripcion) LIKE ?)");
            String like = "%" + term.trim().toLowerCase() + "%";
            params.add(like); params.add(like);
        }
        if (catId != null && catId > 0) {
            sql.append(" AND p.categoria_id = ?");
            params.add(catId);
        }
        sql.append(" ORDER BY p.nombre");
        return query(sql.toString(), params.toArray());
    }

    public Optional<Producto> findById(int id) {
        List<Producto> r = query(BASE_SELECT + " WHERE p.id = ?", id);
        return r.isEmpty() ? Optional.empty() : Optional.of(r.get(0));
    }

    public int countBajoStock() {
        String sql = "SELECT COUNT(*) FROM productos WHERE activo=TRUE AND cantidad <= stock_minimo AND cantidad > 0";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) { return 0; }
    }

    public int countAgotados() {
        String sql = "SELECT COUNT(*) FROM productos WHERE activo=TRUE AND cantidad <= 0";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) { return 0; }
    }

    public void create(Producto p) {
        String sql = """
            INSERT INTO productos (nombre, descripcion, categoria_id, unidad_compra, cantidad,
              precio_arroba, precio_libra, precio_kilo, precio_unidad, precio_docena,
              precio_decena, precio_bulto, precio_litro, precio_paquete, dulces_paquete,
              stock_minimo, activo)
            VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
            """;
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            fillStatement(ps, p);
            ps.executeUpdate();
            ResultSet keys = ps.getGeneratedKeys();
            if (keys.next()) p.setId(keys.getInt(1));
        } catch (SQLException e) {
            throw new IllegalStateException("Error al crear producto", e);
        }
    }

    public void update(Producto p) {
        String sql = """
            UPDATE productos SET nombre=?, descripcion=?, categoria_id=?, unidad_compra=?, cantidad=?,
              precio_arroba=?, precio_libra=?, precio_kilo=?, precio_unidad=?, precio_docena=?,
              precio_decena=?, precio_bulto=?, precio_litro=?, precio_paquete=?, dulces_paquete=?,
              stock_minimo=?, activo=? WHERE id=?
            """;
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            fillStatement(ps, p);
            ps.setInt(18, p.getId());
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new IllegalStateException("Error al actualizar producto", e);
        }
    }

    public void deactivate(int id) {
        String sql = "UPDATE productos SET activo = FALSE WHERE id = ?";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new IllegalStateException("Error al desactivar producto", e);
        }
    }

    /** Descuenta stock en la misma conexión (dentro de una transacción de venta) */
    public void descontarStock(Connection conn, int productoId, double cantidad) throws SQLException {
        String sql = "UPDATE productos SET cantidad = cantidad - ? WHERE id = ? AND cantidad >= ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDouble(1, cantidad);
            ps.setInt(2, productoId);
            ps.setDouble(3, cantidad);
            if (ps.executeUpdate() == 0) {
                throw new IllegalStateException("Stock insuficiente para producto ID " + productoId);
            }
        }
    }

    private void fillStatement(PreparedStatement ps, Producto p) throws SQLException {
        ps.setString(1, p.getNombre());
        ps.setString(2, p.getDescripcion());
        ps.setInt(3, p.getCategoria().getId());
        ps.setString(4, p.getUnidadCompra());
        ps.setBigDecimal(5, p.getCantidad());
        ps.setBigDecimal(6, p.getPrecioArroba());
        ps.setBigDecimal(7, p.getPrecioLibra());
        ps.setBigDecimal(8, p.getPrecioKilo());
        ps.setBigDecimal(9, p.getPrecioUnidad());
        ps.setBigDecimal(10, p.getPrecioDocena());
        ps.setBigDecimal(11, p.getPrecioDecena());
        ps.setBigDecimal(12, p.getPrecioBulto());
        ps.setBigDecimal(13, p.getPrecioLitro());
        ps.setBigDecimal(14, p.getPrecioPaquete());
        if (p.getDulcesPaquete() != null) ps.setInt(15, p.getDulcesPaquete());
        else ps.setNull(15, Types.INTEGER);
        ps.setBigDecimal(16, p.getStockMinimo());
        ps.setBoolean(17, p.isActivo());
    }

    private List<Producto> query(String sql, Object... params) {
        List<Producto> list = new ArrayList<>();
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) ps.setObject(i + 1, params[i]);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(map(rs));
            return list;
        } catch (SQLException e) {
            throw new IllegalStateException("Error al consultar productos", e);
        }
    }

    private Producto map(ResultSet rs) throws SQLException {
        Producto p = new Producto();
        p.setId(rs.getInt("id"));
        p.setNombre(rs.getString("nombre"));
        p.setDescripcion(rs.getString("descripcion"));
        p.setUnidadCompra(rs.getString("unidad_compra"));
        p.setCantidad(rs.getBigDecimal("cantidad"));
        p.setPrecioArroba(rs.getBigDecimal("precio_arroba"));
        p.setPrecioLibra(rs.getBigDecimal("precio_libra"));
        p.setPrecioKilo(rs.getBigDecimal("precio_kilo"));
        p.setPrecioUnidad(rs.getBigDecimal("precio_unidad"));
        p.setPrecioDocena(rs.getBigDecimal("precio_docena"));
        p.setPrecioDecena(rs.getBigDecimal("precio_decena"));
        p.setPrecioBulto(rs.getBigDecimal("precio_bulto"));
        p.setPrecioLitro(rs.getBigDecimal("precio_litro"));
        p.setPrecioPaquete(rs.getBigDecimal("precio_paquete"));
        p.setDulcesPaquete((Integer) rs.getObject("dulces_paquete"));
        p.setStockMinimo(rs.getBigDecimal("stock_minimo"));
        p.setActivo(rs.getBoolean("activo"));
        Timestamp ts = rs.getTimestamp("fecha_creacion");
        if (ts != null) p.setFechaCreacion(ts.toLocalDateTime());
        p.setCategoria(new Categoria(rs.getInt("cat_id"), rs.getString("cat_nombre")));
        return p;
    }
}
