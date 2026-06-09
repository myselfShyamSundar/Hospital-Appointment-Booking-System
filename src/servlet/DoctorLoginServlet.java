package servlet;

import dao.DoctorAuthDAO;
import model.Doctor;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/doctorLogin")
public class DoctorLoginServlet extends HttpServlet {
    private DoctorAuthDAO doctorAuthDAO;

    @Override
    public void init() throws ServletException {
        doctorAuthDAO = new DoctorAuthDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        Doctor doctor = doctorAuthDAO.authenticateDoctor(email, password);

        if (doctor != null) {
            HttpSession session = request.getSession();
            session.setAttribute("doctorId", doctor.getId());
            session.setAttribute("doctorName", doctor.getName());
            response.sendRedirect("doctorDashboard");
        } else {
            response.sendRedirect("doctor_login.jsp?error=invalid");
        }
    }
}
