CREATE DATABASE  IF NOT EXISTS `bctransit`;
USE `bctransit`;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: bctransit
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `bus_route`
--
DROP TABLE IF EXISTS `bus_route`;

CREATE TABLE `bus_route` (
  `route_id` varchar(15) NOT NULL,
  `route_length` int DEFAULT NULL,
  `route_name` varchar(100) DEFAULT NULL UNIQUE,
  PRIMARY KEY (`route_id`)
);

--
-- Dumping data for table `bus_route`
--

LOCK TABLES `bus_route` WRITE;
/*!40000 ALTER TABLE `bus_route` DISABLE KEYS */;
/*!40000 ALTER TABLE `bus_route` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bus_stop`
--
DROP TABLE IF EXISTS `bus_stop`;

CREATE TABLE `bus_stop` (
  `stop_id` int NOT NULL,
  `latitude` float DEFAULT NULL,
  `longitude` float DEFAULT NULL,
  `stop_name` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`stop_id`)
);

DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `create_ratings_for_stop` AFTER INSERT ON `bus_stop` FOR EACH ROW BEGIN
		INSERT INTO ratings (stop_id, type)
		VALUES (NEW.stop_id, 'noise');
		INSERT INTO ratings (stop_id, type)
		VALUES (NEW.stop_id, 'cleanliness');
END */;;
DELIMITER ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `create_stop_accessibility` AFTER INSERT ON `bus_stop` FOR EACH ROW BEGIN
		INSERT INTO tf_accessibility (stop_id, name)
		VALUES (NEW.stop_id, 'wheelchair');
		INSERT INTO tf_accessibility (stop_id, name)
		VALUES (NEW.stop_id, 'shelter');
		INSERT INTO tf_accessibility (stop_id, name)
		VALUES (NEW.stop_id, 'trashcan');
		INSERT INTO tf_accessibility (stop_id, name)
		VALUES (NEW.stop_id, 'seating');
		INSERT INTO tf_accessibility (stop_id, name)
		VALUES (NEW.stop_id, 'sidewalk');
END */;;
DELIMITER ;

--
-- Table structure for table `privileged_user`
--
DROP TABLE IF EXISTS `privileged_user`;

CREATE TABLE `privileged_user` (
  `user_id` int NOT NULL,
  PRIMARY KEY (`user_id`),
  CONSTRAINT `privileged_user_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Table structure for table `proposed_changes`
--
DROP TABLE IF EXISTS `proposed_changes`;

CREATE TABLE `proposed_changes` (
  `user_id` int NOT NULL,
  `stop_id` int DEFAULT NULL,
  `date_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `status` enum('pending','approved','denied') DEFAULT 'pending',
  `description` varchar(200) DEFAULT NULL,
  `value` tinyint(1) DEFAULT NULL,
  `type` enum('wheelchair','shelter','trashcan','seating','sidewalk') NOT NULL,
  `reviewed_by` int DEFAULT NULL,
  PRIMARY KEY (`user_id`,`date_time`),
  KEY `stop_id` (`stop_id`),
  KEY `reviewed_by` (`reviewed_by`),
  CONSTRAINT `proposed_changes_ibfk_1` FOREIGN KEY (`stop_id`) REFERENCES `bus_stop` (`stop_id`),
  CONSTRAINT `proposed_changes_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`),
  CONSTRAINT `proposed_changes_ibfk_3` FOREIGN KEY (`reviewed_by`) REFERENCES `privileged_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Table structure for table `ratings`
--
DROP TABLE IF EXISTS `ratings`;

CREATE TABLE `ratings` (
  `stop_id` int NOT NULL,
  `type` enum('noise','cleanliness') NOT NULL,
  `count` int DEFAULT NULL,
  `sum` int DEFAULT NULL,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `average` double(10,2) GENERATED ALWAYS AS ((`sum` / `count`)) VIRTUAL,
  PRIMARY KEY (`stop_id`,`type`),
  CONSTRAINT `fk_ratings_stop` FOREIGN KEY (`stop_id`) REFERENCES `bus_stop` (`stop_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Table structure for table `route_stops`
--
DROP TABLE IF EXISTS `route_stops`;

