<%@ page import="java.sql.*, java.text.DecimalFormat" %>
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
    // --- NEW: PAGE LOAD (GET) LOGIC ---
    // We need to fetch the student's current info and stats to display on the page
    
    String sFullName = "";
    String sEmail = "";
    int quizCount = 0;
    double avgScore = 0.0;
    String message = ""; // For POST results

    Connection con = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root");

        // 1. Get Profile Info
        PreparedStatement pstInfo = con.prepareStatement("SELECT full_name, email FROM student2 WHERE username = ?");
        pstInfo.setString(1, username);
        ResultSet rsInfo = pstInfo.executeQuery();
        if (rsInfo.next()) {
            sFullName = rsInfo.getString("full_name") != null ? rsInfo.getString("full_name") : "";
            sEmail = rsInfo.getString("email") != null ? rsInfo.getString("email") : "";
        }
        rsInfo.close();
        pstInfo.close();
        
        // 2. Get Quiz Stats from 'quiz_attempts'
        PreparedStatement pstStats = con.prepareStatement(
            "SELECT COUNT(attempt_id) as quiz_count, AVG(score) as total_score, AVG(total_questions) as total_qs " +
            "FROM quiz_attempts WHERE student_username = ?");
        pstStats.setString(1, username);
        ResultSet rsStats = pstStats.executeQuery();
        if (rsStats.next()) {
            quizCount = rsStats.getInt("quiz_count");
            if (quizCount > 0) {
                 // Calculate average score as a percentage
                 avgScore = (rsStats.getDouble("total_score") / rsStats.getDouble("total_qs")) * 100.0;
            }
        }
        rsStats.close();
        pstStats.close();

    } catch (Exception e) {
        message = "<p class='error'>Error loading profile data: " + e.getMessage() + "</p>";
    }


    // --- POST LOGIC ---
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");

        try {
            // Re-open connection if it was closed or null (e.g., after GET)
            if (con == null || con.isClosed()) {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection("jdbc:mysql://localhost:3306/kundan?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "root");
            }

            if ("updateInfo".equals(action)) {
                // --- Handle Profile Info Update ---
                String newFullName = request.getParameter("full_name");
                String newEmail = request.getParameter("email");
                
                PreparedStatement pstUpdate = con.prepareStatement(
                    "UPDATE student2 SET full_name = ?, email = ? WHERE username = ?");
                pstUpdate.setString(1, newFullName);
                pstUpdate.setString(2, newEmail);
                pstUpdate.setString(3, username);
                
                int rows = pstUpdate.executeUpdate();
                if (rows > 0) {
                    message = "<p class='success'>🎉 Profile Info Updated Successfully!</p>";
                    // Refresh the variables to show new info
                    sFullName = newFullName;
                    sEmail = newEmail;
                } else {
                    message = "<p class'error'>Failed to update profile.</p>";
                }
                pstUpdate.close();

            } else if ("updatePassword".equals(action)) {
                // --- Handle Password Update (Your existing logic) ---
                String currentPassword = request.getParameter("current_pw");
                String newPassword = request.getParameter("new_pw");
                String confirmPassword = request.getParameter("confirm_pw");

                if (newPassword == null || !newPassword.equals(confirmPassword)) {
                    message = "<p class='error'>New passwords do not match. Try again.</p>";
                } else if (currentPassword == null || newPassword.isEmpty()) {
                    message = "<p class='error'>All password fields are required.</p>";
                } else {
                    PreparedStatement pstSelect = con.prepareStatement("SELECT password FROM student2 WHERE username = ?");
                    pstSelect.setString(1, username);
                    ResultSet rs = pstSelect.executeQuery();

                    if (rs.next()) {
                        String dbPassword = rs.getString("password");
                        if (dbPassword.equals(currentPassword)) {
                            PreparedStatement pstUpdate = con.prepareStatement("UPDATE student2 SET password = ? WHERE username = ?");
                            pstUpdate.setString(1, newPassword);
                            pstUpdate.setString(2, username);
                            
                            int rows = pstUpdate.executeUpdate();
                            if (rows > 0) {
                                message = "<p class='success'>🎉 Password Updated Successfully!</p>";
                            } else {
                                message = "<p class='error'>Failed to update password.</p>";
                            }
                            pstUpdate.close();
                        } else {
                            message = "<p class='error'>Incorrect current password.</p>";
                        }
                    } else {
                        message = "<p class='error'>Could not find user profile.</p>";
                    }
                    rs.close();
                    pstSelect.close();
                }
            }
        } catch (Exception e) {
            message = "<p class'error'>Database Error: " + e.getMessage() + "</p>";
        } finally {
            if (con != null) { con.close(); }
        }
    }
%>


