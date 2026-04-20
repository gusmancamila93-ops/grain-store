package com.grainstore.controller;

import com.grainstore.model.RolTipo;
import com.grainstore.util.SessionUtil;
import com.grainstore.util.ViewUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

public abstract class BaseServlet extends HttpServlet {

    protected void render(HttpServletRequest req, HttpServletResponse res, String view)
            throws ServletException, IOException {
        ViewUtil.render(req, res, view);
    }

    protected void redirect(HttpServletRequest req, HttpServletResponse res, String path)
            throws IOException {
        ViewUtil.redirect(req, res, path);
    }

    protected void setFlash(HttpServletRequest req, String msg) {
        SessionUtil.setFlash(req, msg);
    }

    protected String consumeFlash(HttpServletRequest req) {
        return SessionUtil.consumeFlash(req);
    }

    protected boolean hasRole(HttpServletRequest req, RolTipo... roles) {
        return SessionUtil.tieneRol(req, roles);
    }

    protected String param(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v != null ? v.trim() : "";
    }

    protected int paramInt(HttpServletRequest req, String name, int def) {
        try { return Integer.parseInt(param(req, name)); }
        catch (NumberFormatException e) { return def; }
    }
}
