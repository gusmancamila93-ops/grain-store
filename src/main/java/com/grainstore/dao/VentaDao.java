package com.grainstore.dao;

import com.grainstore.model.*;
import com.grainstore.util.ConnectionManager;

import java.math.BigDecimal;
import java.sql.*;
import java.util.*;

public class VentaDao {

    // ─── Crear venta con transacción (inserta venta + detalles + descuenta stock) ───
    public void createVenta(Venta venta) {
        String sqlVenta = """
            INSERT INTO ventas (cliente_id, vendedor_id, tipo_venta, total, abono_inicial, deuda_restante, estado)
            VALUES (?,?,?,?,?,?,?)
            """;
        String sqlDetalle = """
            INSERT INTO detalle_ventas (venta_id, producto_id, presentacion, cantidad, precio_unitario, subtotal)
            VALUES (?,?,?,?,?,?)
            """;
        String sqlStock = "UPDATE productos SET cantidad = cantidad - ? WHERE id = ? AND cantidad >= ?";

        try (Connection conn = ConnectionManager.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. Insertar venta
                try (PreparedStatement ps = conn.prepareStatement(sqlVenta, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, venta.getCliente().getId());
                    if (venta.getVendedor() != null) ps.setInt(2, venta.getVendedor().getId());
                    else ps.setNull(2, Types.INTEGER);
                    ps.setString(3, venta.getTipoVenta());
                    ps.setBigDecimal(4, venta.getTotal());
                    ps.setBigDecimal(5, venta.getAbonoInicial() != null ? venta.getAbonoInicial() : venta.getTotal());
                    ps.setBigDecimal(6, venta.getDeudaRestante() != null ? venta.getDeudaRestante() : BigDecimal.ZERO);
                    ps.setString(7, venta.getEstado());
                    ps.executeUpdate();
                    ResultSet keys = ps.getGeneratedKeys();
                    if (keys.next()) venta.setId(keys.getInt(1));
                }

                // 2. Insertar detalles y descontar stock
                try (PreparedStatement psD = conn.prepareStatement(sqlDetalle);
                     PreparedStatement psS = conn.prepareStatement(sqlStock)) {
                    for (DetalleVenta d : venta.getDetalles()) {
                        // Descontar stock
                        psS.setBigDecimal(1, d.getCantidad());
                        psS.setInt(2, d.getProducto().getId());
                        psS.setBigDecimal(3, d.getCantidad());
                        if (psS.executeUpdate() == 0) {
                            throw new IllegalStateException("Stock insuficiente para: " + d.getProducto().getNombre());
                        }
                        // Insertar detalle
                        psD.setInt(1, venta.getId());
                        psD.setInt(2, d.getProducto().getId());
                        psD.setString(3, d.getPresentacion());
                        psD.setBigDecimal(4, d.getCantidad());
                        psD.setBigDecimal(5, d.getPrecioUnitario());
                        psD.setBigDecimal(6, d.getSubtotal());
                        psD.addBatch();
                    }
                    psD.executeBatch();
                }

                conn.commit();
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        } catch (Exception e) {
            throw new IllegalStateException("Error al registrar venta: " + e.getMessage(), e);
        }
    }

