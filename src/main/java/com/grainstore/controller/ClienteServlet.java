package com.grainstore.controller;

import com.grainstore.model.RolTipo;
import com.grainstore.service.ClienteService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet(name = "clienteServlet", urlPatterns = {"/clientes", "/clientes/guardar", "/clientes/toggle"})
public class ClienteServlet extends BaseServlet {
    private final ClienteService service = new ClienteService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String q = param(req, "q");
        req.setAttribute("clientes",     q.isEmpty() ? service.listarTodos() : service.buscar(q));
        req.setAttribute("totalClientes",service.contarTodos());
        req.setAttribute("activos",      service.contarActivos());
        req.setAttribute("inactivos",    service.contarTodos() - service.contarActivos());
        req.setAttribute("searchTerm",   q);
        req.setAttribute("flash",        consumeFlash(req));

        if (hasRole(req, RolTipo.VENDEDOR))      render(req, res, "vendedor/clientes");
        else if (hasRole(req, RolTipo.CONTADOR)) render(req, res, "contador/clientes");
        else                                      render(req, res, "admin/clientes");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws IOException, ServletException {
        String path = req.getServletPath();

        if ("/clientes/toggle".equals(path)) {
            service.toggleActivo(paramInt(req, "id", 0));
            setFlash(req, "Estado del cliente actualizado");
            redirect(req, res, "/clientes");
            return;
        }

        // Guardar o actualizar
        try {
            int id = paramInt(req, "id", 0);
            if (id > 0) {
                service.actualizar(id,
                    param(req,"nombre"), param(req,"telefono"), param(req,"correo"),
                    param(req,"tipo"),   param(req,"direccion"), param(req,"notas"));
                setFlash(req, "Cliente actualizado correctamente ✏️");
            } else {
                service.guardar(
                    param(req,"nombre"), param(req,"telefono"), param(req,"correo"),
                    param(req,"tipo"),   param(req,"direccion"), param(req,"notas"));
                setFlash(req, "Cliente agregado correctamente ✅");
            }
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            req.setAttribute("clientes", service.listarTodos());
            if (hasRole(req, RolTipo.ADMINISTRADOR)) render(req, res, "admin/clientes");
            else if (hasRole(req, RolTipo.CONTADOR)) render(req, res, "contador/clientes");
            else render(req, res, "vendedor/clientes");
            return;
        }
        redirect(req, res, "/clientes");
    }
}
