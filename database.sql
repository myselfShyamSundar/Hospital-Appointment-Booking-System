DROP DATABASE IF EXISTS hospital_db;
CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE IF NOT EXISTS admins (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) UNIQUE,
    password VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS patients (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    age INT,
    gender VARCHAR(10),
    email VARCHAR(100) UNIQUE,
    password VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS doctors (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    specialization VARCHAR(100),
    experience INT,
    email VARCHAR(100) UNIQUE,
    password VARCHAR(255),
    available_slots VARCHAR(200)
);

CREATE TABLE IF NOT EXISTS appointments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    date DATE NOT NULL,
    time VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL,
    priority VARCHAR(20) DEFAULT 'Medium',
    prescription VARCHAR(500) DEFAULT NULL,
    active_slot TINYINT GENERATED ALWAYS AS
        (CASE WHEN status = 'Cancelled' THEN NULL ELSE 1 END) STORED,
    UNIQUE KEY uq_active_slot (doctor_id, date, time, active_slot),
    FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE CASCADE
);

-- Plain text password for admin since we haven't implemented hashing for them yet, but we will in the code.
-- For simplicity, let's insert hashed passwords directly if possible, or just 'admin123' and handle it.
-- We'll use plain 'admin123' and check plainly for admin, but use BCrypt for patients/doctors.
INSERT INTO admins (username, password) VALUES ('admin@gmail.com', 'admin123');


INSERT INTO doctors (name, specialization, experience, email, password, available_slots) VALUES
('Dr. Tilak Mehta', 'Cardiologist', 10, 'tilak@hospital.com', 'doc123', '10:00 AM, 11:00 AM, 12:00 PM'),
('Dr. Roshni Singh', 'Dentist', 8, 'roshni@hospital.com', 'doc123', '02:00 PM, 03:00 PM, 04:00 PM'),
('Dr. Khushi Gupta', 'Neurologist', 5, 'khushi@hospital.com', 'doc123', '03:00 PM, 04:00 PM, 05:00 PM'),
('Dr. Avinash Sharma', 'Pediatrician', 7, 'avinash@hospital.com', 'doc123', '09:00 AM, 10:00 AM, 11:00 AM');