    // ─── Registrar abono ───
    public void registrarAbono(int ventaId, BigDecimal monto, String fecha, Integer usuarioId) {
        String sqlAbono  = "INSERT INTO abonos (venta_id, monto, fecha_abono, registrado_por) VALUES (?,?,?,?)";
        String sqlUpdate = "UPDATE ventas SET deuda_restante = deuda_restante - ?, estado = CASE WHEN deuda_restante - ? <= 0 THEN 'pagado' ELSE 'pendiente' END WHERE id = ?";
        try (Connection conn = ConnectionManager.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(sqlAbono)) {
                    ps.setInt(1, ventaId);
                    ps.setBigDecimal(2, monto);
                    ps.setDate(3, java.sql.Date.valueOf(fecha));
                    if (usuarioId != null) ps.setInt(4, usuarioId); else ps.setNull(4, Types.INTEGER);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = conn.prepareStatement(sqlUpdate)) {
                    ps.setBigDecimal(1, monto);
                    ps.setBigDecimal(2, monto);
                    ps.setInt(3, ventaId);
                    ps.executeUpdate();
                }
                conn.commit();
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        } catch (Exception e) {
            throw new IllegalStateException("Error al registrar abono", e);
        }
    }

    // ─── Listar todas con detalles ───
    public List<Venta> findAll() {
        return queryVentas("""
            SELECT v.id AS vid, v.tipo_venta, v.total, v.abono_inicial, v.deuda_restante, v.estado, v.fecha_venta,
                   cl.id AS cl_id, cl.nombre AS cl_nombre,
                   u.id AS u_id, u.nombre AS u_nombre, u.apellido AS u_apellido,
                   dv.id AS dv_id, dv.presentacion, dv.cantidad AS dv_cant, dv.precio_unitario, dv.subtotal,
                   p.id AS p_id, p.nombre AS p_nombre
            FROM ventas v
            INNER JOIN clientes cl ON cl.id = v.cliente_id
            LEFT  JOIN usuarios u  ON u.id  = v.vendedor_id
            INNER JOIN detalle_ventas dv ON dv.venta_id = v.id
            INNER JOIN productos p ON p.id = dv.producto_id
            ORDER BY v.fecha_venta DESC, v.id DESC
            """);
    }

    public List<Venta> findByCliente(int clienteId) {
        return queryVentas("""
            SELECT v.id AS vid, v.tipo_venta, v.total, v.abono_inicial, v.deuda_restante, v.estado, v.fecha_venta,
                   cl.id AS cl_id, cl.nombre AS cl_nombre,
                   u.id AS u_id, u.nombre AS u_nombre, u.apellido AS u_apellido,
                   dv.id AS dv_id, dv.presentacion, dv.cantidad AS dv_cant, dv.precio_unitario, dv.subtotal,
                   p.id AS p_id, p.nombre AS p_nombre
            FROM ventas v
            INNER JOIN clientes cl ON cl.id = v.cliente_id
            LEFT  JOIN usuarios u  ON u.id  = v.vendedor_id
            INNER JOIN detalle_ventas dv ON dv.venta_id = v.id
            INNER JOIN productos p ON p.id = dv.producto_id
            WHERE v.cliente_id = ?
            ORDER BY v.fecha_venta DESC
            """, clienteId);
    }

    // ─── Estadísticas para dashboard ───
    public BigDecimal totalVentasHoy() {
        String sql = "SELECT COALESCE(SUM(total),0) FROM ventas WHERE DATE(fecha_venta)=CURDATE() AND estado <> 'anulado'";
        return queryDecimal(sql);
    }

    public BigDecimal totalVentasMes() {
        String sql = "SELECT COALESCE(SUM(total),0) FROM ventas WHERE MONTH(fecha_venta)=MONTH(CURDATE()) AND YEAR(fecha_venta)=YEAR(CURDATE()) AND estado <> 'anulado'";
        return queryDecimal(sql);
    }

    public int countVentasHoy() {
        String sql = "SELECT COUNT(*) FROM ventas WHERE DATE(fecha_venta)=CURDATE() AND estado <> 'anulado'";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) { return 0; }
    }

    public int countPendientes() {
        String sql = "SELECT COUNT(*) FROM ventas WHERE estado='pendiente'";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) { return 0; }
    }

    /** Ventas por mes para el año actual (índice 0=Ene … 11=Dic) */
    public BigDecimal[] ventasPorMes() {
        BigDecimal[] meses = new BigDecimal[12];
        for (int i = 0; i < 12; i++) meses[i] = BigDecimal.ZERO;
        String sql = "SELECT MONTH(fecha_venta)-1 AS mes, COALESCE(SUM(total),0) AS total FROM ventas WHERE YEAR(fecha_venta)=YEAR(CURDATE()) AND estado<>'anulado' GROUP BY mes";
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) meses[rs.getInt("mes")] = rs.getBigDecimal("total");
        } catch (SQLException ignored) {}
        return meses;
    }

    /** Últimas N ventas para tabla de movimientos recientes */
    public List<Venta> findRecientes(int limit) {
        String sql = """
            SELECT v.id AS vid, v.tipo_venta, v.total, v.abono_inicial, v.deuda_restante, v.estado, v.fecha_venta,
                   cl.id AS cl_id, cl.nombre AS cl_nombre,
                   u.id AS u_id, u.nombre AS u_nombre, u.apellido AS u_apellido,
                   dv.id AS dv_id, dv.presentacion, dv.cantidad AS dv_cant, dv.precio_unitario, dv.subtotal,
                   p.id AS p_id, p.nombre AS p_nombre
            FROM ventas v
            INNER JOIN clientes cl ON cl.id = v.cliente_id
            LEFT  JOIN usuarios u  ON u.id  = v.vendedor_id
            INNER JOIN detalle_ventas dv ON dv.venta_id = v.id
            INNER JOIN productos p ON p.id = dv.producto_id
            ORDER BY v.fecha_venta DESC, v.id DESC
            LIMIT """ + (limit * 5);  // traer más rows por los detalles, luego limitamos ventas
        List<Venta> todas = queryVentas(sql);
        return todas.size() > limit ? todas.subList(0, limit) : todas;
    }

    // ─── Helpers privados ───
    private BigDecimal queryDecimal(String sql) {
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getBigDecimal(1) : BigDecimal.ZERO;
        } catch (SQLException e) { return BigDecimal.ZERO; }
    }

    private List<Venta> queryVentas(String sql, Object... params) {
        Map<Integer, Venta> map = new LinkedHashMap<>();
        try (Connection c = ConnectionManager.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) ps.setObject(i + 1, params[i]);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                int vid = rs.getInt("vid");
                Venta v = map.get(vid);
                if (v == null) {
                    v = new Venta();
                    v.setId(vid);
                    v.setTipoVenta(rs.getString("tipo_venta"));
                    v.setTotal(rs.getBigDecimal("total"));
                    v.setAbonoInicial(rs.getBigDecimal("abono_inicial"));
                    v.setDeudaRestante(rs.getBigDecimal("deuda_restante"));
                    v.setEstado(rs.getString("estado"));
                    Timestamp ts = rs.getTimestamp("fecha_venta");
                    if (ts != null) v.setFechaVenta(ts.toLocalDateTime());
                    Cliente cl = new Cliente();
                    cl.setId(rs.getInt("cl_id"));
                    cl.setNombre(rs.getString("cl_nombre"));
                    v.setCliente(cl);
                    int uid = rs.getInt("u_id");
                    if (!rs.wasNull()) {
                        Usuario u = new Usuario();
                        u.setId(uid);
                        u.setNombre(rs.getString("u_nombre"));
                        u.setApellido(rs.getString("u_apellido"));
                        v.setVendedor(u);
                    }
                    map.put(vid, v);
                }
                DetalleVenta d = new DetalleVenta();
                d.setId(rs.getInt("dv_id"));
                d.setVentaId(vid);
                d.setPresentacion(rs.getString("presentacion"));
                d.setCantidad(rs.getBigDecimal("dv_cant"));
                d.setPrecioUnitario(rs.getBigDecimal("precio_unitario"));
                d.setSubtotal(rs.getBigDecimal("subtotal"));
                Producto p = new Producto();
                p.setId(rs.getInt("p_id"));
                p.setNombre(rs.getString("p_nombre"));
                d.setProducto(p);
                v.getDetalles().add(d);
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al consultar ventas", e);
        }
        return new ArrayList<>(map.values());
    }
}
