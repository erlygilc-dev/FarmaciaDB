Proyecto Final: Sistema de Gestión de Farmacia (FarmaciaDB)

Base de datos relacional desarrollada en Microsoft SQL Server para gestionar las operaciones principales de una farmacia: catálogo de medicamentos, categorías terapéuticas, clientes, facturación y detalle de ventas. El modelo está normalizado hasta la Tercera Forma Normal (3FN) e incluye una relación N:M resuelta mediante la tabla intermedia DetalleFacturas con llave primaria compuesta (ID_Factura, ID_Medicamento).

1. Modelo Entidad-Relación (3FN)

El diagrama completo del esquema se encuentra en der.png y consta de las siguientes entidades operativas (más una tabla de auditoría creada en 04_objetos.sql):

Categorias: clasificación de los medicamentos (ID_Categoria, Nombre).

Clientes: registro de clientes de la farmacia (ID_Cliente, Nombre, Email, Telefono, Fecha_Registro).

Medicamentos: catálogo de productos farmacéuticos con control de precio, existencias y requisito de receta (ID_Medicamento, Nombre, Precio, Stock, RequiereReceta, ID_Categoria).

Facturas: encabezado de cada venta realizada (ID_Factura, Fecha, ID_Cliente).

DetalleFacturas: tabla puente que resuelve la relación N:M entre Facturas y Medicamentos, conservando la cantidad y el precio histórico unitario al momento de la venta (ID_Factura, ID_Medicamento, Cantidad, PrecioUnitario).

AuditoriaPreciosMedicamentos: bitácora creada en 04_objetos.sql para registrar cambios de precio con fecha y usuario (SYSDATETIME(), SUSER_SNAME()).

2. Entorno Probado

Motor de base de datos: Microsoft SQL Server (Express / Developer / 2022)

Herramientas cliente: SQL Server Management Studio (SSMS) o Visual Studio Code con extensión MSSQL

Autenticación: Modo mixto (SQL Server and Windows Authentication mode) recomendado para probar el login AnalistaFarmacia.

3. Orden de Ejecución (sobre una base vacía)

Todos los scripts están diseñados para ejecutarse secuencialmente de principio a fin sin errores:

01_ddl.sql

Reinicia y crea la base de datos FarmaciaDB, define las 5 tablas en 3FN en orden padre → hijo y establece las restricciones con nombre (PK_, FK_, CK_, UQ_, DF_).

02_datos.sql

Carga los datos iniciales (al menos 10 filas por tabla) respetando la integridad referencial y registra una venta completa dentro de una transacción (BEGIN TRAN ... COMMIT) utilizando SCOPE_IDENTITY().

03_consultas.sql

Ejecuta 6 consultas de negocio comentadas:

3 consultas con INNER JOIN y LEFT JOIN ... IS NULL (detalle de facturas, ventas por categoría y medicamentos sin ventas).

3 consultas con funciones de agregación (SUM, AVG), GROUP BY, HAVING y subconsulta.

04_objetos.sql

Crea y prueba los objetos programables:

Vista vw_VentasFarmacia con el detalle consolidado y subtotales.

Procedimiento almacenado sp_AjustarPreciosCategoria con validación mediante THROW.

Tabla AuditoriaPreciosMedicamentos y triggers multi-fila (trg_Medicamentos_AuditarPrecio y trg_DetalleFacturas_DescontarStock) implementados con JOIN sobre inserted y deleted.

05_seguridad.sql

Configura el principio de mínimo privilegio mediante el login/usuario AnalistaFarmacia y el rol rol_ReportesFarmacia, otorgando SELECT solo sobre objetos autorizados (vw_VentasFarmacia, Categorias, Medicamentos), aplicando DENY SELECT sobre Clientes y verificando con EXECUTE AS USER y REVERT.

06_indices.sql

Crea índices no agrupados (IX_) en llaves foráneas utilizadas en JOIN (ID_Categoria, ID_Cliente, ID_Medicamento) y en Facturas.Fecha para optimizar filtros por rango de fechas.

4. Estructura de la Entrega

ProyectoFinal_FarmaciaDB/Erly Gil/
├── der.png
├── 01_ddl.sql
├── 02_datos.sql
├── 03_consultas.sql
├── 04_objetos.sql
├── 05_seguridad.sql
├── 06_indices.sql
└── README.md
