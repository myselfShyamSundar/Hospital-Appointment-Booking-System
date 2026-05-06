<%@ page import="model.Patient" %><%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%><%
    if (session.getAttribute("patient") == null) {
        response.sendRedirect("login.jsp?error=Please+login+to+access+dashboard.");
        return;
    }
    Patient patient = (Patient) session.getAttribute("patient");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Dashboard - Hospital Appointment System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo">HealthCare Plus</div>
        <div class="nav-links">
            <span style="margin-right: 20px; font-weight: bold;">Welcome, <%= patient.getName() %></span>
            <a href="appointment?action=view">My Appointments</a>
            <a href="logout">Logout</a>
        </div>
    </div>

    <div class="table-container" style="text-align: center;">
        <h2>Patient Dashboard</h2>
        <p>Manage your health efficiently with HealthCare Plus.</p>
        
        <div class="dashboard-cards">
            <div class="card">
                <h3>Book Appointment</h3>
                <p>Schedule a new visit with our specialists.</p>
                <br>
                <a href="appointment?action=bookForm" class="btn primary-btn">Book Now</a>
            </div>
            
            <div class="card">
                <h3>My Appointments</h3>
                <p>View your past and upcoming appointments.</p>
                <br>
                <a href="appointment?action=view" class="btn secondary-btn">View Details</a>
            </div>
        </div>
    </div>
</body>
</html>
