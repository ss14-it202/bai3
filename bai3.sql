USE RikkeiClinicDB;

DROP PROCEDURE IF EXISTS DispenseMedicine;

DELIMITER //

CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_total DECIMAL(18,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Loi: So luong ton kho khong du';
    END;

    START TRANSACTION;

    SELECT stock, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'So luong ton kho khong du';
    END IF;

    SET v_total = v_price * p_quantity;

    UPDATE Medicines
    SET stock = stock - p_quantity
    WHERE medicine_id = p_medicine_id;

    UPDATE Patient_Invoices
    SET total_due = total_due + v_total,
        last_updated = NOW()
    WHERE patient_id = p_patient_id;

    COMMIT;

    SET p_message = 'Da cap phat thanh cong';
END //

DELIMITER ;

-- th cap phat hop le

SELECT *
FROM Medicines
WHERE medicine_id = 1;

SELECT *
FROM Patient_Invoices
WHERE patient_id = 1;

CALL DispenseMedicine(1, 1, 2, @message);

SELECT @message;

SELECT *
FROM Medicines
WHERE medicine_id = 1;

SELECT *
FROM Patient_Invoices
WHERE patient_id = 1;

-- so lg vuot qua ton kho
SELECT *
FROM Medicines
WHERE medicine_id = 2;

SELECT *
FROM Patient_Invoices
WHERE patient_id = 2;

CALL DispenseMedicine(2, 2, 10, @message);

SELECT @message;

SELECT *
FROM Medicines
WHERE medicine_id = 2;

SELECT *
FROM Patient_Invoices
WHERE patient_id = 2;