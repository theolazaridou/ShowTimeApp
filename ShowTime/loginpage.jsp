<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>

<%
    String error = null;

    if ("POST".equalsIgnoreCase(request.getMethod())) {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            conn = DriverManager.getConnection(
                "jdbc:mysql://195.251.249.131:3306/ismgroup38?useSSL=false&serverTimezone=UTC",
                "ismgroup38",
                "q4z#dr"
            );

            String sql = "SELECT first_name, last_name, role FROM website_users WHERE email=? AND password=?";
            stmt = conn.prepareStatement(sql);
            stmt.setString(1, email);
            stmt.setString(2, password);

            rs = stmt.executeQuery();

            if (rs.next()) {
                session.setAttribute("isLoggedIn", "true");
                session.setAttribute("userFirstName", rs.getString("first_name"));
                session.setAttribute("userLastName", rs.getString("last_name"));
                session.setAttribute("userEmail", email);
                session.setAttribute("userRole", rs.getString("role"));

                if ("admin".equals(rs.getString("role"))) {
                    response.sendRedirect("AdminHomePage.jsp");
                } else {
                    response.sendRedirect("CustomerHomePage.jsp");
                }
                return;
            } else {
                error = "Incorrect email or password!";
            }

        } catch (Exception e) {
            error = "Connection error: " + e.getMessage();
        } finally {
            if (rs != null) try { rs.close(); } catch (Exception ignored) {}
            if (stmt != null) try { stmt.close(); } catch (Exception ignored) {}
            if (conn != null) try { conn.close(); } catch (Exception ignored) {}
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShowTime – Login</title>
    <link rel="stylesheet" href="css/loginpage_style.css">
</head>

<body class="login-page">

    
    <div class="back-btn-container">
        <a href="HomePage.jsp" class="back-btn">← Back to Home</a>
    </div>

    <a href="HomePage.jsp" class="login-header">
        <img src="images/ShowTime logo.png" alt="ShowTime logo">
        <span class="title">ShowTime</span>
    </a>

    <div class="login-box">
        <h2>Login</h2>

        <% if (error != null) { %>
            <div class="error-message" style="display:block;"><%= error %></div>
        <% } %>

        <form method="post">
            <div class="form-group">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" placeholder="Enter your email" required>
            </div>

            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" placeholder="Enter your password" required>
            </div>

            <button type="submit">Login</button>
        </form>
    </div>

</body>
</html>