<%@ page import="java.sql.*" %>
<%
    // 1. SESSION CHECK: Must be a teacher
    String username = (String)session.getAttribute("teacherUsername");
    String role = (String)session.getAttribute("role");

    if(username == null || role == null || !role.equals("teacher")) {
        response.sendRedirect("teacherLogin.jsp");
        return;
    }
%>

<%
    // --- LOGIC BLOCK ---
    String message = "";
    String qId = request.getParameter("id"); // Get ID from URL (for GET)
    
    // If it's a POST, get the ID from the hidden form field
    if (request.getMethod().equalsIgnoreCase("POST")) {
        qId = request.getParameter("question_id");
    }

    // 2. HANDLE POST (Update Logic)
    if (request.getMethod().equalsIgnoreCase("POST")) {
        try (Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root")) {
            
            String question = request.getParameter("question_text");
            String opt1 = request.getParameter("opt1");
            String opt2 = request.getParameter("opt2");
            String opt3 = request.getParameter("opt3");
            String opt4 = request.getParameter("opt4");
            String correctAnswer = request.getParameter("correct_answer");
            String category = request.getParameter("category"); // NEW

            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // UPDATED SQL
            String sql = "UPDATE questions SET question_text = ?, opt1 = ?, opt2 = ?, opt3 = ?, opt4 = ?, correct_answer = ?, category = ? WHERE id = ?";
            
            try (PreparedStatement pst = con.prepareStatement(sql)) {
                pst.setString(1, question);
                pst.setString(2, opt1);
                pst.setString(3, opt2);
                pst.setString(4, opt3);
                pst.setString(5, opt4);
                pst.setInt(6, Integer.parseInt(correctAnswer));
                pst.setString(7, category); // NEW
                pst.setInt(8, Integer.parseInt(qId)); // UPDATED parameter index
    
                int rows = pst.executeUpdate();
                if(rows > 0) {
                    message = "<p class='success'>🎉 Question Updated Successfully!</p>";
                } else {
                     message = "<p class='error'>Update failed. Question not found.</p>";
                }
            }
        } catch (Exception e) {
            message = "<p class='error'>Update Error: " + e.getMessage() + "</p>";
        }
    }

    // 3. HANDLE GET (Fetch data to fill the form)
    String qText = "";
    String qOpt1 = "", qOpt2 = "", qOpt3 = "", qOpt4 = "";
    String qCategory = ""; // NEW
    int qCorrect = 0;

    if (qId == null || qId.isEmpty()) {
        message = "<p class='error'>No question ID provided.</p>";
    } else {
        try (Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root")) {
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            try (PreparedStatement pst = con.prepareStatement("SELECT * FROM questions WHERE id = ?")) {
                pst.setInt(1, Integer.parseInt(qId));
                
                try (ResultSet rs = pst.executeQuery()) {
                    if (rs.next()) {
                        qText = rs.getString("question_text");
                        qOpt1 = rs.getString("opt1");
                        qOpt2 = rs.getString("opt2");
                        qOpt3 = rs.getString("opt3");
                        qOpt4 = rs.getString("opt4");
                        qCorrect = rs.getInt("correct_answer");
                        qCategory = rs.getString("category"); // NEW
                    } else {
                        message = "<p class='error'>Question not found.</p>";
                    }
                }
            }
        } catch (Exception e) {
            if(message.isEmpty()) {
                message = "<p class='error'>Fetch Error: " + e.getMessage() + "</p>";
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Edit Question</title>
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
            max-width: 650px;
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
        select, textarea, input[type="text"] {
            width: 100%; padding: 12px; margin: 10px 0;
            border: none; border-radius: 10px; outline: none;
            font-size: 15px; font-family: 'Poppins', sans-serif;
            background: rgba(255, 255, 255, 0.25);
            color: #fff; backdrop-filter: blur(8px);
            transition: 0.3s ease;
        }
        textarea { min-height: 100px; resize: vertical; }
        input::placeholder, textarea::placeholder { color: rgba(255,255,255,0.8); }
        select option { color: #000; }
        input:focus, textarea:focus, select:focus {
            background: rgba(255,255,255,0.35);
            box-shadow: 0 0 10px rgba(255,255,255,0.4);
        }
        input[type="submit"] {
            width: 100%; padding: 12px; margin-top: 15px;
            border: none; border-radius: 12px; font-size: 16px;
            font-weight: 600; cursor: pointer; color: #fff;
            background: linear-gradient(135deg, #00c6ff, #0072ff);
            transition: all 0.3s ease;
        }
        input[type="submit"]:hover {
            transform: translateY(-4px);
            box-shadow: 0 10px 25px rgba(0,0,0,0.3);
        }
        .success { color: #00ffae; margin-top: 20px; font-weight: 600; text-align: center; }
        .error { color: #ff4d4d; margin-top: 20px; font-weight: 600; text-align: center; }
        .back-link {
            display: block; margin-top: 20px; color: #fff;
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
        <h3> Edit Question</h3>

        <form method="post" action="editQuestion.jsp">
            <input type="hidden" name="question_id" value="<%= qId %>">
            
            <textarea name="question_text" placeholder="Enter the question text" required><%= qText %></textarea><br>
            
            <input type="text" name="opt1" placeholder="Option 1" required value="<%= qOpt1 %>"><br>
            <input type="text" name="opt2" placeholder="Option 2" required value="<%= qOpt2 %>"><br>
            <input type="text" name="opt3" placeholder="Option 3" required value="<%= qOpt3 %>"><br>
            <input type="text" name="opt4" placeholder="Option 4" required value="<%= qOpt4 %>"><br>
            
            <select name="correct_answer" required>
                <option value="">-- Select the Correct Answer --</option>
                <option value="1" <%= (qCorrect == 1 ? "selected" : "") %>>Option 1</option>
                <option value="2" <%= (qCorrect == 2 ? "selected" : "") %>>Option 2</option>
                <option value="3" <%= (qCorrect == 3 ? "selected" : "") %>>Option 3</option>
                <option value="4" <%= (qCorrect == 4 ? "selected" : "") %>>Option 4</option>
            </select><br>

            <input type="text" name="category" placeholder="Question Category" required value="<%= qCategory %>"><br>

            <input type="submit" value="Save Changes">
        </form>

        <%= message %>

        <a href="manageQuestions.jsp" class="back-link">Back to Manage Questions</a>
    </div>

</body>
</html>