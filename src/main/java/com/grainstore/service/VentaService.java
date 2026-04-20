package com.grainstore.service;

import com.grainstore.dao.ClienteDao;
import com.grainstore.dao.ProductoDao;
import com.grainstore.dao.UsuarioDao;
import com.grainstore.dao.VentaDao;
import com.grainstore.model.*;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class VentaService {
    private final VentaDao ventaDao       = new VentaDao();
    private final ClienteDao clienteDao   = new ClienteDao();
    private final ProductoDao productoDao = new ProductoDao();
    private final UsuarioDao usuarioDao   = new UsuarioDao();

    public List<Venta> listarTodas()           { return ventaDao.findAll(); }
    public List<Venta> listarRecientes(int n)  { return ventaDao.findRecientes(n); }
    public List<Venta> listarPorCliente(int id){ return ventaDao.findByCliente(id); }

    public BigDecimal totalHoy()   { return ventaDao.totalVentasHoy(); }
    public BigDecimal totalMes()   { return ventaDao.totalVentasMes(); }
    public int ventasHoy()         { return ventaDao.countVentasHoy(); }
    public int ventasPendientes()  { return ventaDao.countPendientes(); }
    public BigDecimal[] porMes()   { return ventaDao.ventasPorMes(); }

    /**
     * Registra una venta.
     * @param clienteId      ID del cliente
     * @param vendedorId     ID del vendedor (nullable)
     * @param tipoVenta      "contado" | "credito"
     * @param abonoInicialStr Monto del abono (para crédito)
     * @param productoIds    IDs de productos
     * @param presentaciones Presentaciones de venta
     * @param cantidades     Cantidades
     */
    public Venta registrar(int clienteId, Integer vendedorId, String tipoVenta,
                           String abonoInicialStr,
                           int[] productoIds, String[] presentaciones, String[] cantidades) {
        Cliente cliente = clienteDao.findById(clienteId)
            .orElseThrow(() -> new IllegalArgumentException("Cliente no encontrado"));

        Venta venta = new Venta();
        venta.setCliente(cliente);
        if (vendedorId != null) {
            usuarioDao.findById(vendedorId).ifPresent(venta::setVendedor);
        }
        venta.setTipoVenta(tipoVenta != null ? tipoVenta : "contado");

        // Construir detalles
        List<DetalleVenta> detalles = new ArrayList<>();
        BigDecimal total = BigDecimal.ZERO;
        for (int i = 0; i < productoIds.length; i++) {
            Producto prod = productoDao.findById(productoIds[i])
                .orElseThrow(() -> new IllegalArgumentException("Producto no encontrado"));
            String pres = presentaciones[i];
            BigDecimal cant = new BigDecimal(cantidades[i]);
            BigDecimal precio = getPrecio(prod, pres);
            if (precio == null || precio.compareTo(BigDecimal.ZERO) == 0)
                throw new IllegalArgumentException("El producto '" + prod.getNombre() + "' no tiene precio para la presentación: " + pres);

            BigDecimal subtotal = precio.multiply(cant);
            DetalleVenta d = new DetalleVenta();
            d.setProducto(prod);
            d.setPresentacion(pres);
            d.setCantidad(cant);
            d.setPrecioUnitario(precio);
            d.setSubtotal(subtotal);
            detalles.add(d);
            total = total.add(subtotal);
        }

        venta.setDetalles(detalles);
        venta.setTotal(total);

        // Abono y deuda
        BigDecimal abono = parseBD(abonoInicialStr);
        if ("contado".equals(tipoVenta)) {
            venta.setAbonoInicial(total);
            venta.setDeudaRestante(BigDecimal.ZERO);
            venta.setEstado("pagado");
        } else {
            abono = abono != null ? abono : BigDecimal.ZERO;
            venta.setAbonoInicial(abono);
            venta.setDeudaRestante(total.subtract(abono));
            venta.setEstado(abono.compareTo(total) >= 0 ? "pagado" : "pendiente");
        }

        ventaDao.createVenta(venta);
        return venta;
    }

    public void registrarAbono(int ventaId, String montoStr, String fecha, Integer usuarioId) {
        BigDecimal monto = parseBD(montoStr);
        if (monto == null || monto.compareTo(BigDecimal.ZERO) <= 0)
            throw new IllegalArgumentException("El monto del abono debe ser mayor a 0");
        if (fecha == null || fecha.isBlank())
            throw new IllegalArgumentException("La fecha del abono es obligatoria");
        try { java.time.LocalDate.parse(fecha); }
        catch (java.time.format.DateTimeParseException e) {
            throw new IllegalArgumentException("Formato de fecha inválido");
        }
        ventaDao.registrarAbono(ventaId, monto, fecha, usuarioId);
    }

    private BigDecimal getPrecio(Producto p, String presentacion) {
        return switch (presentacion) {
            case "arroba"  -> p.getPrecioArroba();
            case "libra"   -> p.getPrecioLibra();
            case "kilo"    -> p.getPrecioKilo();
            case "unidad"  -> p.getPrecioUnidad();
            case "docena"  -> p.getPrecioDocena();
            case "decena"  -> p.getPrecioDecena();
            case "bulto"   -> p.getPrecioBulto();
            case "litro"   -> p.getPrecioLitro();
            case "paquete" -> p.getPrecioPaquete();
            default        -> p.getPrecioBase();
        };
    }

    private BigDecimal parseBD(String s) {
        if (s == null || s.isBlank()) return null;
        try { return new BigDecimal(s.replaceAll("[^0-9.]", "")); }
        catch (NumberFormatException e) { return null; }
    }
}
