-- The CSV import of 2 June - 3 October 2025 read Dutch summer time as UTC,
-- so its rows are stored 2 hours too late. Move them back.
--
-- Imported rows are recognised by having no tariff, voltage or gas timestamp.
-- The EXISTS check looks for the last imported row at its original, wrong time.
-- Once the rows have moved it is gone, so running this again changes nothing.
UPDATE p1.meter_readings
SET created_at = created_at - interval '2 hours'
WHERE active_tariff = 0
  AND active_voltage_l1_v = 0
  AND gas_timestamp = 0
  AND created_at BETWEEN '2025-06-02 20:30:00+00' AND '2025-10-03 13:15:00+00'
  AND EXISTS (
    SELECT 1
    FROM p1.meter_readings
    WHERE active_tariff = 0
      AND active_voltage_l1_v = 0
      AND gas_timestamp = 0
      AND created_at = '2025-10-03 13:15:00+00'
  );
