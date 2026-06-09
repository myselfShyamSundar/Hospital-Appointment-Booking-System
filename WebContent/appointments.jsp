<%@ page import="java.util.List" %>
<%@ page import="model.Appointment" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("patient") == null) {
        response.sendRedirect("login.jsp?error=Please+login+to+view+appointments.");
        return;
    }
    List<Appointment> appointments = (List<Appointment>) request.getAttribute("appointmentList");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Appointments - Hospital Appointment System</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        /* Status Badges */
        .status-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 9999px;
            font-size: 0.875rem;
            font-weight: 500;
            display: inline-block;
        }
        .status-completed {
            background: rgba(16, 185, 129, 0.15);
            color: #10B981;
            border: 1px solid rgba(16, 185, 129, 0.3);
        }
        .status-incomplete {
            background: rgba(245, 158, 11, 0.15);
            color: #F59E0B;
            border: 1px solid rgba(245, 158, 11, 0.3);
        }
        .status-booked {
            background: rgba(59, 130, 246, 0.15);
            color: #3B82F6;
            border: 1px solid rgba(59, 130, 246, 0.3);
        }
        .status-cancelled {
            background: rgba(239, 68, 68, 0.15);
            color: #EF4444;
            border: 1px solid rgba(239, 68, 68, 0.3);
        }

        .alert {
            padding: 1rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            font-weight: 500;
        }
        .alert.success {
            background: rgba(16, 185, 129, 0.15);
            color: #10B981;
            border: 1px solid rgba(16, 185, 129, 0.3);
        }
        .alert.error {
            background: rgba(239, 68, 68, 0.15);
            color: #EF4444;
            border: 1px solid rgba(239, 68, 68, 0.3);
        }
        .btn-group {
            display: flex;
            gap: 0.5rem;
            flex-wrap: wrap;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <div class="logo">CareConnect</div>
        <div class="nav-links">
            <a href="dashboard.jsp">Dashboard</a>
            <a href="appointment?action=bookForm">Book New</a>
            <a href="logout" class="btn danger-btn" style="padding: 0.5rem 1rem;">Logout</a>
        </div>
    </div>

    <div class="container">
        <% if(request.getParameter("msg") != null) { %>
            <div class="alert success"><%= request.getParameter("msg") %></div>
        <% } %>
        
        <% if(request.getParameter("error") != null) { %>
            <div class="alert error"><%= request.getParameter("error") %></div>
        <% } %>

        <div class="glass-card">
            <h1 class="mb-2" style="font-size: 2rem; background: linear-gradient(to right, #fff, #94A3B8); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">My Consultations</h1>
            <p style="color: var(--text-muted); margin-bottom: 2rem;">Track booking states, cancel scheduled slots, and download official documents.</p>
            
            <table>
                <thead>
                    <tr>
                        <th>Doctor Name</th>
                        <th>Specialization</th>
                        <th>Consultation Date</th>
                        <th>Scheduled Time</th>
                        <th>Priority</th>
                        <th>Status</th>
                        <th>Actions / Downloads</th>
                    </tr>
                </thead>
                <tbody>
                    <% 
                        if(appointments != null && !appointments.isEmpty()) {
                            for(Appointment appt : appointments) {
                                String statusClass = "status-booked";
                                if ("Completed".equals(appt.getStatus())) {
                                    statusClass = "status-completed";
                                } else if ("Incomplete".equals(appt.getStatus())) {
                                    statusClass = "status-incomplete";
                                } else if ("Cancelled".equals(appt.getStatus())) {
                                    statusClass = "status-cancelled";
                                }
                    %>
                    <tr>
                        <td style="font-weight: 600; color: #fff;">Dr. <%= appt.getDoctorName() %></td>
                        <td style="color: var(--text-muted);"><%= appt.getDoctorSpecialization() != null ? appt.getDoctorSpecialization() : "General Medicine" %></td>
                        <td><%= appt.getDate() %></td>
                        <td><%= appt.getTime() %></td>
                        <td>
                            <%
                                String priorityClass = "priority-medium";
                                if ("High".equals(appt.getPriority())) {
                                    priorityClass = "priority-high";
                                } else if ("Low".equals(appt.getPriority())) {
                                    priorityClass = "priority-low";
                                }
                            %>
                            <span class="priority-badge <%= priorityClass %>"><%= appt.getPriority() != null ? appt.getPriority() : "Medium" %></span>
                        </td>
                        <td>
                             <span class="status-badge <%= statusClass %>"><%= appt.getStatus() %></span>
                        </td>
                        <td>
                            <div class="btn-group">
                                <% if("Booked".equals(appt.getStatus())) { %>
                                    <a href="downloadSlip?appointmentId=<%= appt.getId() %>" class="btn secondary-btn" style="padding: 0.4rem 0.8rem; font-size: 0.85rem;">Download Slip</a>
                                    <a href="appointment?action=cancel&id=<%= appt.getId() %>" class="btn danger-btn" onclick="return confirm('Are you sure you want to cancel this appointment?');" style="padding: 0.4rem 0.8rem; font-size: 0.85rem;">Cancel</a>
                                <% } else if("Completed".equals(appt.getStatus())) { %>
                                    <a href="downloadPrescription?appointmentId=<%= appt.getId() %>" class="btn primary-btn" style="padding: 0.4rem 0.8rem; font-size: 0.85rem; background: #10B981; box-shadow: none;">Download Prescription</a>
                                    <a href="downloadSlip?appointmentId=<%= appt.getId() %>" class="btn secondary-btn" style="padding: 0.4rem 0.8rem; font-size: 0.85rem;">Download Slip</a>
                                <% } else { %>
                                    <a href="downloadSlip?appointmentId=<%= appt.getId() %>" class="btn secondary-btn" style="padding: 0.4rem 0.8rem; font-size: 0.85rem;">Download Slip</a>
                                <% } %>
                            </div>
                        </td>
                    </tr>
                    <%      }
                        } else { %>
                    <tr>
                        <td colspan="6" style="text-align: center; color: var(--text-muted); padding: 3rem 0;">You have no appointments booked yet.</td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>
