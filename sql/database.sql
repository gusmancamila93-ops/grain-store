-- ============================================================
--  GRAIN STORE - Base de datos
--  INSTRUCCIONES: Selecciona la BD grain_store en phpMyAdmin
--  luego importa este archivo desde Importar > Elegir archivo
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS detalle_ventas;
DROP TABLE IF EXISTS abonos;
DROP TABLE IF EXISTS ventas;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS categorias;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS usuarios;
DROP TABLE IF EXISTS roles;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
--  ROLES
-- ============================================================
CREATE TABLE roles (
    id     INT          PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(20)  NOT NULL UNIQUE
    -- Valores válidos: ADMINISTRADOR | VENDEDOR | CONTADOR
);

-- ============================================================
--  USUARIOS  (empleados del sistema)
-- ============================================================
CREATE TABLE usuarios (
    id             INT          PRIMARY KEY AUTO_INCREMENT,
    nombre         VARCHAR(120) NOT NULL,
    apellido       VARCHAR(120) NOT NULL,
    cedula         VARCHAR(20)  NOT NULL UNIQUE,
    correo         VARCHAR(160) NOT NULL UNIQUE,
    password_hash  VARCHAR(255) NOT NULL,
    telefono       VARCHAR(30),
    direccion      VARCHAR(255),
    genero         VARCHAR(20),
    fecha_nac      DATE,
    rol_id         INT          NOT NULL,
    activo         BOOLEAN      NOT NULL DEFAULT TRUE,
    fecha_creacion TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_usuarios_roles FOREIGN KEY (rol_id) REFERENCES roles(id)
);

