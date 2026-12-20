-- Smart City Management System | CMPE343 | Group 11
-- Run each numbered SELECT separately after loading sample_data.sql.
-- The result counts below refer to the 51 sample records.

-- 1. Residents with Their Districts
-- Expected: 6 rows.
SELECT
    r.first_name, r.last_name, r.email, d.district_name
FROM residents r
JOIN districts d USING (district_id)
ORDER BY d.district_name, r.last_name;

-- 2. Registered Residents in Each District
-- Expected: 3 rows.
SELECT
    d.district_name,
    COUNT(r.resident_id) AS resident_count
FROM districts d
LEFT JOIN residents r USING (district_id)
GROUP BY d.district_id, d.district_name
ORDER BY resident_count DESC;

-- 3. Service Requests with Resident and Department Information
-- Expected: 6 rows.
SELECT
    sr.request_id,
    CONCAT(r.first_name, ' ', r.last_name) AS resident,
    dep.department_name, sr.request_type, sr.priority, sr.status
FROM service_requests sr
JOIN residents r USING (resident_id)
JOIN departments dep USING (department_id)
ORDER BY sr.submitted_at DESC;

-- 4. Number of Requests by Status
-- Expected: 3 rows.
SELECT
    status,
    COUNT(*) AS total
FROM service_requests
GROUP BY status
ORDER BY total DESC;

-- 5. High and Urgent Unresolved Requests
-- Expected: 3 rows.
SELECT
    request_id,
    request_type,
    priority,
    description
FROM service_requests
WHERE priority IN ('high', 'urgent')
  AND status IN ('submitted', 'in_progress')
ORDER BY
    CASE priority
        WHEN 'urgent' THEN 1
        ELSE 2
    END;

-- 6. Districts with Above-Average Population
-- Expected: 1 row.
SELECT
    district_name,
    population
FROM districts
WHERE population > (
    SELECT AVG(population)
    FROM districts
);

-- 7. Average Sensor Reading by Sensor Type
-- Expected: 5 rows.
SELECT
    s.sensor_type,
    ROUND(AVG(sr.reading_value), 2) AS average_reading,
    COUNT(*) AS readings_count
FROM sensors s
JOIN sensor_readings sr USING (sensor_id)
GROUP BY s.sensor_type
ORDER BY s.sensor_type;

-- 8. Latest Reading for Every Sensor
-- Expected: 6 rows. Keep every sensor, including those without a reading.
SELECT district_name, sensor_type, location_description,
       reading_value, unit, recorded_at
FROM (
  SELECT d.district_name, s.sensor_type, s.location_description, sr.reading_value,
         sr.unit, sr.recorded_at, ROW_NUMBER() OVER (
           PARTITION BY s.sensor_id ORDER BY sr.recorded_at DESC NULLS LAST
         ) AS rn
  FROM sensors s JOIN districts d USING (district_id)
  LEFT JOIN sensor_readings sr USING (sensor_id)
) x WHERE rn = 1;

-- 9. Sensors Without Readings
-- Expected: 0 rows. Every sample sensor has at least one reading.
SELECT
    s.sensor_id,
    s.sensor_type,
    s.location_description
FROM sensors s
WHERE NOT EXISTS (
    SELECT 1
    FROM sensor_readings sr
    WHERE sr.sensor_id = s.sensor_id
);

-- 10. Waste Bins Requiring Collection
-- Expected: 3 rows.
SELECT
    b.bin_code,
    d.district_name,
    b.fill_level_percent
FROM waste_bins b
JOIN districts d USING (district_id)
WHERE b.fill_level_percent >= 75
ORDER BY b.fill_level_percent DESC;

-- 11. Waste Collection Cost and Weight by District
-- Expected: 3 rows.
SELECT
    d.district_name,
    ROUND(SUM(wc.waste_weight_kg), 2) AS total_kg,
    ROUND(SUM(wc.collection_cost), 2) AS total_cost
FROM waste_collections wc
JOIN waste_bins b USING (bin_id)
JOIN districts d USING (district_id)
GROUP BY d.district_id, d.district_name
ORDER BY total_cost DESC;

-- 12. Traffic Incidents by Severity and District
-- Expected: 3 rows.
SELECT
    d.district_name,
    ti.severity,
    COUNT(*) AS incident_count
FROM traffic_incidents ti
JOIN districts d USING (district_id)
GROUP BY d.district_name, ti.severity
ORDER BY d.district_name, incident_count DESC;

-- 13. Average Energy Consumption and Total Cost by District
-- Expected: 3 rows.
SELECT
    d.district_name,
    ROUND(AVG(ec.energy_kwh), 2) AS avg_kwh,
    ROUND(SUM(ec.cost), 2) AS total_cost
FROM energy_consumption ec
JOIN districts d USING (district_id)
GROUP BY d.district_id, d.district_name
ORDER BY total_cost DESC;

-- 14. Buildings Consuming More Than the Average
-- Expected: 3 rows.
SELECT
    building_name,
    energy_kwh
FROM energy_consumption
WHERE energy_kwh > (
    SELECT AVG(energy_kwh)
    FROM energy_consumption
)
ORDER BY energy_kwh DESC;

-- 15. Departments Handling More Than One Request
-- Expected: 3 rows.
SELECT
    dep.department_name,
    COUNT(sr.request_id) AS request_count
FROM departments dep
JOIN service_requests sr USING (department_id)
GROUP BY dep.department_id, dep.department_name
HAVING COUNT(sr.request_id) > 1;

-- 16. Service Request Resolution Time
-- Expected: 2 rows.
SELECT
    request_id,
    request_type,
    ROUND(
        (EXTRACT(EPOCH FROM (resolved_at - submitted_at)) / 3600)::numeric,
        2
    ) AS resolution_hours
FROM service_requests
WHERE resolved_at IS NOT NULL
ORDER BY resolution_hours DESC;

-- 17. Residents Who Have Submitted at Least One Request
-- Expected: 6 rows.
SELECT DISTINCT
    r.resident_id,
    r.first_name,
    r.last_name,
    r.email
FROM residents r
JOIN service_requests sr USING (resident_id);

-- 18. Monthly Energy Consumption Statistics
-- Expected: 1 row.
SELECT
    DATE_TRUNC('month', recorded_on)::date AS month,
    ROUND(SUM(energy_kwh), 2) AS total_kwh,
    ROUND(SUM(cost), 2) AS total_cost
FROM energy_consumption
GROUP BY DATE_TRUNC('month', recorded_on)
ORDER BY month;

-- Transaction examples
-- Execute one complete block at a time, including BEGIN and ROLLBACK.
-- Each example affects one row in the sample and restores the original data.

-- UPDATE example
begin;
update service_requests
set status='in_progress'
where request_type='Traffic light' and status='submitted'
returning request_id,request_type,status;
rollback;

-- INSERT example
begin;
insert into districts(district_name,area_km2,population)
values('DML Demo District',1.00,100)
returning *;
rollback;

-- DELETE example
begin;
delete from service_requests
where request_type='Traffic light' and status='submitted'
returning request_id,request_type,status;
rollback;

