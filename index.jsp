<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Welcome - Online Quiz Portal</title>
  <style>
    /* ===== RESET & BASE ===== */
    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
    }

    body {
      font-family: 'Poppins', sans-serif;
      background: linear-gradient(135deg, #667eea, #764ba2, #6dd5ed);
      background-size: 300% 300%;
      animation: gradientMove 10s ease infinite;
      height: 100vh;
      display: flex;
      justify-content: center;
      align-items: center;
      color: #222;
    }

    @keyframes gradientMove {
      0% { background-position: 0% 50%; }
      50% { background-position: 100% 50%; }
      100% { background-position: 0% 50%; }
    }

    /* ===== CONTAINER ===== */
    .container {
      width: 90%;
      max-width: 450px;
      background: rgba(255, 255, 255, 0.18);
      backdrop-filter: blur(20px);
      border-radius: 20px;
      padding: 45px 35px;
      text-align: center;
      box-shadow: 0 10px 30px rgba(0, 0, 0, 0.25);
      animation: fadeIn 1.2s ease;
      border: 1px solid rgba(255, 255, 255, 0.3);
    }

    @keyframes fadeIn {
      from { opacity: 0; transform: translateY(40px); }
      to { opacity: 1; transform: translateY(0); }
    }

    h1 {
      color: #fff;
      font-size: 30px;
      margin-bottom: 12px;
      font-weight: 700;
      letter-spacing: 0.8px;
    }

    p {
      color: #e8e8e8;
      font-size: 15px;
      margin-bottom: 30px;
    }

    /* ===== BUTTON STYLES ===== */
    .button {
      display: block;
      width: 100%;
      padding: 14px;
      margin: 12px 0;
      border-radius: 12px;
      font-size: 16px;
      font-weight: 600;
      border: none;
      cursor: pointer;
      color: #fff;
      position: relative;
      overflow: hidden;
      transition: transform 0.3s ease, box-shadow 0.3s ease;
      z-index: 1;
    }

    .button::before {
      content: "";
      position: absolute;
      left: -100%;
      top: 0;
      width: 100%;
      height: 100%;
      background: rgba(255,255,255,0.2);
      transition: left 0.4s ease;
      z-index: -1;
    }

    .button:hover::before {
      left: 0;
    }

    .button:hover {
      transform: translateY(-5px);
      box-shadow: 0 12px 25px rgba(0,0,0,0.25);
    }

    /* Individual Button Themes */
    .teacher {
      background: linear-gradient(135deg, #00c6ff, #0072ff);
    }

    .student {
      background: linear-gradient(135deg, #43e97b, #38f9d7);
    }

    .register {
      background: linear-gradient(135deg, #f7971e, #ffd200);
      color: #333;
      font-weight: 700;
    }

    /* ===== FOOTER ===== */
    footer {
      position: absolute;
      bottom: 20px;
      width: 100%;
      text-align: center;
      color: #eaeaea;
      font-size: 13px;
      opacity: 0.9;
    }

    footer a {
      color: #fff;
      font-weight: 600;
      text-decoration: none;
      transition: opacity 0.3s;
    }

    footer a:hover {
      opacity: 0.7;
    }

    /* ===== RESPONSIVE ===== */
    @media (max-width: 480px) {
      .container {
        padding: 35px 25px;
      }
      h1 {
        font-size: 24px;
      }
      .button {
        font-size: 15px;
      }
    }
  </style>
</head>

<body>
  <div class="container">
    <h1> Welcome to Quiz Portal</h1>
    <p>Login or Register to continue your journey</p>

    <!-- Teacher Login -->
    <form method="get" action="teacherLogin.jsp">
      <button type="submit" class="button teacher"> Teacher Login</button>
    </form>

    <!-- Student Login -->
    <form method="get" action="Login.jsp">
      <button type="submit" class="button student"> Student Login</button>
    </form>

    <!-- Register -->
    <form method="get" action="register.jsp">
      <button type="submit" class="button register"> Register Now</button>
    </form>
  </div>

  <footer>
    © 2025 Online Quiz Portal | Designed for learners
  </footer>
</body>
</html>
