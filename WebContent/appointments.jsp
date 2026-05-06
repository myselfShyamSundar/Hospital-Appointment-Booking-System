<%@ page import="java.util.List" %><%@ page import="model.Appointment" %><%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%><%
    if (session.getAttribute("patient") == null) {
        response.sendRedirect("login.jsp?error=Please+login+to+view+appointments.");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Appointments - Hospital Appointment System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo">HealthCare Plus</div>
        <div class="nav-links">
            <a href="dashboard.jsp">Dashboard</a>
            <a href="appointment?action=bookForm">Book New</a>
            <a href="logout">Logout</a>
        </div>
    </div>

    <div class="table-container">
        <h2>My Appointments</h2>
        
        <% if(request.getParameter("msg") != null) { %>
            <div class="alert success"><%= request.getParameter("msg") %></div>
        <% } %>
        
        <% if(request.getParameter("error") != null) { %>
            <div class="alert error"><%= request.getParameter("error") %></div>
        <% } %>

        <table>
            <thead>
                <tr>
                    <th>Doctor Name</th>
                    <th>Date</th>
                    <th>Time</th>
                    <th>Status</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
                <% 
                    List<Appointment> appointments = (List<Appointment>) request.getAttribute("appointmentList");
                    if(appointments != null && !appointments.isEmpty()) {
                        for(Appointment appt : appointments) {
                %>
                <tr>
                    <td><%= appt.getDoctorName() %></td>
                    <td><%= appt.getDate() %></td>
                    <td><%= appt.getTime() %></td>
                    <td>
                        <span style="font-weight: 500; color: <%= "Booked".equals(appt.getStatus()) ? "var(--primary-color)" : "var(--text-muted)" %>;">
                            <%= appt.getStatus() != null ? appt.getStatus() : "Pending" %>
                        </span>
                    </td>
                    <td>
                        <% if("Booked".equals(appt.getStatus())) { %>
                            <a href="appointment?action=cancel&id=<%= appt.getId() %>" class="btn danger-btn" onclick="return confirm('Are you sure you want to cancel this appointment?');" style="padding: 5px 10px; font-size: 0.85rem;">Cancel</a>
                        <% } else { %>
                            -
                        <% } %>
                    </td>
                </tr>
                <%      }
                    } else { %>
                <tr>
                    <td colspan="5" style="text-align: center;">You have no appointments.</td>
                </tr>
                <% } %>
            </tbody>
        </table>
    </div>
</body>
</html>
