<%@ page import="java.sql.*, java.util.ArrayList, java.util.Collections" %>
<%
    // 1. SESSION CHECK
    String username = (String)session.getAttribute("studentUsername");
    String role = (String)session.getAttribute("role");

    if(username == null || role == null || !role.equals("student")) {
        response.sendRedirect("Login.jsp");
        return;
    }
    
    // --- NEW: Get category from URL ---
    String category = request.getParameter("category");
    if (category == null || category.isEmpty()) {
        response.sendRedirect("selectQuiz.jsp?error=No_Category_Selected");
        return; 
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Take Quiz: <%= category %></title>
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
            padding: 9px 18px; border: none; border-radius: 12px;
            font-size: 15px; font-weight: 600; cursor: pointer; color: #fff;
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
            max-width: 800px; /* Made wider for quiz */
            border: 1px solid rgba(255, 255, 255, 0.3);
            box-shadow: 0 8px 30px rgba(0,0,0,0.25);
            animation: fadeIn 1.3s ease;
            margin: 40px auto;
            text-align: left;
        }
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(40px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .form-box h3 {
            color: #fff; font-size: 26px; margin-bottom: 30px;
            font-weight: 700; text-align: center;
        }
        .quiz-question {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(5px);
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 25px;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        .question-text {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 20px;
        }
        .quiz-options { list-style-type: none; }
        .quiz-options li { padding: 8px 0; }
        .quiz-options input[type="radio"] {
            opacity: 0;
            position: fixed;
            width: 0;
        }
        .quiz-options label {
            display: inline-block;
            background: rgba(255, 255, 255, 0.2);
            padding: 10px 15px;
            width: 100%;
            border-radius: 8px;
            transition: all 0.3s ease;
            cursor: pointer;
        }
        .quiz-options input[type="radio"]:checked + label {
            background: rgba(40, 167, 69, 0.5); /* Student green theme */
            box-shadow: 0 0 10px rgba(40, 167, 69, 0.4);
            font-weight: 600;
        }
        .quiz-options label:hover {
            background: rgba(255, 255, 255, 0.4);
        }
        input[type="submit"] {
            width: 100%; padding: 12px; margin-top: 15px;
            border: none; border-radius: 12px; font-size: 16px;
            font-weight: 600; cursor: pointer; color: #fff;
            background: linear-gradient(135deg, #28a745, #1e7e34); /* Green submit */
            transition: all 0.3s ease;
        }
        input[type="submit"]:hover {
            transform: translateY(-4px);
            box-shadow: 0 10px 25px rgba(40,167,69,0.3);
        }
        .back-link {
            display: block; margin-top: 25px; color: #fff;
            text-decoration: none; font-weight: 600;
            transition: opacity 0.3s; text-align: center;
        }
        .back-link:hover { opacity: 0.7; }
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
        <h3> Take Quiz: <%= category %></h3>

        <form method="post" action="submitQuiz.jsp">
            <%
                Connection con = null;
                PreparedStatement pst = null; // Use PreparedStatement
                ResultSet rs = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root");
                    
                    // UPDATED SQL: Get 10 random questions from the chosen category
                    String sql = "SELECT * FROM questions WHERE category = ? ORDER BY RAND() LIMIT 10";
                    pst = con.prepareStatement(sql);
                    pst.setString(1, category);
                    rs = pst.executeQuery();

                    int questionCount = 0;
                    while (rs.next()) {
                        questionCount++;
                        String qId = rs.getString("id");
            %>
            <div class="quiz-question">
                <p class="question-text"><%= questionCount %>. <%= rs.getString("question_text") %></p>
                
                <input type="hidden" name="question_id" value="<%= qId %>">

                <ul class="quiz-options">
                    <li>
                        <input type="radio" id="q<%= qId %>_opt1" name="q_<%= qId %>" value="1" required>
                        <label for="q<%= qId %>_opt1"><%= rs.getString("opt1") %></label>
                    </li>
                    <li>
                        <input type="radio" id="q<%= qId %>_opt2" name="q_<%= qId %>" value="2">
                        <label for="q<%= qId %>_opt2"><%= rs.getString("opt2") %></label>
                    </li>
                    <li>
                        <input type="radio" id="q<%= qId %>_opt3" name="q_<%= qId %>" value="3">
                        <label for="q<%= qId %>_opt3"><%= rs.getString("opt3") %></label>
                    </li>
                    <li>
                        <input type="radio" id="q<%= qId %>_opt4" name="q_<%= qId %>" value="4">
                        <label for="q<%= qId %>_opt4"><%= rs.getString("opt4") %></label>
                    </li>
                </ul>
            </div>
            <%
                    } // End while-loop
                    
                    if(questionCount == 0) {
                        out.println("<p style='text-align:center; font-size: 18px;'>No questions available for this category. Please ask your teacher to add some!</p>");
                    } else {
                        // Only show submit button if there are questions
                        out.println("<input type='submit' value='Submit Your Answers'>");
                    }

                } catch (Exception e) {
                    out.println("<p style='text-align:center; color: #ff4d4d;'>Error loading quiz: " + e.getMessage() + "</p>");
                } finally {
                    // Close resources
                    if (rs != null) rs.close();
                    if (pst != null) pst.close();
                    if (con != null) con.close();
                }
            %>
        </form>
        <a href="selectQuiz.jsp" class="back-link"> Back to Categories</a>
    </div>

</body>
</html>