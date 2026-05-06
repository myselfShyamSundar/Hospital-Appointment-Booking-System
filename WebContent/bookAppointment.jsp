<%@ page import="java.util.List" %><%@ page import="model.Doctor" %><%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%><%
    if (session.getAttribute("patient") == null) {
        response.sendRedirect("login.jsp?error=Please+login+to+book+an+appointment.");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Book Appointment - Hospital Appointment System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo">HealthCare Plus</div>
        <div class="nav-links">
            <a href="dashboard.jsp">Dashboard</a>
            <a href="appointment?action=view">My Appointments</a>
            <a href="logout">Logout</a>
        </div>
    </div>

    <div class="container">
        <h2>Book Appointment</h2>
        
        <% if(request.getParameter("error") != null) { %>
            <div class="alert error"><%= request.getParameter("error") %></div>
        <% } %>

        <form action="appointment" method="post">
            <div class="form-group">
                <label for="doctorId">Select Doctor</label>
                <select id="doctorId" name="doctorId" required>
                    <option value="">-- Choose a Doctor --</option>
                    <% 
                        List<Doctor> doctors = (List<Doctor>) request.getAttribute("doctorList");
                        if(doctors != null) {
                            for(Doctor doc : doctors) {
                    %>
                    <option value="<%= doc.getId() %>">
                        <%= doc.getName() %> (<%= doc.getSpecialization() %>) - <%= doc.getAvailableSlots() %>
                    </option>
                    <%      }
                        }
                    %>
                </select>
            </div>
            
            <div class="form-group">
                <label for="date">Date</label>
                <input type="date" id="date" name="date" required>
            </div>
            
            <div class="form-group">
                <label for="time">Time Slot</label>
                <select id="time" name="time" required>
                    <option value="">-- Select Time Slot --</option>
                    <option value="10:00 AM">10:00 AM</option>
                    <option value="11:00 AM">11:00 AM</option>
                    <option value="12:00 PM">12:00 PM</option>
                    <option value="02:00 PM">02:00 PM</option>
                    <option value="03:00 PM">03:00 PM</option>
                    <option value="04:00 PM">04:00 PM</option>
                </select>
            </div>
            
            <button type="submit" class="btn primary-btn" style="width: 100%;">Confirm Booking</button>
        </form>
    </div>

    <script src="js/script.js"></script>
</body>
</html>
