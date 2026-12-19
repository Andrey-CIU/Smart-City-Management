-- Smart City Management System: 18 SQL practice queries.
-- Run each SELECT query separately in Supabase SQL Editor.

-- 1. Residents with their districts (INNER JOIN)
select r.first_name,r.last_name,r.email,d.district_name
from residents r join districts d using(district_id)
order by d.district_name,r.last_name;

-- 2. Count residents in each district (GROUP BY)
select d.district_name,count(r.resident_id) as resident_count
from districts d left join residents r using(district_id)
group by d.district_id,d.district_name order by resident_count desc;

-- 3. Requests with resident and department information (multiple JOINs)
select sr.request_id,r.first_name||' '||r.last_name as resident,
       dep.department_name,sr.request_type,sr.priority,sr.status
from service_requests sr
join residents r using(resident_id)
join departments dep using(department_id)
order by sr.submitted_at desc;

-- 4. Number of requests by status
select status,count(*) as total
from service_requests group by status order by total desc;

-- 5. High and urgent unresolved requests
select request_id,request_type,priority,description
from service_requests
where priority in ('high','urgent') and status in ('submitted','in_progress')
order by case priority when 'urgent' then 1 else 2 end;

-- 6. Districts with above-average population (subquery)
select district_name,population
from districts
where population>(select avg(population) from districts);

-- 7. Average sensor reading by sensor type
select s.sensor_type,round(avg(sr.reading_value),2) as average_reading,
       count(*) as readings_count
from sensors s join sensor_readings sr using(sensor_id)
group by s.sensor_type order by s.sensor_type;

-- 8. Latest reading for every sensor (window function)
-- Sensors without readings are retained, with NULL values for reading columns.
select district_name,sensor_type,location_description,reading_value,unit,recorded_at
from (
  select d.district_name,s.sensor_type,s.location_description,
         sr.reading_value,sr.unit,sr.recorded_at,
         row_number() over(
           partition by s.sensor_id
           order by sr.recorded_at desc nulls last
         ) as rn
  from sensors s join districts d using(district_id)
  left join sensor_readings sr using(sensor_id)
) x where rn=1;

-- 9. Sensors that currently have no readings (NOT EXISTS)
select s.sensor_id,s.sensor_type,s.location_description
from sensors s
where not exists(select 1 from sensor_readings sr where sr.sensor_id=s.sensor_id);

-- 10. Waste bins requiring collection (threshold)
select b.bin_code,d.district_name,b.fill_level_percent
from waste_bins b join districts d using(district_id)
where b.fill_level_percent>=75 order by b.fill_level_percent desc;

-- 11. Waste collection cost and weight by district
select d.district_name,round(sum(wc.waste_weight_kg),2) as total_kg,
       round(sum(wc.collection_cost),2) as total_cost
from waste_collections wc
join waste_bins b using(bin_id)
join districts d using(district_id)
group by d.district_id,d.district_name order by total_cost desc;

-- 12. Traffic incidents by severity and district
select d.district_name,ti.severity,count(*) as incident_count
from traffic_incidents ti join districts d using(district_id)
group by d.district_name,ti.severity order by d.district_name,incident_count desc;

-- 13. Average energy use and total energy cost by district
select d.district_name,round(avg(ec.energy_kwh),2) as avg_kwh,
       round(sum(ec.cost),2) as total_cost
from energy_consumption ec join districts d using(district_id)
group by d.district_id,d.district_name order by total_cost desc;

-- 14. Buildings consuming more than the overall average (subquery)
select building_name,energy_kwh
from energy_consumption
where energy_kwh>(select avg(energy_kwh) from energy_consumption)
order by energy_kwh desc;

-- 15. Departments handling more than one request (HAVING)
select dep.department_name,count(sr.request_id) as request_count
from departments dep join service_requests sr using(department_id)
group by dep.department_id,dep.department_name
having count(sr.request_id)>1;

-- 16. Request resolution time in hours
select request_id,request_type,
       round((extract(epoch from (resolved_at-submitted_at))/3600)::numeric,2) as resolution_hours
from service_requests where resolved_at is not null
order by resolution_hours desc;

-- 17. Residents who have submitted at least one request (DISTINCT)
select distinct r.resident_id,r.first_name,r.last_name,r.email
from residents r join service_requests sr using(resident_id);

-- 18. Monthly energy consumption totals
select date_trunc('month',recorded_on)::date as month,
       round(sum(energy_kwh),2) as total_kwh,
       round(sum(cost),2) as total_cost
from energy_consumption
group by date_trunc('month',recorded_on)
order by month;

-- DML examples.
-- Run each transaction separately. RETURNING displays affected rows;
-- ROLLBACK restores the original sample data after each demonstration.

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
