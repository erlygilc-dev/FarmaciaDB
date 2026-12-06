/* 
   Archivo: 01_ddl.sql
   Proyecto Final: Sistema de Gestión de Farmacia (FarmaciaDB)
   Propósito: Crear la base de datos y las tablas normalizadas en 3FN con
              llaves primarias, llaves foráneas y restricciones con nombre.
   */

USE master;
GO

IF DB_ID(N'FarmaciaDB') IS NOT NULL
BEGIN
    ALTER DATABASE FarmaciaDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE FarmaciaDB;
END
GO

CREATE DATABASE FarmaciaDB;
GO

USE FarmaciaDB;
GO

-- 1) Categorias (sin FK)
CREATE TABLE Categorias (
    ID_Categoria INT IDENTITY(1,1) CONSTRAINT PK_Categorias PRIMARY KEY,
    Nombre       NVARCHAR(60) NOT NULL CONSTRAINT UQ_Categorias_Nombre UNIQUE
);
GO

-- 2) Clientes (sin FK)
CREATE TABLE Clientes (
    ID_Cliente     INT IDENTITY(1,1) CONSTRAINT PK_Clientes PRIMARY KEY,
    Nombre         NVARCHAR(100) NOT NULL,
    Email          NVARCHAR(150) NOT NULL CONSTRAINT UQ_Clientes_Email UNIQUE,
    Telefono       NVARCHAR(20)  NULL,
    Fecha_Registro DATE NOT NULL CONSTRAINT DF_Clientes_Fecha_Registro DEFAULT GETDATE()
);
GO

-- 3) Medicamentos (FK -> Categorias)
CREATE TABLE Medicamentos (
    ID_Medicamento INT IDENTITY(1,1) CONSTRAINT PK_Medicamentos PRIMARY KEY,
    Nombre         NVARCHAR(120) NOT NULL CONSTRAINT UQ_Medicamentos_Nombre UNIQUE,
    Precio         DECIMAL(10,2) NOT NULL,
    Stock          INT NOT NULL CONSTRAINT DF_Medicamentos_Stock DEFAULT 0,
    RequiereReceta BIT NOT NULL CONSTRAINT DF_Medicamentos_RequiereReceta DEFAULT 0,
    ID_Categoria   INT NOT NULL,
    CONSTRAINT CK_Medicamentos_Precio CHECK (Precio > 0),
    CONSTRAINT CK_Medicamentos_Stock  CHECK (Stock >= 0),
    CONSTRAINT FK_Medicamentos_Categorias FOREIGN KEY (ID_Categoria)
        REFERENCES Categorias (ID_Categoria)
);
GO

-- 4) Facturas (FK -> Clientes)
CREATE TABLE Facturas (
    ID_Factura INT IDENTITY(1,1) CONSTRAINT PK_Facturas PRIMARY KEY,
    Fecha      DATETIME2 NOT NULL CONSTRAINT DF_Facturas_Fecha DEFAULT SYSDATETIME(),
    ID_Cliente INT NOT NULL,
    CONSTRAINT FK_Facturas_Clientes FOREIGN KEY (ID_Cliente)
        REFERENCES Clientes (ID_Cliente)
);
GO

-- 5) DetalleFacturas (Tabla intermedia N:M entre Facturas y Medicamentos)
CREATE TABLE DetalleFacturas (
    ID_Factura     INT NOT NULL,
    ID_Medicamento INT NOT NULL,
    Cantidad       INT NOT NULL,
    PrecioUnitario DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_DetalleFacturas PRIMARY KEY (ID_Factura, ID_Medicamento),
    CONSTRAINT FK_DetalleFacturas_Facturas FOREIGN KEY (ID_Factura)
        REFERENCES Facturas (ID_Factura),
    CONSTRAINT FK_DetalleFacturas_Medicamentos FOREIGN KEY (ID_Medicamento)
        REFERENCES Medicamentos (ID_Medicamento),
    CONSTRAINT CK_DetalleFacturas_Cantidad CHECK (Cantidad >= 1),
    CONSTRAINT CK_DetalleFacturas_PrecioUnitario CHECK (PrecioUnitario > 0)
);
GO
