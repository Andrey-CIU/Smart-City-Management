# Smart City Management System

**Cyprus International University  /  CMPE343  /  Group 11  /  Fall 2026–2027**

City staff can use this PostgreSQL database to prioritize service requests, find sensors without readings, plan waste collection and compare energy use across districts. The demonstration runs on Supabase with 10 related tables and 51 fictional records.

[Read the report (PDF)](CMPE343%20Term%20Project.pdf) | [Download the Word report](CMPE343%20Term%20Project.docx) | [Browse the queries and results](documentation/project_report.md)

The sample covers Lefkoşa, Girne and Gazimağusa in Northern Cyprus. It includes a simulated air quality sensor at CIU in Haspolat. All figures and identities are fictional. Budgets and costs use Turkish lira (TRY).

## Project team

| Project member | Contribution |
| --- | --- |
| Andrey Solovyev | Led the project and developed the PostgreSQL database in Supabase. |
| Ayan Abilkhaiyr | Prepared the SQL queries and managed the sample data. |
| Dovlet Umarov | Designed the database structure and the entity–relationship diagram. |

## Database design

The [Chen diagram](documentation/ER_Diagram.md) shows 10 entities, 12 relationships and the key attributes. [Open the vector PDF](documentation/Smart-City-Chen-ERD.pdf) to zoom in.

[![Chen diagram of the Smart City database](documentation/Smart-City-Chen-ERD.svg)](documentation/Smart-City-Chen-ERD.pdf)

## Run the project

The project uses PostgreSQL 17 in Supabase, in the `public` schema. The hosted instance already contains the sample data. For an existing installation, start with step 3.

1. In a new, empty Supabase project, open **SQL Editor** and run [schema.sql](database/schema.sql) once. This defines the tables, constraints and indexes and enables row level security.
2. Run [sample_data.sql](database/sample_data.sql) once. It loads the tables in dependency order. A second run will conflict with unique values.
3. Run each of the 18 numbered SELECT statements in [queries.sql](database/queries.sql) separately. Compare the results with [the query guide](documentation/project_report.md). Generated UUIDs vary between installations. Rows with equal sort keys may appear in a different order.
4. To demonstrate data changes, run each example at the end of the queries file as a **complete block from BEGIN through ROLLBACK**. Each block displays the affected row and then undoes the change.

The schema enables row level security on all ten tables and defines no public access policies. Use the project's SQL Editor for the coursework demonstration. The sample names, emails, phone numbers and operational measurements are fictional.

## Report guide

| Section | Pages |
| --- | --- |
| Team, objectives, scope and assumptions | 1–2 |
| Chen diagrams and relationships | 3–4 |
| Data definition language and constraints | 5–7 |
| Sample inserts and transaction examples | 8–11 |
| Selected fields from every inserted record | 12–13 |
| Query objectives, SQL, result screenshots and interpretation | 14–22 |

