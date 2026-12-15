USE hcms;
-- 1. SELECT + WHERE + ORDER BY: open complaints, oldest first
SELECT complaint_id, category, status, created_at FROM Complaints WHERE status<>'Resolved' ORDER BY created_at;
-- 2. Aggregate + GROUP BY: complaints per category
SELECT category, COUNT(*) AS total FROM Complaints GROUP BY category;
-- 3. HAVING: students with 2 or more complaints
SELECT student_id, COUNT(*) AS total FROM Complaints GROUP BY student_id HAVING COUNT(*)>=2;
-- 4. INNER JOIN: complaint with student details
SELECT c.complaint_id, u.name, s.reg_no, c.category FROM Complaints c
INNER JOIN Students s ON s.student_id=c.student_id INNER JOIN Users u ON u.user_id=s.student_id;
-- 5. LEFT JOIN: all staff, including those with no assignments
SELECT u.name, COUNT(a.assignment_id) AS jobs FROM Maintenance_Staff m
JOIN Users u ON u.user_id=m.staff_id LEFT JOIN Assignments a ON a.staff_id=m.staff_id GROUP BY m.staff_id, u.name;
-- 6. Subquery with IN: students who gave a rating of 3 or less
SELECT name FROM Users WHERE user_id IN
 (SELECT c.student_id FROM Complaints c JOIN Feedback f USING(complaint_id) WHERE f.rating<=3);
-- 7. NOT EXISTS: complaints never assigned
SELECT complaint_id FROM Complaints c WHERE NOT EXISTS (SELECT 1 FROM Assignments a WHERE a.complaint_id=c.complaint_id);
-- 8. Overdue complaints (48 hours)
SELECT code, student, status, age_hours FROM v_complaints WHERE status<>'Resolved' AND age_hours>=48;
-- 9. AVG: average resolution time in hours
SELECT ROUND(AVG(TIMESTAMPDIFF(HOUR,created_at,resolved_at)),1) AS avg_hours FROM Complaints WHERE resolved_at IS NOT NULL;
-- 10. MIN, MAX, AVG of feedback ratings
SELECT MIN(rating), MAX(rating), ROUND(AVG(rating),2) FROM Feedback;
-- 11. VIEW usage
SELECT code, student, staff, priority, status FROM v_complaints ORDER BY complaint_id;
-- 12. Status timeline of one complaint
SELECT h.status, u.name, h.remarks, h.changed_at FROM Status_History h
JOIN Users u ON u.user_id=h.changed_by WHERE h.complaint_id=1 ORDER BY h.history_id;
-- 13. Correlated subquery: latest complaint of each student
SELECT student_id, complaint_id FROM Complaints c WHERE complaint_id=
 (SELECT MAX(complaint_id) FROM Complaints x WHERE x.student_id=c.student_id);
-- 14. UPDATE
UPDATE Users SET phone='9999999999' WHERE email='student1@hcms.test';
-- 15. INSERT and DELETE
INSERT INTO Users(name,email,password_hash,role) VALUES ('Temp','temp@hcms.test','disabled','student');
DELETE FROM Users WHERE email='temp@hcms.test';
-- 16. TRANSACTION with ROLLBACK: the change is undone
START TRANSACTION;
UPDATE Complaints SET priority='Critical' WHERE complaint_id=20;
ROLLBACK;
-- 17. TRANSACTION + STORED PROCEDURE + TRIGGERS
START TRANSACTION;
CALL sp_assign_complaint(17,3,1);
SELECT * FROM Status_History WHERE complaint_id=17;
ROLLBACK;
