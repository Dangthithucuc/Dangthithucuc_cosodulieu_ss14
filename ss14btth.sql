USE RikkeiClinicDB;
DROP PROCEDURE IF EXISTS ProcessEquipmentPurchase;

DELIMITER //

CREATE PROCEDURE ProcessEquipmentPurchase(
    IN p_patient_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_balance DECIMAL(18,2);
    DECLARE v_wallet_status VARCHAR(20);
    DECLARE v_total_cost DECIMAL(18,2);

  
    SELECT stock, price INTO v_stock, v_price 
    FROM Products WHERE product_id = p_product_id;

  
    SELECT balance, status INTO v_balance, v_wallet_status 
    FROM Wallets WHERE patient_id = p_patient_id;

   
    IF v_stock < p_quantity THEN
        SET p_message = 'Thất bại: Kho không đủ sản phẩm';
        
    ELSEIF v_wallet_status = 'Inactive' THEN
        SET p_message = 'Thất bại: Ví đang bị khóa';
        
    ELSE
        SET v_total_cost = p_quantity * v_price;
        
        IF v_balance < v_total_cost THEN
            SET p_message = 'Thất bại: Số dư ví không đủ';
        ELSE
         
            UPDATE Products 
            SET stock = stock - p_quantity 
            WHERE product_id = p_product_id;

            
            UPDATE Wallets 
            SET balance = balance - v_total_cost 
            WHERE patient_id = p_patient_id;

            SET p_message = 'Thành công: Đã xử lý đơn hàng';
        END IF;
    END IF;
END //

DELIMITER ;
SET @msg = '';


UPDATE Wallets SET balance = 1000000 WHERE patient_id = 1;
CALL ProcessEquipmentPurchase(1, 1, 1, @msg);
SELECT @msg AS Result;


CALL ProcessEquipmentPurchase(1, 1, 100, @msg);
SELECT @msg AS Result;


CALL ProcessEquipmentPurchase(2, 1, 1, @msg);
SELECT @msg AS Result;


CALL ProcessEquipmentPurchase(3, 1, 1, @msg);
SELECT @msg AS Result;

SELECT * FROM Products;
SELECT * FROM Wallets;