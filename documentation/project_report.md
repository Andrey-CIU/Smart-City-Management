# Smart City Management System

[Complete report with all 18 result screenshots (PDF)](../CMPE343%20Term%20Project.pdf) | [Word version](../CMPE343%20Term%20Project.docx) | [SQL queries](../database/queries.sql)

## Members and contributions

| Project member | Contribution |
| --- | --- |
| Andrey Solovyev | Led the project and developed the PostgreSQL database in Supabase. |
| Ayan Abilkhaiyr | Prepared the SQL queries and managed the sample data. |
| Dovlet Umarov | Designed the database structure and the entity–relationship diagram. |

## 1. Introduction

The project models three districts in Northern Cyprus, Lefkoşa, Girne and Gazimağusa. The database supports municipal staff responsible for service requests, environmental monitoring, waste collection, traffic incidents and energy use in public buildings. Six registered residents and three municipal departments appear in the fictional dataset. A resident's home district and the district of a reported issue may differ.

District areas and population figures are fictional. Profile counts measure registration in the sample. Each sensor type uses one unit in this sample. Costs and budgets use Turkish lira (TRY). The sample rate is TRY 5 per kWh. The six energy records cover one month, so they support building comparisons without establishing a trend.

## 2. Database

- [ER diagram in Chen notation](ER_Diagram.md) maps all 12 foreign keys to relationships.
- [Schema and constraints](../database/schema.sql) define 10 tables with generated UUIDs, checks, unique values, defaults and referential actions.
- [Sample data](../database/sample_data.sql) populates the tables. The last three blocks of [queries.sql](../database/queries.sql) demonstrate UPDATE, INSERT and DELETE with RETURNING and ROLLBACK.

| Table | Inserted rows |
| --- | ---: |
| `districts` | 3 |
| `residents` | 6 |
| `departments` | 3 |
| `service_requests` | 6 |
| `sensors` | 6 |
| `sensor_readings` | 7 |
| `waste_bins` | 6 |
| `waste_collections` | 5 |
| `traffic_incidents` | 3 |
| `energy_consumption` | 6 |
| **Total** | **51** |

## 3. Management queries

Each number matches the SQL script and the report. The page links lead to the corresponding result screenshots.

### 3.1 Residents with Their Districts

To retrieve a list of residents together with the names of the districts where they live.

```sql
SELECT
    r.first_name, r.last_name, r.email, d.district_name
FROM residents r
JOIN districts d USING (district_id)
ORDER BY d.district_name, r.last_name;
```

