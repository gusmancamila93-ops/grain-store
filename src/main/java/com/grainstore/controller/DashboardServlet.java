package com.grainstore.controller;

import com.grainstore.model.RolTipo;
import com.grainstore.model.Usuario;
import com.grainstore.service.*;
import com.grainstore.util.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.Arrays;
import java.util.Collections;

@WebServlet(name = "dashboardServlet", urlPatterns = "/dashboard")
public class DashboardServlet extends BaseServlet {
    private final VentaService    ventaService    = new VentaService();
    private final ProductoService productoService = new ProductoService();
    private final ClienteService  clienteService  = new ClienteService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        Usuario u = SessionUtil.getUsuarioLogueado(req);

        // Stats con valores por defecto si falla la BD
        try { req.setAttribute("ventasHoy",        ventaService.totalHoy()); }
        catch (Exception e) { req.setAttribute("ventasHoy", BigDecimal.ZERO); }

        try { req.setAttribute("ventasMes",        ventaService.totalMes()); }
        catch (Exception e) { req.setAttribute("ventasMes", BigDecimal.ZERO); }

        try { req.setAttribute("cantVentasHoy",    ventaService.ventasHoy()); }
        catch (Exception e) { req.setAttribute("cantVentasHoy", 0); }

        try { req.setAttribute("ventasPendientes", ventaService.ventasPendientes()); }
        catch (Exception e) { req.setAttribute("ventasPendientes", 0); }

        try { req.setAttribute("totalClientes",    clienteService.contarActivos()); }
        catch (Exception e) { req.setAttribute("totalClientes", 0); }

        try { req.setAttribute("totalProductos",   productoService.listarTodos().size()); }
        catch (Exception e) { req.setAttribute("totalProductos", 0); }

        try { req.setAttribute("bajoStock",        productoService.contarBajoStock()); }
        catch (Exception e) { req.setAttribute("bajoStock", 0); }

        try { req.setAttribute("agotados",         productoService.contarAgotados()); }
        catch (Exception e) { req.setAttribute("agotados", 0); }

        try { req.setAttribute("ventasRecientes",  ventaService.listarRecientes(5)); }
        catch (Exception e) { req.setAttribute("ventasRecientes", Collections.emptyList()); }

        // Array ventas por mes para el gráfico — protegido contra nulls
        try {
            BigDecimal[] meses = ventaService.porMes();
            for (int i = 0; i < meses.length; i++)
                if (meses[i] == null) meses[i] = BigDecimal.ZERO;
            req.setAttribute("mesesJson", Arrays.toString(
                Arrays.stream(meses).mapToLong(BigDecimal::longValue).toArray()
            ));
        } catch (Exception e) {
            req.setAttribute("mesesJson", "[0,0,0,0,0,0,0,0,0,0,0,0]");
        }

        req.setAttribute("flash", consumeFlash(req));

        // Renderizar vista según el rol del usuario
        RolTipo rol = u.getRol().getNombre();
        if      (rol == RolTipo.ADMINISTRADOR) render(req, res, "admin/dashboard");
        else if (rol == RolTipo.VENDEDOR)      render(req, res, "vendedor/dashboard");
        else                                   render(req, res, "contador/dashboard");
    }
}