CREATE TABLE `route_stops` (
  `stop_id` int NOT NULL,
  `route_id` varchar(15) NOT NULL,
  `position_index` int NOT NULL,
  PRIMARY KEY (`route_id`, `position_index`),
  KEY `FK_route` (`route_id`),
  CONSTRAINT `FK_route` FOREIGN KEY (`route_id`) REFERENCES `bus_route` (`route_id`),
  CONSTRAINT `FK_stop` FOREIGN KEY (`stop_id`) REFERENCES `bus_stop` (`stop_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Table structure for table `tf_accessibility`
--
DROP TABLE IF EXISTS `tf_accessibility`;

CREATE TABLE `tf_accessibility` (
  `stop_id` int NOT NULL,
  `name` enum('wheelchair','shelter','trashcan','seating','sidewalk') NOT NULL,
  `value` tinyint(1) DEFAULT NULL,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`stop_id`,`name`),
  CONSTRAINT `tf_accessibility_ibfk_1` FOREIGN KEY (`stop_id`) REFERENCES `bus_stop` (`stop_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Table structure for table `user`
--
DROP TABLE IF EXISTS `user`;

CREATE TABLE `user` (
  `user_id` int NOT NULL,
  `email` varchar(30) DEFAULT NULL,
  `password` varchar(25) DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping routines for database 'bctransit'
--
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

/* Copying the transaction version of privileged_update_change here so that it gets 
    loaded in when the container is created
*/

DROP PROCEDURE IF EXISTS `privileged_update_change`;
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
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED,
        READ WRITE;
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

    SELECT `stop_id`, `type`, `value`, `status`
    INTO v_stop_id, v_type, v_value, v_status
    FROM `proposed_changes`
    WHERE `user_id` = p_target_user_id
    AND `date_time` = p_date_time
    FOR UPDATE;

    IF v_status NOT IN ('pending') THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Cannot change the status of a proposal that has already been approved or denied.';
    END IF;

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

    COMMIT;

END ;;
DELIMITER ;

/* Automatically clean up old proposed changes */
DELIMITER ;;

CREATE EVENT remove_old_entries
ON SCHEDULE EVERY 1 DAY
STARTS '2026-12-01 02:00:00' DO
BEGIN
    DELETE FROM proposed_changes
    WHERE date_time < DATE_SUB(NOW(), INTERVAL 14 DAY)
    AND status <> 'pending';
END;;
DELIMITER ;

-- ==========================================
-- DATABASE ROLES & ACCESS HIERARCHY
-- ==========================================

CREATE ROLE IF NOT EXISTS 'viewer', 'privileged', 'admin';

-- Viewer privileges
GRANT SELECT ON bctransit.bus_route TO 'viewer';
GRANT SELECT ON bctransit.bus_stop TO 'viewer';
GRANT SELECT ON bctransit.route_stops TO 'viewer';
GRANT SELECT ON bctransit.ratings TO 'viewer';
GRANT SELECT ON bctransit.tf_accessibility TO 'viewer';
GRANT SELECT ON bctransit.proposed_changes TO 'viewer';
GRANT SELECT (user_id) ON bctransit.user TO 'viewer';
GRANT UPDATE (count, sum) ON bctransit.ratings TO 'viewer';
GRANT INSERT ON bctransit.proposed_changes TO 'viewer';

-- Privileged privileges
GRANT 'viewer' TO 'privileged';
GRANT EXECUTE ON PROCEDURE bctransit.privileged_update_change TO 'privileged';
GRANT SELECT ON bctransit.user TO 'privileged';
GRANT SELECT ON bctransit.privileged_user TO 'privileged';
GRANT UPDATE ON bctransit.proposed_changes TO 'privileged';
GRANT UPDATE ON bctransit.tf_accessibility TO 'privileged';

-- Admin privileges
GRANT 'privileged' TO 'admin';
GRANT ALL PRIVILEGES ON bctransit.* TO 'admin';

-- Creating Users and Role Assignments
CREATE USER IF NOT EXISTS 'bct_viewer'@'%' IDENTIFIED BY 'ViewerPass123!';
CREATE USER IF NOT EXISTS 'bct_priv'@'%' IDENTIFIED BY 'PrivPass123!';
CREATE USER IF NOT EXISTS 'bct_admin'@'%' IDENTIFIED BY 'AdminPass123!';

GRANT 'viewer' TO 'bct_viewer'@'%';
GRANT 'privileged' TO 'bct_priv'@'%';
GRANT 'admin' TO 'bct_admin'@'%';

SET DEFAULT ROLE ALL TO 'bct_viewer'@'%', 'bct_priv'@'%', 'bct_admin'@'%';
FLUSH PRIVILEGES;