[Result on page 14](../CMPE343%20Term%20Project.pdf#page=14)   There are six registered residents across three districts.

### 3.2 Registered Residents in Each District

To count registered profiles in each district, including districts with no registrations. District population is stored separately.

```sql
SELECT
    d.district_name,
    COUNT(r.resident_id) AS resident_count
FROM districts d
LEFT JOIN residents r USING (district_id)
GROUP BY d.district_id, d.district_name
ORDER BY resident_count DESC;
```

[Result on page 14](../CMPE343%20Term%20Project.pdf#page=14)   Each district has two registered profiles. The population figures appear in Query 6.

### 3.3 Service Requests with Resident and Department Information

To display service requests along with the names of the residents who submitted them and the departments responsible for handling them.

```sql
SELECT
    sr.request_id,
    CONCAT(r.first_name, ' ', r.last_name) AS resident,
    dep.department_name, sr.request_type, sr.priority, sr.status
FROM service_requests sr
JOIN residents r USING (resident_id)
JOIN departments dep USING (department_id)
ORDER BY sr.submitted_at DESC;
```

[Result on page 15](../CMPE343%20Term%20Project.pdf#page=15)   The most recent request concerns a road obstruction assigned to the Transport Department.

### 3.4 Number of Requests by Status

To count service requests according to their current status and monitor the overall progress of city services.

```sql
SELECT
    status,
    COUNT(*) AS total
FROM service_requests
GROUP BY status
ORDER BY total DESC;
```

[Result on page 15](../CMPE343%20Term%20Project.pdf#page=15)   Two requests are awaiting action, two are in progress and two are resolved.

### 3.5 High and Urgent Unresolved Requests

To identify unresolved service requests with high or urgent priority so that important issues can be addressed first.

```sql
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
```

[Result on page 16](../CMPE343%20Term%20Project.pdf#page=16)   The traffic light issue is urgent. The pothole and illegal dumping cases have high priority.

### 3.6 Districts with Above-Average Population

To identify districts whose population is higher than the average population across all districts.

```sql
SELECT
    district_name,
    population
FROM districts
WHERE population > (
    SELECT AVG(population)
    FROM districts
);
```

[Result on page 16](../CMPE343%20Term%20Project.pdf#page=16)   Only Lefkoşa exceeds the mean of 100,000 people. Its recorded population is 129,000.

### 3.7 Average Sensor Reading by Sensor Type

To calculate the average sensor reading for each sensor type and evaluate environmental and infrastructure conditions.

```sql
SELECT
    s.sensor_type,
    ROUND(AVG(sr.reading_value), 2) AS average_reading,
    COUNT(*) AS readings_count
FROM sensors s
JOIN sensor_readings sr USING (sensor_id)
GROUP BY s.sensor_type
ORDER BY s.sensor_type;
```

[Result on page 17](../CMPE343%20Term%20Project.pdf#page=17)   The mean of three air quality measurements is 45.47 AQI. Each other type has one reading.

### 3.8 Latest Reading for Every Sensor

To display the latest measurement for each sensor and keep sensors that have no readings in the result.

```sql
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
```

[Result on page 17](../CMPE343%20Term%20Project.pdf#page=17)   All six sensors appear. The latest air quality reading at the CIU campus in Haspolat is 55.2 AQI.

### 3.9 Sensors Without Readings

To identify sensors that have not recorded any measurements, helping administrators detect potentially inactive or unreported sensors.

```sql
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
```

[Result on page 18](../CMPE343%20Term%20Project.pdf#page=18)   No sensors need investigation for missing measurement history.

### 3.10 Waste Bins Requiring Collection

To identify waste bins with a fill level of 75% or higher so that collection services can prioritize bins that need attention.

```sql
SELECT
    b.bin_code,
    d.district_name,
    b.fill_level_percent
FROM waste_bins b
JOIN districts d USING (district_id)
WHERE b.fill_level_percent >= 75
ORDER BY b.fill_level_percent DESC;
```

[Result on page 18](../CMPE343%20Term%20Project.pdf#page=18)   LEF-001 is 92% full, GIR-001 is 85% full and GZM-001 is 76% full.

### 3.11 Waste Collection Cost and Weight by District

To calculate the total collected waste weight and collection costs for each district.

```sql
SELECT
    d.district_name,
    ROUND(SUM(wc.waste_weight_kg), 2) AS total_kg,
    ROUND(SUM(wc.collection_cost), 2) AS total_cost
FROM waste_collections wc
JOIN waste_bins b USING (bin_id)
JOIN districts d USING (district_id)
GROUP BY d.district_id, d.district_name
ORDER BY total_cost DESC;
```

[Result on page 19](../CMPE343%20Term%20Project.pdf#page=19)   Lefkoşa has the largest total weight (217.50 kg) and the highest collection cost (TRY 1,400.00).

### 3.12 Traffic Incidents by Severity and District

To count traffic incidents in each district according to their severity and evaluate traffic-related problems across the city.

```sql
SELECT
    d.district_name,
    ti.severity,
    COUNT(*) AS incident_count
FROM traffic_incidents ti
JOIN districts d USING (district_id)
GROUP BY d.district_name, ti.severity
ORDER BY d.district_name, incident_count DESC;
```

[Result on page 19](../CMPE343%20Term%20Project.pdf#page=19)   Each district has one incident. The only high-severity incident occurred in Lefkoşa.

### 3.13 Average Energy Consumption and Total Cost by District

To calculate the average energy consumption and total energy costs for each district.

```sql
SELECT
    d.district_name,
    ROUND(AVG(ec.energy_kwh), 2) AS avg_kwh,
    ROUND(SUM(ec.cost), 2) AS total_cost
FROM energy_consumption ec
JOIN districts d USING (district_id)
GROUP BY d.district_id, d.district_name
ORDER BY total_cost DESC;
```

[Result on page 20](../CMPE343%20Term%20Project.pdf#page=20)   Lefkoşa has the highest average consumption (1,675.25 kWh) and total cost (TRY 16,752.50).

### 3.14 Buildings Consuming More Than the Average

To identify buildings whose energy consumption is higher than the overall average, helping administrators detect areas with potentially high energy usage.

```sql
SELECT
    building_name,
    energy_kwh
FROM energy_consumption
WHERE energy_kwh > (
    SELECT AVG(energy_kwh)
    FROM energy_consumption
)
ORDER BY energy_kwh DESC;
```

[Result on page 20](../CMPE343%20Term%20Project.pdf#page=20)   Lefkoşa Sports Hall, Girne School and Maraş Clinic each exceed the mean of 1,546.08 kWh.

### 3.15 Departments Handling More Than One Request

To identify departments responsible for more than one service request and evaluate the distribution of workload among city departments.

```sql
SELECT
    dep.department_name,
    COUNT(sr.request_id) AS request_count
FROM departments dep
JOIN service_requests sr USING (department_id)
GROUP BY dep.department_id, dep.department_name
HAVING COUNT(sr.request_id) > 1;
```

[Result on page 21](../CMPE343%20Term%20Project.pdf#page=21)   All three departments meet the threshold, with two requests each.

### 3.16 Service Request Resolution Time

To calculate how many hours were required to resolve each completed service request and evaluate the efficiency of service departments.

```sql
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
```

[Result on page 21](../CMPE343%20Term%20Project.pdf#page=21)   The street lighting case took 40 hours. The waste case took 26 hours.

### 3.17 Residents Who Have Submitted at Least One Request

To retrieve a list of residents who have submitted at least one service request to the city administration.

```sql
SELECT DISTINCT
    r.resident_id,
    r.first_name,
    r.last_name,
    r.email
FROM residents r
JOIN service_requests sr USING (resident_id);
```

[Result on page 22](../CMPE343%20Term%20Project.pdf#page=22)   All six registered residents have submitted at least one request.

### 3.18 Monthly Energy Consumption Statistics

To calculate the total energy consumption and associated costs for each month, supporting long-term energy monitoring and analysis.

```sql
SELECT
    DATE_TRUNC('month', recorded_on)::date AS month,
    ROUND(SUM(energy_kwh), 2) AS total_kwh,
    ROUND(SUM(cost), 2) AS total_cost
FROM energy_consumption
GROUP BY DATE_TRUNC('month', recorded_on)
ORDER BY month;
```

[Result on page 22](../CMPE343%20Term%20Project.pdf#page=22)   November 2026 totals 9,276.50 kWh at a cost of TRY 46,382.50.

