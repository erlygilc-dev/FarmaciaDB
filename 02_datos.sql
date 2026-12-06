/* 
   Archivo: 02_datos.sql
   Proyecto Final: Sistema de Gestión de Farmacia (FarmaciaDB)
   Propósito: Poblar las tablas en orden (padres primero, hijos después) con
              al menos 10 filas por tabla, incluir pruebas de restricciones
              y registrar una venta completa dentro de una transacción.
  */

USE FarmaciaDB;
GO

-- 1) Categorias (10 filas)
INSERT INTO Categorias (Nombre) VALUES
    (N'Analgésicos'),
    (N'Antibióticos'),
    (N'Antihipertensivos'),
    (N'Antidiabéticos'),
    (N'Vitaminas y Suplementos'),
    (N'Gastrointestinales'),
    (N'Antialérgicos'),
    (N'Dermatológicos'),
    (N'Respiratorios'),
    (N'Cuidado Personal');
GO

-- 2) Clientes (10 filas; dejamos un cliente sin facturas para consultas LEFT JOIN)
INSERT INTO Clientes (Nombre, Email, Telefono, Fecha_Registro) VALUES
    (N'Ana Pérez',        N'ana.perez@correo.com',     N'809-555-0101', '2026-01-10'),
    (N'Luis Gómez',       N'luis.gomez@correo.com',    N'829-555-0102', '2026-01-15'),
    (N'María Reyes',      N'maria.reyes@correo.com',   N'849-555-0103', '2026-01-20'),
    (N'José Peña',        N'jose.pena@correo.com',     NULL,           '2026-01-25'),
    (N'Carmen Taveras',   N'carmen.taveras@correo.com',N'809-555-0105', '2026-02-01'),
    (N'Pedro Almonte',    N'pedro.almonte@correo.com', N'829-555-0106', '2026-02-05'),
    (N'Sofía Mercedes',   N'sofia.mercedes@correo.com',N'809-555-0107', '2026-02-10'),
    (N'Carlos Núñez',     N'carlos.nunez@correo.com',  NULL,           '2026-02-14'),
    (N'Laura Castillo',   N'laura.castillo@correo.com',N'849-555-0109', '2026-02-18'),
    (N'Miguel Santana',   N'miguel.santana@correo.com',N'809-555-0110', '2026-02-22');
GO

-- 3) Medicamentos (12 filas; dejamos uno sin ventas y uno con stock bajo para consultas)
INSERT INTO Medicamentos (Nombre, Precio, Stock, RequiereReceta, ID_Categoria) VALUES
    (N'Acetaminofén 500 mg (Caja 20)',   180.00, 45, 0, 1),
    (N'Ibuprofeno 400 mg (Caja 20)',     240.00, 30, 0, 1),
    (N'Amoxicilina 500 mg (Caja 12)',    520.00, 18, 1, 2),
    (N'Losartán 50 mg (Caja 30)',        690.00, 25, 1, 3),
    (N'Metformina 850 mg (Caja 30)',     410.00, 22, 1, 4),
    (N'Vitamina D3 + Zinc (Frasco)',      850.00, 14, 0, 5),
    (N'Omeprazol 20 mg (Caja 14)',       295.00,  4, 0, 6),
    (N'Loratadina 10 mg (Caja 10)',      195.00, 35, 0, 7),
    (N'Crema Hidrocortisona 1% 30g',     360.00,  3, 0, 8),
    (N'Inhalador Salbutamol 100 mcg',    780.00, 10, 1, 9),
    (N'Gel Antibacterial 500 ml',        320.00, 40, 0, 10),
    (N'Azitromicina 500 mg (Caja 3)',    640.00, 12, 1, 2); -- Sin ventas iniciales
GO

-- 4) Facturas (10 filas)
INSERT INTO Facturas (Fecha, ID_Cliente) VALUES
    ('2026-03-01 09:15:00', 1),
    ('2026-03-02 11:30:00', 2),
    ('2026-03-03 16:05:00', 1),
    ('2026-03-04 10:20:00', 3),
    ('2026-03-05 14:45:00', 5),
    ('2026-03-06 17:10:00', 6),
    ('2026-03-07 08:50:00', 7),
    ('2026-03-08 13:25:00', 9),
    ('2026-03-09 18:00:00', 10),
    ('2026-03-10 15:40:00', 2);
GO

-- 5) DetalleFacturas (14 filas)
INSERT INTO DetalleFacturas (ID_Factura, ID_Medicamento, Cantidad, PrecioUnitario) VALUES
    (1,  1, 2, 180.00),
    (1,  6, 1, 850.00),
    (2,  3, 1, 520.00),
    (2,  7, 1, 295.00),
    (3,  4, 2, 690.00),
    (4,  5, 1, 410.00),
    (4,  8, 2, 195.00),
    (5,  2, 3, 240.00),
    (6,  9, 1, 360.00),
    (7, 10, 1, 780.00),
    (7, 11, 2, 320.00),
    (8,  1, 1, 180.00),
    (9,  4, 1, 690.00),
    (10, 6, 2, 850.00);
GO

-- Venta completa en transacción usando SCOPE_IDENTITY() (11va factura)
BEGIN TRAN;
    INSERT INTO Facturas (ID_Cliente) VALUES (3);
    DECLARE @NuevaFactura INT = SCOPE_IDENTITY();

    INSERT INTO DetalleFacturas (ID_Factura, ID_Medicamento, Cantidad, PrecioUnitario)
    VALUES
        (@NuevaFactura, 1, 1, 180.00),
        (@NuevaFactura, 8, 1, 195.00);
COMMIT;
GO

-- Comprobación de filas cargadas
SELECT
    (SELECT COUNT(*) FROM Categorias)      AS Categorias,
    (SELECT COUNT(*) FROM Clientes)        AS Clientes,
    (SELECT COUNT(*) FROM Medicamentos)    AS Medicamentos,
    (SELECT COUNT(*) FROM Facturas)        AS Facturas,
    (SELECT COUNT(*) FROM DetalleFacturas) AS DetalleFacturas;
GO