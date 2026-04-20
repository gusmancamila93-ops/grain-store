-- ============================================================
--  GRAIN STORE - Scripts de Consulta (NO borra datos)
--  Usa estos scripts en phpMyAdmin > pestaña SQL
--  para consultar usuarios sin perder datos
-- ============================================================

USE grain_store;

-- Ver TODOS los usuarios registrados con su rol
SELECT
    u.id,
    u.nombre,
    u.apellido,
    u.cedula,
    u.correo,
    r.nombre   AS rol,
    u.activo,
    u.fecha_creacion
FROM usuarios u
JOIN roles r ON r.id = u.rol_id
ORDER BY u.fecha_creacion DESC;


-- Actualizar la contraseña de un usuario manualmente
-- (Reemplaza el hash con uno generado por la app o usa el de abajo)
-- Contraseña "Grain2024$":
-- UPDATE usuarios
-- SET password_hash = '$2a$10$tsFhToYSLr4ZMqnsTf.JxO0eP4oXWv1WO2TlsEsH.B/F6pBLpP74m'
-- WHERE correo = 'vendedor@grainstore.com';


-- Activar/desactivar un usuario
-- UPDATE usuarios SET activo = TRUE  WHERE correo = 'vendedor@grainstore.com';
-- UPDATE usuarios SET activo = FALSE WHERE correo = 'vendedor@grainstore.com';


-- Borrar UN usuario específico (por correo)
-- DELETE FROM usuarios WHERE correo = 'correo@ejemplo.com';


-- Ver roles disponibles
SELECT * FROM roles;
