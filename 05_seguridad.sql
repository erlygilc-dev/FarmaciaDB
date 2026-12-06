/* ============================================================================
   Archivo: 05_seguridad.sql
   Proyecto Final: Sistema de Gestión de Farmacia (FarmaciaDB)
   Propósito: Crear un login y usuario de mínimo privilegio, un rol de
              reportes con GRANT y DENY, y probar los permisos.
   ============================================================================ */

USE master;
GO

IF SUSER_ID(N'AnalistaFarmacia') IS NULL
BEGIN
    CREATE LOGIN AnalistaFarmacia
        WITH PASSWORD = N'Farmacia#2026', CHECK_POLICY = ON;
END;
GO

USE FarmaciaDB;
GO

IF USER_ID(N'AnalistaFarmacia') IS NULL
BEGIN
    CREATE USER AnalistaFarmacia FOR LOGIN AnalistaFarmacia;
END;
GO

IF DATABASE_PRINCIPAL_ID(N'rol_ReportesFarmacia') IS NULL
BEGIN
    CREATE ROLE rol_ReportesFarmacia;
END;
GO

-- Permiso solo de lectura sobre la vista de ventas y tablas no sensibles
GRANT SELECT ON dbo.vw_VentasFarmacia TO rol_ReportesFarmacia;
GRANT SELECT ON dbo.Categorias TO rol_ReportesFarmacia;
GRANT SELECT ON dbo.Medicamentos TO rol_ReportesFarmacia;

-- Prohibición explícita sobre datos de clientes
DENY SELECT ON dbo.Clientes TO rol_ReportesFarmacia;
GO

ALTER ROLE rol_ReportesFarmacia ADD MEMBER AnalistaFarmacia;
GO

-- Prueba de permisos (debe permitir la vista y rechazar SELECT en Clientes)
EXECUTE AS USER = N'AnalistaFarmacia';
    SELECT TOP 3 ID_Factura, Cliente, Subtotal FROM dbo.vw_VentasFarmacia;

    BEGIN TRY
        SELECT TOP 1 Email FROM dbo.Clientes;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNum, ERROR_MESSAGE() AS MensajeDenegado;
    END CATCH;
REVERT;
GO