package com.grainstore.controller;

import com.grainstore.model.Usuario;
import com.grainstore.service.AuthService;
import com.grainstore.util.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet(name = "loginServlet", urlPatterns = {"/login", "/", ""})
public class LoginServlet extends BaseServlet {
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        // Si ya está logueado → al dashboard
        if (SessionUtil.getUsuarioLogueado(req) != null) {
            redirect(req, res, "/dashboard");
            return;
        }
        req.setAttribute("flash", consumeFlash(req));
        render(req, res, "auth/login");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws IOException, ServletException {
        try {
            Usuario u = authService.login(
                param(req, "user"),
                param(req, "password"),
                param(req, "role")
            );
            req.getSession(true).setAttribute(SessionUtil.AUTH_USER, u);
            setFlash(req, "¡Bienvenido, " + u.getNombre() + "!");
            redirect(req, res, "/dashboard");
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            req.setAttribute("correo", param(req, "user"));
            req.setAttribute("rolSel", param(req, "role"));
            render(req, res, "auth/login");
        }
    }
}
