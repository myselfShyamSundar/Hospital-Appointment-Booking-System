package servlet;

import dao.UserDAO;
import model.Patient;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private UserDAO userDAO;

    @Override
    public void init() {
        userDAO = new UserDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String name = request.getParameter("name");
        int age = Integer.parseInt(request.getParameter("age"));
        String gender = request.getParameter("gender");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        Patient patient = new Patient(0, name, age, gender, email, password);
        
        boolean success = userDAO.registerPatient(patient);
        
        if (success) {
            response.sendRedirect("login.jsp?msg=Registration+Successful.+Please+Login.");
        } else {
            response.sendRedirect("register.jsp?error=Registration+Failed.+Email+might+be+already+used.");
        }
    }
}
