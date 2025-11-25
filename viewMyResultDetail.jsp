<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<%
    // 1. SESSION CHECK
    String username = (String)session.getAttribute("studentUsername");
    String role = (String)session.getAttribute("role");

    if(username == null || role == null || !role.equals("student")) {
        response.sendRedirect("Login.jsp");
        return;
    }
    
    // 2. Get Attempt ID from URL
    String attemptId = request.getParameter("id");
    if (attemptId == null || attemptId.isEmpty()) {
        response.sendRedirect("viewResults.jsp"); 
        return;
    }
    
    int finalScore = 0;
    int total = 0;
    String quizDate = "";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Quiz Review</title>
    <style>
        /* (Base CSS copied from viewResults.jsp) */
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Poppins', sans-serif; background: linear-gradient(135deg, #43cea2, #185a9d, #6dd5ed); background-size: 300% 300%; animation: gradientFlow 10s ease infinite; min-height: 100vh; color: #fff; }
        @keyframes gradientFlow { 0% { background-position: 0% 50%; } 50% { background-position: 100% 50%; } 100% { background-position: 0% 50%; } }
        .navbar { background: rgba(255, 255, 255, 0.15); backdrop-filter: blur(20px); border-bottom: 1px solid rgba(255, 255, 255, 0.3); box-shadow: 0 8px 30px rgba(0,0,0,0.2); padding: 15px 40px; display: flex; justify-content: space-between; align-items: center; }
        .navbar .welcome { font-size: 18px; font-weight: 600; }
        .logout-btn { padding: 9px 18px; border: none; border-radius: 12px; font-size: 15px; font-weight: 600; cursor: pointer; color: #fff; background: linear-gradient(135deg, #ff4d4d, #cc0000); transition: all 0.3s ease; }
        .logout-btn:hover { transform: translateY(-3px); box-shadow: 0 10px 25px rgba(204, 0, 0, 0.3); }
        .content-box { background: rgba(255, 255, 255, 0.15); backdrop-filter: blur(20px); border-radius: 20px; padding: 40px 35px; width: 90%; max-width: 800px; border: 1px solid rgba(255, 255, 255, 0.3); box-shadow: 0 8px 30px rgba(0,0,0,0.25); animation: fadeIn 1.3s ease; margin: 50px auto; text-align: left; }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(40px); } to { opacity: 1; transform: translateY(0); } }
        h3 { color: #fff; font-size: 26px; margin-bottom: 10px; font-weight: 700; text-align: center; }
        .back-link { display: inline-block; background: rgba(255, 255, 255, 0.2); backdrop-filter: blur(8px); color: #fff; text-decoration: none; padding: 12px 25px; margin-top: 25px; border-radius: 12px; font-size: 16px; font-weight: 600; transition: all 0.3s ease; }
        .back-link:hover { background: rgba(40, 167, 69, 0.35); box-shadow: 0 0 15px rgba(40, 167, 69, 0.4); }
        .error { color: #ff4d4d; font-weight: 600; text-align: center; }

        .summary-header {
            text-align: center;
            font-size: 18px;
            font-weight: 500;
            color: rgba(255,255,255,0.8);
            margin-bottom: 30px;
        }

        /* ===== STYLES THAT SHOW THE ANSWERS ===== */
        .question-review {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(5px);
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 25px;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        .question-text { font-size: 18px; font-weight: 600; margin-bottom: 20px; }
        .review-options { list-style-type: none; padding: 0; }
        .review-options li {
            padding: 10px 15px;
            width: 100%;
            border-radius: 8px;
            margin: 8px 0;
            background: rgba(255, 255, 255, 0.2);
            position: relative;
            padding-left: 45px; /* Space for icon */
        }
        .review-options li::before {
            content: '';
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            font-size: 20px;
            font-weight: bold;
        }
        
        /* This is the class for the correct answer */
        .correct-answer {
            background: rgba(40, 167, 69, 0.5); /* Green */
            border: 1px solid rgba(40, 167, 69, 0.8);
            font-weight: 600;
        }
        .correct-answer::before {
             content: '✔'; /* Checkmark */
             color: #00ffae;
        }
        
        /* This is the class for the student's wrong answer */
        .wrong-answer {
            background: rgba(220, 53, 69, 0.5); /* Red */
            border: 1px solid rgba(220, 53, 69, 0.8);
            font-weight: 600;
        }
         .wrong-answer::before {
             content: '✖'; /* Cross */
             color: #ff4d4d;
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

    <div class="content-box">
        
        <%
            Connection con = null;
            PreparedStatement pst = null;
            ResultSet rs = null;
            String errorMessage = "";
            int questionCount = 0;

            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root");

                // 1. SECURITY CHECK: Verify this attempt belongs to this student
                PreparedStatement pstAuth = con.prepareStatement(
                    "SELECT * FROM quiz_attempts WHERE attempt_id = ? AND student_username = ?");
                pstAuth.setInt(1, Integer.parseInt(attemptId));
                pstAuth.setString(2, username);
                ResultSet rsAuth = pstAuth.executeQuery();
                
                if (!rsAuth.next()) {
                    throw new Exception("This is not your quiz attempt or it does not exist.");
                }
                finalScore = rsAuth.getInt("score");
                total = rsAuth.getInt("total_questions");
                quizDate = new SimpleDateFormat("MMM dd, yyyy").format(rsAuth.getTimestamp("quiz_date"));
                rsAuth.close();
                pstAuth.close();
        %>
        
        <h3>Quiz Review</h3>
        <div class="summary-header">
            <strong>Score:</strong> <%= finalScore %> / <%= total %> | 
            <strong>Date:</strong> <%= quizDate %>
        </div>
        
        <%
                // 2. Get all question details with a JOIN
                // This query gets the question text AND your saved answer
                String sql = "SELECT q.*, d.student_answer " +
                             "FROM quiz_attempt_details d " +
                             "JOIN questions q ON d.question_id = q.id " +
                             "WHERE d.attempt_id = ?";
                
                pst = con.prepareStatement(sql);
                pst.setInt(1, Integer.parseInt(attemptId));
                rs = pst.executeQuery();

                while (rs.next()) {
                    questionCount++;
                    String qText = rs.getString("question_text");
                    String opt1 = rs.getString("opt1");
                    String opt2 = rs.getString("opt2");
                    String opt3 = rs.getString("opt3");
                    String opt4 = rs.getString("opt4");
                    String studentAnswer = rs.getString("student_answer");
                    String correctAnswer = rs.getString("correct_answer");
        %>
            <div class="question-review">
                <p class="question-text"><%= questionCount %>. <%= qText %></p>
                <ul class="review-options">
                    <%
                        // This loop applies the "correct" or "wrong" class to each option
                        for (int i = 1; i <= 4; i++) {
                            String optionText = rs.getString("opt" + i);
                            String cssClass = ""; // Default
                            String iStr = String.valueOf(i);
                            
                            if (iStr.equals(correctAnswer)) {
                                // This is the correct answer
                                cssClass = "correct-answer";
                            } else if (iStr.equals(studentAnswer)) {
                                // This is the wrong answer the student picked
                                cssClass = "wrong-answer";
                            }
                    %>
                    <li class="<%= cssClass %>"><%= optionText %></li>
                    <%
                        } // end for loop
                    %>
                </ul>
            </div>
        <%
                } // end while loop

            } catch (Exception e) {
                errorMessage = e.getMessage();
            } finally {
                if (rs != null) rs.close();
                if (pst != null) pst.close();
                if (con != null) con.close();
            }
        %>
        
        <% if (!errorMessage.isEmpty()) { %>
            <p class="error"><%= errorMessage %></p>
        <% } %>

        <div style="text-align:center;">
            <a href="viewResults.jsp" class="back-link">All My Quizzes</a>
            <a href="student_home.jsp" class="back-link">Back to Dashboard</a>
        </div>
    </div>

</body>
</html>