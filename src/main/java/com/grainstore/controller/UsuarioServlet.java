package com.grainstore.controller;

import com.grainstore.dao.UsuarioDao;
import com.grainstore.model.RolTipo;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet(name = "usuarioServlet", urlPatterns = {"/usuarios", "/usuarios/toggle"})
public class UsuarioServlet extends BaseServlet {
    private final UsuarioDao usuarioDao = new UsuarioDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        // AuthFilter ya garantiza que solo ADMINISTRADOR llega aquí
        req.setAttribute("usuarios", usuarioDao.findAll());
        req.setAttribute("flash",    consumeFlash(req));
        render(req, res, "admin/usuarios");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws IOException, ServletException {
        String path = req.getServletPath();
        if ("/usuarios/toggle".equals(path)) {
            int id      = paramInt(req, "id", 0);
            boolean act = "true".equals(param(req, "activo"));
            try {
                usuarioDao.toggleActivo(id, act);
                setFlash(req, act ? "Usuario activado ✅" : "Usuario desactivado 🚫");
            } catch (Exception e) {
                setFlash(req, "Error: " + e.getMessage());
            }
        }
        redirect(req, res, "/usuarios");
    }
}
