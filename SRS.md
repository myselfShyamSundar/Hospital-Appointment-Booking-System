# Software Requirements Specification (SRS)
## For HealthCare Plus - Hospital Appointment Booking System

---

### Document Control
| Detail | Value |
| :--- | :--- |
| **Project Name** | HealthCare Plus |
| **Document Version** | 1.0.0 |
| **Date** | May 23, 2026 |
| **Status** | Approved / Baseline |
| **Core Technology Stack** | Java (Servlets, JSP), JDBC, MySQL, Maven, iText PDF |
| **Target Server** | Apache Tomcat 7+ (Embedded / External) |

---

## 1. Introduction

### 1.1 Purpose
This document provides a comprehensive detail of the functional, non-functional, and database requirements for **HealthCare Plus**, a web-based Hospital Appointment Booking System. It serves as a blueprint for developers, database administrators, system testers, and stakeholders involved in the deployment and scaling of the system.

### 1.2 Scope
**HealthCare Plus** is designed to bridge the communication gap between patients, medical specialists, and clinic administrators. The system allows:
- **Patients** to securely register, search for doctors, book real-time appointment slots based on availability, view appointment logs, and download PDF medical/appointment slips.
- **Doctors** to log in, view their schedule, and manage appointment requests (Confirm/Cancel).
- **Administrators** to manage doctor records, monitor all users, view global system statistics, and ensure flawless operational workflows.

### 1.3 Intended Audience
- **Developers:** To understand business logic, servlet endpoints, and DAO mappings.
- **Database Administrators (DBAs):** To manage MySQL schemas, relationships, and foreign keys.
- **System Evaluators / Examiners:** To inspect system structure, use cases, and technical compliance.

---

## 2. Overall Description

### 2.1 Product Perspective
HealthCare Plus is a modular MVC (Model-View-Controller) web application. The frontend uses JavaServer Pages (JSP) and standard CSS for dynamic rendering. The controller layer consists of lightweight Java Servlets managing request routing and data manipulation. The persistence layer operates through native Data Access Objects (DAOs) using Java Database Connectivity (JDBC) for database operations.

```mermaid
graph TD
    A[Client Browser] <-->|HTTP Request / Response| B[JSP / HTML Views]
    B <-->|Form Data / URL Actions| C[Java Servlets Controllers]
    C <-->|Data Transfer Objects| D[Java DAOs Persistence Layer]
    D <-->|JDBC Calls| E[(MySQL Database)]
    C -.->|iText Library| F[Generated PDF Receipts]
```

### 2.2 System Features & Roles
The system accommodates three distinct user classes:

```mermaid
usecaseDiagram
    actor Patient
    actor Doctor
    actor Administrator
    
    rect rgb(240, 248, 255)
        note right of Patient : Patient Use Cases
        Patient --> (Register Account)
        Patient --> (Login)
        Patient --> (Search & View Doctors)
        Patient --> (Book Appointment Slots)
        Patient --> (View Scheduled Appointments)
        Patient --> (Download PDF Slip)
    end
    
    rect rgb(255, 240, 245)
        note right of Doctor : Doctor Use Cases
        Doctor --> (Login)
        Doctor --> (View Assigned Schedule)
        Doctor --> (Confirm/Cancel Bookings)
    end
    
    rect rgb(245, 255, 240)
        note right of Administrator : Administrator Use Cases
        Administrator --> (System Authentication)
        Administrator --> (Monitor Patient Registry)
        Administrator --> (Add / Edit Doctor Rosters)
        Administrator --> (Track Overall Analytics)
    end
```

### 2.3 Operating Environment
- **Operating System:** Platform independent (Windows, Linux, macOS)
- **Web Server:** Apache Tomcat 7.0 / 8.5 / 9.0
- **Database Engine:** MySQL Server 5.7 or 8.0+
- **Java Runtime Environment (JRE):** JDK 1.8 (Java 8) or higher
- **Build Automation:** Maven 3.6+

