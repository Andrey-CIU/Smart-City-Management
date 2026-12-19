# Smart City Management System — Project Report

## 1. Introduction
The Smart City Management System is a relational database designed to support municipal operations and data-driven city services. It centralizes information about districts, residents, municipal departments, service requests, IoT sensors, waste collection, traffic incidents, and public-building energy consumption.

## 2. Objectives
- Organize municipal information in a consistent relational database.
- Track and analyze citizen service requests.
- Store sensor measurements for environmental and traffic monitoring.
- Monitor smart waste-bin fill levels and collection costs.
- Analyze traffic incidents and public-building energy usage.
- Demonstrate relational database design and SQL querying.

## 3. Database design
The database contains 10 tables: districts, residents, departments, service_requests, sensors, sensor_readings, waste_bins, waste_collections, traffic_incidents, and energy_consumption. UUID primary keys and foreign keys maintain entity identity and referential integrity.

## 4. Integrity and security
The schema uses NOT NULL, UNIQUE, CHECK, DEFAULT, and foreign-key constraints. Indexes are added to frequently joined and filtered columns. Row Level Security is enabled on all tables; production access policies must be defined according to authenticated user roles before exposing records to application clients.

## 5. SQL functionality
The query set demonstrates INNER and LEFT JOIN, aggregation, GROUP BY, HAVING, ORDER BY, scalar and correlated subqueries, NOT EXISTS, DISTINCT, CASE, date/time calculations, and window functions. Separate transactional DML examples demonstrate INSERT, UPDATE, and DELETE and use ROLLBACK to preserve the sample dataset.

## 6. Sample dataset
The demonstration dataset uses fictional residents and records across three sample districts. It includes service requests, sensor readings, waste bins, collections, traffic incidents, and energy records.

## 7. Conclusion
The project provides a normalized relational foundation for a smart-city information system. It can be extended with authenticated user roles, a web dashboard, real sensor integrations, GIS coordinates, and operational reporting.

## 8. Deployment
The database is deployed on Supabase using PostgreSQL. The project reference is `ccmywwdwcwafaoajozzi`. SQL scripts are provided in the `database/` directory for reproducibility.

## 9. Academic submission note
Before submission, add the student's details, course/instructor information, screenshots of successful SQL execution in Supabase, and any specific formatting required by the instructor.
