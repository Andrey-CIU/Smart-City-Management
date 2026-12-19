-- Fictional demonstration data for Smart City Management System.
-- Run once after schema.sql on a newly created, empty database.
-- Re-running this seed script will conflict with existing UNIQUE values.

insert into public.districts (district_name, area_km2, population) values
('Strovolos',25.00,70000),('Engomi',9.00,20000),('Lakatamia',30.00,40000);

insert into public.departments (department_name,contact_email,annual_budget) values
('Transport Department','transport@smartcity.example',850000),
('Environmental Services','environment@smartcity.example',620000),
('Public Works Department','publicworks@smartcity.example',1100000);

insert into public.residents (district_id,first_name,last_name,email,phone,registration_date)
select d.district_id,v.first_name,v.last_name,v.email,v.phone,v.registration_date::date
from (values
('Strovolos','Elena','Georgiou','elena.georgiou@example.com','+35799001001','2026-01-12'),
('Strovolos','Andreas','Michael','andreas.michael@example.com','+35799001002','2026-02-05'),
('Engomi','Maria','Nicolaou','maria.nicolaou@example.com','+35799001003','2026-03-18'),
('Engomi','George','Christou','george.christou@example.com','+35799001004','2026-04-02'),
('Lakatamia','Anna','Ioannou','anna.ioannou@example.com','+35799001005','2026-05-21'),
('Lakatamia','Nikos','Demetriou','nikos.demetriou@example.com','+35799001006','2026-06-11')
) v(district_name,first_name,last_name,email,phone,registration_date)
join public.districts d on d.district_name=v.district_name;

insert into public.service_requests
(resident_id,district_id,department_id,request_type,description,priority,status,submitted_at,resolved_at)
select r.resident_id,d.district_id,dep.department_id,v.request_type,v.description,v.priority,v.status,
v.submitted_at::timestamptz,case when v.status='resolved' then v.resolved_at::timestamptz end
from (values
('elena.georgiou@example.com','Strovolos','Public Works Department','Pothole','Repair a pothole near the main avenue','high','in_progress','2026-11-02 09:00+02',null),
('andreas.michael@example.com','Strovolos','Environmental Services','Waste','Overflowing public waste bin','medium','resolved','2026-10-20 10:00+02','2026-10-21 12:00+02'),
('maria.nicolaou@example.com','Engomi','Transport Department','Traffic light','Traffic light timing issue','urgent','submitted','2026-12-01 08:30+02',null),
('george.christou@example.com','Engomi','Public Works Department','Street lighting','Street light not working','low','resolved','2026-09-15 19:00+03','2026-09-17 11:00+03'),
('anna.ioannou@example.com','Lakatamia','Environmental Services','Illegal dumping','Illegal dumping reported near park','high','in_progress','2026-11-19 14:15+02',null),
('nikos.demetriou@example.com','Lakatamia','Transport Department','Road obstruction','Blocked lane due to road works','medium','submitted','2026-12-03 07:45+02',null)
) v(email,district_name,department_name,request_type,description,priority,status,submitted_at,resolved_at)
join public.residents r on r.email=v.email
join public.districts d on d.district_name=v.district_name
join public.departments dep on dep.department_name=v.department_name;

insert into public.sensors(district_id,sensor_type,location_description,installation_date,status)
select d.district_id,v.sensor_type,v.location_description,v.installation_date::date,v.status
from (values
('Strovolos','air_quality','Strovolos municipal park','2025-03-10','active'),
('Strovolos','noise','Strovolos central avenue','2025-04-15','active'),
('Engomi','air_quality','University area','2025-02-20','active'),
('Engomi','traffic','Makariou avenue junction','2025-06-01','maintenance'),
('Lakatamia','temperature','Lakatamia community park','2025-05-12','active'),
('Lakatamia','water','Municipal water facility','2025-07-08','active')
) v(district_name,sensor_type,location_description,installation_date,status)
join public.districts d on d.district_name=v.district_name;

