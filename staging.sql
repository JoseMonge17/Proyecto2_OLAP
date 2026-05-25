CREATE DATABASE LaTejarena_DW;
GO

USE LaTejarena_DW;
GO

/* 
esquema staging
*/
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'stg')
BEGIN
    EXEC('CREATE SCHEMA stg');
END
GO

/* 
esquema staging procesada
*/
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'stg_proc')
BEGIN
    EXEC('CREATE SCHEMA stg_proc');
END
GO

/* 
eliminacion de tablas staging
*/
IF OBJECT_ID('stg.llamada', 'U') IS NOT NULL DROP TABLE stg.llamada;
IF OBJECT_ID('stg.aplicacion_llamada', 'U') IS NOT NULL DROP TABLE stg.aplicacion_llamada;
IF OBJECT_ID('stg.contexto_llamada', 'U') IS NOT NULL DROP TABLE stg.contexto_llamada;
IF OBJECT_ID('stg.estado_llamada', 'U') IS NOT NULL DROP TABLE stg.estado_llamada;
IF OBJECT_ID('stg.extension', 'U') IS NOT NULL DROP TABLE stg.extension;
IF OBJECT_ID('stg.telefono_cliente', 'U') IS NOT NULL DROP TABLE stg.telefono_cliente;
IF OBJECT_ID('stg.cliente', 'U') IS NOT NULL DROP TABLE stg.cliente;
GO

/* 
eliminacion de tablas staging procesada
*/
IF OBJECT_ID('stg_proc.llamada', 'U') IS NOT NULL DROP TABLE stg_proc.llamada;
IF OBJECT_ID('stg_proc.estado_llamada', 'U') IS NOT NULL DROP TABLE stg_proc.estado_llamada;
IF OBJECT_ID('stg_proc.extension', 'U') IS NOT NULL DROP TABLE stg_proc.extension;
IF OBJECT_ID('stg_proc.cliente', 'U') IS NOT NULL DROP TABLE stg_proc.cliente;
GO

/* 
tabla staging cliente
*/
CREATE TABLE stg.cliente (
    id_cliente INT NOT NULL,
    nombre_completo VARCHAR(150) NOT NULL,
    fecha_carga DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO

/* 
tabla staging telefono_cliente
*/
CREATE TABLE stg.telefono_cliente (
    id_telefono_cliente INT NOT NULL,
    id_cliente INT NOT NULL,
    numero_telefono VARCHAR(25) NOT NULL,
    principal BIT NOT NULL,
    activo BIT NOT NULL,
    fecha_carga DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO

/* 
extension que recibe la llamada
*/
CREATE TABLE stg.extension (
    id_extension INT NOT NULL,
    numero_extension VARCHAR(25) NOT NULL,
    descripcion VARCHAR(100) NULL,
    activa BIT NOT NULL,
    fecha_carga DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO

/* 
estado en la que termino la llamada
*/
CREATE TABLE stg.estado_llamada (
    id_estado_llamada INT NOT NULL,
    nombre_estado VARCHAR(45) NOT NULL,
    fecha_carga DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO

/* 
contexto de la llamada
*/
CREATE TABLE stg.contexto_llamada (
    id_contexto_llamada INT NOT NULL,
    nombre_contexto VARCHAR(80) NOT NULL,
    fecha_carga DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO

/* 
aplicacion ejecutada durante la llamada
*/
CREATE TABLE stg.aplicacion_llamada (
    id_aplicacion_llamada INT NOT NULL,
    nombre_aplicacion VARCHAR(80) NOT NULL,
    fecha_carga DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO

/* 
registro de llamadas
*/
CREATE TABLE stg.llamada (
    id_llamada BIGINT NOT NULL,
    fecha DATETIME NOT NULL,
    id_estado_llamada INT NOT NULL,
    id_contexto_llamada INT NULL,
    id_aplicacion_llamada INT NULL,
    id_telefono_cliente INT NULL,
    id_extension_origen INT NULL,
    id_extension_destino INT NULL,
    duracion_seg INT NOT NULL,
    tiempo_conversacion_seg INT NOT NULL,
    fecha_carga DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO

/* 
indices staging
*/
CREATE INDEX IX_stg_telefono_cliente_id_cliente
ON stg.telefono_cliente(id_cliente);
GO

CREATE INDEX IX_stg_llamada_fecha
ON stg.llamada(fecha);
GO

CREATE INDEX IX_stg_llamada_estado_fecha
ON stg.llamada(id_estado_llamada, fecha);
GO

CREATE INDEX IX_stg_llamada_id_telefono_cliente
ON stg.llamada(id_telefono_cliente);
GO

CREATE INDEX IX_stg_llamada_extension_origen
ON stg.llamada(id_extension_origen);
GO

CREATE INDEX IX_stg_llamada_extension_destino
ON stg.llamada(id_extension_destino);
GO

/* 
staging procesada cliente
*/
CREATE TABLE stg_proc.cliente (
    id_cliente INT NOT NULL,
    nombre_completo VARCHAR(150) NOT NULL,
    numero_telefono VARCHAR(25) NOT NULL
);
GO

/* 
staging procesada extension
*/
CREATE TABLE stg_proc.extension (
    id_extension INT NOT NULL,
    numero_extension VARCHAR(25) NOT NULL,
    descripcion VARCHAR(100) NULL
);
GO

/* 
staging procesada estado llamada
*/
CREATE TABLE stg_proc.estado_llamada (
    id_estado_llamada INT NOT NULL,
    nombre_estado VARCHAR(45) NOT NULL
);
GO

/* 
staging procesada llamada
*/
CREATE TABLE stg_proc.llamada (
    id_llamada BIGINT NOT NULL,
    id_cliente INT NULL,
    fecha DATE NOT NULL,
    hora INT NOT NULL,
    id_extension INT NOT NULL,
    id_estado_llamada INT NOT NULL,
    duracion_total SMALLINT NOT NULL,
    tiempo_conversacion SMALLINT NOT NULL
);
GO