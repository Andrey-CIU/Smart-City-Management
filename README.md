# Smart City Management System

A PostgreSQL database project for managing core municipal services in a smart city. The database is hosted on Supabase.

## Modules
- Districts and residents
- Municipal departments and citizen service requests
- IoT sensors and sensor readings
- Smart waste bins and collection records
- Traffic incidents
- Public-building energy consumption

## Database
- Platform: Supabase (PostgreSQL 17)
- Project ref: `ccmywwdwcwafaoajozzi`
- Schema: `public`
- Tables: 10

## Repository structure
```
database/
  schema.sql
  sample_data.sql
  queries.sql
documentation/
  ER_Diagram.md
  project_report.md
```

## Setup
1. Create a Supabase project.
2. Open **SQL Editor**.
3. Run `database/schema.sql`.
4. Run `database/sample_data.sql` once on the newly created, empty database. Do not rerun it on an already seeded database.
5. Run individual SELECT or DML demonstration statements from `database/queries.sql`.

The schema enables Row Level Security on all tables. No public policies are created by default; configure authenticated policies before exposing application data through client APIs.

## Notes
All names, contact details, and records in the sample dataset are fictional and intended for coursework demonstrations.
