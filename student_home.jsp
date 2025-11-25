<%@ page import="java.sql.*" %>
<%
    String username = (String)session.getAttribute("studentUsername");
    String role = (String)session.getAttribute("role");
    if(username == null || role == null || !role.equals("student")) {
        response.sendRedirect("Login.jsp"); // redirect to student login page
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Student Dashboard</title>
    <style>
        /* (All CSS remains exactly the same) */
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(135deg, #43cea2, #185a9d, #6dd5ed);
            background-size: 300% 300%;
            animation: gradientFlow 10s ease infinite;
            min-height: 100vh;
            color: #fff;
        }
        @keyframes gradientFlow {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }
        .navbar {
            background: rgba(255, 255, 255, 0.15);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid rgba(255, 255, 255, 0.3);
            box-shadow: 0 8px 30px rgba(0,0,0,0.2);
            padding: 15px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .navbar .welcome { font-size: 18px; font-weight: 600; }
        .logout-btn {
            padding: 9px 18px;
            border: none;
            border-radius: 12px;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            color: #fff;
            background: linear-gradient(135deg, #ff4d4d, #cc0000);
            transition: all 0.3s ease;
        }
        .logout-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(204, 0, 0, 0.3);
        }
        .form-box {
            background: rgba(255, 255, 255, 0.15);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 40px 35px;
            width: 90%;
            max-width: 550px;
            border: 1px solid rgba(255, 255, 255, 0.3);
            box-shadow: 0 8px 30px rgba(0,0,0,0.25);
            animation: fadeIn 1.3s ease;
            margin: 50px auto;
            text-align: left;
        }
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(40px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .form-box h3 {
            color: #fff;
            font-size: 26px;
            margin-bottom: 30px;
            font-weight: 700;
            text-align: center;
        }
        .form-box ul { list-style-type: none; padding: 0; }
        .form-box ul li { margin: 15px 0; }
        .form-box ul li a {
            display: block;
            background: rgba(255, 255, 255, 0.2);
            backdrop-filter: blur(8px);
            color: #fff;
            text-decoration: none;
            padding: 16px 20px;
            border-radius: 12px;
            font-size: 17px;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        .form-box ul li a:hover {
            background: rgba(40, 167, 69, 0.35);
            box-shadow: 0 0 15px rgba(40, 167, 69, 0.4);
            transform: translateX(8px);
        }
        @media (max-width: 600px) {
            .navbar { flex-direction: column; gap: 15px; }
            .form-box { margin: 30px auto; padding: 30px 25px; }
            .form-box h3 { font-size: 22px; }
        }
    </style>
</head>
<body>

    <div class="navbar">
        <div class="welcome">Welcome, <%= username %> (Student)</div>
        <form action="logout.jsp" method="post" style="margin:0;">
            <input type="submit" value="Logout" class="logout-btn">
        </form>
    </div>

    <div class="form-box">
        <h3>Student Options</h3>
        <ul>
           <li><a href="selectQuiz.jsp">Take Quiz</a></li>
           
           <li><a href="viewResults.jsp">View Results</a></li>
           <li><a href="updateProfile.jsp">Update Profile</a></li>
        </ul>
    </div>

</body>
</html>