insert into public.sensor_readings(sensor_id,reading_value,unit,recorded_at)
select s.sensor_id,v.reading_value,v.unit,v.recorded_at::timestamptz
from (values
('Strovolos','air_quality','Strovolos municipal park',42.5,'AQI','2026-12-10 08:00+02'),
('Strovolos','air_quality','Strovolos municipal park',55.2,'AQI','2026-12-11 08:00+02'),
('Strovolos','noise','Strovolos central avenue',63.0,'dB','2026-12-10 09:00+02'),
('Engomi','air_quality','University area',38.7,'AQI','2026-12-10 08:00+02'),
('Engomi','traffic','Makariou avenue junction',71.0,'vehicles/min','2026-12-10 17:00+02'),
('Lakatamia','temperature','Lakatamia community park',19.4,'C','2026-12-10 12:00+02'),
('Lakatamia','water','Municipal water facility',7.2,'pH','2026-12-10 12:00+02')
) v(district_name,sensor_type,location_description,reading_value,unit,recorded_at)
join public.districts d on d.district_name=v.district_name
join public.sensors s on s.district_id=d.district_id and s.sensor_type=v.sensor_type and s.location_description=v.location_description;

insert into public.waste_bins(district_id,bin_code,location_description,capacity_liters,fill_level_percent)
select d.district_id,v.bin_code,v.location_description,v.capacity_liters,v.fill_level_percent
from (values
('Strovolos','STR-001','Strovolos park entrance',1100,92),
('Strovolos','STR-002','Central avenue bus stop',800,48),
('Engomi','ENG-001','University main gate',1100,85),
('Engomi','ENG-002','Residential street 4',660,31),
('Lakatamia','LAK-001','Community sports centre',1100,76),
('Lakatamia','LAK-002','Municipal market',800,22)
) v(district_name,bin_code,location_description,capacity_liters,fill_level_percent)
join public.districts d on d.district_name=v.district_name;

insert into public.waste_collections(bin_id,department_id,collected_at,waste_weight_kg,collection_cost)
select b.bin_id,dep.department_id,v.collected_at::timestamptz,v.waste_weight_kg,v.collection_cost
from (values
('STR-001','2026-12-01 06:30+02',145.5,85),
('STR-002','2026-12-02 07:00+02',72.0,55),
('ENG-001','2026-12-03 06:45+02',130.2,80),
('ENG-002','2026-12-04 07:10+02',48.5,50),
('LAK-001','2026-12-05 06:20+02',118.0,75)
) v(bin_code,collected_at,waste_weight_kg,collection_cost)
join public.waste_bins b on b.bin_code=v.bin_code
join public.departments dep on dep.department_name='Environmental Services';

insert into public.traffic_incidents(district_id,reported_by,incident_type,severity,description,location_description,occurred_at,cleared_at)
select d.district_id,r.resident_id,v.incident_type,v.severity,v.description,v.location_description,
v.occurred_at::timestamptz,v.cleared_at::timestamptz
from (values
('Strovolos','elena.georgiou@example.com','Accident','high','Two-car collision reported','Strovolos central avenue','2026-12-02 08:15+02','2026-12-02 09:40+02'),
('Engomi','maria.nicolaou@example.com','Signal failure','moderate','Traffic signal malfunction','Makariou avenue junction','2026-12-05 17:10+02',null),
('Lakatamia','nikos.demetriou@example.com','Road works','low','Temporary lane closure','Lakatamia main road','2026-12-07 10:00+02','2026-12-07 15:30+02')
) v(district_name,email,incident_type,severity,description,location_description,occurred_at,cleared_at)
join public.districts d on d.district_name=v.district_name
left join public.residents r on r.email=v.email;

insert into public.energy_consumption(district_id,building_name,energy_kwh,cost,recorded_on)
select d.district_id,v.building_name,v.energy_kwh,v.cost,v.recorded_on::date
from (values
('Strovolos','Municipal Library',1250.50,312.63,'2026-11-01'),
('Strovolos','Sports Centre',2100.00,525.00,'2026-11-01'),
('Engomi','Community Hall',980.75,245.19,'2026-11-01'),
('Engomi','Public School',1850.00,462.50,'2026-11-01'),
('Lakatamia','Municipal Office',1420.25,355.06,'2026-11-01'),
('Lakatamia','Health Centre',1675.00,418.75,'2026-11-01')
) v(district_name,building_name,energy_kwh,cost,recorded_on)
join public.districts d on d.district_name=v.district_name;
