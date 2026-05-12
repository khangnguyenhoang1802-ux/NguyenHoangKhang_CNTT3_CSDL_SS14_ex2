-- xóa thủ tục cũ
drop procedure if exists transferBed;

-- viết lại thủ tục mới bảo đảm toàn vẹn dữ liệu
DELIMITER //

create procedure transferBed(
	in p_patient_id int,
    in p_new_bed_id int
)
begin
    -- khai báo biến để kiểm tra trạng thái giường mới (phòng hờ lỗi)
    declare v_bed_check int;

    -- 1. bắt đầu giao dịch
    start transaction;

    -- thao tác 1: giải phóng giường cũ (đưa patient_id về null)
    update beds 
    set patient_id = null 
    where patient_id = p_patient_id;

    -- thao tác 2: gán bệnh nhân vào giường mới
    update beds 
    set patient_id = p_patient_id 
    where bed_id = p_new_bed_id;

    -- kiểm tra lại: xem giường mới đã được cập nhật đúng bệnh nhân chưa
    select count(*) into v_bed_check 
    from beds 
    where bed_id = p_new_bed_id and patient_id = p_patient_id;

    -- quyết định hoàn tất hay hủy bỏ
    if v_bed_check = 1 then
        -- thành công: chốt giao dịch
        commit;
    else
        -- thất bại (có thể do sai id giường): quay về trạng thái ban đầu
        rollback;
    end if;

end //

DELIMITER ;