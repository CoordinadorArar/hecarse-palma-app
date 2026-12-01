/* ============================================================================
   Festivos de Colombia 2026 y 2027 (dbo.nFestivo)
   ----------------------------------------------------------------------------
   QUÉ HACE
   --------
     1) Inserta, por cada empresa de dbo.gEmpresa, los festivos de Colombia
        de 2026 y 2027 en dbo.nFestivo (empresa, fecha) que aún no existan.
     2) Muestra las filas insertadas y un conteo de festivos por empresa y año.

   QUIÉN USA LA TABLA
   ------------------
     - Dominicales automáticos (DominicalesModel): los festivos de lunes a
       sábado no se exigen para tener derecho al dominical (semana completa).
     - Preliminar (InformeModel::diasRestantes): excluye los festivos al
       contar los días hábiles restantes.
     - Procedimientos heredados de Infos (spLiquidacionNominaPeriodo,
       spPreliquidacionDescuentoAgronomico, etc.) que AppPalma no invoca.

   MANTENIMIENTO: hay que cargar los festivos de los años siguientes
   (a partir de 2028) antes de que comiencen.

   IDEMPOTENTE: se puede ejecutar varias veces.
   Archivo UTF-8: ejecutar desde SSMS o con
   "sqlcmd -f 65001 -i cargar_festivos_2026_2027.sql".
   ============================================================================ */

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Festivos TABLE (fecha DATE NOT NULL PRIMARY KEY);

INSERT INTO @Festivos (fecha)
VALUES ('20260101'), ('20260112'), ('20260323'), ('20260402'), ('20260403'), ('20260501'),
       ('20260518'), ('20260608'), ('20260615'), ('20260629'), ('20260720'), ('20260807'),
       ('20260817'), ('20261012'), ('20261102'), ('20261116'), ('20261208'), ('20261225'),
       ('20270101'), ('20270111'), ('20270322'), ('20270325'), ('20270326'), ('20270501'),
       ('20270510'), ('20270531'), ('20270607'), ('20270705'), ('20270720'), ('20270807'),
       ('20270816'), ('20271018'), ('20271101'), ('20271115'), ('20271208'), ('20271225');

BEGIN TRY

    BEGIN TRAN;

    IF OBJECT_ID('dbo.nFestivo', 'U') IS NULL
        THROW 50001, N'No existe la tabla dbo.nFestivo.', 1;

    INSERT INTO dbo.nFestivo (empresa, fecha)
    SELECT e.id, f.fecha
      FROM dbo.gEmpresa e
     CROSS JOIN @Festivos f
     WHERE NOT EXISTS (SELECT 1 FROM dbo.nFestivo n WHERE n.empresa = e.id AND n.fecha = f.fecha);

    PRINT CONCAT(N'Festivos insertados: ', @@ROWCOUNT);

    COMMIT TRAN;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRAN;

    THROW;

END CATCH;

SELECT n.empresa, YEAR(n.fecha) AS anio, COUNT(*) AS festivos,
       MIN(n.fecha) AS primero, MAX(n.fecha) AS ultimo
  FROM dbo.nFestivo n
 WHERE n.fecha >= '20260101' AND n.fecha < '20280101'
 GROUP BY n.empresa, YEAR(n.fecha)
 ORDER BY n.empresa, anio;

/* ----------------------------------------------------------------------------
   REVERSIÓN MANUAL. Descomentar y ejecutar.
   Borra los festivos 2026 y 2027 de todas las empresas.
   ----------------------------------------------------------------------------
SET XACT_ABORT ON;

BEGIN TRY

    BEGIN TRAN;

    DELETE FROM dbo.nFestivo WHERE fecha >= '20260101' AND fecha < '20280101';

    PRINT CONCAT(N'Festivos eliminados: ', @@ROWCOUNT);

    COMMIT TRAN;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRAN;

    THROW;

END CATCH;
---------------------------------------------------------------------------- */
