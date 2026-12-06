/* 
   Archivo: 04_objetos.sql
   Proyecto Final: Sistema de Gestión de Farmacia (FarmaciaDB)
   Propósito: Crear una vista de ventas, un procedimiento almacenado con
              validación (THROW), la tabla de auditoría y triggers que operan
              sobre múltiples filas mediante JOIN con inserted / deleted.
    */

USE FarmaciaDB;
GO

-- 1) Vista: reporte consolidado de ventas
CREATE OR ALTER VIEW vw_VentasFarmacia AS
SELECT
    f.ID_Factura,
    f.Fecha,
    c.Nombre AS Cliente,
    cat.Nombre AS Categoria,
    m.Nombre AS Medicamento,
    df.Cantidad,
    df.PrecioUnitario,
    (df.Cantidad * df.PrecioUnitario) AS Subtotal
FROM Facturas AS f
INNER JOIN Clientes AS c
    ON f.ID_Cliente = c.ID_Cliente
INNER JOIN DetalleFacturas AS df
    ON f.ID_Factura = df.ID_Factura
INNER JOIN Medicamentos AS m
    ON df.ID_Medicamento = m.ID_Medicamento
INNER JOIN Categorias AS cat
    ON m.ID_Categoria = cat.ID_Categoria;
GO

-- Prueba de la vista
SELECT TOP 5
    ID_Factura,
    Cliente,
    Medicamento,
    Subtotal
FROM vw_VentasFarmacia
ORDER BY ID_Factura DESC;
GO

-- 2) Procedimiento almacenado con validación y parámetro
CREATE OR ALTER PROCEDURE sp_AjustarPreciosCategoria
    @ID_Categoria INT,
    @Porcentaje   DECIMAL(5,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF @Porcentaje IS NULL OR @Porcentaje NOT BETWEEN -50.00 AND 50.00
        THROW 50001, 'El porcentaje de ajuste debe estar entre -50 y 50.', 1;

    IF NOT EXISTS (SELECT 1 FROM Categorias WHERE ID_Categoria = @ID_Categoria)
        THROW 50002, 'La categoría indicada no existe.', 1;

    UPDATE Medicamentos
    SET Precio = ROUND(Precio * (1 + (@Porcentaje / 100.0)), 2)
    WHERE ID_Categoria = @ID_Categoria;
END;
GO

EXEC sp_AjustarPreciosCategoria @ID_Categoria = 1, @Porcentaje = 5.00;

SELECT TOP 5 * FROM AuditoriaPreciosMedicamentos ORDER BY ID_Auditoria DESC;
GO

-- 3) Tabla de auditoría de precios
IF OBJECT_ID(N'dbo.AuditoriaPreciosMedicamentos', N'U') IS NULL
BEGIN
    CREATE TABLE AuditoriaPreciosMedicamentos (
        ID_Auditoria   INT IDENTITY(1,1) CONSTRAINT PK_AuditoriaPreciosMedicamentos PRIMARY KEY,
        ID_Medicamento INT NOT NULL,
        PrecioAnterior DECIMAL(10,2) NOT NULL,
        PrecioNuevo    DECIMAL(10,2) NOT NULL,
        FechaCambio    DATETIME2 NOT NULL CONSTRAINT DF_AuditoriaPrecios_Fecha DEFAULT SYSDATETIME(),
        Usuario        NVARCHAR(128) NOT NULL CONSTRAINT DF_AuditoriaPrecios_Usuario DEFAULT SUSER_SNAME()
    );
END;
GO

-- 4) Trigger multi-fila: audita cambios de precio usando JOIN con inserted y deleted
CREATE OR ALTER TRIGGER trg_Medicamentos_AuditarPrecio
ON Medicamentos
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO AuditoriaPreciosMedicamentos (ID_Medicamento, PrecioAnterior, PrecioNuevo)
    SELECT
        d.ID_Medicamento,
        d.Precio,
        i.Precio
    FROM deleted AS d
    INNER JOIN inserted AS i
        ON d.ID_Medicamento = i.ID_Medicamento
    WHERE d.Precio <> i.Precio;
END;
GO

-- 5) Trigger multi-fila: descuenta stock al insertar líneas en DetalleFacturas
CREATE OR ALTER TRIGGER trg_DetalleFacturas_DescontarStock
ON DetalleFacturas
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE m
    SET m.Stock = m.Stock - i.Cantidad
    FROM Medicamentos AS m
    INNER JOIN inserted AS i
        ON m.ID_Medicamento = i.ID_Medicamento;
END;
GO

-- Prueba del procedimiento + trigger de auditoría (multi-fila)
EXEC sp_AjustarPreciosCategoria @ID_Categoria = 1, @Porcentaje = 5.00;
SELECT TOP 5 * FROM AuditoriaPreciosMedicamentos ORDER BY ID_Auditoria DESC;
GO


EXEC sp_AjustarPreciosCategoria @ID_Categoria = 1, @Porcentaje = 10.00;


-- Prueba del trigger de descuento de stock con múltiples filas
BEGIN TRAN;
    INSERT INTO Facturas (ID_Cliente) VALUES (1);
    DECLARE @FacPrueba INT = SCOPE_IDENTITY();

    -- Stock ANTES de registrar la venta
    SELECT ID_Medicamento, Nombre, Stock AS Stock_Antes
    FROM Medicamentos
    WHERE ID_Medicamento IN (1, 2);

    INSERT INTO DetalleFacturas (ID_Factura, ID_Medicamento, Cantidad, PrecioUnitario)
    VALUES
        (@FacPrueba, 1, 10, 189.00),
        (@FacPrueba, 2, 10, 240.00);

    -- Stock DESPUÉS de que el trigger descuente lo vendido
    SELECT ID_Medicamento, Nombre, Stock AS Stock_Despues
    FROM Medicamentos
    WHERE ID_Medicamento IN (1, 2);
ROLLBACK;
GO


