<%@ page import="dao.AdminDAO" %>
<%@ page import="dao.DoctorDAO" %>
<%@ page import="model.Doctor" %>
<%@ page import="java.util.List" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("adminId") == null) {
        response.sendRedirect("admin_login.jsp?error=Please+login+first.");
        return;
    }
    AdminDAO adminDAO = new AdminDAO();
    DoctorDAO doctorDAO = new DoctorDAO();
    int totalPatients = adminDAO.getTotalPatients();
    int totalDoctors = adminDAO.getTotalDoctors();
    int totalAppointments = adminDAO.getTotalAppointments();
    List<Doctor> doctors = doctorDAO.getAllDoctors();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - HealthCare Plus</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo" style="background: linear-gradient(to right, #F59E0B, #EF4444); -webkit-background-clip: text; -webkit-text-fill-color: transparent; font-weight: 700;">Admin Control Panel</div>
        <div class="nav-links">
            <span style="margin-right: 1rem; color: #E2E8F0;">Admin: <%= session.getAttribute("adminUsername") %></span>
            <a href="logout" class="btn danger-btn" style="padding: 0.5rem 1rem;">Logout</a>
        </div>
    </div>

    <div class="container">
        <div class="glass-card">
            <h1 class="mb-2" style="background: linear-gradient(to right, #fff, #94A3B8); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">System Analytics & Overview</h1>
            <p style="color: var(--text-muted); margin-bottom: 2rem;">Real-time metrics and administration controls for HealthCare Plus portal.</p>
            
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 1.5rem;">
                <div class="glass-card text-center" style="padding: 1.5rem; background: rgba(59, 130, 246, 0.1); border-color: rgba(59, 130, 246, 0.3);">
                    <h3 style="font-size: 2.5rem; color: #3B82F6; margin-bottom: 0.25rem;"><%= totalPatients %></h3>
                    <p style="color: var(--text-muted); font-weight: 500;">Registered Patients</p>
                </div>

                <div class="glass-card text-center" style="padding: 1.5rem; background: rgba(16, 185, 129, 0.1); border-color: rgba(16, 185, 129, 0.3);">
                    <h3 style="font-size: 2.5rem; color: #10B981; margin-bottom: 0.25rem;"><%= totalDoctors %></h3>
                    <p style="color: var(--text-muted); font-weight: 500;">Active Specialists</p>
                </div>

                <div class="glass-card text-center" style="padding: 1.5rem; background: rgba(245, 158, 11, 0.1); border-color: rgba(245, 158, 11, 0.3);">
                    <h3 style="font-size: 2.5rem; color: #F59E0B; margin-bottom: 0.25rem;"><%= totalAppointments %></h3>
                    <p style="color: var(--text-muted); font-weight: 500;">Total Bookings</p>
                </div>

                <div class="glass-card text-center" style="padding: 1.5rem; background: rgba(139, 92, 246, 0.1); border-color: rgba(139, 92, 246, 0.3);">
                    <h3 style="font-size: 1.5rem; color: #8B5CF6; margin-bottom: 0.25rem; font-weight: 700; margin-top: 0.5rem;">ONLINE</h3>
                    <p style="color: var(--text-muted); font-weight: 500;">System Status</p>
                </div>
            </div>
        </div>

        <div class="glass-card mt-2">
            <h2 class="mb-2" style="font-size: 1.75rem; background: linear-gradient(to right, #fff, #94A3B8); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">Hospital Specialist Roster</h2>
            <p style="color: var(--text-muted); margin-bottom: 1.5rem;">Overview of doctors registered in the system and their clinical availability.</p>
            
            <table>
                <thead>
                    <tr>
                        <th>Doctor ID</th>
                        <th>Name</th>
                        <th>Specialization</th>
                        <th>Experience</th>
                        <th>Available Time Slots</th>
                    </tr>
                </thead>
                <tbody>
                    <% if(doctors != null && !doctors.isEmpty()) {
                        for(Doctor doc : doctors) { %>
                    <tr>
                        <td>#<%= doc.getId() %></td>
                        <td style="font-weight: 600; color: #fff;"><%= doc.getName() %></td>
                        <td><span class="priority-badge priority-low"><%= doc.getSpecialization() %></span></td>
                        <td><%= doc.getExperience() %> Years</td>
                        <td style="color: var(--text-muted);"><%= doc.getAvailableSlots() != null ? doc.getAvailableSlots() : "No slots assigned" %></td>
                    </tr>
                    <%  }
                    } else { %>
                    <tr>
                        <td colspan="5" style="text-align: center; color: var(--text-muted); padding: 2rem 0;">No doctors registered in the system.</td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>
