-- Northern Cyprus demonstration dataset. All figures and identities are fictional.
-- Costs and budgets are in TRY. Energy uses a sample rate of 5 TRY per kWh.
-- Run once after schema.sql on a newly created, empty database.
-- Re-running this seed script will conflict with existing UNIQUE values.

insert into public.districts (district_name, area_km2, population) values
('Lefkoşa',480.00,129000),('Girne',640.00,81000),('Gazimağusa',960.00,90000);

insert into public.departments (department_name,contact_email,annual_budget) values
('Transport Department','transport@citync.example',85000000),
('Environmental Services','environment@citync.example',62000000),
('Public Works Department','publicworks@citync.example',110000000);

insert into public.residents (district_id,first_name,last_name,email,phone,registration_date)
select d.district_id,v.first_name,v.last_name,v.email,v.phone,v.registration_date::date
from (values
('Lefkoşa','Elif','Kaya','elif.kaya@example.com','+90 533 XXX 1001','2026-01-12'),
('Lefkoşa','Emre','Aydın','emre.aydin@example.com','+90 533 XXX 1002','2026-02-05'),
('Girne','Selin','Yıldız','selin.yildiz@example.com','+90 533 XXX 1003','2026-03-18'),
('Girne','Deniz','Aras','deniz.aras@example.com','+90 533 XXX 1004','2026-04-02'),
('Gazimağusa','Ece','Öztürk','ece.ozturk@example.com','+90 533 XXX 1005','2026-05-21'),
('Gazimağusa','Mert','Demir','mert.demir@example.com','+90 533 XXX 1006','2026-06-11')
) v(district_name,first_name,last_name,email,phone,registration_date)
join public.districts d on d.district_name=v.district_name;

insert into public.service_requests
(resident_id,district_id,department_id,request_type,description,priority,status,submitted_at,resolved_at)
select r.resident_id,d.district_id,dep.department_id,v.request_type,v.description,v.priority,v.status,
v.submitted_at::timestamptz,case when v.status='resolved' then v.resolved_at::timestamptz end
from (values
('elif.kaya@example.com','Lefkoşa','Public Works Department','Pothole','Pothole on Dereboyu','high','in_progress','2026-11-02 09:00+02',null),
('emre.aydin@example.com','Lefkoşa','Environmental Services','Waste','Full bin near CIU','medium','resolved','2026-10-20 10:00+02','2026-10-21 12:00+02'),
('selin.yildiz@example.com','Girne','Transport Department','Traffic light','Timing at Girne port junction','urgent','submitted','2026-12-01 08:30+02',null),
('deniz.aras@example.com','Girne','Public Works Department','Street lighting','Broken lamp in Karakum','low','resolved','2026-09-15 19:00+03','2026-09-17 11:00+03'),
('ece.ozturk@example.com','Gazimağusa','Environmental Services','Illegal dumping','Dumping near Gazimağusa park','high','in_progress','2026-11-19 14:15+02',null),
('mert.demir@example.com','Gazimağusa','Transport Department','Road obstruction','Blocked Gazimağusa ring road','medium','submitted','2026-12-03 07:45+02',null)
) v(email,district_name,department_name,request_type,description,priority,status,submitted_at,resolved_at)
join public.residents r on r.email=v.email
join public.districts d on d.district_name=v.district_name
join public.departments dep on dep.department_name=v.department_name;

insert into public.sensors(district_id,sensor_type,location_description,installation_date,status)
select d.district_id,v.sensor_type,v.location_description,v.installation_date::date,v.status
from (values
('Lefkoşa','air_quality','CIU campus, Haspolat','2025-03-10','active'),
('Lefkoşa','noise','Dereboyu, Lefkoşa','2025-04-15','active'),
('Girne','air_quality','Girne harbour','2025-02-20','active'),
('Girne','traffic','Girne port junction','2025-06-01','maintenance'),
('Gazimağusa','temperature','Gazimağusa city park','2025-05-12','active'),
('Gazimağusa','water','Maraş water station','2025-07-08','active')
) v(district_name,sensor_type,location_description,installation_date,status)
join public.districts d on d.district_name=v.district_name;

