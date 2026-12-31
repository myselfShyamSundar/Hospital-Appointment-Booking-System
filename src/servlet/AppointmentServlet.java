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
import java.sql.SQLException;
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

        if ("slots".equals(action)) {
            try {
                int doctorId = Integer.parseInt(request.getParameter("doctorId"));
                Date date = Date.valueOf(request.getParameter("date"));
                response.setContentType("text/plain;charset=UTF-8");
                response.setHeader("Cache-Control", "no-store");
                response.getWriter().write(String.join("\n", appointmentDAO.getBookedTimes(doctorId, date)));
            } catch (IllegalArgumentException e) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            } catch (SQLException | RuntimeException e) {
                e.printStackTrace();
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            }
        } else if ("view".equals(action)) {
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
        } catch (IllegalArgumentException e) {
            showBookingForm(request, response, "Please select a valid doctor and date.");
            return;
        }
        
        // Prevent booking past dates
        java.time.LocalDate localBookingDate = date.toLocalDate();
        java.time.LocalDate localToday = java.time.LocalDate.now();
        if (localBookingDate.isBefore(localToday)) {
            showBookingForm(request, response, "Cannot book an appointment for a past date.");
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
            showBookingForm(request, response, "Please select a valid priority and an upcoming available time slot.");
            return;
        }

        Appointment appointment = new Appointment(0, patient.getId(), doctorId, date, time, "Booked");
        appointment.setPriority(priority);

        AppointmentDAO.BookingResult result = appointmentDAO.createBooking(appointment);
        if (result == AppointmentDAO.BookingResult.BOOKED) {
            response.sendRedirect("appointment?action=view&msg=Appointment+Booked+Successfully.");
        } else {
            String message = result == AppointmentDAO.BookingResult.SLOT_TAKEN
                    ? "This time slot is already booked. Please choose another slot."
                    : result == AppointmentDAO.BookingResult.INVALID_SLOT
                    ? "This doctor or time slot is no longer available. Please choose again."
                    : "Unable to save the appointment. Please try again or contact the administrator.";
            showBookingForm(request, response, message);
        }
    }

    private void showBookingForm(HttpServletRequest request, HttpServletResponse response, String message)
            throws ServletException, IOException {
        request.setAttribute("bookingError", message);
        request.setAttribute("doctorList", doctorDAO.getAllDoctors());
        request.getRequestDispatcher("bookAppointment.jsp").forward(request, response);
    }
}
