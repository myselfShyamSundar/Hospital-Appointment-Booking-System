<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login - HealthCare Plus</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo">CareConnect</div>
        <div class="nav-links">
            <a href="index.html">Home</a>
        </div>
    </div>

    <div class="container" style="max-width: 500px; margin-top: 5rem;">
        <div class="glass-card" style="border-top: 4px solid #F59E0B;">
            <h2 class="text-center mb-2">Admin Control Panel</h2>
            
            <% String error = request.getParameter("error");
               if(error != null) { %>
                <div style="color: var(--danger); text-align: center; margin-bottom: 1rem;">
                    Invalid credentials.
                </div>
            <% } %>

            <form action="adminLogin" method="post">
                <div class="form-group">
                    <label>Admin Username</label>
                    <input type="text" name="username" required placeholder="Enter username">
                </div>
                <div class="form-group">
                    <label>Password</label>
                    <input type="password" name="password" required placeholder="Enter admin password">
                </div>
                <button type="submit" class="btn primary-btn" style="width: 100%; background: #F59E0B;">Login as Admin</button>
            </form>
        </div>
    </div>
</body>
</html>
