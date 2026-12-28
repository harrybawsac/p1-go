-- CSV imports used to store 0 for the total active power.
-- Fill in the average power until the next reading, from the change in the
-- meter totals: kWh * 3600000 / seconds = W. Export counts as negative.
--
-- Only touches imported rows (no tariff, voltage or gas timestamp), because
-- 0 W can be a real live reading. Rows with no reading in the next 30 minutes
-- are left alone. Safe to run more than once. Requires 004 and 005.
UPDATE p1.meter_readings AS m
SET active_power_w = round((n.next_net - n.net) * 3600000 / n.seconds)
FROM (
  SELECT id, net,
         lead(net) OVER w AS next_net,
         extract(epoch FROM lead(created_at) OVER w - created_at)::numeric AS seconds
  FROM (
    SELECT id, created_at, total_power_import_kwh - total_power_export_kwh AS net
    FROM p1.meter_readings
  ) r
  WINDOW w AS (ORDER BY created_at, id)
) n
WHERE m.id = n.id
  AND m.active_power_w = 0
  AND m.active_tariff = 0
  AND m.active_voltage_l1_v = 0
  AND m.gas_timestamp = 0
  AND n.seconds > 0
  AND n.seconds <= 1800;
