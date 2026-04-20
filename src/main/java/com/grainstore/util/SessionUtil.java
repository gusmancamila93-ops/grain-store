package com.grainstore.util;

import com.grainstore.model.RolTipo;
import com.grainstore.model.Usuario;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

public final class SessionUtil {
    public static final String AUTH_USER = "authUser";
    public static final String FLASH     = "flash";

    private SessionUtil() {}

    public static Usuario getUsuarioLogueado(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return s == null ? null : (Usuario) s.getAttribute(AUTH_USER);
    }

    public static boolean tieneRol(HttpServletRequest req, RolTipo... roles) {
        Usuario u = getUsuarioLogueado(req);
        if (u == null || u.getRol() == null) return false;
        for (RolTipo r : roles) {
            if (u.getRol().getNombre() == r) return true;
        }
        return false;
    }

    public static void setFlash(HttpServletRequest req, String msg) {
        req.getSession(true).setAttribute(FLASH, msg);
    }

    public static String consumeFlash(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null) return null;
        String msg = (String) s.getAttribute(FLASH);
        s.removeAttribute(FLASH);
        return msg;
    }
}
