package com.grainstore.service;

import com.grainstore.dao.UsuarioDao;
import com.grainstore.model.RolTipo;
import com.grainstore.model.Usuario;
import com.grainstore.util.PasswordUtil;

import java.time.LocalDate;
import java.time.Period;
import java.util.Optional;

public class AuthService {
    private final UsuarioDao usuarioDao = new UsuarioDao();

    public Usuario login(String correo, String password, String rolRequerido) {
        if (correo == null || correo.isBlank() || password == null || password.isBlank())
            throw new IllegalArgumentException("Debes ingresar correo y contraseña");
        if (rolRequerido == null || rolRequerido.isBlank())
            throw new IllegalArgumentException("Debes seleccionar un rol");

        Usuario u = usuarioDao.findByCorreo(correo.trim())
            .orElseThrow(() -> new IllegalArgumentException("Credenciales inválidas"));

        if (!u.isActivo())
            throw new IllegalArgumentException("Tu cuenta está desactivada. Contacta al administrador.");

        if (!PasswordUtil.matches(password, u.getPasswordHash()))
            throw new IllegalArgumentException("Credenciales inválidas");

        // Verificar que el rol seleccionado coincide con el rol real
        if (!u.getRol().getCodigo().equalsIgnoreCase(rolRequerido))
            throw new IllegalArgumentException("El rol seleccionado no coincide con tu cuenta");

        return u;
    }

    public Usuario registrar(String nombre, String apellido, String cedula, String correo,
                             String password, String confPassword, String telefono,
                             String direccion, String genero, String fechaNacStr, String rolStr) {
        // Validaciones
        if (nombre == null || nombre.isBlank())     throw new IllegalArgumentException("El nombre es obligatorio");
        if (apellido == null || apellido.isBlank())  throw new IllegalArgumentException("El apellido es obligatorio");
        if (cedula == null || cedula.isBlank())      throw new IllegalArgumentException("La cédula es obligatoria");
        if (correo == null || correo.isBlank())      throw new IllegalArgumentException("El correo es obligatorio");
        if (telefono == null || telefono.isBlank())  throw new IllegalArgumentException("El teléfono es obligatorio");
        if (direccion == null || direccion.isBlank()) throw new IllegalArgumentException("La dirección es obligatoria");
        if (password == null || password.length() < 8)
            throw new IllegalArgumentException("La contraseña debe tener al menos 8 caracteres");
        if (!password.equals(confPassword))
            throw new IllegalArgumentException("Las contraseñas no coinciden");

        // Validar edad mínima 18 años
        if (fechaNacStr != null && !fechaNacStr.isBlank()) {
            try {
                LocalDate fn = LocalDate.parse(fechaNacStr);
                if (Period.between(fn, LocalDate.now()).getYears() < 18)
                    throw new IllegalArgumentException("Debes ser mayor de 18 años para registrarte");
            } catch (java.time.format.DateTimeParseException e) {
                throw new IllegalArgumentException("Formato de fecha inválido. Usa el selector de fecha.");
            }
        }

        // Verificar duplicados
        if (usuarioDao.findByCorreo(correo.trim()).isPresent())
            throw new IllegalArgumentException("El correo ya está registrado");
        if (usuarioDao.findByCedula(cedula.trim()).isPresent())
            throw new IllegalArgumentException("La cédula ya está registrada");

        Usuario u = new Usuario();
        u.setNombre(nombre.trim());
        u.setApellido(apellido.trim());
        u.setCedula(cedula.trim());
        u.setCorreo(correo.trim().toLowerCase());
        u.setPasswordHash(PasswordUtil.hash(password));
        u.setTelefono(telefono.trim());
        u.setDireccion(direccion.trim());
        u.setGenero(genero);
        if (fechaNacStr != null && !fechaNacStr.isBlank()) {
            try { u.setFechaNac(LocalDate.parse(fechaNacStr)); }
            catch (java.time.format.DateTimeParseException ignored) {}
        }
        // Determinar rol — si no viene o es inválido, VENDEDOR por defecto
        RolTipo rolTipo = RolTipo.VENDEDOR;
        if (rolStr != null && !rolStr.isBlank()) {
            try { rolTipo = RolTipo.valueOf(rolStr.toUpperCase()); }
            catch (IllegalArgumentException ignored) {}
        }
        u.setRol(usuarioDao.findRolByNombre(rolTipo));
        u.setActivo(true);
        usuarioDao.create(u);
        return u;
    }
}
