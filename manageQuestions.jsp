<%@ page import="java.sql.*" %>
<%
    // 1. SESSION CHECK: Must be a teacher
    String username = (String)session.getAttribute("teacherUsername");
    String role = (String)session.getAttribute("role");

    if(username == null || role == null || !role.equals("teacher")) {
        response.sendRedirect("teacherLogin.jsp");
        return; // Stop processing the page
    }
%>

<%
    // 2. DELETE LOGIC: Check if a delete action was requested
    String action = request.getParameter("action");
    String questionId = request.getParameter("id");
    String message = ""; // To show success/error

    if ("delete".equals(action) && questionId != null) {
        Connection con = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root");
            
            PreparedStatement pst = con.prepareStatement("DELETE FROM questions WHERE id = ?");
            pst.setInt(1, Integer.parseInt(questionId));
            int rows = pst.executeUpdate();

            if (rows > 0) {
                message = "<p class='success'>Question deleted successfully!</p>";
            } else {
                message = "<p class='error'>Could not find question to delete.</p>";
            }
            con.close();
        } catch (Exception e) {
            message = "<p class='error'>Database Error: " + e.getMessage() + "</p>";
            if (con != null) { con.close(); }
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Questions</title>
    <style>
        /* ===== RESET & BASE (Copied) ===== */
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

        /* ===== NAVBAR (Copied) ===== */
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
        
        /* ===== LOGOUT BUTTON (Copied) ===== */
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

        /* ===== CONTENT CONTAINER (Copied) ===== */
        .form-box {
            background: rgba(255, 255, 255, 0.15);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 40px 35px;
            width: 90%;
            max-width: 800px; /* Made wider for questions */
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
        
        /* ===== NEW: QUESTION LIST STYLES ===== */
        .question-list {
            list-style-type: none;
            padding: 0;
            max-height: 60vh; /* Make list scrollable */
            overflow-y: auto;
            padding-right: 15px; /* Space for scrollbar */
        }
        .question-item {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(5px);
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 20px;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        .question-text {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 15px;
        }
        .question-item ol {
            list-style-type: decimal;
            list-style-position: inside;
            padding-left: 5px;
        }
        .question-item ol li {
            padding: 5px 0;
            color: rgba(255,255,255,0.85);
        }
        .correct-answer {
            color: #00ffae; /* Bright green for correct answer */
            font-weight: bold;
        }

        /* ===== NEW: ACTION BUTTONS ===== */
        .action-buttons {
            margin-top: 15px;
            text-align: right;
        }
        .edit-btn, .delete-btn {
            display: inline-block;
            padding: 6px 14px;
            color: #fff;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
            font-size: 14px;
            transition: all 0.3s ease;
            margin-left: 10px;
        }
        .edit-btn {
            background: linear-gradient(135deg, #00c6ff, #0072ff);
        }
        .edit-btn:hover {
            box-shadow: 0 5px 15px rgba(0, 114, 255, 0.3);
        }
        .delete-btn {
            background: linear-gradient(135deg, #ff4d4d, #cc0000);
        }
        .delete-btn:hover {
            box-shadow: 0 5px 15px rgba(204, 0, 0, 0.3);
        }

        /* ===== NEW: STATUS & BACK LINK ===== */
        .success { color: #00ffae; margin-bottom: 20px; font-weight: 600; text-align: center; }
        .error { color: #ff4d4d; margin-bottom: 20px; font-weight: 600; text-align: center; }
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
        <div class="welcome">Welcome, <%= username %> (Teacher)</div>
        <form action="logout.jsp" method="post" style="margin:0;">
            <input type="submit" value="Logout" class="logout-btn">
        </form>
    </div>

    <div class="form-box">
        <h3> Manage Questions</h3>
        
        <%= message %>

        <div class="question-list">
            <%
                // 3. SELECT LOGIC: Fetch all questions from DB
                Connection con = null;
                Statement stmt = null;
                ResultSet rs = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root");
                    
                    String sql = "SELECT * FROM questions ORDER BY id DESC"; // Show newest first
                    stmt = con.createStatement();
                    rs = stmt.executeQuery(sql);

                    int count = 0;
                    while (rs.next()) {
                        count++;
                        int qId = rs.getInt("id");
                        String qText = rs.getString("question_text");
                        String opt1 = rs.getString("opt1");
                        String opt2 = rs.getString("opt2");
                        String opt3 = rs.getString("opt3");
                        String opt4 = rs.getString("opt4");
                        int correctAns = rs.getInt("correct_answer");
            %>
            
            <div class="question-item">
                <p class="question-text"><%= qId %>. <%= qText %></p>
                <ol>
                    <li class="<%= (correctAns == 1 ? "correct-answer" : "") %>"><%= opt1 %></li>
                    <li class="<%= (correctAns == 2 ? "correct-answer" : "") %>"><%= opt2 %></li>
                    <li class="<%= (correctAns == 3 ? "correct-answer" : "") %>"><%= opt3 %></li>
                    <li class="<%= (correctAns == 4 ? "correct-answer" : "") %>"><%= opt4 %></li>
                </ol>
                <div class="action-buttons">
                    <a href="editQuestion.jsp?id=<%= qId %>" class="edit-btn">Edit</a>
                    <a href="manageQuestions.jsp?action=delete&id=<%= qId %>" class="delete-btn" 
                       onclick="return confirm('Are you sure you want to delete this question?');">Delete</a>
                </div>
            </div>

            <%
                    } // End of while-loop
                    
                    if(count == 0) {
                        out.println("<p style='text-align:center; font-size: 18px;'>No questions found. <a href='addQuestion.jsp' style='color: #00ffae;'>Add one!</a></p>");
                    }

                    con.close();
                } catch (Exception e) {
                    out.println("<p class='error'>Error loading questions: " + e.getMessage() + "</p>");
                    e.printStackTrace();
                    if(con != null) { con.close(); }
                }
            %>
        </div> <a href="teacher_home.jsp" class="back-link">Back to Dashboard</a>
    </div>

</body>
</html>