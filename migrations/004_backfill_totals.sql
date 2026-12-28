-- CSV imports used to store 0 for the import/export totals.
-- Fill them in from the T1 and T2 values. Safe to run more than once.
BEGIN;

UPDATE p1.meter_readings
SET total_power_import_kwh = total_power_import_t1_kwh + total_power_import_t2_kwh
WHERE total_power_import_kwh = 0
  AND total_power_import_t1_kwh + total_power_import_t2_kwh <> 0;

UPDATE p1.meter_readings
SET total_power_export_kwh = total_power_export_t1_kwh + total_power_export_t2_kwh
WHERE total_power_export_kwh = 0
  AND total_power_export_t1_kwh + total_power_export_t2_kwh <> 0;

COMMIT;
