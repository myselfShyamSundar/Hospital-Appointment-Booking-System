<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Login - Hospital Appointment System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo">HealthCare Plus</div>
        <div class="nav-links">
            <a href="index.html">Home</a>
            <a href="register.jsp">Register</a>
        </div>
    </div>

    <div class="container">
        <h2>Patient Login</h2>
        
        <% if(request.getParameter("msg") != null) { %>
            <div class="alert success"><%= request.getParameter("msg") %></div>
        <% } %>
        
        <% if(request.getParameter("error") != null) { %>
            <div class="alert error"><%= request.getParameter("error") %></div>
        <% } %>

        <form action="login" method="post">
            <div class="form-group">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" required>
            </div>
            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" required>
            </div>
            <button type="submit" class="btn primary-btn" style="width: 100%;">Login</button>
        </form>
    </div>
</body>
</html>
