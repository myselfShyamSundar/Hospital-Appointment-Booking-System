<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("adminId") == null) {
        response.sendRedirect("admin_login.jsp?error=Please login first.");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - CareConnect</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="navbar">
        <div class="logo" style="background: linear-gradient(to right, #F59E0B, #EF4444); -webkit-background-clip: text;">Admin Panel</div>
        <div class="nav-links">
            <span style="margin-right: 1rem;">Admin: <%= session.getAttribute("adminUsername") %></span>
            <a href="logout" class="btn danger-btn" style="padding: 0.5rem 1rem;">Logout</a>
        </div>
    </div>

    <div class="container">
        <div class="glass-card">
            <h1 class="mb-2">System Overview</h1>
            <p style="color: var(--text-muted);">Welcome to the administrator dashboard. More statistical features will be added here in future updates.</p>
            
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 1.5rem; margin-top: 2rem;">
                <div class="glass-card text-center" style="padding: 1.5rem;">
                    <h3 style="font-size: 2rem; color: #10B981;">Active</h3>
                    <p>System Status</p>
                </div>
                <div class="glass-card text-center" style="padding: 1.5rem;">
                    <h3 style="font-size: 2rem; color: #4F46E5;">Database</h3>
                    <p>Connected</p>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
