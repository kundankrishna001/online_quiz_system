<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register - Online Quiz Portal</title>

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
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            color: #fff;
        }

        @keyframes gradientFlow {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }

        /* ===== CONTAINER ===== */
        .form-box {
            background: rgba(255, 255, 255, 0.15);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 40px 35px;
            width: 90%;
            max-width: 420px;
            text-align: center;
            border: 1px solid rgba(255, 255, 255, 0.3);
            box-shadow: 0 8px 30px rgba(0,0,0,0.25);
            animation: fadeIn 1.3s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(40px); }
            to { opacity: 1; transform: translateY(0); }
        }

        h2 {
            color: #fff;
            font-size: 26px;
            margin-bottom: 25px;
            font-weight: 700;
        }

        /* ===== FORM FIELDS ===== */
        select, input[type="text"], input[type="password"] {
            width: 100%;
            padding: 12px;
            margin: 12px 0;
            border: none;
            border-radius: 10px;
            outline: none;
            font-size: 15px;
            background: rgba(255, 255, 255, 0.25);
            color: #fff;
            backdrop-filter: blur(8px);
            transition: 0.3s ease;
        }

        input::placeholder {
            color: rgba(255,255,255,0.8);
        }

        select option {
            color: #000;
        }

        input:focus, select:focus {
            background: rgba(255,255,255,0.35);
            box-shadow: 0 0 10px rgba(255,255,255,0.4);
        }

        /* ===== BUTTONS ===== */
        input[type="submit"], .button {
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

        input[type="submit"]:hover, .button:hover {
            transform: translateY(-4px);
            box-shadow: 0 10px 25px rgba(0,0,0,0.3);
        }

        .teacher {
            background: linear-gradient(135deg, #007bff, #004dc9);
        }

        .teacher:hover {
            box-shadow: 0 10px 25px rgba(0,123,255,0.3);
        }

        .student {
            background: linear-gradient(135deg, #28a745, #1e7e34);
        }

        .student:hover {
            box-shadow: 0 10px 25px rgba(40,167,69,0.3);
        }

        /* ===== STATUS MESSAGES ===== */
        .success {
            color: #00ffae;
            margin-top: 20px;
            font-weight: 600;
            font-size: 15px;
        }

        .error {
            color: #ff4d4d;
            margin-top: 20px;
            font-weight: 600;
            font-size: 15px;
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
            .form-box {
                padding: 30px 25px;
            }
            h2 {
                font-size: 22px;
            }
        }
    </style>
</head>

<body>
    <div class="form-box">
        <h2> Register</h2>

        <form method="post" action="register.jsp">
            <input type="text" name="un" placeholder="Enter Username" required><br>
            <input type="password" name="pw" placeholder="Enter Password" required><br>
            <select name="role" required>
                <option value="">-- Select Role --</option>
                <option value="teacher">Teacher</option>
                <option value="student">Student</option>
            </select><br>
            <input type="submit" value="Register">
        </form>

        <%
            String username = request.getParameter("un");
            String password = request.getParameter("pw");
            String role = request.getParameter("role");

            if(username != null && password != null && role != null) {
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
                        "root", "root");

                    String sql = "";
                    if("teacher".equals(role)) {
                        sql = "INSERT INTO teacher (username, password) VALUES (?, ?)";
                    } else if("student".equals(role)) {
                        sql = "INSERT INTO student2 (username, password) VALUES (?, ?)";
                    }

                    PreparedStatement pst = con.prepareStatement(sql);
                    pst.setString(1, username);
                    pst.setString(2, password);

                    int rows = pst.executeUpdate();
                    if(rows > 0) {
        %>
                        <p class="success"> Registration Completed Successfully!</p>
                        <p>Please login using your account:</p>
                        <form method="get" action="teacherLogin.jsp">
                            <button type="submit" class="button teacher">Teacher Login</button>
                        </form>
                        <form method="get" action="Login.jsp">
                            <button type="submit" class="button student">Student Login</button>
                        </form>
        <%
                    } else {
                        out.println("<p class='error'>Registration failed. Try again.</p>");
                    }

                    con.close();
                } catch(SQLException e) {
                    if(e.getSQLState().equals("23000")) {
                        out.println("<p class='error'> Username already exists. Please choose another.</p>");
                    } else {
                        out.println("<p class='error'>Database Error: " + e.getMessage() + "</p>");
                        e.printStackTrace();
                    }
                } catch(Exception e) {
                    out.println("<p class='error'>Error: " + e.getMessage() + "</p>");
                    e.printStackTrace();
                }
            }
        %>

        <a href="index.jsp" class="back-link">Back to Home</a>
    </div>
</body>
</html>
