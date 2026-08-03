# Hospital Appointment Booking System - Level 1 DFD & Requirements

This document provides a technical specification of the **HealthCare Plus** system. It details the **Level 1 Data Flow Diagram (DFD)**, describes how each module connects and communicates, and defines the **Functional** and **Non-Functional Requirements** of the application.

---

## 1. Level 1 Data Flow Diagram (DFD)

The Level 1 Data Flow Diagram decomposes the system's context level to show the specific sub-systems (modules), external entities, database stores, and the data flow between them.

### DFD Flowchart

```mermaid
flowchart TD
    %% External Entities
    P[Patient]
    D[Doctor]
    A[Admin]

    %% Data Stores
    subgraph Data Stores
        DS1[("D1: patients Table")]
        DS2[("D2: doctors Table")]
        DS3[("D3: appointments Table")]
        DS4[("D4: admins Table")]
    end

    %% Processing Modules (Level 1 Processes)
    subgraph Processes
        P1["1.0 User Registration & Auth"]
        P2["2.0 Patient Booking Portal"]
        P3["3.0 Doctor Portal & Scheduling"]
        P4["4.0 Admin Resource Panel"]
        P5["5.0 PDF & Slip Generator"]
    end

    %% Connectivity / Data Flows for Process 1.0
    P -->|1.1 Registration Info / Credentials| P1
    P1 -->|1.2 Salt-Hashed Credentials| DS1
    D -->|1.3 Login Credentials| P1
    P1 <-->|1.4 Verify Doctor| DS2
    A -->|1.5 Admin Login Credentials| P1
    P1 <-->|1.6 Verify Admin| DS4

    %% Connectivity / Data Flows for Process 2.0
    P -->|2.1 Browse & Book Request| P2
    P2 <-->|2.2 Fetch Availability / Slots| DS2
    P2 -->|2.3 Create Appointment Slot & Priority| DS3
    P2 <-->|2.4 View Booking History / Logs| DS3

    %% Connectivity / Data Flows for Process 3.0
    D -->|3.1 Confirm / Cancel / Prescribe| P3
    P3 <-->|3.2 Fetch Assigned Schedules| DS3
    P3 -->|3.3 Update Booking Status & Prescription| DS3

    %% Connectivity / Data Flows for Process 4.0
    A -->|4.1 Manage Roster & Stats Query| P4
    P4 <-->|4.2 Add / Edit Roster & Slots| DS2
    P4 <-->|4.3 Monitor Patient Registry| DS1
    P4 <-->|4.4 Fetch Global Stats| DS3

    %% Connectivity / Data Flows for Process 5.0
    P -->|5.1 Request PDF Slip / Prescription| P5
    P5 <-->|5.2 Read Patient, Doctor, Appointment Details| DS3
    P5 -->|5.3 Generated PDF Download| P
```

---

## 2. Module Connectivity & Data Flow Description

Below is an overview of how the modules and database tables connect and communicate with one another:

### 2.1 Process 1.0: User Registration & Authentication
- **Connectivity:** Patient registration inputs (name, age, gender, email, password) from `register.jsp` are sent to `RegisterServlet.java`. 
- **Data Action:** Passwords are hashed using `jBCrypt` and saved to the `patients` data store (**D1**).
- **Authentication:** `LoginServlet.java`, `DoctorLoginServlet.java`, and `AdminLoginServlet.java` verify user credentials against `patients` (**D1**), `doctors` (**D2**), and `admins` (**D4**) stores, initiating role-based HTTP sessions.

### 2.2 Process 2.0: Patient Booking Portal
- **Connectivity:** Logged-in patients browse doctors (`dashboard.jsp` and `bookAppointment.jsp`).
- **Data Action:** The booking page queries the `doctors` (**D2**) table to retrieve available schedules. When a patient schedules a slot (specifying priority like High, Medium, or Low), `AppointmentServlet.java` inserts the new record into the `appointments` (**D3**) table.

### 2.3 Process 3.0: Doctor Portal & Scheduling
- **Connectivity:** Doctors log in and access `doctor_dashboard.jsp`.
- **Data Action:** `DoctorDashboardServlet.java` fetches appointments assigned to their unique ID from the `appointments` (**D3**) table. The doctor can update the booking status (e.g., `Confirmed` or `Cancelled`) and submit prescriptions, which updates the database.

### 2.4 Process 4.0: Admin Resource Panel
- **Connectivity:** System administrators manage clinical operational assets through `admin_dashboard.jsp`.
- **Data Action:** Admins trigger `DoctorServlet.java` to perform CRUD operations on the `doctors` (**D2**) table (e.g., creating credentials, changing specializations, updating slot times). The dashboard also aggregates metrics from `patients` (**D1**) and `appointments` (**D3**) for administrative reporting.

### 2.5 Process 5.0: PDF & Slip Generator
- **Connectivity:** Patients click options to download slips or check prescriptions.
- **Data Action:** `DownloadSlipServlet.java` and `DownloadPrescriptionServlet.java` fetch appointment details from the database (**D3**), generate files on-the-fly using the `iText` framework, and stream the PDF to the user's browser.

---

## 3. Functional Requirements (FR)

Functional requirements define the specific actions the system must perform:

### Authentication & Sessions
* **FR-1.1:** New patients must be able to register by providing name, age, gender, unique email, and password.
* **FR-1.2:** The system must secure patient and doctor passwords by salting and hashing them with **jBCrypt** before database write.
* **FR-1.3:** The system must restrict admin, doctor, and patient functions through secure role-based portals using servlet filters or session checks.

### Appointment Scheduling
* **FR-2.1:** Patients must be able to query and filter doctors by specialization.
* **FR-2.2:** Patients must be allowed to select an appointment date, a doctor's pre-configured available time slot, and assign booking priority level.
* **FR-2.3:** Patients must have an active page showing their list of past bookings and their current status (`Pending`, `Confirmed`, or `Cancelled`).

### Medical Staff Interface
* **FR-3.1:** Doctors must be able to see a queue of scheduled appointments specific to their roster.
* **FR-3.2:** Doctors must be able to confirm or cancel appointments and record prescriptions.

### System Control
* **FR-4.1:** Admins must be able to add new doctor records and customize available time slots.
* **FR-4.2:** Admins must be able to view registered user lists and global metrics (e.g. total patient count, total appointments booked).

### Printable Documentation
* **FR-5.1:** The system must dynamically render and download PDF appointment confirmation slips and medical prescriptions.

---

## 4. Non-Functional Requirements (NFR)

Non-functional requirements describe operational performance, quality, and design constraints:

### Security & Privacy
* **SQL Injection Prevention:** All JDBC database interactions must utilize `PreparedStatement` parameters instead of dynamic string builders to prevent injection vulnerabilities.
* **Access Control:** Unauthorized direct URL navigation (e.g., trying to access `admin_dashboard.jsp` or `doctor_dashboard.jsp` without login) must redirect immediately to the login portals.

### Performance & Responsiveness
* **Database Optimization:** Query times for standard bookings and checks must take less than 100ms.
* **UI Responsiveness:** The system styles must adapt cleanly to different viewport widths (desktops, tablets, and phones) using vanilla CSS layouts.

### Reliability & Integrity
* **Cascading Integrity:** Foreign keys in the MySQL schema must maintain referential integrity (e.g., deleting a patient or doctor should clean-delete associated appointments automatically using `ON DELETE CASCADE`).
