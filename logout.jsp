<%@ page import="java.io.*" %>
<%
    // Get the role from session
    String role = (String) session.getAttribute("role");

    // Invalidate the session
    session.invalidate();

    // Redirect based on role
    if("teacher".equals(role)) {
        response.sendRedirect("teacherLogin.jsp");
    } else if("student".equals(role)) {
        response.sendRedirect("Login.jsp");
    } else {
        // Default login page if role not found
        response.sendRedirect("login.jsp");
    }
%>