---

## 3. Database Design & Entity-Relationship

### 3.1 Entity-Relationship (ER) Schema
The relational schema ensures data integrity through normalized relations and cascading foreign keys.

```mermaid
erDiagram
    admins {
        int id PK
        varchar username UK
        varchar password
    }
    patients {
        int id PK
        varchar name
        int age
        varchar gender
        varchar email UK
        varchar password
    }
    doctors {
        int id PK
        varchar name
        varchar specialization
        int experience
        varchar email UK
        varchar password
        varchar available_slots
    }
    appointments {
        int id PK
        int patient_id FK
        int doctor_id FK
        date date
        varchar time
        varchar status
    }
    
    patients ||--o{ appointments : "books"
    doctors ||--o{ appointments : "attends"
```

### 3.2 Data Dictionary

#### Table: `admins`
Stores the login credentials for system administrators.
| Column | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | INT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier for each admin |
| `username` | VARCHAR(100) | UNIQUE, NOT NULL | Login username |
| `password` | VARCHAR(255) | NOT NULL | Plain/Hashed authentication key |

#### Table: `patients`
Stores registered patient accounts.
| Column | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | INT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier for the patient |
| `name` | VARCHAR(100) | NOT NULL | Full name of the patient |
| `age` | INT | NOT NULL | Age in years |
| `gender` | VARCHAR(10) | NOT NULL | Gender orientation (Male/Female/Other) |
| `email` | VARCHAR(100) | UNIQUE, NOT NULL | Email address used for login |
| `password` | VARCHAR(255) | NOT NULL | Secure salted password hashed using jBCrypt |

#### Table: `doctors`
Stores professional data and active slot availability schedules for clinical specialists.
| Column | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | INT | PRIMARY KEY, AUTO_INCREMENT | Unique specialist ID |
| `name` | VARCHAR(100) | NOT NULL | Doctor's professional name |
| `specialization` | VARCHAR(100) | NOT NULL | Medical specialty (e.g. Cardiologist, Dentist) |
| `experience` | INT | NOT NULL | Total years of medical experience |
| `email` | VARCHAR(100) | UNIQUE, NOT NULL | Official login email |
| `password` | VARCHAR(255) | NOT NULL | Hashed security key |
| `available_slots` | VARCHAR(200) | NOT NULL | Comma-separated time intervals (e.g., '10:00 AM, 11:00 AM') |

#### Table: `appointments`
Maintains records of bookings made by patients with specific doctors.
| Column | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | INT | PRIMARY KEY, AUTO_INCREMENT | Unique appointment reference |
| `patient_id` | INT | FOREIGN KEY (patients.id) ON DELETE CASCADE | Associated patient |
| `doctor_id` | INT | FOREIGN KEY (doctors.id) ON DELETE CASCADE | Target consulting doctor |
| `date` | DATE | NOT NULL | Day of appointment |
| `time` | VARCHAR(20) | NOT NULL | Selected slot time |
| `status` | VARCHAR(20) | DEFAULT 'Pending' | Booking state: `Pending`, `Confirmed`, `Cancelled` |

---

## 4. Functional Requirements

### 4.1 Authentication & Registration Modules
- **FR-AUTH-01:** The system shall allow new patients to register by validating fields like name, age, gender, email (must be unique), and password.
- **FR-AUTH-02:** Passwords for patients and doctors must be hashed using **jBCrypt** with an appropriate work factor before database insertion to prevent unauthorized exposure.
- **FR-AUTH-03:** The system must provide role-based login interfaces (`login.jsp`, `doctor_login.jsp`, `admin_login.jsp`) and establish dedicated HTTP Sessions for authenticated sessions.
- **FR-AUTH-04:** A centralized `LogoutServlet` must invalidate the active user session and redirect the user back to the public homepage.

