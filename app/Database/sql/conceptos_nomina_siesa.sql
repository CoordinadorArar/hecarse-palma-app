/* ============================================================================
   Conceptos de nómina desde Siesa + submódulo "Conceptos de nómina"
   ----------------------------------------------------------------------------
   QUÉ HACE
   --------
     1) Lee de Siesa (vista dbo.vSiesaConceptosNomina ->
        [LinkedServerRDSSQL].[SUnoEE_AgroInvHecarse_Real].dbo.w0501_conceptos)
        los conceptos 079, 086 y 087 a una tabla temporal, ANTES de abrir la
        transacción (así no se promueve a transacción distribuida / MSDTC).
     2) Inserta en dbo.nConcepto el concepto 087
        "LABOR MANTENIMIENTO LOCATIVO DESARROLLO" si no existe.
     3) Actualiza descripción y abreviatura de 079 y 086 con las de Siesa:
          079  MAPEO no usar  -> LABOR COSECHA NO BASICO   (abrev. COSECHA)
          086  MAPEO          -> MAPEO PLANTACIONES        (abrev. MAPEO)
        Ninguna labor usa hoy el 079; el 086 lo usan 2 labores (solo cambia
        el nombre que se muestra, el código no cambia).
     4) Registra el submódulo "Conceptos de nómina" en Maestros Palma >
        Configuración (mismo contenedor que "Periodos de nómina"),
        Ruta gestion-palma/nomina/conceptos, Orden al final de sus hermanos,
        y copia en ModulosRoles los roles activos de "Periodos de nómina"
        (gestion-palma/nomina/periodos).

   IDEMPOTENTE: se puede ejecutar varias veces.
   Ejecutar desde SSMS o con "sqlcmd -f 65001 -i conceptos_nomina_siesa.sql".
   ============================================================================ */

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Empresa      INT = 1;
DECLARE @IdUsuario    INT = 1;
DECLARE @Fecha        DATETIME = GETDATE();
DECLARE @Ruta         VARCHAR(200) = 'gestion-palma/nomina/conceptos';
DECLARE @IdLoseta     INT;
DECLARE @IdContenedor INT;
DECLARE @IdHermano    INT;
DECLARE @IdNuevo      INT;

IF OBJECT_ID('tempdb..#siesa') IS NOT NULL
    DROP TABLE #siesa;

SELECT *
  INTO #siesa
  FROM dbo.vSiesaConceptosNomina
 WHERE codigo IN ('079', '086', '087');

