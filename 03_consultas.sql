/* ============================================================================
   Archivo: 03_consultas.sql
   Proyecto Final: Sistema de Gestión de Farmacia (FarmaciaDB)
   Propósito: Consultas de negocio con JOIN, LEFT JOIN + IS NULL, agregación,
              GROUP BY / HAVING y subconsulta, cada una con su pregunta.
   ============================================================================ */

USE FarmaciaDB;
GO

-- Pregunta 1 (JOIN de 4 tablas): ¿Cuál es el detalle de cada factura con el
-- nombre del cliente, el medicamento, la cantidad y el subtotal?
SELECT
    f.ID_Factura,
    c.Nombre AS Cliente,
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
ORDER BY f.ID_Factura, m.Nombre;
GO

-- Pregunta 2 (JOIN de 3 tablas): ¿Qué medicamentos se han vendido y a qué
-- categoría pertenecen?
SELECT
    m.Nombre AS Medicamento,
    cat.Nombre AS Categoria,
    df.Cantidad,
    df.PrecioUnitario
FROM DetalleFacturas AS df
INNER JOIN Medicamentos AS m
    ON df.ID_Medicamento = m.ID_Medicamento
INNER JOIN Categorias AS cat
    ON m.ID_Categoria = cat.ID_Categoria
ORDER BY cat.Nombre, m.Nombre;
GO

-- Pregunta 3 (LEFT JOIN + IS NULL): ¿Qué medicamentos nunca se han vendido?
SELECT
    m.ID_Medicamento,
    m.Nombre AS MedicamentoSinVentas,
    m.Stock
FROM Medicamentos AS m
LEFT JOIN DetalleFacturas AS df
    ON m.ID_Medicamento = df.ID_Medicamento
WHERE df.ID_Medicamento IS NULL;
GO

-- Pregunta 4 (Agregación + GROUP BY): ¿Cuánto dinero ha facturado cada
-- cliente en total?
SELECT
    c.Nombre AS Cliente,
    SUM(df.Cantidad * df.PrecioUnitario) AS TotalComprado
FROM Clientes AS c
INNER JOIN Facturas AS f
    ON c.ID_Cliente = f.ID_Cliente
INNER JOIN DetalleFacturas AS df
    ON f.ID_Factura = df.ID_Factura
GROUP BY c.Nombre
ORDER BY TotalComprado DESC;
GO

-- Pregunta 5 (Agregación + GROUP BY + HAVING): ¿Qué categorías de
-- medicamentos acumulan más de RD$ 700.00 en ventas?
SELECT
    cat.Nombre AS Categoria,
    SUM(df.Cantidad * df.PrecioUnitario) AS TotalVendido
FROM Categorias AS cat
INNER JOIN Medicamentos AS m
    ON cat.ID_Categoria = m.ID_Categoria
INNER JOIN DetalleFacturas AS df
    ON m.ID_Medicamento = df.ID_Medicamento
GROUP BY cat.Nombre
HAVING SUM(df.Cantidad * df.PrecioUnitario) > 700.00
ORDER BY TotalVendido DESC;
GO

-- Pregunta 6 (Subconsulta en WHERE): ¿Qué medicamentos tienen un precio
-- mayor al precio promedio de todo el catálogo?
SELECT
    m.Nombre AS Medicamento,
    m.Precio,
    (SELECT AVG(Precio) FROM Medicamentos) AS PrecioPromedioCatalogo
FROM Medicamentos AS m
WHERE m.Precio > (SELECT AVG(Precio) FROM Medicamentos)
ORDER BY m.Precio DESC;
GO