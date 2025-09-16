-- ====================================================================
-- FATIX CIALTDA - Sistema de Gestión de Ventas
-- Base de Datos: Productos, Clientes y Compras
-- ====================================================================

-- Crear base de datos
CREATE DATABASE IF NOT EXISTS fatix_cialtda;
USE fatix_cialtda;

-- ====================================================================
-- TABLA: tbl_producto
-- Descripción: Almacena información de productos en la bodega
-- ====================================================================
CREATE TABLE tbl_producto (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    precio DECIMAL(10,2) NOT NULL,
    estado ENUM('activo', 'inactivo') NOT NULL DEFAULT 'activo',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ====================================================================
-- TABLA: tbl_cliente
-- Descripción: Almacena información de clientes
-- ====================================================================
CREATE TABLE tbl_cliente (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    cedula VARCHAR(20) UNIQUE NOT NULL,
    correo VARCHAR(255) UNIQUE NOT NULL,
    estado ENUM('activo', 'inactivo') NOT NULL DEFAULT 'activo',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ====================================================================
-- TABLA: tbl_compra
-- Descripción: Almacena información de compras/ventas realizadas
-- ====================================================================
CREATE TABLE tbl_compra (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    fecha_venta DATE NOT NULL,
    fecha_venta_larga VARCHAR(100) NOT NULL, -- Formato fecha larga
    subtotal DECIMAL(10,2) NOT NULL,
    valor_iva DECIMAL(10,2) NOT NULL,
    total DECIMAL(10,2) NOT NULL,
    estado ENUM('pendiente', 'completada', 'cancelada') NOT NULL DEFAULT 'pendiente',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Llave foránea
    FOREIGN KEY (cliente_id) REFERENCES tbl_cliente(id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ====================================================================
-- TABLA: tbl_compra_detalle
-- Descripción: Detalle de productos en cada compra
-- ====================================================================
CREATE TABLE tbl_compra_detalle (
    id INT AUTO_INCREMENT PRIMARY KEY,
    compra_id INT NOT NULL,
    producto_id INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal_linea DECIMAL(10,2) NOT NULL,
    
    -- Llaves foráneas
    FOREIGN KEY (compra_id) REFERENCES tbl_compra(id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES tbl_producto(id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ====================================================================
-- TABLA: tbl_bodega
-- Descripción: Entidad para registrar manualmente toda la mercancía
-- ====================================================================
CREATE TABLE tbl_bodega (
    id INT AUTO_INCREMENT PRIMARY KEY,
    producto_id INT NOT NULL,
    tipo_movimiento ENUM('entrada', 'salida', 'ajuste') NOT NULL,
    cantidad INT NOT NULL,
    stock_anterior INT NOT NULL,
    stock_nuevo INT NOT NULL,
    motivo VARCHAR(255),
    fecha_movimiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_registro VARCHAR(100),
    
    -- Llave foránea
    FOREIGN KEY (producto_id) REFERENCES tbl_producto(id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ====================================================================
-- ÍNDICES PARA OPTIMIZACIÓN
-- ====================================================================

-- Índices para tbl_cliente
CREATE INDEX idx_cliente_cedula ON tbl_cliente(cedula);
CREATE INDEX idx_cliente_correo ON tbl_cliente(correo);
CREATE INDEX idx_cliente_estado ON tbl_cliente(estado);

-- Índices para tbl_producto
CREATE INDEX idx_producto_nombre ON tbl_producto(nombre);
CREATE INDEX idx_producto_estado ON tbl_producto(estado);

-- Índices para tbl_compra
CREATE INDEX idx_compra_cliente ON tbl_compra(cliente_id);
CREATE INDEX idx_compra_fecha ON tbl_compra(fecha_venta);
CREATE INDEX idx_compra_estado ON tbl_compra(estado);

-- Índices para tbl_compra_detalle
CREATE INDEX idx_detalle_compra ON tbl_compra_detalle(compra_id);
CREATE INDEX idx_detalle_producto ON tbl_compra_detalle(producto_id);

-- Índices para tbl_bodega
CREATE INDEX idx_bodega_producto ON tbl_bodega(producto_id);
CREATE INDEX idx_bodega_fecha ON tbl_bodega(fecha_movimiento);
CREATE INDEX idx_bodega_tipo ON tbl_bodega(tipo_movimiento);

-- ====================================================================
-- TRIGGERS PARA AUTOMATIZACIÓN
-- ====================================================================

-- Trigger para actualizar stock al registrar movimientos de bodega
DELIMITER //
CREATE TRIGGER tr_actualizar_stock_bodega
    AFTER INSERT ON tbl_bodega
    FOR EACH ROW
BEGIN
    UPDATE tbl_producto 
    SET stock = NEW.stock_nuevo 
    WHERE id = NEW.producto_id;
END//
DELIMITER ;

-- Trigger para registrar movimiento de bodega al realizar venta
DELIMITER //
CREATE TRIGGER tr_registrar_venta_bodega
    AFTER INSERT ON tbl_compra_detalle
    FOR EACH ROW
BEGIN
    DECLARE stock_actual INT;
    
    -- Obtener stock actual
    SELECT stock INTO stock_actual 
    FROM tbl_producto 
    WHERE id = NEW.producto_id;
    
    -- Registrar movimiento de salida en bodega
    INSERT INTO tbl_bodega (
        producto_id, 
        tipo_movimiento, 
        cantidad, 
        stock_anterior, 
        stock_nuevo, 
        motivo
    ) VALUES (
        NEW.producto_id,
        'salida',
        NEW.cantidad,
        stock_actual,
        stock_actual - NEW.cantidad,
        CONCAT('Venta ID: ', NEW.compra_id)
    );
END//
DELIMITER ;