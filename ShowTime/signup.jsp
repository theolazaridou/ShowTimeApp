<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>

<%
    String error = null;
    String firstNameValue = "";
    String lastNameValue = "";
    String phoneValue = "";
    String emailValue = "";
    String roleValue = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String firstName = request.getParameter("firstName");
        String lastName = request.getParameter("lastName");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String role = request.getParameter("role");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        firstNameValue = firstName != null ? firstName : "";
        lastNameValue = lastName != null ? lastName : "";
        phoneValue = phone != null ? phone : "";
        emailValue = email != null ? email : "";
        roleValue = role != null ? role : "";

        if (password == null || confirmPassword == null || !password.equals(confirmPassword)) {
            error = "Passwords do not match";
        } else if (password.length() < 6) {
            error = "Password must be at least 6 characters";
        } else if (role == null || role.isEmpty()) {
            error = "You must select a role";
        } else {
            Connection conn = null;
            PreparedStatement pstmt = null;
            
            try {

                Class.forName("com.mysql.cj.jdbc.Driver");
                
                conn = DriverManager.getConnection(
                    "jdbc:mysql://195.251.249.131:3306/ismgroup38?useSSL=false&serverTimezone=UTC",
                    "ismgroup38",
                    "q4z#dr"
                );
                

                Statement stmt = conn.createStatement();
                String createTableSQL =
                    "CREATE TABLE IF NOT EXISTS website_users (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "first_name VARCHAR(50) NOT NULL, " +
                    "last_name VARCHAR(50) NOT NULL, " +
                    "phone VARCHAR(20), " +
                    "email VARCHAR(100) UNIQUE NOT NULL, " +
                    "password VARCHAR(255) NOT NULL, " +
                    "role VARCHAR(20) DEFAULT 'customer', " +
                    "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP" +
                    ")";
                
                stmt.executeUpdate(createTableSQL);
                stmt.close();
                
                String checkSql = "SELECT 1 FROM website_users WHERE email = ? LIMIT 1";
                pstmt = conn.prepareStatement(checkSql);
                pstmt.setString(1, email);
                ResultSet rs = pstmt.executeQuery();
                
                if (rs.next()) {
                    error = "Email already in use";
                    rs.close();
                    pstmt.close();
                } else {
                    rs.close();
                    pstmt.close();
                    
                    String sql = "INSERT INTO website_users (first_name, last_name, phone, email, password, role) VALUES (?,?,?,?,?,?)";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setString(1, firstName);
                    pstmt.setString(2, lastName);
                    pstmt.setString(3, phone);
                    pstmt.setString(4, email);
                    pstmt.setString(5, password);
                    pstmt.setString(6, role);
                    
                    int rows = pstmt.executeUpdate();
                    
                    if (rows > 0) {
                        // Successful registration
                        session.setAttribute("isLoggedIn", "true");
                        session.setAttribute("userFirstName", firstName);
                        session.setAttribute("userLastName", lastName);
                        session.setAttribute("userEmail", email);
                        session.setAttribute("userRole", role);
                        
                        // Redirect based on role
                        if ("admin".equals(role)) {
                            response.sendRedirect("AdminHomePage.jsp");
                        } else {
                            response.sendRedirect("CustomerHomePage.jsp");
                        }
                        return;
                    } else {
                        error = "Registration failed";
                    }
                }
                
            } catch (SQLException sqle) {
                error = "Database error: " + sqle.getMessage();
            } catch (ClassNotFoundException cnfe) {
                error = "Error: MySQL Driver is missing.";
            } catch (Exception e) {
                error = "Error: " + e.getMessage();
            } finally {
                try { if (pstmt != null) pstmt.close(); } catch (Exception ignored) {}
                try { if (conn != null) conn.close(); } catch (Exception ignored) {}
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>ShowTime – Sign Up</title>
  <link rel="stylesheet" href="css/signup_style.css">
  <style>
    .success-msg {
        color: green;
        font-weight: bold;
        background: #e8f8e8;
        padding: 10px;
        border-radius: 5px;
        border: 1px solid #c3e6c3;
    }
    .error-msg {
        color: #721c24;
        background: #f8d7da;
        padding: 10px;
        border-radius: 5px;
        border: 1px solid #f5c6cb;
    }
    select {
        width: 100%;
        padding: 12px 15px;
        border: 1px solid #ddd;
        border-radius: 8px;
        font-size: 16px;
        background: white;
        margin-top: 5px;
    }
    select:focus {
        outline: none;
        border-color: #6c63ff;
        box-shadow: 0 0 0 2px rgba(108, 99, 255, 0.2);
    }
  </style>
</head>

<body>
  <a href="HomePage.jsp" class="back-btn">← Back to Home</a>
  
  <div class="signup-container">
    <a href="HomePage.jsp" class="login-header">
      <img src="images/ShowTime logo.png" alt="ShowTime logo" />
      <span class="title">ShowTime</span>
    </a>

    <div class="signup-box">
      <h2>Create Account</h2>
      

      <% if (error != null) { %>
        <div class="signup-error-message error-msg">
          <%= error %>
        </div>
      <% } %>

      <form method="post" id="signupForm">
        
        <div class="form-group">
          <label for="firstName">First Name</label>
          <input type="text" id="firstName" name="firstName" placeholder="First Name" value="<%= firstNameValue %>" required>
        </div>

        <div class="form-group">
          <label for="lastName">Last Name</label>
          <input type="text" id="lastName" name="lastName" placeholder="Last Name" value="<%= lastNameValue %>" required>
        </div>

        <div class="form-group">
          <label for="phone">Phone</label>
          <input type="tel" id="phone" name="phone" placeholder="Phone" value="<%= phoneValue %>">
        </div>

        <div class="form-group">
          <label for="email">Email</label>
          <input type="email" id="email" name="email" placeholder="Email" value="<%= emailValue %>" required>
        </div>

        <div class="form-group">
          <label for="role">Role *</label>
          <select id="role" name="role" required>
            <option value="">Select role</option>
            <option value="customer" <%= "customer".equals(roleValue) ? "selected" : "" %>>Customer</option>
            <option value="admin" <%= "admin".equals(roleValue) ? "selected" : "" %>>Admin</option>
          </select>
        </div>

        <div class="form-group">
          <label for="password">Password</label>
          <div class="password-wrapper">
            <input type="password" id="password" name="password" placeholder="Password" required>
            <button type="button" class="password-toggle" data-target="password">Show</button>
          </div>
          <div class="error-message" id="password-error"></div>
        </div>

        <div class="form-group">
          <label for="confirmPassword">Confirm Password</label>
          <div class="password-wrapper">
            <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Confirm Password" required>
            <button type="button" class="password-toggle" data-target="confirmPassword">Show</button>
          </div>
          <div class="error-message" id="confirm-password-error"></div>
        </div>

        <button type="submit">Create Account</button>
      </form>
      
      <div class="signup-login-link">
        Already have an account? <a href="loginpage.jsp">Log In</a>
      </div>
    </div>
  </div>

  <script>
    document.querySelectorAll('.password-toggle').forEach(button => {
      button.addEventListener('click', function() {
        const targetId = this.getAttribute('data-target');
        const targetInput = document.getElementById(targetId);
        
        if (targetInput.type === 'password') {
          targetInput.type = 'text';
          this.textContent = 'Hide';
        } else {
          targetInput.type = 'password';
          this.textContent = 'Show';
        }
      });
    });

    const signupForm = document.getElementById('signupForm');
    const passwordInput = document.getElementById('password');
    const confirmPasswordInput = document.getElementById('confirmPassword');
    const passwordError = document.getElementById('password-error');
    const confirmPasswordError = document.getElementById('confirm-password-error');
    const roleSelect = document.getElementById('role');

    function validatePassword() {
      const password = passwordInput.value;
      const confirmPassword = confirmPasswordInput.value;
      let isValid = true;

      passwordError.style.display = 'none';
      confirmPasswordError.style.display = 'none';
      passwordInput.classList.remove('error', 'success');
      confirmPasswordInput.classList.remove('error', 'success');

      if (password.length < 6) {
        passwordError.textContent = 'Password must be at least 6 characters';
        passwordError.style.display = 'block';
        passwordInput.classList.add('error');
        isValid = false;
      } else {
        passwordInput.classList.add('success');
      }

      if (password !== confirmPassword) {
        confirmPasswordError.textContent = 'Passwords do not match';
        confirmPasswordError.style.display = 'block';
        confirmPasswordInput.classList.add('error');
        isValid = false;
      } else if (confirmPassword.length > 0) {
        confirmPasswordInput.classList.add('success');
      }

      return isValid;
    }

    function validateRole() {
      if (!roleSelect.value) {
        roleSelect.style.borderColor = '#dc3545';
        return false;
      } else {
        roleSelect.style.borderColor = '#28a745';
        return true;
      }
    }

    passwordInput.addEventListener('input', validatePassword);
    confirmPasswordInput.addEventListener('input', validatePassword);
    roleSelect.addEventListener('change', validateRole);

    signupForm.addEventListener('submit', (e) => {
      const isPasswordValid = validatePassword();
      const isRoleValid = validateRole();
      
      if (!isPasswordValid || !isRoleValid) {
        e.preventDefault();
        if (!isRoleValid) {
          alert('You must select a role!');
        }
        return;
      }
    });
  
  </script>

</body>

</html>