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
        
        <% if(request.getAttribute("bookingError") != null) { %>
            <div class="alert error"><%= request.getAttribute("bookingError") %></div>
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
                    <option value="<%= doc.getId() %>" <%= String.valueOf(doc.getId()).equals(request.getParameter("doctorId")) ? "selected" : "" %> data-slots="<%= doc.getAvailableSlots() != null ? doc.getAvailableSlots() : "" %>">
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
                    <option value="Low" <%= "Low".equals(request.getParameter("priority")) ? "selected" : "" %>>Low - Routine Checkup / General Consultation</option>
                    <option value="Medium" <%= !"Low".equals(request.getParameter("priority")) && !"High".equals(request.getParameter("priority")) ? "selected" : "" %>>Medium - Standard Consultation / Follow-up</option>
                    <option value="High" <%= "High".equals(request.getParameter("priority")) ? "selected" : "" %>>High - Urgent / Severe Symptoms / Emergency</option>
                </select>
            </div>
            
            <div class="form-group">
                <label for="date">Date</label>
                <% String selectedDate = request.getParameter("date"); %>
                <input type="date" id="date" name="date" value="<%= selectedDate != null && selectedDate.matches("\\d{4}-\\d{2}-\\d{2}") ? selectedDate : "" %>" required>
            </div>
            
            <div class="form-group">
                <label for="time">Time Slot</label>
                <select id="time" name="time" required>
                    <option value="">-- Choose Doctor First --</option>
                </select>
            </div>
            
            <button id="confirmBooking" type="submit" class="btn primary-btn" style="width: 100%;" disabled>Confirm Booking</button>
        </form>
    </div>

    <script>
        const doctorSelect = document.getElementById('doctorId');
        const dateInput = document.getElementById('date');
        const timeSelect = document.getElementById('time');
        const confirmBooking = document.getElementById('confirmBooking');
        const today = new Date();
        dateInput.min = [today.getFullYear(), String(today.getMonth() + 1).padStart(2, '0'),
            String(today.getDate()).padStart(2, '0')].join('-');
        let slotRequest = 0;
        async function refreshSlots() {
            const requestNumber = ++slotRequest;
            confirmBooking.disabled = true;
            timeSelect.replaceChildren(new Option('-- Choose doctor and date first --', ''));
            if (!doctorSelect.value || !dateInput.value || !dateInput.checkValidity()) return;
            const slots = (doctorSelect.selectedOptions[0].dataset.slots || '').split(',')
                .map(slot => slot.trim()).filter(Boolean);
            timeSelect.replaceChildren(new Option('Loading slots...', ''));
            try {
                const params = new URLSearchParams({action: 'slots', doctorId: doctorSelect.value, date: dateInput.value});
                const response = await fetch('appointment?' + params.toString());
                if (!response.ok || response.redirected) throw new Error('Unable to load slots');
                const booked = new Set((await response.text()).split('\n').map(slot => slot.trim()));
                if (requestNumber !== slotRequest) return;
                const available = slots.filter(slot => !booked.has(slot));
                timeSelect.replaceChildren(new Option(available.length ? '-- Select Time Slot --' : '-- No slots available --', ''));
                available.forEach(slot => timeSelect.add(new Option(slot, slot)));
            } catch (error) {
                if (requestNumber === slotRequest) timeSelect.replaceChildren(new Option('Could not load slots. Change date to retry.', ''));
            }
        }
        doctorSelect.addEventListener('change', refreshSlots);
        dateInput.addEventListener('change', refreshSlots);
        timeSelect.addEventListener('change', () => { confirmBooking.disabled = !timeSelect.value; });
        refreshSlots();
    </script>
    <script src="js/script.js"></script>
</body>
</html>
