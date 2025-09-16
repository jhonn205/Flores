-- ====================================================================
-- FATIX CIALTDA - Datos de Ejemplo
-- Inserción de datos de muestra para el sistema de ventas
-- ====================================================================

USE fatix_cialtda;

-- ====================================================================
-- INSERTAR PRODUCTOS DE EJEMPLO
-- ====================================================================
INSERT INTO tbl_producto (nombre, stock, precio, estado) VALUES
('Laptop HP Pavilion 15', 25, 2500000.00, 'activo'),
('Mouse Inalámbrico Logitech', 150, 65000.00, 'activo'),
('Teclado Mecánico Gaming', 75, 180000.00, 'activo'),
('Monitor Samsung 24"', 40, 850000.00, 'activo'),
('Disco Duro SSD 500GB', 60, 320000.00, 'activo'),
('Memoria RAM 8GB DDR4', 200, 280000.00, 'activo'),
('Auriculares Sony WH-1000XM4', 30, 420000.00, 'activo'),
('Cámara Web Logitech C920', 45, 180000.00, 'activo'),
('Cable HDMI 2.0', 100, 35000.00, 'activo'),
('Adaptador USB-C Hub', 80, 95000.00, 'activo');

-- ====================================================================
-- INSERTAR CLIENTES DE EJEMPLO
-- ====================================================================
INSERT INTO tbl_cliente (nombres, apellidos, cedula, correo, estado) VALUES
('Juan Carlos', 'Pérez González', '1234567890', 'juan.perez@email.com', 'activo'),
('María Elena', 'Rodríguez López', '2345678901', 'maria.rodriguez@email.com', 'activo'),
('Carlos Alberto', 'Martínez Silva', '3456789012', 'carlos.martinez@email.com', 'activo'),
('Ana Patricia', 'García Hernández', '4567890123', 'ana.garcia@email.com', 'activo'),
('Luis Fernando', 'Sánchez Vargas', '5678901234', 'luis.sanchez@email.com', 'activo'),
('Laura Cristina', 'Torres Morales', '6789012345', 'laura.torres@email.com', 'activo'),
('Diego Alejandro', 'Ramírez Castro', '7890123456', 'diego.ramirez@email.com', 'activo'),
('Sandra Milena', 'Jiménez Ruiz', '8901234567', 'sandra.jimenez@email.com', 'activo');

-- ====================================================================
-- INSERTAR MOVIMIENTOS INICIALES DE BODEGA
-- ====================================================================
INSERT INTO tbl_bodega (producto_id, tipo_movimiento, cantidad, stock_anterior, stock_nuevo, motivo, usuario_registro) VALUES
(1, 'entrada', 25, 0, 25, 'Inventario inicial', 'admin'),
(2, 'entrada', 150, 0, 150, 'Inventario inicial', 'admin'),
(3, 'entrada', 75, 0, 75, 'Inventario inicial', 'admin'),
(4, 'entrada', 40, 0, 40, 'Inventario inicial', 'admin'),
(5, 'entrada', 60, 0, 60, 'Inventario inicial', 'admin'),
(6, 'entrada', 200, 0, 200, 'Inventario inicial', 'admin'),
(7, 'entrada', 30, 0, 30, 'Inventario inicial', 'admin'),
(8, 'entrada', 45, 0, 45, 'Inventario inicial', 'admin'),
(9, 'entrada', 100, 0, 100, 'Inventario inicial', 'admin'),
(10, 'entrada', 80, 0, 80, 'Inventario inicial', 'admin');

-- ====================================================================
-- FUNCIÓN PARA FORMATO DE FECHA LARGA
-- ====================================================================
DELIMITER //
CREATE FUNCTION fecha_larga(fecha DATE) 
RETURNS VARCHAR(100)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE resultado VARCHAR(100);
    DECLARE dia_semana VARCHAR(20);
    DECLARE mes_nombre VARCHAR(20);
    DECLARE dia INT;
    DECLARE año INT;
    
    SET dia = DAY(fecha);
    SET año = YEAR(fecha);
    
    -- Obtener día de la semana en español
    CASE DAYOFWEEK(fecha)
        WHEN 1 THEN SET dia_semana = 'Domingo';
        WHEN 2 THEN SET dia_semana = 'Lunes';
        WHEN 3 THEN SET dia_semana = 'Martes';
        WHEN 4 THEN SET dia_semana = 'Miércoles';
        WHEN 5 THEN SET dia_semana = 'Jueves';
        WHEN 6 THEN SET dia_semana = 'Viernes';
        WHEN 7 THEN SET dia_semana = 'Sábado';
    END CASE;
    
    -- Obtener mes en español
    CASE MONTH(fecha)
        WHEN 1 THEN SET mes_nombre = 'Enero';
        WHEN 2 THEN SET mes_nombre = 'Febrero';
        WHEN 3 THEN SET mes_nombre = 'Marzo';
        WHEN 4 THEN SET mes_nombre = 'Abril';
        WHEN 5 THEN SET mes_nombre = 'Mayo';
        WHEN 6 THEN SET mes_nombre = 'Junio';
        WHEN 7 THEN SET mes_nombre = 'Julio';
        WHEN 8 THEN SET mes_nombre = 'Agosto';
        WHEN 9 THEN SET mes_nombre = 'Septiembre';
        WHEN 10 THEN SET mes_nombre = 'Octubre';
        WHEN 11 THEN SET mes_nombre = 'Noviembre';
        WHEN 12 THEN SET mes_nombre = 'Diciembre';
    END CASE;
    
    SET resultado = CONCAT(dia_semana, ', ', dia, ' de ', mes_nombre, ' de ', año);
    RETURN resultado;
