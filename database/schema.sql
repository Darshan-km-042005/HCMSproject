DROP DATABASE IF EXISTS hcms;
CREATE DATABASE hcms CHARACTER SET utf8mb4;
USE hcms;

CREATE TABLE Users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(10) NOT NULL CHECK (role IN ('student','warden','staff')),
  phone VARCHAR(15),
  is_active TINYINT NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE Students (
  student_id INT PRIMARY KEY,
  reg_no VARCHAR(20) NOT NULL UNIQUE,
  hostel_block VARCHAR(10) NOT NULL,
  room_no VARCHAR(10) NOT NULL,
  FOREIGN KEY (student_id) REFERENCES Users(user_id) ON DELETE CASCADE
);
CREATE TABLE Wardens (
  warden_id INT PRIMARY KEY,
  office_room VARCHAR(20) NOT NULL,
  FOREIGN KEY (warden_id) REFERENCES Users(user_id) ON DELETE CASCADE
);
CREATE TABLE Maintenance_Staff (
  staff_id INT PRIMARY KEY,
  specialization VARCHAR(40) NOT NULL,
  FOREIGN KEY (staff_id) REFERENCES Users(user_id) ON DELETE CASCADE
);
CREATE TABLE Complaints (
  complaint_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  category VARCHAR(20) NOT NULL CHECK (category IN ('Electrical','Plumbing','Carpentry','Cleaning','Internet','Other')),
  room_no VARCHAR(10) NOT NULL,
  description VARCHAR(1000) NOT NULL,
  image VARCHAR(60),
  priority VARCHAR(10) NOT NULL DEFAULT 'Medium' CHECK (priority IN ('Low','Medium','High','Critical')),
  status VARCHAR(15) NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending','Assigned','In Progress','Resolved','Reopened')),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  resolved_at DATETIME,
  FOREIGN KEY (student_id) REFERENCES Students(student_id),
  INDEX idx_status (status, created_at)
);
CREATE TABLE Assignments (
  assignment_id INT AUTO_INCREMENT PRIMARY KEY,
  complaint_id INT NOT NULL,
  staff_id INT NOT NULL,
  warden_id INT NOT NULL,
  assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (complaint_id) REFERENCES Complaints(complaint_id) ON DELETE CASCADE,
  FOREIGN KEY (staff_id) REFERENCES Maintenance_Staff(staff_id),
  FOREIGN KEY (warden_id) REFERENCES Wardens(warden_id)
);
CREATE TABLE Status_History (
  history_id INT AUTO_INCREMENT PRIMARY KEY,
  complaint_id INT NOT NULL,
  status VARCHAR(15) NOT NULL,
  changed_by INT NOT NULL,
  remarks VARCHAR(300),
  changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (complaint_id) REFERENCES Complaints(complaint_id) ON DELETE CASCADE,
  FOREIGN KEY (changed_by) REFERENCES Users(user_id)
);
CREATE TABLE Feedback (
  feedback_id INT AUTO_INCREMENT PRIMARY KEY,
  complaint_id INT NOT NULL UNIQUE,
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comments VARCHAR(500),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (complaint_id) REFERENCES Complaints(complaint_id) ON DELETE CASCADE
);
CREATE TABLE Notifications (
  notification_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  complaint_id INT NOT NULL,
  message VARCHAR(200) NOT NULL,
  is_read TINYINT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (complaint_id) REFERENCES Complaints(complaint_id) ON DELETE CASCADE
);

-- VIEW: one readable row per complaint with its latest assignment
CREATE VIEW v_complaints AS
SELECT c.*, CONCAT('HCMS-', LPAD(c.complaint_id,5,'0')) AS code, su.name AS student,
       a.staff_id, mu.name AS staff,
       TIMESTAMPDIFF(HOUR, c.created_at, NOW()) AS age_hours
FROM Complaints c
JOIN Users su ON su.user_id = c.student_id
LEFT JOIN Assignments a ON a.assignment_id =
     (SELECT MAX(assignment_id) FROM Assignments WHERE complaint_id = c.complaint_id)
LEFT JOIN Users mu ON mu.user_id = a.staff_id;

DELIMITER $$
CREATE TRIGGER trg_complaint_new AFTER INSERT ON Complaints FOR EACH ROW
BEGIN
  INSERT INTO Status_History(complaint_id,status,changed_by,remarks,changed_at)
  VALUES (NEW.complaint_id, NEW.status, NEW.student_id, 'Complaint submitted', NEW.created_at);
  INSERT INTO Notifications(user_id,complaint_id,message)
  SELECT warden_id, NEW.complaint_id, CONCAT('New complaint HCMS-', LPAD(NEW.complaint_id,5,'0')) FROM Wardens;
END$$

CREATE TRIGGER trg_resolved_time BEFORE UPDATE ON Complaints FOR EACH ROW
BEGIN
  IF NEW.status <> OLD.status THEN
    SET NEW.resolved_at = IF(NEW.status='Resolved', NOW(), NULL);
  END IF;
END$$

-- The app sets @actor and @remarks before changing a status
CREATE TRIGGER trg_status_change AFTER UPDATE ON Complaints FOR EACH ROW
BEGIN
  IF NEW.status <> OLD.status THEN
    INSERT INTO Status_History(complaint_id,status,changed_by,remarks)
    VALUES (NEW.complaint_id, NEW.status, COALESCE(@actor, NEW.student_id), @remarks);
    INSERT INTO Notifications(user_id,complaint_id,message)
    VALUES (NEW.student_id, NEW.complaint_id, CONCAT('HCMS-', LPAD(NEW.complaint_id,5,'0'), ' is now ', NEW.status));
    IF NEW.status = 'Reopened' THEN
      INSERT INTO Notifications(user_id,complaint_id,message)
      SELECT warden_id, NEW.complaint_id, CONCAT('Reopened: HCMS-', LPAD(NEW.complaint_id,5,'0')) FROM Wardens;
    END IF;
  END IF;
END$$

CREATE TRIGGER trg_assigned AFTER INSERT ON Assignments FOR EACH ROW
BEGIN
  INSERT INTO Notifications(user_id,complaint_id,message)
  VALUES (NEW.staff_id, NEW.complaint_id, CONCAT('You were assigned HCMS-', LPAD(NEW.complaint_id,5,'0')));
END$$

-- STORED PROCEDURE (the caller controls the transaction)
CREATE PROCEDURE sp_assign_complaint(IN p_complaint INT, IN p_staff INT, IN p_warden INT)
BEGIN
  SET @actor = p_warden, @remarks = 'Assigned by warden';
  INSERT INTO Assignments(complaint_id,staff_id,warden_id) VALUES (p_complaint,p_staff,p_warden);
  UPDATE Complaints SET status='Assigned' WHERE complaint_id=p_complaint;
END$$
DELIMITER ;
