# 🏥 Hospital Appointment Booking System

![Java](https://img.shields.io/badge/Java-8%2B-orange.svg?style=for-the-badge&logo=java)
![Servlet](https://img.shields.io/badge/Jakarta--EE-Servlets%20%26%20JSP-blue.svg?style=for-the-badge)
![MySQL](https://img.shields.io/badge/MySQL-8.0-blue.svg?style=for-the-badge&logo=mysql&logoColor=white)
![Build](https://img.shields.io/badge/Build-Maven-red.svg?style=for-the-badge&logo=apachemaven)
![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)

A comprehensive, full-stack **Hospital Appointment Booking & Management System** built with **Java (Servlets & JSP)**, **MySQL**, and **Maven**. Designed for modern healthcare providers, this web application streamlines appointment scheduling, patient record tracking, doctor availability management, priority-based queuing, and automated PDF prescription/slip generation.

---

## 📑 Table of Contents
- [✨ Key Features](#-key-features)
- [🛠️ Tech Stack & Dependencies](#️-tech-stack--dependencies)
- [📊 System Architecture & Database Schema](#-system-architecture--database-schema)
- [📁 Directory Structure](#-directory-structure)
- [🚀 Quick Start & Installation Guide](#-quick-start--installation-guide)
  - [Prerequisites](#prerequisites)
  - [1. Clone Repository](#1-clone-repository)
  - [2. Database Setup](#2-database-setup)
  - [3. Configure Database Connection](#3-configure-database-connection)
  - [4. Build & Run Application](#4-build--run-application)
- [🔐 Default Login Credentials](#-default-login-credentials)
- [📜 PDF Generation](#-pdf-generation)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)

---

## ✨ Key Features

### 👨‍⚕️ 1. Doctor Management Module
- **Interactive Dashboard**: Real-time stats on pending appointments, completed sessions, and total patients.
- **Priority Queue Management**: View appointments color-coded by urgency level (*Low*, *Medium*, *High*, *Emergency*).
- **Digital Prescriptions**: Add & update diagnosis, medical advice, and prescriptions directly from the portal.
- **Dynamic Availability Slots**: Update personal available hours (e.g., `10:00 AM, 11:00 AM, 02:00 PM`) dynamically.
- **PDF Export**: Generate & download official PDF prescriptions powered by **iText PDF**.

### 🏥 2. Patient Portal
- **User Authentication**: Secure registration and password-protected login using **BCrypt** hashing.
- **Doctor Discovery**: Browse doctors by specialization, experience, and current slot availability.
- **Smart Appointment Booking**: Reserve specific time slots with custom priority tags.
- **Appointment History**: Track real-time status (`Pending`, `Approved`, `Completed`, `Cancelled`).
- **Downloadable Slips**: Download PDF confirmation slips for scheduled visits.

### 🛡️ 3. Admin Control Panel
- **System Metrics Overview**: Track total count of doctors, registered patients, and appointment statistics.
- **Doctor Onboarding**: Add new medical staff, assign specializations, experience levels, and initial login credentials.
- **Patient Management**: View registered patients and maintain system records.
- **Global Appointment Oversight**: Monitor all booked sessions across departments and cancel invalid requests.

---

## 🛠️ Tech Stack & Dependencies

### **Backend Core**
- **Language**: Java 8+
- **Architecture**: MVC (Model-View-Controller) Pattern
- **Server Technologies**: Java Servlets (3.1.0), JSP (JavaServer Pages), JSTL
- **Build Tool**: Apache Maven

### **Database & Security**
- **Database**: MySQL 8.0+
- **Database Driver**: `mysql-connector-java` (8.0.33)
- **Password Hashing**: `jBCrypt` (0.4) for secure patient & doctor password storage

### **Document & PDF Engine**
- **PDF Generation**: `iText PDF` (5.5.13.3) for generating digital prescriptions and booking receipts

### **Frontend & UI**
- **Markup & Styling**: HTML5, CSS3, JavaScript (ES6)
- **UI Components**: Modern responsive dark/light elements, FontAwesome Icons

---

## 📊 System Architecture & Database Schema

The system relies on a relational database design stored in MySQL. Below is an overview of the core entity relationships:

![ER Diagram](E%20R%20Diagram%20for%20the%20project.png)

### **Core Tables (`hospital_db`)**
1. **`admins`**: Stores administrative credentials (`id`, `username`, `password`).
2. **`patients`**: Manages patient profiles (`id`, `name`, `age`, `gender`, `email`, `password`).
3. **`doctors`**: Holds medical practitioner details (`id`, `name`, `specialization`, `experience`, `email`, `password`, `available_slots`).
4. **`appointments`**: Central transaction log (`id`, `patient_id`, `doctor_id`, `date`, `time`, `status`, `priority`, `prescription`).

---

## 📁 Directory Structure

```text
Hospital Appointment Booking System/
│
├── WebContent/                     # JSP Pages, HTML, CSS, & JS Web Assets
│   ├── css/                        # Custom stylesheets
│   ├── js/                         # Client-side JavaScript
│   ├── WEB-INF/                    # Deployment descriptor (web.xml)
│   ├── admin_dashboard.jsp         # Admin management interface
│   ├── admin_login.jsp             # Admin authentication portal
│   ├── appointments.jsp            # Patient appointment overview
│   ├── bookAppointment.jsp         # Appointment booking form
│   ├── doctor_dashboard.jsp        # Doctor session control & prescription management
│   ├── doctor_login.jsp            # Doctor authentication portal
│   ├── doctors.jsp                 # Doctor directory page
│   ├── index.html                  # Landing page
│   ├── login.jsp                   # Patient login page
│   └── register.jsp                # Patient registration page
│
├── src/                            # Java Source Files (MVC Architecture)
│   ├── dao/                        # Data Access Objects (AdminDAO, DoctorDAO, PatientDAO, AppointmentDAO)
│   ├── model/                      # Java Beans / Data Models (Admin, Doctor, Patient, Appointment)
│   ├── servlet/                    # Controller Servlets (Login, Booking, Prescription, PDF Export, etc.)
│   └── util/                       # Helper Utilities & DBConnection Manager
│
├── database.sql                    # Complete SQL Schema & Initial Seed Data
├── E R Diagram for the project.png # System Entity-Relationship Diagram
├── SRS.md                          # Software Requirements Specification
├── DFD_Requirements.md             # Data Flow Diagrams & Requirements
├── pom.xml                         # Maven Dependencies & Embedded Tomcat Configuration
└── README.md                       # Project Documentation
```

---

## 🚀 Quick Start & Installation Guide

### Prerequisites
Make sure you have the following installed on your local system:
- **JDK 8 or higher**: [Download Java](https://www.oracle.com/java/technologies/downloads/)
- **MySQL Server 8.0+**: [Download MySQL](https://dev.mysql.com/downloads/installer/)
- **Apache Maven 3.6+**: [Download Maven](https://maven.apache.org/download.cgi)
- **Apache Tomcat 8.5/9.0** *(Optional - Maven Tomcat plugin is pre-configured)*

---

### 1. Clone Repository
```bash
git clone https://github.com/myselfShyamSundar/Hospital-Appointment-Booking-System.git
cd Hospital-Appointment-Booking-System
```

---

### 2. Database Setup
1. Open your MySQL client (MySQL Workbench, Command Line, or DBeaver).
2. Execute the `database.sql` file provided in the repository root to create the database schema and seed default data:

```sql
SOURCE path/to/database.sql;
```

*Or manually run:*
```sql
CREATE DATABASE hospital_db;
USE hospital_db;
-- Execute script contents from database.sql
```

---

### 3. Configure Database Connection
Update the database connection details in `src/util/DBConnection.java` with your local MySQL credentials:

```java
private static final String URL = "jdbc:mysql://localhost:3306/hospital_db?useSSL=false&allowPublicKeyRetrieval=true";
private static final String USER = "root";       // Your MySQL username
private static final String PASSWORD = "password";   // Your MySQL password
```

---

### 4. Build & Run Application

#### Option A: Run using Maven Embedded Tomcat Plugin (Recommended)
You can run the web server directly without installing external Tomcat:

```bash
mvn clean compile tomcat7:run
```

Once started, open your browser and navigate to:
👉 **`http://localhost:8080/`**

#### Option B: Deploy via Eclipse / IntelliJ / Standalone Tomcat
1. Package the application into a `.war` file:
   ```bash
   mvn clean package
   ```
2. Deploy the generated `target/hospital-system.war` to your Apache Tomcat `webapps/` folder.
3. Start Tomcat and visit `http://localhost:8080/hospital-system/`.

---

## 🔐 Default Login Credentials

After importing `database.sql`, use the following initial credentials to log in:

### 🛡️ Admin Portal (`/admin_login.jsp`)
- **Username:** `admin@gmail.com`
- **Password:** `admin123`

### 👨‍⚕️ Doctor Portal (`/doctor_login.jsp`)
- **Doctor 1 (Cardiologist):** `tilak@hospital.com` | Password: `doc123`
- **Doctor 2 (Dentist):** `roshni@hospital.com` | Password: `doc123`
- **Doctor 3 (Neurologist):** `khushi@hospital.com` | Password: `doc123`
- **Doctor 4 (Pediatrician):** `avinash@hospital.com` | Password: `doc123`

### 🏥 Patient Portal (`/login.jsp`)
- Register a new patient account using the **Register Page** or log in with any newly created credentials.

---

## 📜 PDF Generation Features

The system supports automated PDF creation using **iText PDF**:
- **Prescription PDF**: Doctors can generate printable prescription cards for patients containing medical advice, drug prescriptions, date, and doctor credentials.
- **Appointment Receipt**: Patients can export an official booking confirmation slip for hospital check-in.

---

## 🤝 Contributing

Contributions are welcome! If you'd like to improve the project or add new features:
1. Fork the project.
2. Create your Feature Branch (`git checkout -b feature/AwesomeFeature`).
3. Commit your changes (`git commit -m 'Add some AwesomeFeature'`).
4. Push to the Branch (`git push origin feature/AwesomeFeature`).
5. Open a Pull Request.

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---
<p center="align">
  Crafted with ❤️ for healthcare automation & medical appointment efficiency.
</p>
