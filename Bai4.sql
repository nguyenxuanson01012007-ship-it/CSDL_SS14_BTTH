DELIMITER //

CREATE PROCEDURE PayMedicalBill(
    IN p_patient_id INT,
    IN p_amount DECIMAL(15,2)
)
BEGIN

    DECLARE v_balance DECIMAL(15,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;

        SELECT 'Giao dich that bai - Da rollback du lieu' AS message;
    END;

    START TRANSACTION;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'So tien thanh toan phai lon hon 0';
    END IF;

    SELECT balance
    INTO v_balance
    FROM Wallets
    WHERE patient_id = p_patient_id;

    IF v_balance IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Benh nhan khong ton tai';
    END IF;

    IF v_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'So du vi khong du de thanh toan';
    END IF;

    UPDATE Wallets
    SET balance = balance - p_amount
    WHERE patient_id = p_patient_id;

    UPDATE Debts
    SET debt_amount = debt_amount - p_amount
    WHERE patient_id = p_patient_id;

    COMMIT;

    SELECT 'Thanh toan thanh cong' AS message;

END //

DELIMITER ;