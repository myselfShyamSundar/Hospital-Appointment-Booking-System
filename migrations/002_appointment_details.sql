-- Safe to run on an existing hospital_db. Existing appointments are preserved.
USE hospital_db;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'appointments' AND COLUMN_NAME = 'priority') = 0,
    'ALTER TABLE appointments ADD COLUMN priority VARCHAR(20) DEFAULT ''Medium''',
    'SELECT 1'
);
PREPARE migration_stmt FROM @sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'appointments' AND COLUMN_NAME = 'prescription') = 0,
    'ALTER TABLE appointments ADD COLUMN prescription VARCHAR(500) DEFAULT NULL',
    'SELECT 1'
);
PREPARE migration_stmt FROM @sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;
