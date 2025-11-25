<%@ page import="java.sql.*" %>
<%
    String role = request.getParameter("role"); 
    if(role != null) {
        out.println("<p style='text-align:center; color:white;'>You are logging in as <b>" + role.toUpperCase() + "</b></p>");
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Teacher Login - Online Quiz Portal</title>
    <style>
        /* ===== RESET & BASE ===== */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(135deg, #667eea, #764ba2, #6dd5ed);
            background-size: 300% 300%;
            animation: gradientMove 10s ease infinite;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            color: #fff;
        }

        @keyframes gradientMove {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }

        /* ===== CONTAINER ===== */
        .login-box {
            background: rgba(255, 255, 255, 0.18);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 40px 35px;
            width: 90%;
            max-width: 400px;
            text-align: center;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.25);
            border: 1px solid rgba(255, 255, 255, 0.3);
            animation: fadeIn 1.2s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(40px); }
            to { opacity: 1; transform: translateY(0); }
        }

        h2 {
            color: #fff;
            font-size: 26px;
            margin-bottom: 20px;
            font-weight: 700;
        }

        /* ===== INPUT FIELDS ===== */
        input[type="text"], input[type="password"] {
            width: 100%;
            padding: 12px;
            margin: 10px 0;
            border: none;
            border-radius: 10px;
            outline: none;
            font-size: 15px;
            background: rgba(255, 255, 255, 0.2);
            color: #fff;
            transition: 0.3s ease;
            backdrop-filter: blur(10px);
        }

        input[type="text"]::placeholder,
        input[type="password"]::placeholder {
            color: rgba(255,255,255,0.8);
        }

        input[type="text"]:focus,
        input[type="password"]:focus {
            background: rgba(255, 255, 255, 0.3);
            box-shadow: 0 0 10px rgba(255,255,255,0.4);
        }

        /* ===== LOGIN BUTTON ===== */
        input[type="submit"] {
            width: 100%;
            padding: 12px;
            margin-top: 15px;
            border: none;
            border-radius: 12px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            color: #fff;
            background: linear-gradient(135deg, #00c6ff, #0072ff);
            transition: all 0.3s ease;
        }

        input[type="submit"]:hover {
            transform: translateY(-4px);
            box-shadow: 0 10px 25px rgba(0,0,0,0.25);
        }

        .error {
            color: #ff4d4d;
            margin-top: 15px;
            font-weight: 600;
        }

        /* ===== BACK LINK ===== */
        .back-link {
            display: inline-block;
            margin-top: 15px;
            color: #fff;
            text-decoration: none;
            font-weight: 600;
            transition: opacity 0.3s;
        }

        .back-link:hover {
            opacity: 0.7;
        }

        /* ===== RESPONSIVE ===== */
        @media (max-width: 480px) {
            .login-box {
                padding: 30px 25px;
            }
            h2 {
                font-size: 22px;
            }
        }
    </style>
</head>

<body>
    <div class="login-box">
        <h2> Teacher Login</h2>

        <form method="post" action="teacherLogin.jsp">
            <input type="text" name="un" placeholder="Username" required><br>
            <input type="password" name="pw" placeholder="Password" required><br>
            <input type="submit" value="Login">
        </form>

        <a href="index.jsp" class="back-link">Back to Home</a>

        <%
            String username = request.getParameter("un");
            String password = request.getParameter("pw");

            if(username != null && password != null) {
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection con = DriverManager.getConnection(
                            "jdbc:mysql://localhost:3306/kundan", "root", "root");

                    String sql = "SELECT * FROM teacher WHERE username=? AND password=?";
                    PreparedStatement pst = con.prepareStatement(sql);
                    pst.setString(1, username);
                    pst.setString(2, password);

                    ResultSet rs = pst.executeQuery();

                    if(rs.next()) {
                        session.setAttribute("teacherUsername", username);
                        session.setAttribute("role", "teacher");
                        response.sendRedirect("teacher_home.jsp");
                    } else {
                        out.println("<p class='error'>Invalid Teacher Credentials!</p>");
                    }

                    con.close();
                } catch(Exception e) {
                    out.println("<p class='error'>Error: " + e.getMessage() + "</p>");
                    e.printStackTrace();
                }
            }
        %>
    </div>
</body>
</html>
