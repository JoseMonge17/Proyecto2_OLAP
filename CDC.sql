USE LaTejarena_OLTP;
GO
EXEC sys.sp_cdc_enable_db;
GO

USE LaTejarena_OLTP;
GO
SELECT name, is_cdc_enabled FROM sys.databases WHERE name = 'LaTejarena_OLTP';

USE LaTejarena_OLTP;
GO
EXEC sys.sp_cdc_enable_table
	@source_schema      = N'dbo',
	@source_name        = N'llamada',
	@role_name          = N'cdc_reader',
	@supports_net_changes = 0;
GO
EXEC sys.sp_cdc_enable_table
	@source_schema      = N'dbo',
	@source_name        = N'cliente',
	@role_name          = N'cdc_reader',
	@supports_net_changes = 0;
GO

USE LaTejarena_OLTP;
GO
INSERT INTO dbo.cliente (nombre_completo)
VALUES ('CDC_Test_Cliente1'), ('CDC_Test_Cliente2');
GO
INSERT INTO dbo.telefono_cliente (id_cliente, numero_telefono)
VALUES (21, '88881111'), (22, '88882222');
GO
INSERT INTO dbo.llamada
(fecha, id_estado_llamada, id_contexto_llamada, id_aplicacion_llamada,id_telefono_cliente, id_extension_origen, id_extension_destino,duracion_seg, tiempo_conversacion_seg)
VALUES
	(GETDATE(), 5, 4, 5, 1, 2, 6, 180, 175),
	(GETDATE(), 4, 3, 8, 5, 3, 1, 45, 0);
GO

USE LaTejarena_OLTP;
GO
DECLARE @from_lsn BINARY(10), @to_lsn BINARY(10);
SET @from_lsn = sys.fn_cdc_get_min_lsn('dbo_cliente');
SET @to_lsn   = sys.fn_cdc_get_max_lsn();
SELECT *
FROM cdc.fn_cdc_get_all_changes_dbo_cliente(@from_lsn, @to_lsn, 'all')
WHERE __$operation = 2;
GO
DECLARE @from_lsn BINARY(10), @to_lsn BINARY(10);
SET @from_lsn = sys.fn_cdc_get_min_lsn('dbo_llamada');
SET @to_lsn   = sys.fn_cdc_get_max_lsn();
SELECT *
FROM cdc.fn_cdc_get_all_changes_dbo_llamada(@from_lsn, @to_lsn, 'all')
WHERE __$operation = 2;
GO

USE LaTejarena_OLTP;
GO
DECLARE @from_lsn BINARY(10), @to_lsn BINARY(10), @min_lsn BINARY(10);
SET @from_lsn = sys.fn_cdc_map_time_to_lsn('smallest greater than or equal', CAST(CAST(GETDATE() - 1 AS DATE) AS DATETIME));
SET @to_lsn   = sys.fn_cdc_map_time_to_lsn('largest less than or equal', GETDATE());
SET @min_lsn  = sys.fn_cdc_get_min_lsn('dbo_cliente');
IF @from_lsn < @min_lsn
		SET @from_lsn = @min_lsn;
IF @from_lsn IS NOT NULL AND @to_lsn IS NOT NULL AND @from_lsn <= @to_lsn
BEGIN
	SELECT *
	FROM cdc.fn_cdc_get_all_changes_dbo_cliente(@from_lsn, @to_lsn, 'all')
	WHERE __$operation = 2;
END
GO
DECLARE @from_lsn BINARY(10), @to_lsn BINARY(10), @min_lsn BINARY(10);
SET @from_lsn = sys.fn_cdc_map_time_to_lsn('smallest greater than or equal', CAST(CAST(GETDATE() - 1 AS DATE) AS DATETIME));
SET @to_lsn   = sys.fn_cdc_map_time_to_lsn('largest less than or equal', GETDATE());
SET @min_lsn  = sys.fn_cdc_get_min_lsn('dbo_llamada');
IF @from_lsn < @min_lsn
	SET @from_lsn = @min_lsn;
IF @from_lsn IS NOT NULL AND @to_lsn IS NOT NULL AND @from_lsn <= @to_lsn
BEGIN
	SELECT *
	FROM cdc.fn_cdc_get_all_changes_dbo_llamada(@from_lsn, @to_lsn, 'all')
	WHERE __$operation = 2;
END
GO


