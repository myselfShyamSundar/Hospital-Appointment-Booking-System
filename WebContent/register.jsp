<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Registration - CareConnect</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo">CareConnect</div>
        <div class="nav-links">
            <a href="index.html">Home</a>
            <a href="login.jsp">Login</a>
        </div>
    </div>

    <div class="container" style="max-width: 600px; margin-top: 3rem;">
        <div class="glass-card">
            <h2 class="text-center mb-2">Create an Account</h2>
            
            <% String error = request.getParameter("error");
               if(error != null) { %>
                <div style="color: var(--danger); text-align: center; margin-bottom: 1rem;">
                    <%= error %>
                </div>
            <% } %>

            <form action="register" method="post">
                <div class="form-group">
                    <label>Full Name</label>
                    <input type="text" name="name" required placeholder="John Doe">
                </div>
                <div style="display: flex; gap: 1rem;">
                    <div class="form-group" style="flex: 1;">
                        <label>Age</label>
                        <input type="number" name="age" required min="1" max="120" placeholder="25">
                    </div>
                    <div class="form-group" style="flex: 1;">
                        <label>Gender</label>
                        <select name="gender" required style="background: rgba(0,0,0,0.2); color: white;">
                            <option value="Male" style="color: black;">Male</option>
                            <option value="Female" style="color: black;">Female</option>
                            <option value="Other" style="color: black;">Other</option>
                        </select>
                    </div>
                </div>
                <div class="form-group">
                    <label>Email Address</label>
                    <input type="email" name="email" required placeholder="john@example.com">
                </div>
                <div class="form-group">
                    <label>Password</label>
                    <input type="password" name="password" required placeholder="Secure password">
                </div>
                <button type="submit" class="btn primary-btn" style="width: 100%;">Register Now</button>
            </form>
            <p class="text-center mt-2" style="color: var(--text-muted); font-size: 0.9rem;">
                Already have an account? <a href="login.jsp" style="color: var(--primary-color);">Login here</a>
            </p>
        </div>
    </div>
</body>
</html>
