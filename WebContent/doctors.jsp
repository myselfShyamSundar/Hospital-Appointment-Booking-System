<%@ page import="java.util.List" %>
<%@ page import="model.Doctor" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Our Doctors - Hospital Appointment System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo">HealthCare Plus</div>
        <div class="nav-links">
            <a href="index.html">Home</a>
            <a href="login.jsp">Login</a>
            <a href="register.jsp">Register</a>
        </div>
    </div>

    <div class="table-container">
        <h2 style="text-align: center;">Our Specialists</h2>
        
        <table>
            <thead>
                <tr>
                    <th>Doctor Name</th>
                    <th>Specialization</th>
                    <th>Experience</th>
                    <th>Available Slots</th>
                </tr>
            </thead>
            <tbody>
                <% 
                    List<Doctor> doctors = (List<Doctor>) request.getAttribute("doctorList");
                    if(doctors != null && !doctors.isEmpty()) {
                        for(Doctor doc : doctors) {
                %>
                <tr>
                    <td><%= doc.getName() %></td>
                    <td><%= doc.getSpecialization() %></td>
                    <td><%= doc.getExperience() %> Years</td>
                    <td><%= doc.getAvailableSlots() %></td>
                </tr>
                <%      }
                    } else { %>
                <tr>
                    <td colspan="4" style="text-align: center;">No doctors available at the moment.</td>
                </tr>
                <% } %>
            </tbody>
        </table>
        
        <div style="text-align: center; margin-top: 20px;">
            <a href="login.jsp" class="btn primary-btn">Login to Book Appointment</a>
        </div>
    </div>
</body>
</html>
