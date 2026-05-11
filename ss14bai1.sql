create database ss14;
 use ss14;
CALL PayHospitalFee(1, 200000);


SELECT * FROM Wallets WHERE patient_id = 1;         
SELECT * FROM Patient_Invoices WHERE patient_id = 1; 

DROP PROCEDURE IF EXISTS PayHospitalFee;

DELIMITER //

CREATE PROCEDURE PayHospitalFee(IN p_patient_id INT, IN p_amount DECIMAL(18,2))
BEGIN
   
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL SET MESSAGE_TEXT = 'Lỗi hệ thống: Giao dịch đã được hủy bỏ và hoàn tác dữ liệu!';
    END;

    -- Bắt đầu giao dịch
    START TRANSACTION;

    -- Bước 1: Trừ tiền trong ví
    UPDATE Wallets 
    SET balance = balance - p_amount 
    WHERE patient_id = p_patient_id;

   
    UPDATE Patient_Invoices 
    SET total_due = total_due - p_amount 
    WHERE patient_id = p_patient_id;

  
    COMMIT;
END //

DELIMITER ;