package com.grainstore.controller;

import com.grainstore.model.RolTipo;
import com.grainstore.model.Usuario;
import com.grainstore.service.ClienteService;
import com.grainstore.service.ProductoService;
import com.grainstore.service.VentaService;
import com.grainstore.util.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.Collections;

@WebServlet(name = "ventaServlet", urlPatterns = {
    "/ventas", "/ventas/nueva", "/ventas/registrar", "/ventas/abono"})
public class VentaServlet extends BaseServlet {
    private final VentaService    ventaService    = new VentaService();
    private final ProductoService productoService = new ProductoService();
    private final ClienteService  clienteService  = new ClienteService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String path = req.getServletPath();

        if ("/ventas/nueva".equals(path)) {
            try { req.setAttribute("productos", productoService.listarActivos()); }
            catch (Exception e) { req.setAttribute("productos", Collections.emptyList()); }
            try { req.setAttribute("clientes",  clienteService.listarActivos()); }
            catch (Exception e) { req.setAttribute("clientes", Collections.emptyList()); }
            if (hasRole(req, RolTipo.VENDEDOR)) render(req, res, "vendedor/venta_nueva");
            else                                render(req, res, "admin/venta_nueva");
            return;
        }

        // Panel de ventas — con fallbacks seguros
        try { req.setAttribute("ventas",           ventaService.listarTodas()); }
        catch (Exception e) { req.setAttribute("ventas", Collections.emptyList()); }

        try { req.setAttribute("totalHoy",         ventaService.totalHoy()); }
        catch (Exception e) { req.setAttribute("totalHoy", BigDecimal.ZERO); }

        try { req.setAttribute("totalMes",         ventaService.totalMes()); }
        catch (Exception e) { req.setAttribute("totalMes", BigDecimal.ZERO); }

        try { req.setAttribute("totalClientes",    clienteService.contarActivos()); }
        catch (Exception e) { req.setAttribute("totalClientes", 0); }

        try { req.setAttribute("ventasPendientes", ventaService.ventasPendientes()); }
        catch (Exception e) { req.setAttribute("ventasPendientes", 0); }

        req.setAttribute("flash", consumeFlash(req));

        if      (hasRole(req, RolTipo.VENDEDOR))  render(req, res, "vendedor/ventas");
        else if (hasRole(req, RolTipo.CONTADOR))  render(req, res, "contador/ventas");
        else                                       render(req, res, "admin/ventas");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws IOException, ServletException {
        String path = req.getServletPath();

        // Registrar abono
        if ("/ventas/abono".equals(path)) {
            try {
                Usuario u = SessionUtil.getUsuarioLogueado(req);
                ventaService.registrarAbono(
                    paramInt(req, "ventaId", 0),
                    param(req, "monto"),
                    param(req, "fecha"),
                    u != null ? u.getId() : null);
                setFlash(req, "Abono registrado correctamente ✅");
            } catch (Exception e) {
                setFlash(req, "Error al registrar abono: " + e.getMessage());
            }
            redirect(req, res, "/ventas");
            return;
        }

        // Registrar nueva venta
        try {
            Usuario u    = SessionUtil.getUsuarioLogueado(req);
            String[] pIds  = req.getParameterValues("productoId");
            String[] pres  = req.getParameterValues("presentacion");
            String[] cants = req.getParameterValues("cantidad");

            if (pIds == null || pIds.length == 0)
                throw new IllegalArgumentException("Debes agregar al menos un producto a la venta");

            int[] ids = new int[pIds.length];
            for (int i = 0; i < pIds.length; i++) ids[i] = Integer.parseInt(pIds[i]);

            ventaService.registrar(
                paramInt(req, "clienteId", 0),
                u != null ? u.getId() : null,
                param(req, "tipoVenta"),
                param(req, "abonoInicial"),
                ids, pres, cants);

            setFlash(req, "Venta registrada correctamente ✅");
            redirect(req, res, "/ventas");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            try { req.setAttribute("productos", productoService.listarActivos()); }
            catch (Exception ex) { req.setAttribute("productos", Collections.emptyList()); }
            try { req.setAttribute("clientes",  clienteService.listarActivos()); }
            catch (Exception ex) { req.setAttribute("clientes", Collections.emptyList()); }
            if (hasRole(req, RolTipo.VENDEDOR)) render(req, res, "vendedor/venta_nueva");
            else                                render(req, res, "admin/venta_nueva");
        }
    }
}
