# HCMS project report

## Introduction and problem statement
Hostel complaints are usually handled verbally or in registers. This causes slow communication, unclear responsibility, no tracking and little history. HCMS is a web system for one hostel where students report issues, the warden assigns them and staff update progress.

## Objectives and scope
Register complaints online with a unique ID; let the warden prioritise and assign; let staff update progress; send in-app alerts; flag overdue work; keep history and feedback.
Out of scope: multiple hostels, mobile apps, AI classification, SMS/email, payments, chat.

## Functional requirements and modules
| Module | Functions |
|---|---|
| Authentication | Student registration, login, logout, hashed passwords, roles |
| Student | Submit (optional photo), track, history, feedback, reopen |
| Warden | View, search, filter, priority, assign, manage people, reports, CSV |
| Staff | Assigned tasks, remarks, status updates, completed work (filter by Resolved) |
| Notifications | New, assigned, status change, reopened, overdue |

## Requirements
Software: Windows 11, Python 3.10+, MySQL 8.0.16+, VS Code, a modern browser. Hardware: dual-core CPU, 4 GB RAM, 1 GB free disk.

## Workflow
Pending -> Assigned -> In Progress -> Resolved -> (optional) Reopened -> Assigned.
A complaint is overdue when it is not Resolved 48 hours after it was raised (configurable). Reopened complaints keep their original date.

## ER diagram
![ER diagram](ER_Diagram.png)

## Relational schema (PK first, FK marked *)
- Users(user_id, name, email, password_hash, role, phone, is_active, created_at)
- Students(student_id*, reg_no, hostel_block, room_no)
- Wardens(warden_id*, office_room)
- Maintenance_Staff(staff_id*, specialization)
- Complaints(complaint_id, student_id*, category, room_no, description, image, priority, status, created_at, resolved_at)
- Assignments(assignment_id, complaint_id*, staff_id*, warden_id*, assigned_at)
- Status_History(history_id, complaint_id*, status, changed_by*, remarks, changed_at)
- Feedback(feedback_id, complaint_id*, rating, comments, created_at)
- Notifications(notification_id, user_id*, complaint_id*, message, is_read, created_at)

## Relationships
Users 1:0..1 Students, Wardens, Maintenance_Staff. Student 1:N Complaints. Complaint 1:N Assignments, Status_History, Notifications; 1:0..1 Feedback. Staff 1:N Assignments. Warden 1:N Assignments. User 1:N Notifications and Status_History.

## Normalization
- 1NF: every column holds one value; history and assignments are separate rows, not lists.
- 2NF: every table has a single-column primary key, so no partial dependency is possible.
- 3NF: names and emails are stored only in Users; reg_no and block only in Students; staff skill only in Maintenance_Staff. The complaint code, student name and current staff are derived in the view, not stored.
- Deliberate choices: Complaints.room_no records where the fault was, which can differ from the student's present room. Complaints.status and resolved_at repeat facts found in Status_History to keep queries simple; triggers keep them consistent.

## Screenshots
Not included. Capture login, the three dashboards, a complaint page and reports after running the app.

## Data dictionary
Key: PRI primary, UNI unique, MUL indexed or foreign key. Allowed values (CHECK) are listed in schema.sql.

| Table | Column | Type | Null | Key | Default |
|---|---|---|---|---|---|
| Assignments | assignment_id | int(11) | NO | PRI |  |
| Assignments | complaint_id | int(11) | NO | MUL |  |
| Assignments | staff_id | int(11) | NO | MUL |  |
| Assignments | warden_id | int(11) | NO | MUL |  |
| Assignments | assigned_at | datetime | NO |  | current_timestamp() |
| Complaints | complaint_id | int(11) | NO | PRI |  |
| Complaints | student_id | int(11) | NO | MUL |  |
| Complaints | category | varchar(20) | NO |  |  |
| Complaints | room_no | varchar(10) | NO |  |  |
| Complaints | description | varchar(1000) | NO |  |  |
| Complaints | image | varchar(60) | YES |  |  |
| Complaints | priority | varchar(10) | NO |  | 'Medium' |
| Complaints | status | varchar(15) | NO | MUL | 'Pending' |
| Complaints | created_at | datetime | NO |  | current_timestamp() |
| Complaints | resolved_at | datetime | YES |  |  |
| Feedback | feedback_id | int(11) | NO | PRI |  |
| Feedback | complaint_id | int(11) | NO | UNI |  |
| Feedback | rating | int(11) | NO |  |  |
| Feedback | comments | varchar(500) | YES |  |  |
| Feedback | created_at | datetime | NO |  | current_timestamp() |
| Maintenance_Staff | staff_id | int(11) | NO | PRI |  |
| Maintenance_Staff | specialization | varchar(40) | NO |  |  |
| Notifications | notification_id | int(11) | NO | PRI |  |
| Notifications | user_id | int(11) | NO | MUL |  |
| Notifications | complaint_id | int(11) | NO | MUL |  |
| Notifications | message | varchar(200) | NO |  |  |
| Notifications | is_read | tinyint(4) | NO |  | 0 |
| Notifications | created_at | datetime | NO |  | current_timestamp() |
| Status_History | history_id | int(11) | NO | PRI |  |
| Status_History | complaint_id | int(11) | NO | MUL |  |
| Status_History | status | varchar(15) | NO |  |  |
| Status_History | changed_by | int(11) | NO | MUL |  |
| Status_History | remarks | varchar(300) | YES |  |  |
| Status_History | changed_at | datetime | NO |  | current_timestamp() |
| Students | student_id | int(11) | NO | PRI |  |
| Students | reg_no | varchar(20) | NO | UNI |  |
| Students | hostel_block | varchar(10) | NO |  |  |
| Students | room_no | varchar(10) | NO |  |  |
| Users | user_id | int(11) | NO | PRI |  |
| Users | name | varchar(80) | NO |  |  |
| Users | email | varchar(120) | NO | UNI |  |
| Users | password_hash | varchar(255) | NO |  |  |
| Users | role | varchar(10) | NO |  |  |
| Users | phone | varchar(15) | YES |  |  |
| Users | is_active | tinyint(4) | NO |  | 1 |
| Users | created_at | datetime | NO |  | current_timestamp() |
| Wardens | warden_id | int(11) | NO | PRI |  |
| Wardens | office_room | varchar(20) | NO |  |  |
