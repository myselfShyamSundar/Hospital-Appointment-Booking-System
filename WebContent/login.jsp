<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - CareConnect</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo"> CareConnect </div>
        <div class="nav-links">
            <a href="index.html">Home</a>
            <a href="register.jsp">Register</a>
            <a href="doctor_login.jsp">Doctor Login</a>
            <a href="admin_login.jsp">Admin</a>
        </div>
    </div>

    <div class="container" style="max-width: 500px; margin-top: 5rem;">
        <div class="glass-card">
            <h2 class="text-center mb-2">Patient Login</h2>
            
            <% String error = request.getParameter("error");
               if(error != null) { %>
                <div style="color: var(--danger); text-align: center; margin-bottom: 1rem;">
                    <%= error %>
                </div>
            <% } %>

            <form action="login" method="post">
                <div class="form-group">
                    <label>Email Address</label>
                    <input type="email" name="email" required placeholder="Enter your email">
                </div>
                <div class="form-group">
                    <label>Password</label>
                    <input type="password" name="password" required placeholder="Enter your password">
                </div>
                <button type="submit" class="btn primary-btn" style="width: 100%;">Login to Dashboard</button>
            </form>
            <p class="text-center mt-2" style="color: var(--text-muted); font-size: 0.9rem;">
                Don't have an account? <a href="register.jsp" style="color: var(--primary-color);">Register here</a>
            </p>
        </div>
    </div>
</body>
</html>
