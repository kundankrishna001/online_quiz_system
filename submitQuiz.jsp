<%@ page import="java.sql.*, java.util.HashMap" %>
<%
    // 1. SESSION CHECK
    String username = (String)session.getAttribute("studentUsername");
    String role = (String)session.getAttribute("role");

    if(username == null || role == null || !role.equals("student")) {
        response.sendRedirect("Login.jsp");
        return;
    }
%>

<%
    // 2. NEW QUIZ CALCULATION LOGIC
    int score = 0;
    String[] questionIds = request.getParameterValues("question_id");
    int totalQuestions = 0;
    int newAttemptId = 0; // To store the new ID
    
    // This Map will hold <QuestionID, CorrectAnswer>
    HashMap<String, String> correctAnswers = new HashMap<>();
    
    Connection con = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root");
        
        // Disable auto-commit to handle this as a transaction
        con.setAutoCommit(false); 

        if (questionIds != null && questionIds.length > 0) {
            totalQuestions = questionIds.length;

            // Step 1: Create the main quiz attempt record
            String sqlInsertAttempt = "INSERT INTO quiz_attempts (student_username, total_questions, quiz_date) VALUES (?, ?, NOW())";
            PreparedStatement pstAttempt = con.prepareStatement(sqlInsertAttempt, Statement.RETURN_GENERATED_KEYS);
            
            pstAttempt.setString(1, username);
            pstAttempt.setInt(2, totalQuestions);
            pstAttempt.executeUpdate();

            // Step 2: Get the new attempt_id
            ResultSet rsKeys = pstAttempt.getGeneratedKeys();
            if (rsKeys.next()) {
                newAttemptId = rsKeys.getInt(1);
            }
            rsKeys.close();
            pstAttempt.close();

            if (newAttemptId == 0) {
                throw new Exception("Could not create quiz attempt record.");
            }

            // --- Get all correct answers in one go (Optimization) ---
            StringBuilder inClause = new StringBuilder();
            for (int i = 0; i < questionIds.length; i++) {
                inClause.append("?");
                if (i < questionIds.length - 1) inClause.append(",");
            }
            String sqlSelect = "SELECT id, correct_answer FROM questions WHERE id IN (" + inClause.toString() + ")";
            PreparedStatement pstSelect = con.prepareStatement(sqlSelect);
            for (int i = 0; i < questionIds.length; i++) {
                pstSelect.setInt(i + 1, Integer.parseInt(questionIds[i]));
            }
            ResultSet rs = pstSelect.executeQuery();
            while (rs.next()) {
                correctAnswers.put(rs.getString("id"), rs.getString("correct_answer"));
            }
            rs.close();
            pstSelect.close();
            
            // --- Step 3: Loop, Grade, and Save Details ---
            PreparedStatement pstDetails = con.prepareStatement(
                "INSERT INTO quiz_attempt_details (attempt_id, question_id, student_answer) VALUES (?, ?, ?)");

            for (String qId : questionIds) {
                String studentAnswer = request.getParameter("q_" + qId);

                // Save this answer to the DB
                pstDetails.setInt(1, newAttemptId);
                pstDetails.setInt(2, Integer.parseInt(qId));
                pstDetails.setString(3, studentAnswer);
                pstDetails.addBatch(); // Add to a batch for efficient insert

                // Grade it
                String correctAnswer = correctAnswers.get(qId);
                if (studentAnswer != null && studentAnswer.equals(correctAnswer)) {
                    score++;
                }
            }
            pstDetails.executeBatch(); // Execute all inserts at once
            pstDetails.close();
            
            // Step 4: Update the attempt with the final score
            PreparedStatement pstUpdateScore = con.prepareStatement(
                "UPDATE quiz_attempts SET score = ? WHERE attempt_id = ?");
            pstUpdateScore.setInt(1, score);
            pstUpdateScore.setInt(2, newAttemptId);
            pstUpdateScore.executeUpdate();
            pstUpdateScore.close();

            // All good? Commit the transaction
            con.commit(); 
            
        } // end if (questionIds != null)

    } catch (Exception e) {
        if (con != null) con.rollback(); // Undo changes on error
        request.setAttribute("errorMessage", "Error processing quiz: " + e.getMessage());
    } finally {
        if (con != null) con.close();
    }
    
    // Pass results to the HTML part of the page
    request.setAttribute("finalScore", score);
    request.setAttribute("totalCount", totalQuestions);
    request.setAttribute("attemptId", newAttemptId); // Pass the new ID
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Quiz Results</title>
    <style>
        /* (Your CSS is all correct, no changes needed) */
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Poppins', sans-serif; background: linear-gradient(135deg, #43cea2, #185a9d, #6dd5ed); background-size: 300% 300%; animation: gradientFlow 10s ease infinite; min-height: 100vh; color: #fff; }
        @keyframes gradientFlow { 0% { background-position: 0% 50%; } 50% { background-position: 100% 50%; } 100% { background-position: 0% 50%; } }
        .navbar { background: rgba(255, 255, 255, 0.15); backdrop-filter: blur(20px); border-bottom: 1px solid rgba(255, 255, 255, 0.3); box-shadow: 0 8px 30px rgba(0,0,0,0.2); padding: 15px 40px; display: flex; justify-content: space-between; align-items: center; }
        .navbar .welcome { font-size: 18px; font-weight: 600; }
        .logout-btn { padding: 9px 18px; border: none; border-radius: 12px; font-size: 15px; font-weight: 600; cursor: pointer; color: #fff; background: linear-gradient(135deg, #ff4d4d, #cc0000); transition: all 0.3s ease; }
        .logout-btn:hover { transform: translateY(-3px); box-shadow: 0 10px 25px rgba(204, 0, 0, 0.3); }
        .form-box { background: rgba(255, 255, 255, 0.15); backdrop-filter: blur(20px); border-radius: 20px; padding: 40px 35px; width: 90%; max-width: 550px; border: 1px solid rgba(255, 255, 255, 0.3); box-shadow: 0 8px 30px rgba(0,0,0,0.25); animation: fadeIn 1.3s ease; margin: 50px auto; text-align: center; }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(40px); } to { opacity: 1; transform: translateY(0); } }
        h3 { color: #fff; font-size: 26px; margin-bottom: 20px; font-weight: 700; }
        .score-display { font-size: 60px; font-weight: 700; margin: 20px 0; color: #00ffae; }
        .score-total { font-size: 20px; margin-bottom: 30px; }
        .error { color: #ff4d4d; font-weight: 600; }
        .button-link { display: block; background: rgba(255, 255, 255, 0.2); backdrop-filter: blur(8px); color: #fff; text-decoration: none; padding: 16px 20px; margin: 15px 0; border-radius: 12px; font-size: 17px; font-weight: 600; transition: all 0.3s ease; }
        .button-link:hover { background: rgba(40, 167, 69, 0.35); box-shadow: 0 0 15px rgba(40, 167, 69, 0.4); transform: translateX(8px); }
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
        <%
            if(request.getAttribute("errorMessage") != null) {
        %>
            <h3> Error</h3>
            <p class="error"><%= request.getAttribute("errorMessage") %></p>
        <%
            } else { // Show results
        %>
            <h3> Quiz Complete!</h3>
            <p class="score-total">You Scored:</p>
            <div class="score-display"><%= request.getAttribute("finalScore") %></div>
            <p class="score-total">out of <%= request.getAttribute("totalCount") %> questions</p>
        <%
            }
        %>
        
        <a href="viewMyResultDetail.jsp?id=<%= request.getAttribute("attemptId") %>" class="button-link">See Detailed Review</a>
        
        <a href="viewResults.jsp" class="button-link">View All My Results</a>
        <a href="student_home.jsp" class="button-link">Back to Dashboard</a>
    </div>

</body>
</html>