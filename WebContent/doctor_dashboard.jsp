<%@ page import="java.util.List" %>
<%@ page import="model.Appointment" %>
<%@ page import="model.Doctor" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("doctorId") == null) {
        response.sendRedirect("doctor_login.jsp?error=Please+login+first.");
        return;
    }
    List<Appointment> appointments = (List<Appointment>) request.getAttribute("appointmentList");
    Doctor doctor = (Doctor) request.getAttribute("doctor");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Doctor Dashboard - CareConnect</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        /* Modern Alert Badges and CSS overrides */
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

        /* Glassmorphic Modal Styles */
        .modal {
            display: none; 
            position: fixed; 
            z-index: 1000; 
            left: 0;
            top: 0;
            width: 100%; 
            height: 100%; 
            overflow: auto; 
            background-color: rgba(15, 23, 42, 0.8); /* Slate 900 with opacity */
            backdrop-filter: blur(8px);
        }
        .modal-content {
            background: rgba(30, 41, 59, 0.95); /* Surface color */
            border: 1px solid rgba(255, 255, 255, 0.1);
            margin: 10% auto; 
            padding: 2.5rem;
            border-radius: 16px;
            width: 90%;
            max-width: 600px;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.8);
            position: relative;
            animation: modalFadeIn 0.3s ease;
        }
        @keyframes modalFadeIn {
            from { transform: translateY(-30px); opacity: 0; }
            to { transform: translateY(0); opacity: 1; }
        }
        .close-btn {
            position: absolute;
            top: 1rem;
            right: 1.5rem;
            color: var(--text-muted);
            font-size: 2rem;
            font-weight: bold;
            cursor: pointer;
            transition: color 0.2s;
        }
        .close-btn:hover {
            color: white;
        }
        .prescription-textarea {
            width: 100%;
            height: 150px;
            padding: 0.875rem;
            background: rgba(0, 0, 0, 0.3);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 8px;
            color: white;
            font-family: 'Courier New', Courier, monospace;
            font-size: 0.95rem;
            resize: vertical;
            margin-bottom: 1.5rem;
        }
        .prescription-textarea:focus {
            outline: none;
            border-color: var(--secondary-color);
        }
        .btn-group {
            display: flex;
            gap: 0.5rem;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <div class="logo">Doctor Portal</div>
        <div class="nav-links">
            <span style="font-weight: 500; font-size: 1.1rem;">Welcome, Dr. <%= session.getAttribute("doctorName") %> 👨‍⚕️</span>
            <a href="logout" class="btn danger-btn" style="padding: 0.5rem 1.25rem;">Logout</a>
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
            <h1 class="mb-2" style="font-size: 2rem; background: linear-gradient(to right, #fff, #94A3B8); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">My Schedule</h1>
            <p style="color: var(--text-muted); margin-bottom: 2rem;">Manage booked consultations, mark patient visit outcomes, and prescribe treatment notes.</p>
            
            <table>
                <thead>
                    <tr>
                        <th>Patient Details</th>
                        <th>Scheduled Schedule</th>
                        <th>Priority</th>
                        <th>Status</th>
                        <th>Actions / Prescriptions</th>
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
                    <tr <%= "High".equals(appt.getPriority()) ? "style='background: rgba(239, 68, 68, 0.05); border-left: 4px solid #EF4444;'" : "" %>>
                        <td>
                            <div style="font-weight: 600; color: #fff;"><%= appt.getPatientName() %></div>
                            <div style="font-size: 0.85rem; color: var(--text-muted);"><%= appt.getPatientAge() %> yrs | <%= appt.getPatientGender() %></div>
                            <div style="font-size: 0.8rem; color: var(--text-muted);"><%= appt.getPatientEmail() %></div>
                        </td>
                        <td>
                            <div style="font-weight: 500;"><%= appt.getDate() %></div>
                            <div style="font-size: 0.875rem; color: var(--text-muted);"><%= appt.getTime() %></div>
                        </td>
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
                                <% if ("Booked".equals(appt.getStatus())) { %>
                                    <button class="btn primary-btn" style="padding: 0.4rem 0.8rem; font-size: 0.85rem;" onclick="openPrescriptionModal(<%= appt.getId() %>, '<%= appt.getPatientName() %>')">Mark Complete</button>
                                    
                                    <form action="doctorDashboard" method="POST" style="display:inline;" onsubmit="return confirm('Mark this appointment as Incomplete?');">
                                        <input type="hidden" name="appointmentId" value="<%= appt.getId() %>">
                                        <input type="hidden" name="action" value="incomplete">
                                        <button type="submit" class="btn secondary-btn" style="padding: 0.4rem 0.8rem; font-size: 0.85rem; border-color: rgba(245,158,11,0.4); color: #F59E0B;">Mark Incomplete</button>
                                    </form>
                                <% } else if ("Completed".equals(appt.getStatus())) { %>
                                    <div style="display: flex; flex-direction: column; gap: 0.25rem;">
                                        <a href="downloadPrescription?appointmentId=<%= appt.getId() %>" class="btn primary-btn" style="padding: 0.4rem 0.8rem; font-size: 0.85rem; background: #10B981; box-shadow: none; text-align: center;">Download Prescription</a>
                                        <a href="downloadSlip?appointmentId=<%= appt.getId() %>" class="btn secondary-btn" style="padding: 0.4rem 0.8rem; font-size: 0.85rem; text-align: center;">Download Slip</a>
                                    </div>
                                <% } else { %>
                                    <a href="downloadSlip?appointmentId=<%= appt.getId() %>" class="btn secondary-btn" style="padding: 0.4rem 0.8rem; font-size: 0.85rem;">Download Slip</a>
                                <% } %>
                            </div>
                        </td>
                    </tr>
                    <%      }
                        } else { %>
                    <tr>
                        <td colspan="4" style="text-align: center; color: var(--text-muted); padding: 3rem 0;">You have no scheduled consultations at the moment.</td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>

        <div class="glass-card mt-2">
            <h2 class="mb-2" style="font-size: 1.75rem; background: linear-gradient(to right, #fff, #94A3B8); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">Manage My Availability</h2>
            <p style="color: var(--text-muted); margin-bottom: 1.5rem;">Select the time slots you are available for patient consultations. Active slots will display immediately on the Patient booking form.</p>
            
            <form action="doctorDashboard" method="POST">
                <input type="hidden" name="action" value="updateAvailability">
                
                <%
                    String currentSlots = (doctor != null && doctor.getAvailableSlots() != null) ? doctor.getAvailableSlots() : "";
                    String[] standardSlots = {
                        "09:00 AM", "10:00 AM", "11:00 AM", "12:00 PM",
                        "02:00 PM", "03:00 PM", "04:00 PM", "05:00 PM", "06:00 PM"
                    };
                %>
                
                <div class="availability-grid">
                    <% for(String slot : standardSlots) {
                        boolean isChecked = currentSlots.contains(slot);
                    %>
                    <label class="availability-checkbox">
                        <input type="checkbox" name="slots" value="<%= slot %>" <%= isChecked ? "checked" : "" %>>
                        <span><%= slot %></span>
                    </label>
                    <% } %>
                </div>
                
                <button type="submit" class="btn primary-btn" style="background: var(--secondary-color); box-shadow: 0 4px 14px 0 rgba(16, 185, 129, 0.4);">Save Availability Slots</button>
            </form>
        </div>
    </div>

    <!-- Mark Complete Modal -->
    <div id="prescriptionModal" class="modal">
        <div class="modal-content">
            <span class="close-btn" onclick="closePrescriptionModal()">&times;</span>
            <h2 id="modalTitle" class="mb-2" style="font-size: 1.5rem; color: #fff;">Medical Prescription</h2>
            
            <form action="doctorDashboard" method="POST">
                <input type="hidden" name="appointmentId" id="modalApptId">
                <input type="hidden" name="action" value="complete">
                
                <div class="form-group">
                    <label for="diseasePreset">Standard Illness Templates (Auto-fills Rx):</label>
                    <select id="diseasePreset" onchange="applyPresetTemplate()" style="background: rgba(0,0,0,0.4); border-color: rgba(255,255,255,0.15);">
                        <option value="custom">-- Custom Prescription (Write below) --</option>
                        <option value="fever">Fever & Body Ache</option>
                        <option value="cold">Common Cold / Flu</option>
                        <option value="cough">Dry Cough</option>
                        <option value="headache">Headache / Migraine</option>
                        <option value="stomach">Stomach Infection / Acidity</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="prescriptionText">Prescription details & Advice (Rx):</label>
                    <textarea name="prescription" id="prescriptionText" class="prescription-textarea" placeholder="Enter medicine details, dosages, and diagnostic advice here..."></textarea>
                </div>
                
                <div style="display: flex; gap: 1rem; justify-content: flex-end;">
                    <button type="button" class="btn secondary-btn" onclick="closePrescriptionModal()">Cancel</button>
                    <button type="submit" class="btn primary-btn" style="background: #10B981; box-shadow: 0 4px 14px 0 rgba(16, 185, 129, 0.4);">Save & Complete</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        const modal = document.getElementById("prescriptionModal");
        const modalApptId = document.getElementById("modalApptId");
        const modalTitle = document.getElementById("modalTitle");
        const prescriptionText = document.getElementById("prescriptionText");
        const diseasePreset = document.getElementById("diseasePreset");

        const presets = {
            fever: "1. Tab. Paracetamol 500mg\n   Dosage: 1 tablet thrice a day (after breakfast, lunch, and dinner) for 3 days.\n\n2. Tab. Vitamin C 500mg\n   Dosage: 1 tablet once daily for 5 days.\n\nAdvice: Rest well. Drink plenty of warm water. Monitor temperature.",
            cold: "1. Tab. Cetirizine 10mg\n   Dosage: 1 tablet daily at bedtime for 5 days.\n\n2. Tab. Montelukast & Levocetirizine\n   Dosage: 1 tablet once daily at night for 3 days.\n\nAdvice: Avoid chilled foods/drinks. Practice steam inhalation twice a day.",
            cough: "1. Syrup Dextromethorphan (Cough Syrup)\n   Dosage: 2 teaspoonfuls (10ml) three times a day for 5 days.\n\n2. Tab. Amoxicillin 500mg (Antibiotic - if needed)\n   Dosage: 1 tablet twice daily for 5 days.\n\nAdvice: Saltwater gargles twice a day. Rest your vocal cords.",
            headache: "1. Tab. Ibuprofen 400mg\n   Dosage: 1 tablet after meals only in case of severe pain. Max 2 tablets in a day.\n\nAdvice: Sleep in a dark and quiet room. Avoid screen time for at least 3 hours. Drink a cup of warm chamomile tea.",
            stomach: "1. Cap. Pantoprazole 40mg\n   Dosage: 1 capsule daily in the morning, 30 minutes before breakfast, for 5 days.\n\n2. Tab. Ofloxacin & Ornidazole\n   Dosage: 1 tablet twice daily after meals for 3 days.\n\nAdvice: Follow a light diet (Rice/Curd). Strictly avoid deep-fried, spicy, or oily foods.",
            custom: ""
        };

        function openPrescriptionModal(apptId, patientName) {
            modalApptId.value = apptId;
            modalTitle.innerText = "Medical Prescription - " + patientName;
            prescriptionText.value = "";
            diseasePreset.value = "custom";
            modal.style.display = "block";
        }

        function closePrescriptionModal() {
            modal.style.display = "none";
        }

        function applyPresetTemplate() {
            const selectedVal = diseasePreset.value;
            prescriptionText.value = presets[selectedVal] || "";
        }

        // Close modal if user clicks outside of it
        window.onclick = function(event) {
            if (event.target == modal) {
                closePrescriptionModal();
            }
        }
    </script>
</body>
</html>
