CREATE TABLE RikkeiClinicDB;
USE RikkeiClinicDB;

-- PHẦN A: PHÂN TÍCH LỖI
-- Thử cập nhật lịch khám từ Pending sang Completed
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;
-- Trigger cũ sẽ chặn thao tác này dù đây là cập nhật hợp lệ.
-- Giải thích:
-- Phải dùng OLD.status để kiểm tra trạng thái cũ của lịch khám.
-- Vì OLD chứa dữ liệu trước khi UPDATE.
-- Nếu OLD.status = 'Completed' thì lịch khám đã đóng sổ và không được phép chỉnh sửa nữa.
-- PHẦN B: SỬA TRIGGER
-- Xóa trigger cũ
DROP TRIGGER IF EXISTS PreventStatusRevert;
DELIMITER //
-- Tạo lại trigger đúng logic
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Nếu lịch khám trước đó đã Completed
    -- thì chặn mọi thao tác UPDATE
    IF OLD.status = 'Completed' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám đã hoàn thành!';

    END IF;

END //
DELIMITER ;
-- =========================
-- KIỂM THỬ
-- =========================
-- Hợp lệ: Pending -> Completed
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;
-- Không hợp lệ: sửa lịch đã Completed
UPDATE Appointments
SET status = 'Cancelled'
WHERE appointment_id = 105;