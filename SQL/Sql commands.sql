CREATE DATABASE crm_db;
USE crm_db;
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    is_verified TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
);
DESC users;
CREATE TABLE pending_registrations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    otp_hash VARCHAR(255) NOT NULL,
    otp_expires_at DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
DESC pending_registrations;

USE crm_db;

SELECT
    id,
    full_name,
    email,
    password_hash,
    otp_hash,
    otp_expires_at,
    created_at
FROM pending_registrations;

USE crm_db;

SELECT
    id,
    full_name,
    email,
    otp_hash,
    otp_expires_at,
    created_at
FROM pending_registrations;

USE crm_db;

DELETE FROM pending_registrations
WHERE id > 0;

SELECT * FROM pending_registrations;


SELECT * FROM users;

USE crm_db;

CREATE TABLE password_resets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    email VARCHAR(150) NOT NULL,
    otp_hash VARCHAR(255) NOT NULL,
    otp_expires_at DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
DESCRIBE password_resets;

USE crm_db;

ALTER TABLE users
ADD COLUMN role VARCHAR(20) NOT NULL DEFAULT 'user';

UPDATE users
SET role = 'admin'
WHERE email = 'mohanlikhilabhiramnaidu@gmail.com';

SELECT id, full_name, email, role, is_verified
FROM users;

select * from users
select * from pending_registrations
select * from password_resets

USE crm_db;

DROP TABLE IF EXISTS pending_registrations;

DROP TABLE IF EXISTS password_resets;

USE crm_db;

ALTER TABLE users
ADD COLUMN role VARCHAR(20) NOT NULL DEFAULT 'user',
ADD COLUMN otp_hash VARCHAR(255) NULL,
ADD COLUMN otp_expires_at DATETIME NULL,
ADD COLUMN otp_purpose VARCHAR(30) NULL;]
USE crm_db;

DESCRIBE users;

ALTER TABLE users
ADD COLUMN otp_hash VARCHAR(255) NULL,
ADD COLUMN otp_expires_at DATETIME NULL,
ADD COLUMN otp_purpose VARCHAR(30) NULL;

DESCRIBE users;



USE crm_db;

CREATE TABLE requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    subject VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
);

DESCRIBE requests;

USE crm_db;

ALTER TABLE requests
ADD COLUMN department VARCHAR(100) NOT NULL AFTER subject;

USE crm_db;

ALTER TABLE users
ADD COLUMN phone VARCHAR(20) NULL,
ADD COLUMN profile_pic VARCHAR(255) NULL;


SELECT *
FROM users;

DESCRIBE requests;
ALTER TABLE requests MODIFY id INT NOT NULL AUTO_INCREMENT;
ALTER TABLE requests AUTO_INCREMENT = 2;

-- Set variable to the current max ID + 1
SET @max_id = (SELECT IFNULL(MAX(id), 0) + 1 FROM requests);

-- Resync AUTO_INCREMENT to avoid duplicate primary key collisions
ALTER TABLE requests AUTO_INCREMENT = @max_id;



SELECT COALESCE(MAX(id), 0) + 1 INTO @next_id FROM requests;
SET @sql_stmt = CONCAT('ALTER TABLE requests AUTO_INCREMENT = ', @next_id);
PREPARE stmt FROM @sql_stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

TRUNCATE TABLE requests;


CREATE TABLE activity_logs (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    action VARCHAR(100) NOT NULL,
    description TEXT NULL,
    ip_address VARCHAR(45) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE requests AUTO_INCREMENT = 1;




DESCRIBE users;
DESCRIBE requests;
DESCRIBE activity_logs;

DESCRIBE users;


ALTER TABLE users
ADD COLUMN status VARCHAR(20) NOT NULL DEFAULT 'active';

UPDATE users
SET status = 'active';

SELECT
    id,
    full_name,
    email,
    role,
    status,
    is_verified,
    created_at
FROM users;




TRUNCATE TABLE requests;

SHOW CREATE TABLE requests;
SHOW CREATE TABLE users;


SHOW TABLES;

DESCRIBE users;

DESCRIBE customers;

CREATE TABLE IF NOT EXISTS customers (
    id INT NOT NULL AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    phone VARCHAR(20) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_customers_email (email),
    INDEX idx_customers_name (name)
) ENGINE=InnoDB;
DESCRIBE customers;
SELECT * FROM customers;


TRUNCATE TABLE customers;

DESCRIBE activity_logs;


USE crm_DB;

ALTER TABLE users
ADD COLUMN otp_type VARCHAR(30) NULL;


DESCRIBE users;