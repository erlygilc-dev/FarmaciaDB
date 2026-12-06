/* 
   Archivo: 06_indices.sql
   Proyecto Final: Sistema de Gestión de Farmacia (FarmaciaDB)
   Propósito: Crear índices no agrupados en llaves foráneas usadas en JOIN y
              en columnas de consulta/filtro frecuente, y verificar el plan.
    */

USE FarmaciaDB;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_Medicamentos_ID_Categoria'
      AND object_id = OBJECT_ID(N'dbo.Medicamentos')
)
BEGIN
    EXEC sp_executesql N'
        CREATE NONCLUSTERED INDEX IX_Medicamentos_ID_Categoria
            ON dbo.Medicamentos (ID_Categoria)
            INCLUDE (Nombre, Precio, Stock);
    ';
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_Facturas_ID_Cliente'
      AND object_id = OBJECT_ID(N'dbo.Facturas')
)
BEGIN
    EXEC sp_executesql N'
        CREATE NONCLUSTERED INDEX IX_Facturas_ID_Cliente
            ON dbo.Facturas (ID_Cliente)
            INCLUDE (Fecha);
    ';
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_Facturas_Fecha'
      AND object_id = OBJECT_ID(N'dbo.Facturas')
)
BEGIN
    EXEC sp_executesql N'
        CREATE NONCLUSTERED INDEX IX_Facturas_Fecha
            ON dbo.Facturas (Fecha)
            INCLUDE (ID_Cliente);
    ';
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_DetalleFacturas_ID_Medicamento'
      AND object_id = OBJECT_ID(N'dbo.DetalleFacturas')
)
BEGIN
    EXEC sp_executesql N'
        CREATE NONCLUSTERED INDEX IX_DetalleFacturas_ID_Medicamento
            ON dbo.DetalleFacturas (ID_Medicamento)
            INCLUDE (Cantidad, PrecioUnitario);
    ';
END;
GO

-- Consulta de verificación con INNER JOIN (activa Ctrl + M para ver el plan)
SELECT
    f.ID_Factura,
    f.Fecha,
    m.Nombre AS Medicamento,
    df.Cantidad,
    df.PrecioUnitario
FROM dbo.Facturas AS f
INNER JOIN dbo.DetalleFacturas AS df
    ON f.ID_Factura = df.ID_Factura
INNER JOIN dbo.Medicamentos AS m
    ON df.ID_Medicamento = m.ID_Medicamento
WHERE f.Fecha >= '2026-03-01';
GO