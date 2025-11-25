<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<%
    // 1. SESSION CHECK: Must be a teacher
    String username = (String)session.getAttribute("teacherUsername");
    String role = (String)session.getAttribute("role");

    if(username == null || role == null || !role.equals("teacher")) {
        response.sendRedirect("teacherLogin.jsp");
        return;
    }

    // 2. Get the specific attempt ID from the URL
    int attemptId = 0;
    try {
        attemptId = Integer.parseInt(request.getParameter("id"));
    } catch (NumberFormatException e) {
        response.sendRedirect("viewStudentScores.jsp?error=Invalid_Attempt_ID");
        return;
    }

    Connection con = null;
    PreparedStatement pst = null;
    ResultSet rs = null;
    String studentUser = "";
    int totalScore = 0;
    int totalQs = 0;
    String quizDate = "";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Attempt Details</title>
    <style>
        /* (CSS is updated to show correct/wrong answers) */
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
        
        .summary-header { text-align: center; font-size: 18px; font-weight: 500; color: rgba(255,255,255,0.8); margin-bottom: 30px; }
        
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
            padding-left: 45px;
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
        .correct-answer {
            background: rgba(40, 167, 69, 0.5); /* Green */
            border: 1px solid rgba(40, 167, 69, 0.8);
            font-weight: 600;
        }
        .correct-answer::before { content: '✔'; color: #00ffae; }
        .wrong-answer {
            background: rgba(220, 53, 69, 0.5); /* Red */
            border: 1px solid rgba(220, 53, 69, 0.8);
            font-weight: 600;
        }
        .wrong-answer::before { content: '✖'; color: #ff4d4d; }
        
        .back-link { display: block; margin-top: 25px; color: #fff; text-decoration: none; font-weight: 600; transition: opacity 0.3s; text-align: center; }
        .back-link:hover { opacity: 0.7; }
        .error { color: #ff4d4d; font-weight: 600; text-align: center; }
    </style>
</head>
<body>

    <div class="navbar">
        <div class="welcome">Welcome, <%= username %> (Teacher)</div>
        <form action="logout.jsp" method="post" style="margin:0;">
            <input type="submit" value="Logout" class="logout-btn">
        </form>
    </div>

    <%
        // --- DATABASE LOGIC ---
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root");
            
            // 1. Get the quiz summary (Student, Score, etc.) from 'quiz_attempts'
            String sqlSummary = "SELECT * FROM quiz_attempts WHERE attempt_id = ?";
            pst = con.prepareStatement(sqlSummary);
            pst.setInt(1, attemptId);
            rs = pst.executeQuery();

            if (rs.next()) {
                studentUser = rs.getString("student_username");
                totalScore = rs.getInt("score");
                totalQs = rs.getInt("total_questions");
                Timestamp ts = rs.getTimestamp("quiz_date");
                quizDate = new SimpleDateFormat("MMM dd, yyyy").format(ts);
            } else {
                throw new Exception("Attempt not found.");
            }
            rs.close();
            pst.close();
    %>

    <div class="content-box">
        <h3>Quiz Details</h3>
        <div class="summary-header">
            <strong>Student:</strong> <%= studentUser %> |
            <strong>Score:</strong> <%= totalScore %> / <%= totalQs %> | 
            <strong>Date:</strong> <%= quizDate %>
        </div>

        <div class="question-list">
            <%
                // 2. Get all questions and answers for this attempt
                // This query joins the student's answers with the question data
                String sqlDetails = "SELECT q.question_text, q.opt1, q.opt2, q.opt3, q.opt4, q.correct_answer, d.student_answer " +
                                    "FROM quiz_attempt_details d " +
                                    "JOIN questions q ON d.question_id = q.id " +
                                    "WHERE d.attempt_id = ?";
                
                pst = con.prepareStatement(sqlDetails);
                pst.setInt(1, attemptId);
                rs = pst.executeQuery();

                int qNum = 0;
                while (rs.next()) {
                    qNum++;
                    String qText = rs.getString("question_text");
                    String correctAnswer = rs.getString("correct_answer");
                    String studentAnswer = rs.getString("student_answer");
            %>
            
            <div class="question-review">
                <p class="question-text"><%= qNum %>. <%= qText %></p>
                <ul class="review-options">
                    <%
                        // This loop applies the "correct" or "wrong" class to each option
                        for (int i = 1; i <= 4; i++) {
                            String optionText = rs.getString("opt" + i);
                            String cssClass = ""; // Default
                            String iStr = String.valueOf(i);
                            
                            if (iStr.equals(correctAnswer)) {
                                cssClass = "correct-answer";
                            } else if (iStr.equals(studentAnswer)) {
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
                } // End while-loop
            %>
        </div> 

        <a href="viewStudentScores.jsp" class="back-link"> Back to All Scores</a>
    </div>

    <%
        } catch (Exception e) {
            out.println("<h3 class='error' style='margin: 40px auto; text-align: center;'>" + e.getMessage() + "</h3>");
            e.printStackTrace();
        } finally {
            if(rs != null) rs.close();
            if(pst != null) pst.close();
            if(con != null) con.close();
        }
    %>

</body>
</html>