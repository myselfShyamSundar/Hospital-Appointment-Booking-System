package servlet;

import dao.AppointmentDAO;
import dao.DoctorDAO;
import model.Appointment;
import model.Doctor;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/doctorDashboard")
public class DoctorDashboardServlet extends HttpServlet {
    private AppointmentDAO appointmentDAO;
    private DoctorDAO doctorDAO;

    @Override
    public void init() {
        appointmentDAO = new AppointmentDAO();
        doctorDAO = new DoctorDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("doctorId") == null) {
            response.sendRedirect("doctor_login.jsp?error=Please+login+first.");
            return;
        }

        int doctorId = (Integer) session.getAttribute("doctorId");
        List<Appointment> appointments = appointmentDAO.getAppointmentsByDoctor(doctorId);
        Doctor doctor = doctorDAO.getDoctorById(doctorId);
        
        request.setAttribute("appointmentList", appointments);
        request.setAttribute("doctor", doctor);
        request.getRequestDispatcher("doctor_dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("doctorId") == null) {
            response.sendRedirect("doctor_login.jsp?error=Please+login+first.");
            return;
        }

        int doctorId = (Integer) session.getAttribute("doctorId");
        String action = request.getParameter("action");

        if ("updateAvailability".equals(action)) {
            String[] slotsArray = request.getParameterValues("slots");
            String slotsStr = "";
            if (slotsArray != null) {
                slotsStr = String.join(", ", slotsArray);
            }
            boolean success = doctorDAO.updateAvailableSlots(doctorId, slotsStr);
            if (success) {
                response.sendRedirect("doctorDashboard?msg=Availability+slots+updated+successfully.");
            } else {
                response.sendRedirect("doctorDashboard?error=Failed+to+update+availability.");
            }
            return;
        }
        
        try {
            int appointmentId = Integer.parseInt(request.getParameter("appointmentId"));
            String prescription = request.getParameter("prescription");
            
            String status = "Booked";
            if ("complete".equals(action)) {
                status = "Completed";
                if (prescription == null || prescription.trim().isEmpty()) {
                    prescription = "No prescription provided.";
                }
            } else if ("incomplete".equals(action)) {
                status = "Incomplete";
                prescription = "Incomplete treatment / Not attended.";
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid appointment action");
                return;
            }

            boolean success = appointmentDAO.updateAppointmentStatusAndPrescription(appointmentId, doctorId, status, prescription);
            if (success) {
                response.sendRedirect("doctorDashboard?msg=Appointment+status+updated+successfully.");
            } else {
                response.sendRedirect("doctorDashboard?error=Failed+to+update+appointment+status.");
            }
        } catch (NumberFormatException e) {
            e.printStackTrace();
            response.sendRedirect("doctorDashboard?error=Invalid+appointment+details.");
        }
    }
}
