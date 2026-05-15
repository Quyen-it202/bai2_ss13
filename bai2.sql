create database bai2_ss13;
use bai2_ss13;


CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(18,2) NOT NULL
);


CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);



CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending', -- 'Pending', 'Completed', 'Cancelled'
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Employees(employee_id)
);


INSERT INTO Employees (employee_id, full_name, position, salary) VALUES
(101, 'Dr. Hoang Minh', 'Doctor', 20000.00),
(102, 'Dr. Lan Anh', 'Doctor', 25000.00),
(103, 'Nurse Thu Ha', 'Nurse', 12000.00);



INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');


INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) VALUES
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'Completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');


-- trigger cũ

DELIMITER //
CREATE TRIGGER PreventStatusRevert 
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
	IF NEW.status = 'Completed' THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: không được phép thao tác trên lịch khám ! ';
	END IF;
END //
DELIMITER ;

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- Để kiểm tra xem một lịch khám trong quá khứ đã hoàn thành hay chưa, bạn phải dùng đối tượng OLD.
-- Vì nếu sử dụng NEW tức là trạng thái mới là Completed sẽ không được phép cật nhật, mà yêu cầu của đề là Tuyệt đối không được phép thay đổi trạng thái của những lịch khám đã 'Completed' -> dùng OLD.

-- Viết lệnh DROP để xóa Trigger cũ.
DROP TRIGGER PreventStatusRevert;


-- Viết lại Trigger PreventStatusRevert để chặn UPDATE

DELIMITER //
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
	IF OLD.status = 'Completed' THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: không được phép thao tác trên lịch khám!';
	END IF;
END //
DELIMITER ;

-- TEST ĐÚNG
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- TEST SAI
UPDATE Appointments
SET status = 'Pending'
WHERE appointment_id = 105;





