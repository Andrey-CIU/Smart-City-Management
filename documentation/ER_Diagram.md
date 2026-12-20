# Entity–relationship diagram

[Full-size diagram (PDF)](Smart-City-Chen-ERD.pdf) | [Scalable diagram (SVG)](Smart-City-Chen-ERD.svg) | [Table definitions](../database/schema.sql)

[![Smart City Management System in Chen notation](Smart-City-Chen-ERD.svg)](Smart-City-Chen-ERD.pdf)

## Reading the diagram

Rectangles represent entities, diamonds represent relationships and ovals represent attributes. An underlined attribute is a primary key. A double line indicates mandatory participation. The labels 1 and N show the maximum cardinality at each end.

The conceptual model shows 55 attributes and 12 relationships. In the relational schema, each relationship adds one foreign key column, for a total of 67 columns. Every table has a generated UUID primary key. Each parent can have zero or more child records.

## Mapping to PostgreSQL

| Parent table | Child table | Foreign key on child | Parents per child | On delete |
| --- | --- | --- | --- | --- |
| `departments` | `service_requests` | `department_id` | 1 | RESTRICT |
| `departments` | `waste_collections` | `department_id` | 1 | RESTRICT |
| `districts` | `energy_consumption` | `district_id` | 1 | RESTRICT |
| `districts` | `residents` | `district_id` | 1 | RESTRICT |
| `districts` | `sensors` | `district_id` | 1 | RESTRICT |
| `districts` | `service_requests` | `district_id` | 1 | RESTRICT |
| `districts` | `traffic_incidents` | `district_id` | 1 | RESTRICT |
| `districts` | `waste_bins` | `district_id` | 1 | RESTRICT |
| `residents` | `service_requests` | `resident_id` | 1 | RESTRICT |
| `residents` | `traffic_incidents` | `reported_by` | 0 or 1 | SET NULL |
| `sensors` | `sensor_readings` | `sensor_id` | 1 | CASCADE |
| `waste_bins` | `waste_collections` | `bin_id` | 1 | RESTRICT |

All twelve foreign keys use `ON UPDATE CASCADE`. An incident must have a district, but its reporter is optional. Deleting a resident who is referenced as a reporter sets that reference to NULL, provided no other constraint blocks the deletion. Deleting a sensor removes its readings.

A service request identifies the district where the issue occurred. That district may differ from the resident's home district.

