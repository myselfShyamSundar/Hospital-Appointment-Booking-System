<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Patient" %>
<%
    Patient patient = (Patient) session.getAttribute("patient");
    if (patient == null) {
        response.sendRedirect("login.jsp?error=Please login first.");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Dashboard - CareConnect</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo">CareConnect</div>
        <div class="nav-links">
            <a href="appointment?action=view">My Appointments</a>
            <a href="appointment?action=bookForm">Book Appointment</a>
            <a href="logout" class="btn danger-btn" style="padding: 0.5rem 1rem;">Logout</a>
        </div>
    </div>

    <div class="container">
        <div class="glass-card text-center">
            <h1 style="font-size: 2.5rem; margin-bottom: 1rem;">Welcome, <%= patient.getName() %>! 👋</h1>
            <p style="color: var(--text-muted); font-size: 1.1rem; margin-bottom: 2rem;">
                Manage your appointments, explore doctors, and stay healthy.
            </p>
            
            <div style="display: flex; gap: 1rem; justify-content: center;">
                <a href="appointment?action=bookForm" class="btn primary-btn">Book New Appointment</a>
                <a href="appointment?action=view" class="btn secondary-btn">View My Appointments</a>
            </div>
        </div>
    </div>
</body>
</html>
