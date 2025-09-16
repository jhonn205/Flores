# FATIX CIALTDA - Sistema de Gestión de Ventas

## Descripción del Sistema

Este sistema de base de datos está diseñado para gestionar las ventas de productos y clientes de la empresa FATIX CIALTDA. Incluye funcionalidades para el registro de productos, clientes, compras y control de inventario en bodega.

## Estructura de la Base de Datos

### Tablas Principales

#### 1. `tbl_producto`
Almacena la información de los productos disponibles para la venta.

**Campos:**
- `id` (INT, AUTO_INCREMENT, PRIMARY KEY): Identificador único del producto
- `nombre` (VARCHAR(255), NOT NULL): Nombre del producto
- `stock` (INT, NOT NULL, DEFAULT 0): Cantidad disponible en inventario
- `precio` (DECIMAL(10,2), NOT NULL): Precio unitario del producto
- `estado` (ENUM('activo', 'inactivo'), DEFAULT 'activo'): Estado del producto
- `fecha_registro` (TIMESTAMP): Fecha de registro del producto
- `fecha_actualizacion` (TIMESTAMP): Fecha de última actualización

#### 2. `tbl_cliente`
Almacena la información de los clientes registrados en el sistema.

**Campos:**
- `id` (INT, AUTO_INCREMENT, PRIMARY KEY): Identificador único del cliente
- `nombres` (VARCHAR(100), NOT NULL): Nombres del cliente
- `apellidos` (VARCHAR(100), NOT NULL): Apellidos del cliente
- `cedula` (VARCHAR(20), UNIQUE, NOT NULL): Número de cédula del cliente
- `correo` (VARCHAR(255), UNIQUE, NOT NULL): Correo electrónico del cliente
- `estado` (ENUM('activo', 'inactivo'), DEFAULT 'activo'): Estado del cliente
- `fecha_registro` (TIMESTAMP): Fecha de registro del cliente
- `fecha_actualizacion` (TIMESTAMP): Fecha de última actualización

#### 3. `tbl_compra`
Almacena la información general de las compras/ventas realizadas.

**Campos:**
- `id` (INT, AUTO_INCREMENT, PRIMARY KEY): Identificador único de la compra
- `cliente_id` (INT, NOT NULL): Referencia al cliente que realiza la compra
- `fecha_venta` (DATE, NOT NULL): Fecha de la venta
- `fecha_venta_larga` (VARCHAR(100), NOT NULL): Fecha en formato largo
- `subtotal` (DECIMAL(10,2), NOT NULL): Subtotal antes de impuestos
- `valor_iva` (DECIMAL(10,2), NOT NULL): Valor del IVA aplicado
- `total` (DECIMAL(10,2), NOT NULL): Total de la compra
- `estado` (ENUM('pendiente', 'completada', 'cancelada'), DEFAULT 'pendiente'): Estado de la compra
- `fecha_registro` (TIMESTAMP): Fecha de registro de la compra

**Relaciones:**
- `cliente_id` → `tbl_cliente.id` (FOREIGN KEY)

#### 4. `tbl_compra_detalle`
Almacena el detalle de los productos incluidos en cada compra.

**Campos:**
- `id` (INT, AUTO_INCREMENT, PRIMARY KEY): Identificador único del detalle
- `compra_id` (INT, NOT NULL): Referencia a la compra
- `producto_id` (INT, NOT NULL): Referencia al producto
- `cantidad` (INT, NOT NULL): Cantidad del producto vendido
- `precio_unitario` (DECIMAL(10,2), NOT NULL): Precio unitario al momento de la venta
- `subtotal_linea` (DECIMAL(10,2), NOT NULL): Subtotal de la línea (cantidad × precio_unitario)

**Relaciones:**
- `compra_id` → `tbl_compra.id` (FOREIGN KEY)
- `producto_id` → `tbl_producto.id` (FOREIGN KEY)

#### 5. `tbl_bodega`
Entidad para registrar manualmente todos los movimientos de mercancía en la bodega.

