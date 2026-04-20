package com.grainstore.controller;

import com.grainstore.model.RolTipo;
import com.grainstore.service.ClienteService;
import com.grainstore.service.ProductoService;
import com.grainstore.service.VentaService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.Arrays;
import java.util.Collections;

@WebServlet(name = "reporteServlet", urlPatterns = "/reportes")
public class ReporteServlet extends BaseServlet {
    private final VentaService    ventaService    = new VentaService();
    private final ProductoService productoService = new ProductoService();
    private final ClienteService  clienteService  = new ClienteService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        try { req.setAttribute("totalHoy",      ventaService.totalHoy()); }
        catch (Exception e) { req.setAttribute("totalHoy", BigDecimal.ZERO); }

        try { req.setAttribute("totalMes",      ventaService.totalMes()); }
        catch (Exception e) { req.setAttribute("totalMes", BigDecimal.ZERO); }

        try { req.setAttribute("totalClientes", clienteService.contarTodos()); }
        catch (Exception e) { req.setAttribute("totalClientes", 0); }

        try { req.setAttribute("bajoStock",     productoService.contarBajoStock()); }
        catch (Exception e) { req.setAttribute("bajoStock", 0); }

        try {
            var productos = productoService.listarTodos();
            req.setAttribute("totalProductos", productos.size());
            req.setAttribute("productos",      productos);
        } catch (Exception e) {
            req.setAttribute("totalProductos", 0);
            req.setAttribute("productos", Collections.emptyList());
        }

        // Array ventas por mes — protegido contra nulls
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

        if (hasRole(req, RolTipo.CONTADOR)) render(req, res, "contador/reportes");
        else                                render(req, res, "admin/reportes");
    }
}
