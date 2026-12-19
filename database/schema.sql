-- Smart City Management System
-- PostgreSQL / Supabase schema
create extension if not exists pgcrypto;

create table public.districts (
  district_id uuid primary key default gen_random_uuid(),
  district_name varchar(100) not null unique,
  area_km2 numeric(8,2) not null check (area_km2 > 0),
  population integer not null default 0 check (population >= 0),
  created_at timestamptz not null default now()
);

create table public.residents (
  resident_id uuid primary key default gen_random_uuid(),
  district_id uuid not null references public.districts(district_id) on update cascade on delete restrict,
  first_name varchar(60) not null,
  last_name varchar(60) not null,
  email varchar(255) not null unique,
  phone varchar(30),
  registration_date date not null default current_date,
  created_at timestamptz not null default now()
);

create table public.departments (
  department_id uuid primary key default gen_random_uuid(),
  department_name varchar(120) not null unique,
  contact_email varchar(255) unique,
  annual_budget numeric(14,2) not null default 0 check (annual_budget >= 0),
  created_at timestamptz not null default now()
);

create table public.service_requests (
  request_id uuid primary key default gen_random_uuid(),
  resident_id uuid not null references public.residents(resident_id) on update cascade on delete restrict,
  district_id uuid not null references public.districts(district_id) on update cascade on delete restrict,
  department_id uuid not null references public.departments(department_id) on update cascade on delete restrict,
  request_type varchar(80) not null,
  description text not null,
  priority varchar(15) not null default 'medium' check (priority in ('low','medium','high','urgent')),
  status varchar(20) not null default 'submitted' check (status in ('submitted','in_progress','resolved','rejected')),
  submitted_at timestamptz not null default now(),
  resolved_at timestamptz,
  check (resolved_at is null or resolved_at >= submitted_at)
);

create table public.sensors (
  sensor_id uuid primary key default gen_random_uuid(),
  district_id uuid not null references public.districts(district_id) on update cascade on delete restrict,
  sensor_type varchar(40) not null check (sensor_type in ('air_quality','noise','temperature','traffic','water')),
  location_description varchar(200) not null,
  installation_date date not null default current_date,
  status varchar(15) not null default 'active' check (status in ('active','maintenance','inactive'))
);

create table public.sensor_readings (
  reading_id uuid primary key default gen_random_uuid(),
  sensor_id uuid not null references public.sensors(sensor_id) on update cascade on delete cascade,
  reading_value numeric(12,3) not null,
  unit varchar(20) not null,
  recorded_at timestamptz not null default now()
);

create table public.waste_bins (
  bin_id uuid primary key default gen_random_uuid(),
  district_id uuid not null references public.districts(district_id) on update cascade on delete restrict,
  bin_code varchar(30) not null unique,
  location_description varchar(200) not null,
  capacity_liters integer not null check (capacity_liters > 0),
  fill_level_percent numeric(5,2) not null default 0 check (fill_level_percent between 0 and 100),
  last_updated timestamptz not null default now()
);

create table public.waste_collections (
  collection_id uuid primary key default gen_random_uuid(),
  bin_id uuid not null references public.waste_bins(bin_id) on update cascade on delete restrict,
  department_id uuid not null references public.departments(department_id) on update cascade on delete restrict,
  collected_at timestamptz not null default now(),
  waste_weight_kg numeric(10,2) not null check (waste_weight_kg >= 0),
  collection_cost numeric(10,2) not null default 0 check (collection_cost >= 0)
);

create table public.traffic_incidents (
  incident_id uuid primary key default gen_random_uuid(),
  district_id uuid not null references public.districts(district_id) on update cascade on delete restrict,
  reported_by uuid references public.residents(resident_id) on update cascade on delete set null,
  incident_type varchar(60) not null,
  severity varchar(15) not null check (severity in ('low','moderate','high','critical')),
  description text,
  location_description varchar(200) not null,
  occurred_at timestamptz not null default now(),
  cleared_at timestamptz,
  check (cleared_at is null or cleared_at >= occurred_at)
);

create table public.energy_consumption (
  consumption_id uuid primary key default gen_random_uuid(),
  district_id uuid not null references public.districts(district_id) on update cascade on delete restrict,
  building_name varchar(150) not null,
  energy_kwh numeric(12,2) not null check (energy_kwh >= 0),
  cost numeric(12,2) not null check (cost >= 0),
  recorded_on date not null default current_date
);

create index idx_residents_district on public.residents(district_id);
create index idx_requests_district_status on public.service_requests(district_id, status);
create index idx_requests_department on public.service_requests(department_id);
create index idx_sensors_district_type on public.sensors(district_id, sensor_type);
create index idx_readings_sensor_time on public.sensor_readings(sensor_id, recorded_at desc);
create index idx_bins_district_fill on public.waste_bins(district_id, fill_level_percent desc);
create index idx_collections_date on public.waste_collections(collected_at desc);
create index idx_incidents_district_time on public.traffic_incidents(district_id, occurred_at desc);
create index idx_energy_district_date on public.energy_consumption(district_id, recorded_on desc);

alter table public.districts enable row level security;
alter table public.residents enable row level security;
alter table public.departments enable row level security;
alter table public.service_requests enable row level security;
alter table public.sensors enable row level security;
alter table public.sensor_readings enable row level security;
alter table public.waste_bins enable row level security;
alter table public.waste_collections enable row level security;
alter table public.traffic_incidents enable row level security;
alter table public.energy_consumption enable row level security;
