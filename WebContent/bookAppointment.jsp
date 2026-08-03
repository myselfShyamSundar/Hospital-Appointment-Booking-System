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
                    <option value="<%= doc.getId() %>" data-slots="<%= doc.getAvailableSlots() != null ? doc.getAvailableSlots() : "" %>">
                        <%= doc.getName() %> (<%= doc.getSpecialization() %>)
                    </option>
                    <%      }
                        }
                    %>
                </select>
            </div>

            <div class="form-group">
                <label for="priority">Appointment Priority</label>
                <select id="priority" name="priority" required>
                    <option value="Low">Low - Routine Checkup / General Consultation</option>
                    <option value="Medium" selected>Medium - Standard Consultation / Follow-up</option>
                    <option value="High">High - Urgent / Severe Symptoms / Emergency</option>
                </select>
            </div>
            
            <div class="form-group">
                <label for="date">Date</label>
                <input type="date" id="date" name="date" required>
            </div>
            
            <div class="form-group">
                <label for="time">Time Slot</label>
                <select id="time" name="time" required>
                    <option value="">-- Choose Doctor First --</option>
                </select>
            </div>
            
            <button type="submit" class="btn primary-btn" style="width: 100%;">Confirm Booking</button>
        </form>
    </div>

    <script>
        // Set minimum date to today
        document.getElementById('date').min = new Date().toISOString().split('T')[0];

        document.getElementById('doctorId').addEventListener('change', function() {
            const selectedOption = this.options[this.selectedIndex];
            const slotsStr = selectedOption.getAttribute('data-slots');
            const timeSelect = document.getElementById('time');
            
            // Clear old options except the first one
            timeSelect.innerHTML = '<option value="">-- Select Time Slot --</option>';
            
            if (slotsStr && slotsStr.trim().length > 0) {
                const slots = slotsStr.split(',').map(s => s.trim()).filter(s => s.length > 0);
                slots.forEach(slot => {
                    const opt = document.createElement('option');
                    opt.value = slot;
                    opt.textContent = slot;
                    timeSelect.appendChild(opt);
                });
            } else {
                timeSelect.innerHTML = '<option value="">-- No Slots Available --</option>';
            }
        });
    </script>
    <script src="js/script.js"></script>
</body>
</html>