**Campos:**
- `id` (INT, AUTO_INCREMENT, PRIMARY KEY): Identificador único del movimiento
- `producto_id` (INT, NOT NULL): Referencia al producto
- `tipo_movimiento` (ENUM('entrada', 'salida', 'ajuste'), NOT NULL): Tipo de movimiento
- `cantidad` (INT, NOT NULL): Cantidad del movimiento
- `stock_anterior` (INT, NOT NULL): Stock antes del movimiento
- `stock_nuevo` (INT, NOT NULL): Stock después del movimiento
- `motivo` (VARCHAR(255)): Motivo del movimiento
- `fecha_movimiento` (TIMESTAMP): Fecha del movimiento
- `usuario_registro` (VARCHAR(100)): Usuario que registra el movimiento

**Relaciones:**
- `producto_id` → `tbl_producto.id` (FOREIGN KEY)

## Funcionalidades Implementadas

### 1. Automatización con Triggers

#### `tr_actualizar_stock_bodega`
- **Propósito:** Actualiza automáticamente el stock del producto cuando se registra un movimiento en la bodega
- **Evento:** AFTER INSERT en `tbl_bodega`

#### `tr_registrar_venta_bodega`
- **Propósito:** Registra automáticamente un movimiento de salida en la bodega cuando se registra una venta
- **Evento:** AFTER INSERT en `tbl_compra_detalle`

### 2. Función de Fecha Larga

#### `fecha_larga(fecha)`
- **Propósito:** Convierte una fecha en formato estándar a formato largo en español
- **Ejemplo:** '2024-01-15' → 'Lunes, 15 de Enero de 2024'

### 3. Índices para Optimización

Se han creado índices en campos frecuentemente consultados para mejorar el rendimiento:
- Cédula y correo de clientes
- Nombres de productos
- Fechas de compras y movimientos de bodega
- Estados de las entidades

## Instalación y Uso

### 1. Crear la Base de Datos
```sql
-- Ejecutar el archivo principal del esquema
source fatix_cialtda_schema.sql;
```

### 2. Cargar Datos de Ejemplo
```sql
-- Ejecutar el archivo de datos de muestra
source fatix_cialtda_sample_data.sql;
```

### 3. Consultas Básicas de Verificación

#### Listar todos los productos:
```sql
SELECT id, nombre, stock, precio, estado FROM tbl_producto;
```

#### Listar todos los clientes:
```sql
SELECT id, CONCAT(nombres, ' ', apellidos) as nombre_completo, cedula, correo 
FROM tbl_cliente WHERE estado = 'activo';
```

#### Ver compras realizadas:
```sql
SELECT co.id, CONCAT(cl.nombres, ' ', cl.apellidos) as cliente, 
       co.fecha_venta_larga, co.total
FROM tbl_compra co
JOIN tbl_cliente cl ON co.cliente_id = cl.id
ORDER BY co.fecha_venta DESC;
```

#### Ver movimientos de bodega:
```sql
SELECT b.fecha_movimiento, p.nombre, b.tipo_movimiento, 
       b.cantidad, b.stock_nuevo, b.motivo
FROM tbl_bodega b
JOIN tbl_producto p ON b.producto_id = p.id
ORDER BY b.fecha_movimiento DESC;
```

## Características del Sistema

1. **Control de Inventario:** Registro automático de movimientos de stock
2. **Formato de Fecha Larga:** Fechas en formato legible en español
3. **Integridad Referencial:** Relaciones consistentes entre tablas
4. **Auditoría:** Timestamps automáticos para registro y actualización
5. **Flexibilidad:** Estados para manejo de entidades activas/inactivas
6. **Escalabilidad:** Estructura preparada para crecimiento futuro

## Notas Importantes

- El IVA se calcula y almacena por separado para facilitar reportes fiscales
- Los precios se almacenan en el detalle de compra para mantener histórico
- Los movimientos de bodega son automáticos pero también permiten registro manual
- La estructura permite múltiples productos por compra
- Se mantiene trazabilidad completa de inventario y ventas