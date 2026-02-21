<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");
    
    String userRole = (String) session.getAttribute("userRole");
    if (userRole == null || !"admin".equals(userRole)) {
        response.sendRedirect("loginpage.jsp");
        return;
    }

    String message = "";
    boolean success = false;

    String titleValue = "", artistValue = "", concertDateValue = "", concertTimeValue = "";
    String venueValue = "", cityValue = "", priceValue = "", availableSeatsValue = "";
    String detailsValue = "", imageUrlValue = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            // Get form parameters
            String title = request.getParameter("title");
            String artist = request.getParameter("artist");
            String concertDateStr = request.getParameter("concertDate");
            String concertTimeStr = request.getParameter("concertTime");
            String venue = request.getParameter("venue");
            String city = request.getParameter("city");
            String priceStr = request.getParameter("price");
            String availableSeatsStr = request.getParameter("availableSeats");
            String details = request.getParameter("details");
            String imageUrl = request.getParameter("imageUrl");


            titleValue = (title != null) ? title : "";
            artistValue = (artist != null) ? artist : "";
            concertDateValue = (concertDateStr != null) ? concertDateStr : "";
            concertTimeStr = (concertTimeStr != null) ? concertTimeStr : "20:00";
            concertTimeValue = concertTimeStr;
            venueValue = (venue != null) ? venue : "";
            cityValue = (city != null) ? city : "";
            priceValue = (priceStr != null) ? priceStr : "";
            availableSeatsValue = (availableSeatsStr != null) ? availableSeatsStr : "";
            detailsValue = (details != null) ? details : "";
            imageUrlValue = (imageUrl != null) ? imageUrl : "";


            if(title == null || title.trim().isEmpty() ||
               artist == null || artist.trim().isEmpty() ||
               concertDateStr == null || concertDateStr.trim().isEmpty() ||
               concertTimeStr == null || concertTimeStr.trim().isEmpty() ||
               venue == null || venue.trim().isEmpty() ||
               city == null || city.trim().isEmpty() ||
               priceStr == null || priceStr.trim().isEmpty() ||
               availableSeatsStr == null || availableSeatsStr.trim().isEmpty()) {

                message = "❌ Please fill in all required fields!";
            } else {
                // Load MySQL Driver
                Class.forName("com.mysql.cj.jdbc.Driver");
                
                // Connect to database
                conn = DriverManager.getConnection(
                    "jdbc:mysql://195.251.249.131:3306/ismgroup38?useUnicode=true&characterEncoding=UTF-8&useSSL=false",
                    "ismgroup38",
                    "q4z#dr"
                );
                
                // Format time (ensure HH:mm:ss format)
                if (!concertTimeStr.contains(":")) {
                    concertTimeStr = concertTimeStr + ":00";
                }
                if (concertTimeStr.length() == 5) {  // HH:mm format
                    concertTimeStr = concertTimeStr + ":00";
                }
                

                String sql = "INSERT INTO concerts (title, artist, concert_date, concert_time, " +
                            "price, available_seats, venue, city, image_url, details) " +
                            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                
                pstmt = conn.prepareStatement(sql);
                

                pstmt.setString(1, title);
                pstmt.setString(2, artist);
                pstmt.setString(3, concertDateStr);
                pstmt.setString(4, concertTimeStr);
                pstmt.setDouble(5, Double.parseDouble(priceStr));
                pstmt.setInt(6, Integer.parseInt(availableSeatsStr));
                pstmt.setString(7, venue);
                pstmt.setString(8, city);
                pstmt.setString(9, imageUrl);
                pstmt.setString(10, details);
                

                int rowsAffected = pstmt.executeUpdate();
                success = rowsAffected > 0;
                
                if(success) {
                    session.setAttribute("successMessage", "✅ Concert added successfully!");
                    response.sendRedirect("AdminHomePage.jsp");
                    return;
                } else {
                    message = "❌ Error while saving to database.";
                }
            }
            
        } catch(ClassNotFoundException e) {
            message = "❌ MySQL Driver not found! Make sure mysql-connector-java-x.x.xx.jar is in WEB-INF/lib/";
        } catch(SQLException e) {
            message = "❌ Database error: " + e.getMessage();
            e.printStackTrace();
        } catch(NumberFormatException e) {
            message = "❌ Invalid price or available seats value. Please use numbers.";
        } catch(Exception e) {
            message = "❌ Error: " + e.getMessage();
            e.printStackTrace();
        } finally {
            // Close resources
            if (pstmt != null) { try { pstmt.close(); } catch(SQLException e) {} }
            if (conn != null) { try { conn.close(); } catch(SQLException e) {} }
        }
    }
    
    if (concertDateValue.isEmpty()) {
        java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
        concertDateValue = sdf.format(new java.util.Date());
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Concert - ShowTime</title>
    <link rel="stylesheet" href="css/AddConcert_style.css">
</head>
<body>


<div class="back-btn-container">
    <a href="AdminHomePage.jsp" class="back-btn">← Back to Admin Home</a>
</div>

<div class="login-box">
    
    <div class="form-header-inline">
        <img src="images/ShowTime logo.png" alt="ShowTime Logo" class="inline-logo">
        <h1 class="inline-title">Add Concert</h1>
    </div>

    <% if(!message.isEmpty()) { %>
        <div class="error-message"><%= message %></div>
    <% } %>

    <form method="POST">
        <div class="form-group">
            <label>Concert Title *</label>
            <input type="text" name="title" value="<%= titleValue %>" required>
        </div>
        
        <div class="form-group">
            <label>Artist/Band *</label>
            <input type="text" name="artist" value="<%= artistValue %>" required>
        </div>
        
        <div class="form-group">
            <label>Date *</label>
            <input type="date" name="concertDate" value="<%= concertDateValue %>" required>
        </div>
        
        <div class="form-group">
            <label>Time *</label>
            <input type="time" name="concertTime" value="<%= concertTimeValue %>" required>
            <small class="form-hint"></small>
        </div>
        
        <div class="form-group">
            <label>Venue *</label>
            <input type="text" name="venue" value="<%= venueValue %>" required
                   placeholder=>
        </div>
        
        <div class="form-group">
            <label>City *</label>
            <input type="text" name="city" value="<%= cityValue %>" required
                   placeholder=>
        </div>
        
        <div class="form-group">
            <label>Ticket Price (€) *</label>
            <input type="number" step="0.01" min="0" name="price"
                   value="<%= priceValue %>" >
        </div>
        
        <div class="form-group">
            <label>Available Seats *</label>
            <input type="number" min="1" name="availableSeats"
                   value="<%= availableSeatsValue %>" >
        </div>
        
        <div class="form-group">
            <label>Description</label>
            <textarea name="details" ><%= detailsValue %></textarea>
        </div>
        
        <div class="form-group">
            <label>Image URL</label>
            <input type="text" name="imageUrl" value="<%= imageUrlValue %>"
                   placeholder=>
            <small class="form-hint">Relative path to image (optional)</small>
        </div>

        <button type="submit" class="submit-btn">➕ Add Concert</button>
        
        <div class="required-note">
            <span class="required-star">*</span> Required fields
        </div>
    </form>
</div>

<script>

    document.addEventListener('DOMContentLoaded', function() {
        var today = new Date().toISOString().split('T')[0];
        var dateInput = document.querySelector('input[name="concertDate"]');
        dateInput.setAttribute('min', today);
        

        if (!dateInput.value || dateInput.value < today) {
            dateInput.value = today;
        }
        
        
        var timeInput = document.querySelector('input[name="concertTime"]');
        if (!timeInput.value) {
            timeInput.value = '20:00';
        }
    });
</script>

</body>
</html>