set autocommit = 0;
DELIMITER //
create procedure DispenseMedicine(IN p_patient_id INT, IN p_medicine_id INT, IN p_quantity INT, OUT status_message TEXT)
BEGIN
	START TRANSACTION;
    IF (select stock from medicines where medicine_id = p_medicine_id) < p_quantity THEN
			set status_message = 'Lỗi: Số lượng tồn kho không đủ';
        ROLLBACK;
    else
		update medicines set stock = stock - p_quantity where medicine_id = p_medicine_id;
        IF EXISTS (select 1 from patient_invoices where patient_id = p_patient_id) > 0 THEN
			update patient_invoices set total_due = total_due + p_quantity * (select price from medicines where medicine_id = p_medicine_id);
		ELSE
			insert into patient_invoices values
			(p_patient_id, (select price from medicines where medicine_id = p_medicine_id) * p_quantity, current_timestamp);
        END IF;
		set status_message = 'Đã cấp phát thành công';
        COMMIT;
    END IF;
END //
DELIMITER ;

CALL DispenseMedicine(2, 2, 3, @result_case1);

SELECT @result_case1 AS 'Trạng thái Ca 1'; 

SELECT * FROM medicines WHERE medicine_id = 2;
SELECT * FROM patient_invoices WHERE patient_id = 2;