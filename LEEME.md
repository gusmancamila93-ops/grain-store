# Grain Store — Instrucciones de instalación

## Usuarios de prueba (contraseña para todos: Grain2024$)
| Correo                     | Rol           |
|----------------------------|---------------|
| admin@grainstore.com       | ADMINISTRADOR |
| vendedor@grainstore.com    | VENDEDOR      |
| contador@grainstore.com    | CONTADOR      |

## Paso 1 — Importar base de datos en phpMyAdmin
1. Abre phpMyAdmin
2. Crea una base de datos llamada `grain_store` (utf8mb4_unicode_ci)
3. Selecciónala en el panel izquierdo
4. Pestaña Importar → elige `sql/database.sql` → Ejecutar
5. ⚠️ Solo importa UNA vez. Si ya tienes datos, usa `sql/consultas_utiles.sql`

## Paso 2 — Desplegar en Tomcat
1. Copia `despliegue/grain-store-web.war` a la carpeta `webapps/` de Tomcat
2. Inicia Tomcat
3. Abre: http://localhost:8080/grain-store-web

## Correcciones aplicadas
- ✅ Contraseñas de los 3 usuarios de prueba corregidas
- ✅ Botón Modo Oscuro con ícono luna/sol unificado en todos los paneles
- ✅ database.sql sin errores #1046 / #1007 / #1051
- ✅ Usuarios registrados desde el formulario se guardan correctamente
