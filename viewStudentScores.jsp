<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<%
    // 1. SESSION CHECK: Must be a teacher
    String username = (String)session.getAttribute("teacherUsername");
    String role = (String)session.getAttribute("role");

    if(username == null || role == null || !role.equals("teacher")) {
        response.sendRedirect("teacherLogin.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>View Student Scores</title>
    <style>
        /* (All CSS is copied from your file, with new styles for the link) */
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Poppins', sans-serif; background: linear-gradient(135deg, #43cea2, #185a9d, #6dd5ed); background-size: 300% 300%; animation: gradientFlow 10s ease infinite; min-height: 100vh; color: #fff; }
        @keyframes gradientFlow { 0% { background-position: 0% 50%; } 50% { background-position: 100% 50%; } 100% { background-position: 0% 50%; } }
        .navbar { background: rgba(255, 255, 255, 0.15); backdrop-filter: blur(20px); border-bottom: 1px solid rgba(255, 255, 255, 0.3); box-shadow: 0 8px 30px rgba(0,0,0,0.2); padding: 15px 40px; display: flex; justify-content: space-between; align-items: center; }
        .navbar .welcome { font-size: 18px; font-weight: 600; }
        .logout-btn { padding: 9px 18px; border: none; border-radius: 12px; font-size: 15px; font-weight: 600; cursor: pointer; color: #fff; background: linear-gradient(135deg, #ff4d4d, #cc0000); transition: all 0.3s ease; }
        .logout-btn:hover { transform: translateY(-3px); box-shadow: 0 10px 25px rgba(204, 0, 0, 0.3); }
        .form-box { background: rgba(255, 255, 255, 0.15); backdrop-filter: blur(20px); border-radius: 20px; padding: 40px 35px; width: 90%; max-width: 700px; border: 1px solid rgba(255, 255, 255, 0.3); box-shadow: 0 8px 30px rgba(0,0,0,0.25); animation: fadeIn 1.3s ease; margin: 50px auto; text-align: left; }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(40px); } to { opacity: 1; transform: translateY(0); } }
        .form-box h3 { color: #fff; font-size: 26px; margin-bottom: 30px; font-weight: 700; text-align: center; }
        
        .results-list { list-style-type: none; padding: 0; max-height: 60vh; overflow-y: auto; padding-right: 15px; }
        
        /* NEW: Make the link cover the whole item */
        .result-link {
            display: block;
            text-decoration: none;
            color: #fff;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(5px);
            border-radius: 15px;
            margin-bottom: 15px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            transition: all 0.3s ease;
        }
        .result-link:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: translateX(5px);
            box-shadow: 0 0 15px rgba(255,255,255,0.2);
        }
        .result-item {
            padding: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .result-score { font-size: 28px; font-weight: 700; color: #00ffae; }
        .result-details { text-align: right; font-size: 14px; color: rgba(255,255,255,0.8); }
        .result-student { font-size: 18px; font-weight: 600; color: #fff; }
        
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

    <div class="form-box">
        <h3> All Student Scores</h3>
        <p style="text-align:center; margin-bottom: 20px; opacity: 0.8;">Click any result to see a detailed review.</p>

        <ul class="results-list">
            <%
                Connection con = null;
                PreparedStatement pst = null;
                ResultSet rs = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root");
                    
                    // UPDATED SQL: Read from 'quiz_attempts' table
                    String sql = "SELECT * FROM quiz_attempts ORDER BY quiz_date DESC";
                    pst = con.prepareStatement(sql);
                    rs = pst.executeQuery();

                    SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy 'at' hh:mm a");
                    int count = 0;
                    while (rs.next()) {
                        count++;
                        int attemptId = rs.getInt("attempt_id"); // Get the ID
                        String studentUser = rs.getString("student_username");
                        int score = rs.getInt("score");
                        int total = rs.getInt("total_questions");
                        Timestamp quizDate = rs.getTimestamp("quiz_date");
                        String formattedDate = sdf.format(quizDate);
            %>
            
            <a href="view_attempt_details.jsp?id=<%= attemptId %>" class="result-link">
                <li class="result-item">
                    <div class="result-score"><%= score %> / <%= total %></div>
                    <div class="result-details">
                        <div class="result-student"><%= studentUser %></div>
                        <div>Taken on: <%= formattedDate %></div>
                    </div>
                </li>
            </a>

            <%
                    } // End of while-loop
                    
                    if(count == 0) {
                        out.println("<p style='text-align:center; font-size: 18px;'>No student has taken a quiz yet.</p>");
                    }

                    con.close();
                } catch (Exception e) {
                    out.println("<p class='error'>Error loading results: " + e.getMessage() + "</p>");
                    e.printStackTrace();
                    if(con != null) { con.close(); }
                }
            %>
        </ul> 
        <a href="teacher_home.jsp" class="back-link"> Back to Dashboard</a>
    </div>

</body>
</html>