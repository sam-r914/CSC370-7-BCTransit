/*!50003 DROP PROCEDURE IF EXISTS `privileged_update_change` */;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `privileged_update_change`(
    IN p_reviewer_id INT,
    IN p_target_user_id INT,
    IN p_date_time DATETIME,
    IN p_new_status VARCHAR(20)
)
BEGIN
    DECLARE v_stop_id INT;
    DECLARE v_type VARCHAR(20);
    DECLARE v_value TINYINT(1);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    SET TRANSACTION READ WRITE 
        ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION;

    IF NOT EXISTS (
        SELECT 1 FROM `privileged_user` WHERE `user_id` = p_reviewer_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Access Denied: Only a privileged user can make changes to a proposed change.';
    END IF;

    IF p_new_status NOT IN ('pending', 'approved', 'denied') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid status: must be pending, approved or denied.';
    END IF;

    SELECT `stop_id`, `type`, `value`
    INTO v_stop_id, v_type, v_value
    FROM `proposed_changes`
    WHERE `user_id` = p_target_user_id
    AND `date_time` = p_date_time;
    FOR UPDATE;

    IF v_stop_id IS NULL THEN 
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Proposed change not found.';
    END IF;

    UPDATE `proposed_changes`
    SET `status` = p_new_status,
    `reviewed_by` = p_reviewer_id
    WHERE `user_id` = p_target_user_id
    AND `date_time` = p_date_time;

    IF p_new_status = 'approved' AND v_stop_id IS NOT NULL THEN
        UPDATE `tf_accessibility`
        SET `value` = v_value 
        WHERE `stop_id` = v_stop_id AND `name` = v_type;
    END IF;

END ;;
DELIMITER ;