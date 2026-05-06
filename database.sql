DROP DATABASE IF EXISTS hospital_db;
CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE IF NOT EXISTS patients (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    age INT,
    gender VARCHAR(10),
    email VARCHAR(100) UNIQUE,
    password VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS doctors (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    specialization VARCHAR(100),
    experience INT,
    available_slots VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS appointments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    doctor_id INT,
    date DATE,
    time VARCHAR(20),
    status VARCHAR(20),
    FOREIGN KEY (patient_id) REFERENCES patients(id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

INSERT INTO patients (name, age, gender, email, password) VALUES
('Rahul Sharma', 22, 'Male', 'rahul@gmail.com', '1234'),
('Anita Verma', 25, 'Female', 'anita@gmail.com', '1234'),
('Riya Singh', 23, 'Female','riya@gamil.com','2345'),
('Swati', 23, 'Female','swati@gamil.com','2145');

INSERT INTO doctors (name, specialization, experience, available_slots) VALUES
('Dr. Tilak Mehta', 'Cardiologist', 10, '10AM-1PM'),
('Dr. Roshni Singh', 'Dentist', 8, '2PM-6PM'),
('Dr. Khushi Gupta', 'Neurologist', 5, '3PM-7PM'),
('Dr. Avinash  Sharma', 'Pediatrician', 7, '9AM-12PM'),
('Dr. Ravi singh', 'orthologist',5,'8AM-10AM');


INSERT INTO appointments (patient_id, doctor_id, date, time, status) VALUES
(1, 1, '2026-05-01', '10:00 AM', 'Booked');
