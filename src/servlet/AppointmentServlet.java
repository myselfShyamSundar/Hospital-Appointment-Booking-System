package servlet;

import dao.AppointmentDAO;
import dao.DoctorDAO;
import model.Appointment;
import model.Doctor;
import model.Patient;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.util.List;

@WebServlet("/appointment")
public class AppointmentServlet extends HttpServlet {
    private AppointmentDAO appointmentDAO;
    private DoctorDAO doctorDAO;

    @Override
    public void init() {
        appointmentDAO = new AppointmentDAO();
        doctorDAO = new DoctorDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession(false);
        
        if (session == null || session.getAttribute("patient") == null) {
            response.sendRedirect("login.jsp?error=Please+login+first.");
            return;
        }
        
        Patient patient = (Patient) session.getAttribute("patient");

        if ("view".equals(action)) {
            List<Appointment> appointments = appointmentDAO.getAppointmentsByPatient(patient.getId());
            request.setAttribute("appointmentList", appointments);
            request.getRequestDispatcher("appointments.jsp").forward(request, response);
        } else if ("bookForm".equals(action)) {
            List<Doctor> doctors = doctorDAO.getAllDoctors();
            request.setAttribute("doctorList", doctors);
            request.getRequestDispatcher("bookAppointment.jsp").forward(request, response);
        } else if ("cancel".equals(action)) {
            int apptId = Integer.parseInt(request.getParameter("id"));
            boolean success = appointmentDAO.cancelAppointment(apptId, patient.getId());
            if (success) {
                response.sendRedirect("appointment?action=view&msg=Appointment+Cancelled.");
            } else {
                response.sendRedirect("appointment?action=view&error=Failed+to+cancel+appointment.");
            }
        } else {
            response.sendRedirect("dashboard.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("patient") == null) {
            response.sendRedirect("login.jsp?error=Please+login+first.");
            return;
        }

        Patient patient = (Patient) session.getAttribute("patient");
        int doctorId;
        Date date;
        try {
            doctorId = Integer.parseInt(request.getParameter("doctorId"));
            date = Date.valueOf(request.getParameter("date"));
            if (doctorId <= 0) throw new IllegalArgumentException();
        } catch (IllegalArgumentException | NullPointerException e) {
            response.sendRedirect("appointment?action=bookForm&error=Invalid+booking+details.");
            return;
        }
        
        // Prevent booking past dates
        java.time.LocalDate localBookingDate = date.toLocalDate();
        java.time.LocalDate localToday = java.time.LocalDate.now();
        if (localBookingDate.isBefore(localToday)) {
            response.sendRedirect("appointment?action=bookForm&error=Cannot+book+an+appointment+for+a+past+date.");
            return;
        }

        String time = request.getParameter("time");
        String priority = request.getParameter("priority");
        if (priority == null || priority.trim().isEmpty()) {
            priority = "Medium";
        }

        Doctor doctor = doctorDAO.getDoctorById(doctorId);
        if (!BookingRules.validPriority(priority) || doctor == null
                || !BookingRules.availableSlot(doctor.getAvailableSlots(), time,
                    localBookingDate, java.time.LocalDateTime.now())) {
            response.sendRedirect("appointment?action=bookForm&error=Invalid+priority+or+time+slot.");
            return;
        }

        Appointment appointment = new Appointment(0, patient.getId(), doctorId, date, time, "Booked");
        appointment.setPriority(priority);

        boolean success = appointmentDAO.bookAppointment(appointment);
        if (success) {
            response.sendRedirect("appointment?action=view&msg=Appointment+Booked+Successfully.");
        } else {
            response.sendRedirect("appointment?action=bookForm&error=Slot+already+booked+or+invalid+details.+Try+again.");
        }
    }
}
