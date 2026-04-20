package com.grainstore.controller;

import com.grainstore.model.RolTipo;
import com.grainstore.model.Usuario;
import com.grainstore.util.SessionUtil;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

import java.io.IOException;

// ✅ FIX: Sin @WebFilter — registrado únicamente en web.xml para evitar doble filtrado
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest  request  = (HttpServletRequest)  req;
        HttpServletResponse response = (HttpServletResponse) res;

        Usuario u = SessionUtil.getUsuarioLogueado(request);

        if (u == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String path = request.getServletPath();
        RolTipo rol = u.getRol().getNombre();

        // Solo ADMINISTRADOR puede gestionar usuarios
        if (path.startsWith("/usuarios")) {
            if (rol != RolTipo.ADMINISTRADOR) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Solo el administrador puede gestionar usuarios");
                return;
            }
        }

        // CONTADOR no puede registrar ventas
        if (path.equals("/ventas/nueva") || path.equals("/ventas/registrar")) {
            if (rol == RolTipo.CONTADOR) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "No tienes permiso para registrar ventas");
                return;
            }
        }

        chain.doFilter(req, res);
    }
}