END//
DELIMITER ;

-- ====================================================================
-- INSERTAR COMPRAS DE EJEMPLO
-- ====================================================================

-- Compra 1: Juan Carlos Pérez - Laptop y accesorios
INSERT INTO tbl_compra (cliente_id, fecha_venta, fecha_venta_larga, subtotal, valor_iva, total, estado) VALUES
(1, '2024-01-15', fecha_larga('2024-01-15'), 2865000.00, 544350.00, 3409350.00, 'completada');

INSERT INTO tbl_compra_detalle (compra_id, producto_id, cantidad, precio_unitario, subtotal_linea) VALUES
(1, 1, 1, 2500000.00, 2500000.00), -- Laptop
(1, 2, 1, 65000.00, 65000.00),     -- Mouse
(1, 4, 1, 850000.00, 850000.00);   -- Monitor - Error: debería ser (1, 4, 1, 850000.00, 850000.00) pero el subtotal no cuadra

-- Corregir la compra 1
DELETE FROM tbl_compra_detalle WHERE compra_id = 1;
DELETE FROM tbl_compra WHERE id = 1;

INSERT INTO tbl_compra (cliente_id, fecha_venta, fecha_venta_larga, subtotal, valor_iva, total, estado) VALUES
(1, '2024-01-15', fecha_larga('2024-01-15'), 2565000.00, 487350.00, 3052350.00, 'completada');

INSERT INTO tbl_compra_detalle (compra_id, producto_id, cantidad, precio_unitario, subtotal_linea) VALUES
(1, 1, 1, 2500000.00, 2500000.00), -- Laptop
(1, 2, 1, 65000.00, 65000.00);     -- Mouse

-- Compra 2: María Elena Rodríguez - Setup gaming
INSERT INTO tbl_compra (cliente_id, fecha_venta, fecha_venta_larga, subtotal, valor_iva, total, estado) VALUES
(2, '2024-01-20', fecha_larga('2024-01-20'), 1110000.00, 210900.00, 1320900.00, 'completada');

INSERT INTO tbl_compra_detalle (compra_id, producto_id, cantidad, precio_unitario, subtotal_linea) VALUES
(2, 3, 1, 180000.00, 180000.00),   -- Teclado Gaming
(2, 4, 1, 850000.00, 850000.00),   -- Monitor
(2, 9, 2, 35000.00, 70000.00),     -- Cables HDMI
(2, 10, 1, 95000.00, 95000.00);    -- USB-C Hub

-- Compra 3: Carlos Alberto Martínez - Upgrade de PC
INSERT INTO tbl_compra (cliente_id, fecha_venta, fecha_venta_larga, subtotal, valor_iva, total, estado) VALUES
(3, '2024-02-05', fecha_larga('2024-02-05'), 880000.00, 167200.00, 1047200.00, 'completada');

INSERT INTO tbl_compra_detalle (compra_id, producto_id, cantidad, precio_unitario, subtotal_linea) VALUES
(3, 5, 1, 320000.00, 320000.00),   -- SSD
(3, 6, 2, 280000.00, 560000.00);   -- RAM (2 unidades)

-- ====================================================================
-- CONSULTAS DE VERIFICACIÓN
-- ====================================================================

-- Ver resumen de productos
SELECT 
    p.id,
    p.nombre,
    p.stock,
    p.precio,
    p.estado
FROM tbl_producto p
ORDER BY p.nombre;

-- Ver resumen de clientes
SELECT 
    c.id,
    CONCAT(c.nombres, ' ', c.apellidos) as nombre_completo,
    c.cedula,
    c.correo,
    c.estado
FROM tbl_cliente c
ORDER BY c.apellidos, c.nombres;

-- Ver resumen de compras
SELECT 
    co.id,
    CONCAT(cl.nombres, ' ', cl.apellidos) as cliente,
    co.fecha_venta_larga,
    co.subtotal,
    co.valor_iva,
    co.total,
    co.estado
FROM tbl_compra co
JOIN tbl_cliente cl ON co.cliente_id = cl.id
ORDER BY co.fecha_venta DESC;

-- Ver detalle de compras con productos
SELECT 
    co.id as compra_id,
    CONCAT(cl.nombres, ' ', cl.apellidos) as cliente,
    p.nombre as producto,
    cd.cantidad,
    cd.precio_unitario,
    cd.subtotal_linea,
    co.fecha_venta_larga
FROM tbl_compra co
JOIN tbl_cliente cl ON co.cliente_id = cl.id
JOIN tbl_compra_detalle cd ON co.id = cd.compra_id
JOIN tbl_producto p ON cd.producto_id = p.id
ORDER BY co.id, cd.id;

-- Ver movimientos de bodega
SELECT 
    b.id,
    p.nombre as producto,
    b.tipo_movimiento,
    b.cantidad,
    b.stock_anterior,
    b.stock_nuevo,
    b.motivo,
    b.fecha_movimiento
FROM tbl_bodega b
JOIN tbl_producto p ON b.producto_id = p.id
ORDER BY b.fecha_movimiento DESC;