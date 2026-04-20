package com.grainstore.controller;

import com.grainstore.model.RolTipo;
import com.grainstore.service.ProductoService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet(name = "productoServlet", urlPatterns = {"/productos", "/productos/nuevo",
    "/productos/editar", "/productos/eliminar"})
public class ProductoServlet extends BaseServlet {
    private final ProductoService service = new ProductoService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String path = req.getServletPath();

        if ("/productos/nuevo".equals(path)) {
            // ✅ FIX: verificar rol y retornar inmediatamente si no tiene permiso
            if (!hasRole(req, RolTipo.ADMINISTRADOR)) {
                res.sendError(403, "Solo el administrador puede gestionar productos");
                return;
            }
            req.setAttribute("categorias", service.listarCategorias());
            render(req, res, "admin/producto_form");
            return;
        }

        if ("/productos/editar".equals(path)) {
            if (!hasRole(req, RolTipo.ADMINISTRADOR)) {
                res.sendError(403, "Solo el administrador puede gestionar productos");
                return;
            }
            int id = paramInt(req, "id", 0);
            req.setAttribute("producto", service.buscarPorId(id)
                .orElseThrow(() -> new IllegalArgumentException("Producto no encontrado")));
            req.setAttribute("categorias", service.listarCategorias());
            render(req, res, "admin/producto_form");
            return;
        }

        // Listado general
        String q     = param(req, "q");
        int    catId = paramInt(req, "catId", 0);
        boolean admin = hasRole(req, RolTipo.ADMINISTRADOR);

        req.setAttribute("productos",    q.isEmpty() && catId == 0
            ? (admin ? service.listarTodos() : service.listarActivos())
            : service.buscar(q.isEmpty() ? null : q, catId == 0 ? null : catId));
        req.setAttribute("categorias",   service.listarCategorias());
        req.setAttribute("bajoStock",    service.contarBajoStock());
        req.setAttribute("agotados",     service.contarAgotados());
        req.setAttribute("totalActivos", service.listarActivos().size());
        req.setAttribute("searchTerm",   q);
        req.setAttribute("catSelId",     catId);
        req.setAttribute("flash",        consumeFlash(req));

        if      (hasRole(req, RolTipo.VENDEDOR))  render(req, res, "vendedor/productos");
        else if (hasRole(req, RolTipo.CONTADOR))  render(req, res, "contador/productos");
        else                                       render(req, res, "admin/productos");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws IOException, ServletException {
        String path = req.getServletPath();

        if ("/productos/eliminar".equals(path)) {
            if (!hasRole(req, RolTipo.ADMINISTRADOR)) {
                res.sendError(403, "Solo el administrador puede gestionar productos");
                return;
            }
            service.desactivar(paramInt(req, "id", 0));
            setFlash(req, "Producto desactivado correctamente");
            redirect(req, res, "/productos");
            return;
        }

        // Solo admin puede crear/editar
        if (!hasRole(req, RolTipo.ADMINISTRADOR)) {
            res.sendError(403, "Solo el administrador puede gestionar productos");
            return;
        }

        try {
            int id = paramInt(req, "id", 0);
            if (id > 0) {
                service.actualizar(id,
                    param(req,"nombre"), param(req,"descripcion"),
                    paramInt(req,"categoriaId",0), param(req,"unidadCompra"),
                    param(req,"cantidad"), param(req,"minimo"),
                    param(req,"precioArroba"), param(req,"precioLibra"), param(req,"precioKilo"),
                    param(req,"precioUnidad"), param(req,"precioDocena"), param(req,"precioDecena"),
                    param(req,"precioBulto"), param(req,"precioLitro"), param(req,"precioPaquete"),
                    param(req,"dulcesPaquete"), "true".equals(param(req,"activo")));
                setFlash(req, "Producto actualizado correctamente ✏️");
            } else {
                service.guardar(
                    param(req,"nombre"), param(req,"descripcion"),
                    paramInt(req,"categoriaId",0), param(req,"unidadCompra"),
                    param(req,"cantidad"), param(req,"minimo"),
                    param(req,"precioArroba"), param(req,"precioLibra"), param(req,"precioKilo"),
                    param(req,"precioUnidad"), param(req,"precioDocena"), param(req,"precioDecena"),
                    param(req,"precioBulto"), param(req,"precioLitro"), param(req,"precioPaquete"),
                    param(req,"dulcesPaquete"));
                setFlash(req, "Producto registrado correctamente ✅");
            }
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            req.setAttribute("categorias", service.listarCategorias());
            render(req, res, "admin/producto_form");
            return;
        }
        redirect(req, res, "/productos");
    }
}
