<%@ page import="java.sql.*" %>
<%
    String username = (String)session.getAttribute("teacherUsername");
    String role = (String)session.getAttribute("role");

    if(username == null || role == null || !role.equals("teacher")) {
        response.sendRedirect("teacherLogin.jsp");
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Teacher Dashboard</title>
    <style>
        /* ===== RESET & BASE ===== */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(135deg, #43cea2, #185a9d, #6dd5ed);
            background-size: 300% 300%;
            animation: gradientFlow 10s ease infinite;
            min-height: 100vh; /* Use min-height to fill screen */
            color: #fff;
        }

        @keyframes gradientFlow {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }

        /* ===== NAVBAR ===== */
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

        .navbar .welcome {
            font-size: 18px;
            font-weight: 600;
        }

        /* ===== LOGOUT BUTTON ===== */
        .logout-btn {
            padding: 9px 18px;
            border: none;
            border-radius: 12px;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            color: #fff;
            /* Red gradient for logout */
            background: linear-gradient(135deg, #ff4d4d, #cc0000);
            transition: all 0.3s ease;
        }
        
        .logout-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(204, 0, 0, 0.3);
        }

        /* ===== CONTENT CONTAINER ===== */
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
            
            /* Center the box on the page */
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

        /* ===== DASHBOARD LINKS ===== */
        .form-box ul {
            list-style-type: none;
            padding: 0;
        }

        .form-box ul li {
            margin: 15px 0;
        }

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
            background: rgba(255, 255, 255, 0.4);
            box-shadow: 0 0 15px rgba(255,255,255,0.3);
            transform: translateX(8px);
        }

        /* ===== RESPONSIVE ===== */
        @media (max-width: 600px) {
            .navbar {
                flex-direction: column;
                gap: 15px;
            }
            .form-box {
                margin: 30px auto;
                padding: 30px 25px;
            }
            .form-box h3 {
                font-size: 22px;
            }
        }
    </style>
</head>
<body>

    <div class="navbar">
        <div class="welcome">Welcome, <%= username %> (Teacher)</div>
        <form action="logout.jsp" method="post" style="margin:0;">
            <input type="submit" value="Logout" class="logout-btn">
        </form>
    </div>

    <div class="form-box">
        <h3>Teacher Options</h3>
        <ul>
            <li><a href="addQuestion.jsp">Create Quiz</a></li>
            <li><a href="viewStudentScores.jsp">View Student Scores</a></li>
            <li><a href="manageQuestions.jsp">Manage Questions</a></li>
        </ul>
    </div>

</body>
</html>