IF (SELECT COUNT(*) FROM #siesa) <> 3
    THROW 50001, N'No se leyeron de Siesa los conceptos 079, 086 y 087. Revise el linked server.', 1;

BEGIN TRY

    BEGIN TRAN;

    INSERT INTO dbo.nConcepto (empresa, codigo, descripcion, abreviatura, signo, tipoLiquidacion, base, porcentaje,
           valor, valorMinimo, basePrimas, baseCajaCompensacion, baseCesantias, baseVacaciones, baseIntereses,
           baseSeguridadSocial, controlaSaldo, manejaRango, ingresoGravado, controlConcepto, activo, fechaRegistro,
           usuarioRegistro, validaPorcentaje, fijo, baseEmbargo, prioridad, descuentaDomingo, descuentaTransporte,
           mostrarFecha, noMostrar, mostrarDetalle, ausentismo, prestacionSocial, sumaPrestacionSocial,
           mostrarCantidad, noMes, habilitaValorTotal)
    SELECT @Empresa, RTRIM(s.codigo), RTRIM(s.descripcion), RTRIM(s.abreviatura), s.signo, s.tipoLiquidacion, s.base,
           s.porcentaje, s.valor, s.valorMinimo, s.basePrimas, s.baseCajaCompensacion, s.baseCesantias,
           s.baseVacaciones, s.baseIntereses, s.baseSeguridadSocial, s.controlaSaldo, s.manejaRango,
           s.ingresoGravado, s.controlConcepto, s.activo, s.fechaRegistro, s.usuarioRegistro, s.validaPorcentaje,
           s.fijo, s.baseEmbargo, s.prioridad, s.descuentaDomingo, s.descuentaTransporte, s.mostrarFecha,
           s.noMostrar, s.mostrarDetalle, s.ausentismo, s.prestacionSocial, s.sumaPrestacionSocial,
           s.mostrarCantidad, s.noMes, s.habilitaValorTotal
      FROM #siesa s
     WHERE s.codigo = '087'
       AND NOT EXISTS (SELECT 1 FROM dbo.nConcepto c
                        WHERE c.empresa = @Empresa AND RTRIM(c.codigo) = '087');

    PRINT CONCAT(N'Conceptos insertados (087): ', @@ROWCOUNT);

    UPDATE c
       SET c.descripcion = RTRIM(s.descripcion),
           c.abreviatura = RTRIM(s.abreviatura)
      FROM dbo.nConcepto c
      JOIN #siesa s ON RTRIM(s.codigo) COLLATE DATABASE_DEFAULT = RTRIM(c.codigo)
     WHERE c.empresa = @Empresa
       AND RTRIM(c.codigo) IN ('079', '086')
       AND (c.descripcion <> RTRIM(s.descripcion) COLLATE DATABASE_DEFAULT
            OR c.abreviatura <> RTRIM(s.abreviatura) COLLATE DATABASE_DEFAULT);

    PRINT CONCAT(N'Conceptos actualizados (079, 086): ', @@ROWCOUNT);

    SELECT TOP 1 @IdLoseta = Id
      FROM Modulos
     WHERE Ruta = 'gestion-palma/onboarding'
       AND IdLoseta IS NULL
       AND FechaFinalizacion IS NULL
     ORDER BY Id;

    IF @IdLoseta IS NULL
        THROW 50003, N'No existe la loseta "Maestros Palma" (Ruta gestion-palma/onboarding).', 1;

    SELECT TOP 1 @IdHermano = Id, @IdContenedor = IdModulo
      FROM Modulos
     WHERE Ruta = 'gestion-palma/nomina/periodos'
       AND IdLoseta = @IdLoseta
       AND FechaFinalizacion IS NULL
     ORDER BY Id;

    IF @IdHermano IS NULL
        THROW 50004, N'No existe el submódulo "Periodos de nómina" (gestion-palma/nomina/periodos).', 1;

    IF @IdContenedor IS NULL
        THROW 50005, N'El submódulo "Periodos de nómina" no tiene contenedor (IdModulo).', 1;

    SELECT TOP 1 @IdNuevo = Id
      FROM Modulos
     WHERE Ruta = @Ruta
       AND IdLoseta = @IdLoseta
       AND FechaFinalizacion IS NULL
     ORDER BY Id;

    IF @IdNuevo IS NULL
    BEGIN
        INSERT INTO Modulos (Nombre, Ruta, Icono, IdLoseta, IdModulo, IdUsuario, FechaInicio, Orden)
        SELECT N'Conceptos de nómina', @Ruta, 'bi bi-tags', @IdLoseta, @IdContenedor, @IdUsuario, @Fecha,
               ISNULL(MAX(Orden), 0) + 1
          FROM Modulos
         WHERE IdModulo = @IdContenedor
           AND FechaFinalizacion IS NULL;

        SET @IdNuevo = SCOPE_IDENTITY();

        PRINT CONCAT(N'Submódulo creado con Id ', @IdNuevo);
    END
    ELSE
        PRINT CONCAT(N'El submódulo ya existía con Id ', @IdNuevo);

    INSERT INTO ModulosRoles (IdModulo, IdRol, FechaInicio)
    SELECT DISTINCT @IdNuevo, pr.IdRol, @Fecha
      FROM ModulosRoles pr
     WHERE pr.IdModulo = @IdHermano
       AND pr.FechaFinalizacion IS NULL
       AND NOT EXISTS (SELECT 1 FROM ModulosRoles mr
                        WHERE mr.IdModulo = @IdNuevo AND mr.IdRol = pr.IdRol AND mr.FechaFinalizacion IS NULL);

    PRINT CONCAT(N'Permisos creados en ModulosRoles: ', @@ROWCOUNT);

    COMMIT TRAN;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRAN;

    THROW;

END CATCH;

SELECT RTRIM(codigo) AS codigo, descripcion, abreviatura, activo, fechaRegistro
  FROM dbo.nConcepto
 WHERE empresa = @Empresa
 ORDER BY codigo;

SELECT m.Id, m.Nombre, m.Ruta, m.Icono, m.IdLoseta, m.IdModulo AS IdModuloPadre, m.Orden,
       COUNT(mr.IdRol) AS Roles
  FROM Modulos m
  LEFT JOIN ModulosRoles mr ON mr.IdModulo = m.Id AND mr.FechaFinalizacion IS NULL
 WHERE m.Ruta IN (@Ruta, 'gestion-palma/nomina/periodos')
   AND m.FechaFinalizacion IS NULL
 GROUP BY m.Id, m.Nombre, m.Ruta, m.Icono, m.IdLoseta, m.IdModulo, m.Orden
 ORDER BY m.Id;

/* ----------------------------------------------------------------------------
   REVERSIÓN MANUAL. Descomentar y ejecutar.
   Quita el submódulo y el concepto 087 (solo si ninguna labor lo usa) y
   devuelve los nombres anteriores de 079 y 086.
   ----------------------------------------------------------------------------
SET XACT_ABORT ON;

BEGIN TRAN;

DELETE FROM ModulosRoles
 WHERE IdModulo IN (SELECT Id FROM Modulos WHERE Ruta = 'gestion-palma/nomina/conceptos');

DELETE FROM Modulos WHERE Ruta = 'gestion-palma/nomina/conceptos';

DELETE FROM dbo.nConcepto
 WHERE empresa = 1 AND RTRIM(codigo) = '087'
   AND NOT EXISTS (SELECT 1 FROM dbo.aNovedad n WHERE n.empresa = 1 AND RTRIM(n.concepto) = '087');

UPDATE dbo.nConcepto SET descripcion = 'MAPEO no usar', abreviatura = 'MAPEO' WHERE empresa = 1 AND RTRIM(codigo) = '079';
UPDATE dbo.nConcepto SET descripcion = 'MAPEO',         abreviatura = 'MAPEO' WHERE empresa = 1 AND RTRIM(codigo) = '086';

COMMIT TRAN;
---------------------------------------------------------------------------- */