insert into public.sensor_readings(sensor_id,reading_value,unit,recorded_at)
select s.sensor_id,v.reading_value,v.unit,v.recorded_at::timestamptz
from (values
('Lefkoşa','air_quality','CIU campus, Haspolat',42.5,'AQI','2026-12-10 08:00+02'),
('Lefkoşa','air_quality','CIU campus, Haspolat',55.2,'AQI','2026-12-11 08:00+02'),
('Lefkoşa','noise','Dereboyu, Lefkoşa',63.0,'dB','2026-12-10 09:00+02'),
('Girne','air_quality','Girne harbour',38.7,'AQI','2026-12-10 08:00+02'),
('Girne','traffic','Girne port junction',71.0,'vehicles/min','2026-12-10 17:00+02'),
('Gazimağusa','temperature','Gazimağusa city park',19.4,'C','2026-12-10 12:00+02'),
('Gazimağusa','water','Maraş water station',7.2,'pH','2026-12-10 12:00+02')
) v(district_name,sensor_type,location_description,reading_value,unit,recorded_at)
join public.districts d on d.district_name=v.district_name
join public.sensors s on s.district_id=d.district_id and s.sensor_type=v.sensor_type and s.location_description=v.location_description;

insert into public.waste_bins(district_id,bin_code,location_description,capacity_liters,fill_level_percent)
select d.district_id,v.bin_code,v.location_description,v.capacity_liters,v.fill_level_percent
from (values
('Lefkoşa','LEF-001','CIU main gate',1100,92),
('Lefkoşa','LEF-002','Dereboyu bus stop',800,48),
('Girne','GIR-001','Girne harbour entrance',1100,85),
('Girne','GIR-002','Karakum bus stop',660,31),
('Gazimağusa','GZM-001','Gazimağusa sports hall',1100,76),
('Gazimağusa','GZM-002','Gazimağusa market',800,22)
) v(district_name,bin_code,location_description,capacity_liters,fill_level_percent)
join public.districts d on d.district_name=v.district_name;

insert into public.waste_collections(bin_id,department_id,collected_at,waste_weight_kg,collection_cost)
select b.bin_id,dep.department_id,v.collected_at::timestamptz,v.waste_weight_kg,v.collection_cost
from (values
('LEF-001','2026-12-01 06:30+02',145.5,850),
('LEF-002','2026-12-02 07:00+02',72.0,550),
('GIR-001','2026-12-03 06:45+02',130.2,800),
('GIR-002','2026-12-04 07:10+02',48.5,500),
('GZM-001','2026-12-05 06:20+02',118.0,750)
) v(bin_code,collected_at,waste_weight_kg,collection_cost)
join public.waste_bins b on b.bin_code=v.bin_code
join public.departments dep on dep.department_name='Environmental Services';

insert into public.traffic_incidents(district_id,reported_by,incident_type,severity,description,location_description,occurred_at,cleared_at)
select d.district_id,r.resident_id,v.incident_type,v.severity,v.description,v.location_description,
v.occurred_at::timestamptz,v.cleared_at::timestamptz
from (values
('Lefkoşa','elif.kaya@example.com','Accident','high','Collision on Dereboyu','Dereboyu, Lefkoşa','2026-12-02 08:15+02','2026-12-02 09:40+02'),
('Girne','selin.yildiz@example.com','Signal failure','moderate','Girne port signal fault','Girne port junction','2026-12-05 17:10+02',null),
('Gazimağusa','mert.demir@example.com','Road works','low','Ring road lane closure','Gazimağusa ring road','2026-12-07 10:00+02','2026-12-07 15:30+02')
) v(district_name,email,incident_type,severity,description,location_description,occurred_at,cleared_at)
join public.districts d on d.district_name=v.district_name
left join public.residents r on r.email=v.email;

insert into public.energy_consumption(district_id,building_name,energy_kwh,cost,recorded_on)
select d.district_id,v.building_name,v.energy_kwh,v.cost,v.recorded_on::date
from (values
('Lefkoşa','Lefkoşa Library',1250.50,6252.50,'2026-11-01'),
('Lefkoşa','Lefkoşa Sports Hall',2100.00,10500.00,'2026-11-01'),
('Girne','Girne Civic Hall',980.75,4903.75,'2026-11-01'),
('Girne','Girne School',1850.00,9250.00,'2026-11-01'),
('Gazimağusa','Gazimağusa Office',1420.25,7101.25,'2026-11-01'),
('Gazimağusa','Maraş Clinic',1675.00,8375.00,'2026-11-01')
) v(district_name,building_name,energy_kwh,cost,recorded_on)
join public.districts d on d.district_name=v.district_name;
