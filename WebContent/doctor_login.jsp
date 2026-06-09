<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Doctor Login - CareConnect</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo">CareConnect</div>
        <div class="nav-links">
            <a href="index.html">Home</a>
            <a href="login.jsp">Patient Login</a>
        </div>
    </div>

    <div class="container" style="max-width: 500px; margin-top: 5rem;">
        <div class="glass-card" style="border-top: 4px solid var(--secondary-color);">
            <h2 class="text-center mb-2">Doctor Portal</h2>
            
            <% String error = request.getParameter("error");
               if(error != null) { %>
                <div style="color: var(--danger); text-align: center; margin-bottom: 1rem;">
                    Invalid email or password.
                </div>
            <% } %>

            <form action="doctorLogin" method="post">
                <div class="form-group">
                    <label>Doctor Email</label>
                    <input type="email" name="email" required placeholder="e.g. dr.smith@hospital.com">
                </div>
                <div class="form-group">
                    <label>Password</label>
                    <input type="password" name="password" required placeholder="Enter your password">
                </div>
                <button type="submit" class="btn primary-btn" style="width: 100%; background: var(--secondary-color);">Access Portal</button>
            </form>
        </div>
    </div>
</body>
</html>