-- ============================================================
--  CATEGORIAS de productos
-- ============================================================
CREATE TABLE categorias (
    id     INT          PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

-- ============================================================
--  PRODUCTOS
-- ============================================================
CREATE TABLE productos (
    id             INT            PRIMARY KEY AUTO_INCREMENT,
    nombre         VARCHAR(150)   NOT NULL,
    descripcion    TEXT,
    categoria_id   INT            NOT NULL,
    unidad_compra  VARCHAR(30)    NOT NULL DEFAULT 'unidad',
    cantidad       DECIMAL(12,3)  NOT NULL DEFAULT 0,
    precio_arroba  DECIMAL(12,2),
    precio_libra   DECIMAL(12,2),
    precio_kilo    DECIMAL(12,2),
    precio_unidad  DECIMAL(12,2),
    precio_docena  DECIMAL(12,2),
    precio_decena  DECIMAL(12,2),
    precio_bulto   DECIMAL(12,2),
    precio_litro   DECIMAL(12,2),
    precio_paquete DECIMAL(12,2),
    dulces_paquete INT,
    stock_minimo   DECIMAL(12,3)  NOT NULL DEFAULT 0,
    activo         BOOLEAN        NOT NULL DEFAULT TRUE,
    fecha_creacion TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_productos_cat FOREIGN KEY (categoria_id) REFERENCES categorias(id),
    INDEX idx_prod_activo    (activo, cantidad),
    INDEX idx_prod_categoria (categoria_id)
);

-- ============================================================
--  CLIENTES
-- ============================================================
CREATE TABLE clientes (
    id             INT          PRIMARY KEY AUTO_INCREMENT,
    nombre         VARCHAR(160) NOT NULL,
    telefono       VARCHAR(30),
    correo         VARCHAR(160),
    tipo           VARCHAR(20)  NOT NULL DEFAULT 'nuevo',
    -- tipo: nuevo | ocasional | frecuente
    direccion      VARCHAR(255),
    notas          TEXT,
    activo         BOOLEAN      NOT NULL DEFAULT TRUE,
    fecha_registro TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
--  VENTAS
-- ============================================================
CREATE TABLE ventas (
    id             INT           PRIMARY KEY AUTO_INCREMENT,
    cliente_id     INT           NOT NULL,
    vendedor_id    INT,
    tipo_venta     VARCHAR(20)   NOT NULL DEFAULT 'contado',
    -- tipo_venta: contado | credito
    total          DECIMAL(12,2) NOT NULL,
    abono_inicial  DECIMAL(12,2) NOT NULL DEFAULT 0,
    deuda_restante DECIMAL(12,2) NOT NULL DEFAULT 0,
    estado         VARCHAR(20)   NOT NULL DEFAULT 'pagado',
    -- estado: pagado | pendiente | anulado
    fecha_venta    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ventas_cliente  FOREIGN KEY (cliente_id)  REFERENCES clientes(id),
    CONSTRAINT fk_ventas_vendedor FOREIGN KEY (vendedor_id) REFERENCES usuarios(id),
    INDEX idx_ventas_cliente (cliente_id),
    INDEX idx_ventas_fecha   (fecha_venta),
    INDEX idx_ventas_estado  (estado)
);

-- ============================================================
--  DETALLE DE VENTAS
-- ============================================================
CREATE TABLE detalle_ventas (
    id              INT           PRIMARY KEY AUTO_INCREMENT,
    venta_id        INT           NOT NULL,
    producto_id     INT           NOT NULL,
    presentacion    VARCHAR(30)   NOT NULL DEFAULT 'unidad',
    cantidad        DECIMAL(12,3) NOT NULL,
    precio_unitario DECIMAL(12,2) NOT NULL,
    subtotal        DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_dv_venta    FOREIGN KEY (venta_id)    REFERENCES ventas(id),
    CONSTRAINT fk_dv_producto FOREIGN KEY (producto_id) REFERENCES productos(id)
);

-- ============================================================
--  ABONOS  (pagos parciales de ventas a crédito)
-- ============================================================
CREATE TABLE abonos (
    id             INT           PRIMARY KEY AUTO_INCREMENT,
    venta_id       INT           NOT NULL,
    monto          DECIMAL(12,2) NOT NULL,
    fecha_abono    DATE          NOT NULL,
    registrado_por INT,
    CONSTRAINT fk_abonos_venta FOREIGN KEY (venta_id)        REFERENCES ventas(id),
    CONSTRAINT fk_abonos_user  FOREIGN KEY (registrado_por)  REFERENCES usuarios(id)
);

-- ============================================================
--  DATOS INICIALES
-- ============================================================

-- Roles del sistema
INSERT INTO roles (nombre) VALUES
    ('ADMINISTRADOR'),
    ('VENDEDOR'),
    ('CONTADOR');

-- --------------------------------------------------------
--  Usuarios de prueba
--  Contraseña para TODOS: Grain2024$
--  (Hash BCrypt generado con jbcrypt, factor 10)
-- --------------------------------------------------------
INSERT INTO usuarios
    (nombre, apellido, cedula, correo, password_hash, telefono, rol_id, activo)
VALUES
(
    'Administrador', 'Principal', '00000001', 'admin@grainstore.com',
    '$2a$10$tsFhToYSLr4ZMqnsTf.JxO0eP4oXWv1WO2TlsEsH.B/F6pBLpP74m',
    '300-000-0001', 1, TRUE
),
(
    'Carlos', 'Rodriguez', '12345678', 'vendedor@grainstore.com',
    '$2a$10$UaxqLjM5jNNbbEJOh5j1ZOCNWCv7hzaM3HIHADlu6tvNom4BJgEpG',
    '310-111-2222', 2, TRUE
),
(
    'Maria', 'Lopez', '87654321', 'contador@grainstore.com',
    '$2a$10$caEqCyhD6JMrC83..fhEgO5RzxpKIZ8tA97KwMH4FEg4PuZUk3x3u',
    '320-333-4444', 3, TRUE
);

-- Categorías de productos
INSERT INTO categorias (nombre) VALUES
    ('Arroz'),
    ('Frijol'),
    ('Maíz'),
    ('Lenteja'),
    ('Garbanzo'),
    ('Trigo'),
    ('Quinoa'),
    ('Avena'),
    ('Soya'),
    ('Limpiador / Jabón'),
    ('Jugo / Bebida'),
    ('Dulcería'),
    ('Otro');

-- Productos de ejemplo
INSERT INTO productos
    (nombre, descripcion, categoria_id, unidad_compra, cantidad,
     precio_libra, precio_arroba, precio_kilo, stock_minimo, activo)
VALUES
('Arroz Diana',       'Arroz de mesa blanco premium',      1, 'arroba', 20, 2500.00, 55000.00, 5500.00, 10, TRUE),
('Frijol Bola Roja',  'Frijol rojo colombiano selecto',    2, 'arroba', 15, 3200.00, 70000.00, 7000.00,  8, TRUE),
('Maíz Amarillo',     'Maíz trillado para arepas',         3, 'arroba', 30, 1800.00, 40000.00, 4000.00, 15, TRUE),
('Lenteja Verde',     'Lenteja importada calidad extra',   4, 'kilo',   25,    NULL,      NULL, 6500.00,  5, TRUE),
('Garbanzo Importado','Garbanzo grande calibrado',         5, 'kilo',   12,    NULL,      NULL, 8000.00,  5, TRUE),
('Avena en Hojuelas', 'Avena tradicional desayuno',        8, 'kilo',   18,    NULL,      NULL, 5500.00,  8, TRUE);

-- Clientes de ejemplo
INSERT INTO clientes
    (nombre, telefono, correo, tipo, direccion, notas, activo)
VALUES
('Carlos Ruiz',   '300 123 4567', 'carlos@mail.com', 'frecuente', 'Cra 5 #12-34', 'Cliente mayorista',       TRUE),
('Laura Gómez',   '310 987 6543', 'laura@mail.com',  'frecuente', '',             '',                        TRUE),
('Pedro Díaz',    '320 555 1234', '',                'ocasional', '',             '',                        TRUE),
('Ana Mora',      '',             'ana@mail.com',    'nuevo',     '',             'Primera compra reciente',  TRUE),
('Miguel Torres', '315 444 7890', '',                'ocasional', '',             '',                        FALSE),
('Sofía Castro',  '305 222 3344', 'sofia@mail.com',  'frecuente', '',             '',                        TRUE);

-- ============================================================
--  FIN DEL SCRIPT
--  Usuarios de acceso:
--    admin@grainstore.com    / Grain2024$  (ADMINISTRADOR)
--    vendedor@grainstore.com / Grain2024$  (VENDEDOR)
--    contador@grainstore.com / Grain2024$  (CONTADOR)
--
--  ⚠️  IMPORTANTE: No re-importes este SQL si ya tienes usuarios registrados.
--  Hacerlo borrará todos los usuarios nuevos (DROP TABLE al inicio del script).
--  Para ver usuarios registrados usa: SELECT * FROM usuarios;
-- ============================================================
