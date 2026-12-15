# SQL concepts and where to show them
| Concept | Location |
|---|---|
| CREATE TABLE, keys, UNIQUE, NOT NULL, CHECK, DEFAULT | schema.sql |
| INSERT, UPDATE, DELETE, SELECT, WHERE, ORDER BY | queries.sql 1, 14, 15 |
| Aggregates, GROUP BY, HAVING | queries.sql 2, 3, 9, 10 |
| INNER JOIN, LEFT JOIN | queries.sql 4, 5 |
| Subqueries (IN, NOT EXISTS, correlated) | queries.sql 6, 7, 13 |
| View `v_complaints` | schema.sql; queries 8, 11 |
| Stored procedure `sp_assign_complaint` | schema.sql; query 17 |
| Transactions | queries 16, 17; registration in routes/auth.py |

## Triggers
- trg_complaint_new: writes the first history row and notifies wardens.
- trg_resolved_time: sets or clears resolved_at.
- trg_status_change: records every status change and notifies the student (and wardens on reopen).
- trg_assigned: notifies the chosen staff member.

## Referential integrity
Deleting a complaint cascades to its assignments, history, feedback and notifications. A student with complaints or a staff member with assignments cannot be deleted (RESTRICT); disable the account instead.

## Viva tip
Demonstrate one assignment: the app calls one procedure, which inserts an assignment and updates the status; two triggers then write history and notifications. All of it commits or rolls back together.