### 4.2 Patient Dashboard & Portal Modules
- **FR-PAT-01:** Upon successful login, the patient dashboard (`dashboard.jsp`) should display personalized greetings and provide rapid links to book appointments or view logs.
- **FR-PAT-02:** Patients shall be able to browse a comprehensive roster of available doctors, complete with details on experience and specializations.
- **FR-PAT-03:** The booking interface (`bookAppointment.jsp`) must query the database to fetch active doctor availability and allow slot scheduling.
- **FR-PAT-04:** Patients must be able to view their complete appointment history, including current statuses (`Pending`, `Confirmed`, `Cancelled`).
- **FR-PAT-05:** **PDF Ticket Download:** The patient can click "Download" to fetch a dynamic PDF appointment ticket generated on the fly via the `DownloadPrescriptionServlet` utilizing the `iText` library.

### 4.3 Doctor Portal Modules
- **FR-DOC-01:** Doctors must be able to securely log in to access the `doctor_dashboard.jsp`.
- **FR-DOC-02:** The system must display a real-time list of all appointments scheduled for the logged-in doctor.
- **FR-DOC-03:** **Appointment Management:** The doctor shall have controls to change the status of an appointment to either `Confirmed` or `Cancelled`, immediately updating the patient's view.

### 4.4 Admin Dashboard Modules
- **FR-ADM-01:** System administrators must log in via a dedicated, secure credential portal.
- **FR-ADM-02:** The admin panel must display global health metrics, including the total count of registered patients, working doctors, and scheduled appointments.
- **FR-ADM-03:** The admin shall have complete read/write access to doctor credentials, specialization fields, and scheduling slots.

---

## 5. Non-Functional Requirements

### 5.1 Security Requirements
> [!IMPORTANT]
> To comply with clinical and user privacy regulations, HealthCare Plus incorporates rigorous security measures:
- **Hashing:** Plaintext passwords must never be stored. All patient and doctor records use BCrypt salt-hashing algorithms via `org.mindrot.jbcrypt`.
- **SQL Injection Prevention:** JDBC operations must use `PreparedStatement` with parameterized placeholders rather than raw string concatenation.
- **Access Control:** Sensitive JSPs must implement session verification filters or checks to prevent unauthenticated direct URL bypass (e.g., direct navigation to `admin_dashboard.jsp` without active admin session).

### 5.2 Usability & Styling
- **Clean UI System:** The layout uses CSS variables mapped to professional deep-indigo (`#1e3a8a`), teal highlights (`#0d9488`), and pure glassmorphic white panels.
- **Responsive Layout:** Views use media queries to seamlessly adapt layouts between desktop monitors, tablets, and mobile browser screens.

### 5.3 Reliability & Performance
- **Connection Efficiency:** The system maintains lightweight SQL statements to resolve database queries under 100 milliseconds.
- **Transaction Safety:** Cascading deletes ensure that deleting a doctor or patient clean-deletes associated appointments, maintaining database cleanliness.

---

## 6. Execution & Deployment Guide

> [!TIP]
> The system utilizes a specialized Maven build pipeline that supports running an embedded server directly out of the box.

### Step 1: Database Initialization
1. Ensure a MySQL Server instance is running on your local machine.
2. Log into MySQL client and execute the queries listed in `database.sql`:
   ```sql
   SOURCE c:/path/to/project/database.sql;
   ```
3. This creates the database `hospital_db`, allocates tables, and populates initial admin accounts and dummy doctors.

### Step 2: Configure Database Credentials
Open `c:\Users\HP1\OneDrive\Desktop\Hospital Appointment booking System\src\util\DBConnection.java` and ensure your local MySQL login `username` and `password` match the parameters defined inside `DriverManager.getConnection()`.

### Step 3: Run the Application
You can run the web server instantly through the pre-configured Maven Tomcat plugin in the root directory:
```powershell
mvn clean install
mvn tomcat7:run
```
Once initialized, open your browser and navigate to:
```http
http://localhost:8080/
```
