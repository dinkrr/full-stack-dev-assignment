-- ============================================================================
-- Campus Voice Database User Setup Script
-- ============================================================================
-- Description: Creates database users and sets up proper permissions
-- Version: 1.0
-- Date: October 2025
-- Note: Run this as MySQL root user for security setup
-- ============================================================================

-- ============================================================================
-- CREATE APPLICATION USERS
-- ============================================================================

-- Create main application user
CREATE USER IF NOT EXISTS 'campusvoice_app'@'localhost' IDENTIFIED BY 'CampusVoice2025!';
CREATE USER IF NOT EXISTS 'campusvoice_app'@'%' IDENTIFIED BY 'CampusVoice2025!';

-- Create read-only user for reporting/analytics
CREATE USER IF NOT EXISTS 'campusvoice_readonly'@'localhost' IDENTIFIED BY 'ReadOnly2025!';
CREATE USER IF NOT EXISTS 'campusvoice_readonly'@'%' IDENTIFIED BY 'ReadOnly2025!';

-- Create backup user
CREATE USER IF NOT EXISTS 'campusvoice_backup'@'localhost' IDENTIFIED BY 'Backup2025!';

-- ============================================================================
-- GRANT PERMISSIONS TO APPLICATION USER
-- ============================================================================

-- Grant full access to campus_voice database for main app user
GRANT SELECT, INSERT, UPDATE, DELETE ON campus_voice.* TO 'campusvoice_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON campus_voice.* TO 'campusvoice_app'@'%';

-- Grant specific permissions for stored procedures
GRANT EXECUTE ON campus_voice.* TO 'campusvoice_app'@'localhost';
GRANT EXECUTE ON campus_voice.* TO 'campusvoice_app'@'%';

-- Grant CREATE TEMPORARY TABLES for complex queries
GRANT CREATE TEMPORARY TABLES ON campus_voice.* TO 'campusvoice_app'@'localhost';
GRANT CREATE TEMPORARY TABLES ON campus_voice.* TO 'campusvoice_app'@'%';

-- ============================================================================
-- GRANT PERMISSIONS TO READ-ONLY USER
-- ============================================================================

-- Grant read-only access for analytics/reporting
GRANT SELECT ON campus_voice.* TO 'campusvoice_readonly'@'localhost';
GRANT SELECT ON campus_voice.* TO 'campusvoice_readonly'@'%';

-- Grant execute on read-only procedures
GRANT EXECUTE ON PROCEDURE campus_voice.GetReviewStats TO 'campusvoice_readonly'@'localhost';
GRANT EXECUTE ON PROCEDURE campus_voice.GetComplaintStats TO 'campusvoice_readonly'@'localhost';
GRANT EXECUTE ON PROCEDURE campus_voice.GetStudentEngagement TO 'campusvoice_readonly'@'localhost';

-- ============================================================================
-- GRANT PERMISSIONS TO BACKUP USER
-- ============================================================================

-- Grant backup permissions
GRANT SELECT, LOCK TABLES ON campus_voice.* TO 'campusvoice_backup'@'localhost';
GRANT RELOAD, PROCESS ON *.* TO 'campusvoice_backup'@'localhost';

-- ============================================================================
-- SECURITY CONFIGURATIONS
-- ============================================================================

-- Set password expiration policies
ALTER USER 'campusvoice_app'@'localhost' PASSWORD EXPIRE INTERVAL 90 DAY;
ALTER USER 'campusvoice_app'@'%' PASSWORD EXPIRE INTERVAL 90 DAY;
ALTER USER 'campusvoice_readonly'@'localhost' PASSWORD EXPIRE INTERVAL 180 DAY;
ALTER USER 'campusvoice_readonly'@'%' PASSWORD EXPIRE INTERVAL 180 DAY;

-- Set connection limits
ALTER USER 'campusvoice_app'@'localhost' WITH MAX_CONNECTIONS_PER_HOUR 1000;
ALTER USER 'campusvoice_app'@'%' WITH MAX_CONNECTIONS_PER_HOUR 1000;
ALTER USER 'campusvoice_readonly'@'localhost' WITH MAX_CONNECTIONS_PER_HOUR 100;
ALTER USER 'campusvoice_readonly'@'%' WITH MAX_CONNECTIONS_PER_HOUR 100;

-- ============================================================================
-- FLUSH PRIVILEGES
-- ============================================================================
FLUSH PRIVILEGES;

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================

-- Show created users
SELECT User, Host FROM mysql.user WHERE User LIKE 'campusvoice%';

-- Show privileges for main app user
SHOW GRANTS FOR 'campusvoice_app'@'localhost';

-- Show privileges for readonly user
SHOW GRANTS FOR 'campusvoice_readonly'@'localhost';

-- ============================================================================
-- CONNECTION TEST COMMANDS
-- ============================================================================

-- Test connection commands (run these in separate terminal sessions):

-- Test main app user:
-- mysql -u campusvoice_app -p campus_voice

-- Test readonly user:
-- mysql -u campusvoice_readonly -p campus_voice

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
SELECT 'Database users created successfully!' AS status;
SELECT 'Users: campusvoice_app, campusvoice_readonly, campusvoice_backup' AS info;