<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Update Profile</title>
    <style>
        /* (All base CSS copied from your file) */
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Poppins', sans-serif; background: linear-gradient(135deg, #43cea2, #185a9d, #6dd5ed); background-size: 300% 300%; animation: gradientFlow 10s ease infinite; min-height: 100vh; color: #fff; }
        @keyframes gradientFlow { 0% { background-position: 0% 50%; } 50% { background-position: 100% 50%; } 100% { background-position: 0% 50%; } }
        .navbar { background: rgba(255, 255, 255, 0.15); backdrop-filter: blur(20px); border-bottom: 1px solid rgba(255, 255, 255, 0.3); box-shadow: 0 8px 30px rgba(0,0,0,0.2); padding: 15px 40px; display: flex; justify-content: space-between; align-items: center; }
        .navbar .welcome { font-size: 18px; font-weight: 600; }
        .logout-btn { padding: 9px 18px; border: none; border-radius: 12px; font-size: 15px; font-weight: 600; cursor: pointer; color: #fff; background: linear-gradient(135deg, #ff4d4d, #cc0000); transition: all 0.3s ease; }
        .logout-btn:hover { transform: translateY(-3px); box-shadow: 0 10px 25px rgba(204, 0, 0, 0.3); }
        
        /* Updated: Made container wider */
        .container-wrapper {
            width: 90%;
            max-width: 800px; /* Wider to hold two columns */
            margin: 40px auto;
            display: flex;
            gap: 30px;
            align-items: flex-start;
        }
        .form-box {
            background: rgba(255, 255, 255, 0.15);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 35px 30px;
            border: 1px solid rgba(255, 255, 255, 0.3);
            box-shadow: 0 8px 30px rgba(0,0,0,0.25);
            animation: fadeIn 1.3s ease;
            text-align: left;
            flex: 1; /* Make columns flexible */
        }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(40px); } to { opacity: 1; transform: translateY(0); } }
        .form-box h3 { color: #fff; font-size: 24px; margin-bottom: 25px; font-weight: 700; text-align: center; }
        
        input[type="text"], input[type="password"], input[type="email"] {
            width: 100%; padding: 12px; margin: 10px 0;
            border: none; border-radius: 10px; outline: none;
            font-size: 15px; font-family: 'Poppins', sans-serif;
            background: rgba(255, 255, 255, 0.25);
            color: #fff; backdrop-filter: blur(8px);
            transition: 0.3s ease;
        }
        input::placeholder { color: rgba(255,255,255,0.8); }
        input:focus { background: rgba(255,255,255,0.35); box-shadow: 0 0 10px rgba(255,255,255,0.4); }
        
        .username-field { background: rgba(0, 0, 0, 0.2); padding: 12px; border-radius: 10px; margin-bottom: 15px; font-size: 16px; }
        .username-field span { font-weight: 600; color: rgba(255,255,255,0.8); margin-right: 10px; }

        input[type="submit"] {
            width: 100%; padding: 12px; margin-top: 15px;
            border: none; border-radius: 12px; font-size: 16px;
            font-weight: 600; cursor: pointer; color: #fff;
            background: linear-gradient(135deg, #28a745, #1e7e34); /* Green submit */
            transition: all 0.3s ease;
        }
        input[type="submit"]:hover { transform: translateY(-4px); box-shadow: 0 10px 25px rgba(40,167,69,0.3); }
        
        /* NEW: Stat box styles */
        .stat-box { text-align: center; margin-bottom: 20px; }
        .stat-value { font-size: 42px; font-weight: 700; color: #00ffae; }
        .stat-label { font-size: 16px; color: rgba(255,255,255,0.8); }

        /* Form labels */
        label { font-weight: 600; font-size: 15px; color: rgba(255,255,255,0.9); }
        
        .success { color: #00ffae; margin-top: 20px; font-weight: 600; text-align: center; }
        .error { color: #ff4d4d; margin-top: 20px; font-weight: 600; text-align: center; }
        
        .back-link { display: block; margin: 30px auto 0; color: #fff; text-decoration: none; font-weight: 600; transition: opacity 0.3s; text-align: center; }
        .back-link:hover { opacity: 0.7; }
        
        /* Responsive layout */
        @media (max-width: 768px) {
            .container-wrapper { flex-direction: column; }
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

    <% if (!message.isEmpty()) { %>
        <div style="width: 90%; max-width: 800px; margin: 20px auto -20px auto;">
            <%= message %>
        </div>
    <% } %>

    <div class="container-wrapper">
        
        <div class="form-box">
            <h3>My Profile</h3>

            <div class="stat-box">
                <div class="stat-value"><%= quizCount %></div>
                <div class="stat-label">Total Quizzes Taken</div>
            </div>
            <div class="stat-box">
                <div class="stat-value"><%= new DecimalFormat("0.0").format(avgScore) %>%</div>
                <div class="stat-label">Average Score</div>
            </div>
            
            <hr style="border: 0; height: 1px; background: rgba(255,255,255,0.3); margin: 30px 0;">

            <form method="post" action="updateProfile.jsp">
                <input type="hidden" name="action" value="updateInfo">
                
                <div class="username-field">
                    <span>Username:</span> <%= username %>
                </div>
                
                <label for="full_name">Full Name:</label>
                <input type="text" id="full_name" name="full_name" placeholder="Enter your full name" value="<%= sFullName %>">
                
                <label for="email">Email:</label>
                <input type="email" id="email" name="email" placeholder="Enter your email" value="<%= sEmail %>">
                
                <input type="submit" value="Save Profile Info">
            </form>
        </div>

        <div class="form-box">
            <h3>Change Password</h3>
        
             <form method="post" action="updateProfile.jsp">
                <input type="hidden" name="action" value="updatePassword">
                
                <label for="current_pw">Current Password:</label>
                <input type="password" id="current_pw" name="current_pw" placeholder="Enter Current Password" required><br>
                
                <label for="new_pw">New Password:</label>
                <input type="password" id="new_pw" name="new_pw" placeholder="Enter New Password" required><br>
                
                <label for="confirm_pw">Confirm New Password:</label>
                <input type="password" id="confirm_pw" name="confirm_pw" placeholder="Confirm New Password" required><br>
                
                <input type="submit" value="Update Password">
            </form>
        </div>
        
    </div>
    
    <a href="student_home.jsp" class="back-link">Back to Dashboard</a>

</body>
</html>