<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Teacher - Add Question</title>
  <style>
    body {
      font-family: Arial, sans-serif;
      background: #f3f6fa;
      text-align: center;
      padding: 40px;
    }
    .form-box {
      background: #fff;
      padding: 30px;
      width: 400px;
      margin: auto;
      border-radius: 10px;
      box-shadow: 0 0 10px rgba(0,0,0,0.1);
    }
    input[type="text"] {
      width: 90%;
      padding: 10px;
      margin: 10px 0;
      border: 1px solid #ccc;
      border-radius: 5px;
    }
    input[type="submit"] {
      padding: 10px 20px;
      background: #28a745;
      color: white;
      border: none;
      border-radius: 5px;
      cursor: pointer;
    }
    input[type="submit"]:hover {
      background: #1e7e34;
    }
    .success { color: green; margin-top: 15px; }
    .error { color: red; margin-top: 15px; }
  </style>
</head>
<body>

  <div class="form-box">
    <h2>Add a New Question</h2>
    <form method="post" action="question.jsp">
      <input type="text" name="qu" placeholder="Enter question" required><br>
      <input type="text" name="ch1" placeholder="Choice 1" required><br>
      <input type="text" name="ch2" placeholder="Choice 2" required><br>
      <input type="text" name="ch3" placeholder="Choice 3" required><br>
      <input type="submit" value="Save Question">
    </form>

    <%
      String q = request.getParameter("qu");
      String c1 = request.getParameter("ch1");
      String c2 = request.getParameter("ch2");
      String c3 = request.getParameter("ch3");

      if(q != null && c1 != null && c2 != null && c3 != null) {
          try {
              Class.forName("com.mysql.cj.jdbc.Driver");
              Connection con = DriverManager.getConnection(
                  "jdbc:mysql://localhost:3306/kundan?useSSL=false&serverTimezone=UTC",
                  "root", "root");

              PreparedStatement pst = con.prepareStatement(
                  "INSERT INTO question (q, choice1, choice2, choice3) VALUES (?, ?, ?, ?)");
              pst.setString(1, q);
              pst.setString(2, c1);
              pst.setString(3, c2);
              pst.setString(4, c3);

              int rows = pst.executeUpdate();
              if(rows > 0) {
                  out.println("<p class='success'>Question saved successfully!</p>");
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
