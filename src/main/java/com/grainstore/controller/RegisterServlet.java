package com.grainstore.controller;

import com.grainstore.model.Usuario;
import com.grainstore.service.AuthService;
import com.grainstore.util.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet(name = "registerServlet", urlPatterns = "/registro")
public class RegisterServlet extends BaseServlet {
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        render(req, res, "auth/registro");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws IOException, ServletException {
        try {
            // Registrar usuario
            Usuario u = authService.registrar(
                param(req, "nombre"),    param(req, "apellido"),
                param(req, "cedula"),    param(req, "correo"),
                param(req, "password"), param(req, "confPassword"),
                param(req, "telefono"), param(req, "direccion"),
                param(req, "genero"),   param(req, "fecha"),
                param(req, "rol")
            );

            // ✅ FIX: Login automático después del registro — guardar sesión y redirigir al dashboard
            req.getSession(true).setAttribute(SessionUtil.AUTH_USER, u);
            setFlash(req, "¡Bienvenido, " + u.getNombre() + "! Tu cuenta fue creada exitosamente.");
            redirect(req, res, "/dashboard");

        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            req.setAttribute("form", req.getParameterMap());
            render(req, res, "auth/registro");
        }
    }
}
