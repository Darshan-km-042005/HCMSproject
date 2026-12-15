USE hcms;
-- Every demo account uses the password hostel123
INSERT INTO Users(user_id,name,email,password_hash,role,phone) VALUES
(1,'Anita Rao','warden1@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','warden','9000000001'),
(2,'Suresh Kumar','warden2@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','warden','9000000002'),
(3,'Ravi','staff1@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','staff','9000000003'),
(4,'Mahesh','staff2@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','staff','9000000004'),
(5,'Imran','staff3@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','staff','9000000005'),
(6,'Lakshmi','staff4@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','staff','9000000006'),
(7,'Joseph','staff5@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','staff','9000000007'),
(8,'Aarav','student1@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','student','9000000008'),
(9,'Diya','student2@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','student','9000000009'),
(10,'Kiran','student3@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','student','9000000010'),
(11,'Meera','student4@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','student','9000000011'),
(12,'Nikhil','student5@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','student','9000000012'),
(13,'Pooja','student6@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','student','9000000013'),
(14,'Rahul','student7@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','student','9000000014'),
(15,'Sneha','student8@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','student','9000000015'),
(16,'Tarun','student9@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','student','9000000016'),
(17,'Varsha','student10@hcms.test','scrypt:32768:8:1$RXmZJEtPYvj7nn90$5b8505a094107e52b4812f29ec761e0bd2e5419b9b003b49431cd698e27ccb2ca5d7c97326137d25f2fc2c42d0ccb74c5463969d68d74706f46f7735e906593a','student','9000000017');
INSERT INTO Wardens VALUES (1,'W-01'),(2,'W-02');
INSERT INTO Maintenance_Staff VALUES (3,'Electrical'),(4,'Plumbing'),(5,'Carpentry'),(6,'Cleaning'),(7,'Internet');
INSERT INTO Students VALUES
(8,'1SI23CS001','A','108'),
(9,'1SI23CS002','A','109'),
(10,'1SI23CS003','A','110'),
(11,'1SI23CS004','A','111'),
(12,'1SI23CS005','A','112'),
(13,'1SI23CS006','B','113'),
(14,'1SI23CS007','B','114'),
(15,'1SI23CS008','B','115'),
(16,'1SI23CS009','B','116'),
(17,'1SI23CS010','B','117');
INSERT INTO Complaints(complaint_id,student_id,category,room_no,description,priority,created_at) VALUES
(1,8,'Electrical','108','Ceiling fan is not working in room 108','Low',NOW() - INTERVAL 140 HOUR),
(2,9,'Plumbing','109','Bathroom tap is leaking in room 109','Medium',NOW() - INTERVAL 133 HOUR),
(3,10,'Carpentry','110','Cupboard door hinge is broken in room 110','High',NOW() - INTERVAL 126 HOUR),
(4,11,'Cleaning','111','Corridor has not been cleaned in room 111','Critical',NOW() - INTERVAL 119 HOUR),
(5,12,'Internet','112','Wi-Fi keeps disconnecting in room 112','Low',NOW() - INTERVAL 112 HOUR),
(6,13,'Electrical','113','Ceiling fan is not working in room 113','Medium',NOW() - INTERVAL 105 HOUR),
(7,14,'Plumbing','114','Bathroom tap is leaking in room 114','High',NOW() - INTERVAL 98 HOUR),
(8,15,'Carpentry','115','Cupboard door hinge is broken in room 115','Critical',NOW() - INTERVAL 91 HOUR),
(9,16,'Cleaning','116','Corridor has not been cleaned in room 116','Low',NOW() - INTERVAL 84 HOUR),
(10,17,'Internet','117','Wi-Fi keeps disconnecting in room 117','Medium',NOW() - INTERVAL 77 HOUR),
(11,8,'Electrical','108','Ceiling fan is not working in room 108','High',NOW() - INTERVAL 70 HOUR),
(12,9,'Plumbing','109','Bathroom tap is leaking in room 109','Critical',NOW() - INTERVAL 63 HOUR),
(13,10,'Carpentry','110','Cupboard door hinge is broken in room 110','Low',NOW() - INTERVAL 56 HOUR),
(14,11,'Cleaning','111','Corridor has not been cleaned in room 111','Medium',NOW() - INTERVAL 49 HOUR),
(15,12,'Internet','112','Wi-Fi keeps disconnecting in room 112','High',NOW() - INTERVAL 42 HOUR),
(16,13,'Electrical','113','Ceiling fan is not working in room 113','Critical',NOW() - INTERVAL 35 HOUR),
(17,14,'Plumbing','114','Bathroom tap is leaking in room 114','Low',NOW() - INTERVAL 28 HOUR),
(18,15,'Carpentry','115','Cupboard door hinge is broken in room 115','Medium',NOW() - INTERVAL 21 HOUR),
(19,16,'Cleaning','116','Corridor has not been cleaned in room 116','High',NOW() - INTERVAL 14 HOUR),
(20,17,'Internet','117','Wi-Fi keeps disconnecting in room 117','Critical',NOW() - INTERVAL 7 HOUR);
-- Move complaints through the workflow (triggers write history and notifications)
CALL sp_assign_complaint(1,3,1);
CALL sp_assign_complaint(2,4,2);
CALL sp_assign_complaint(3,5,1);
CALL sp_assign_complaint(4,6,2);
CALL sp_assign_complaint(5,7,1);
CALL sp_assign_complaint(6,3,2);
CALL sp_assign_complaint(7,4,1);
CALL sp_assign_complaint(8,5,2);
CALL sp_assign_complaint(9,6,1);
CALL sp_assign_complaint(10,7,2);
CALL sp_assign_complaint(11,3,1);
CALL sp_assign_complaint(12,4,2);
CALL sp_assign_complaint(13,5,1);
CALL sp_assign_complaint(14,6,2);
CALL sp_assign_complaint(15,7,1);
CALL sp_assign_complaint(16,3,2);
SET @actor=3, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=1;
SET @actor=4, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=2;
SET @actor=5, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=3;
SET @actor=6, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=4;
SET @actor=7, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=5;
SET @actor=3, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=6;
SET @actor=4, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=7;
SET @actor=5, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=8;
SET @actor=6, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=9;
SET @actor=7, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=10;
SET @actor=3, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=11;
SET @actor=4, @remarks='Work started';
UPDATE Complaints SET status='In Progress' WHERE complaint_id=12;
SET @actor=3, @remarks='Issue fixed';
UPDATE Complaints SET status='Resolved' WHERE complaint_id=1;
SET @actor=4, @remarks='Issue fixed';
UPDATE Complaints SET status='Resolved' WHERE complaint_id=2;
SET @actor=5, @remarks='Issue fixed';
UPDATE Complaints SET status='Resolved' WHERE complaint_id=3;
SET @actor=6, @remarks='Issue fixed';
UPDATE Complaints SET status='Resolved' WHERE complaint_id=4;
SET @actor=7, @remarks='Issue fixed';
UPDATE Complaints SET status='Resolved' WHERE complaint_id=5;
SET @actor=3, @remarks='Issue fixed';
UPDATE Complaints SET status='Resolved' WHERE complaint_id=6;
SET @actor=4, @remarks='Issue fixed';
UPDATE Complaints SET status='Resolved' WHERE complaint_id=7;
SET @actor=5, @remarks='Issue fixed';
UPDATE Complaints SET status='Resolved' WHERE complaint_id=8;
-- Spread the timestamps over time for realistic history
UPDATE Status_History h JOIN Complaints c USING(complaint_id)
SET h.changed_at = c.created_at + INTERVAL (CASE h.status WHEN 'Assigned' THEN 1 WHEN 'In Progress' THEN 2 WHEN 'Resolved' THEN 5 ELSE 0 END) HOUR;
UPDATE Complaints SET resolved_at = created_at + INTERVAL 5 HOUR WHERE status='Resolved';
INSERT INTO Feedback(complaint_id,rating,comments) VALUES
(1,5,'Fixed quickly'),(2,4,'Good work'),(3,3,'Took some time'),(4,5,'Very clean now'),(5,4,'Wi-Fi is stable'),(6,2,'Fan is still noisy');
SET @actor=NULL, @remarks=NULL;
COMMIT;
