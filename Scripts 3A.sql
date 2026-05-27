/*
Tabla de control para guardar la última fecha de control de la tabla dbo_llamada
*/
USE LaTejarena_DW;
GO

IF OBJECT_ID('dbo.cdc_control', 'U') IS NOT NULL
    DROP TABLE dbo.cdc_control;
GO

CREATE TABLE dbo.cdc_control (
    tabla VARCHAR(100) NOT NULL PRIMARY KEY,
    ultima_fecha DATETIME2(0) NOT NULL,
    fecha_carga DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO


/*
SP para guardar la última fecha de control de la tabla dbo_llamada en la tabla dbo.cdc_control
*/
USE LaTejarena_DW;
GO

CREATE OR ALTER PROCEDURE dbo.usp_guardar_fecha_control
    @fecha DATETIME2
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.cdc_control WHERE tabla = 'dbo_llamada')
        UPDATE dbo.cdc_control 
        SET ultima_fecha = @fecha,
            fecha_carga = SYSDATETIME()
        WHERE tabla = 'dbo_llamada';
    ELSE
        INSERT INTO dbo.cdc_control (tabla, ultima_fecha)
        VALUES ('dbo_llamada', @fecha);
END
GO