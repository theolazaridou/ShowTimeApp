<%@ page import="dao.ReservationDAO, dao.ConcertDAO, model.Concert, java.util.List" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
String userRole = (String) session.getAttribute("userRole");
String userEmail = (String) session.getAttribute("userEmail");

if (userRole == null || !"customer".equals(userRole) || userEmail == null) {
    response.sendRedirect("loginpage.jsp?redirect=Reservation.jsp");
    return;
}

String error = "";
String success = "";
Concert concert = null;

String concertIdStr = request.getParameter("concertId");
boolean isPost = "POST".equalsIgnoreCase(request.getMethod());

if (concertIdStr != null && !concertIdStr.trim().isEmpty()) { // <-- Διορθωμένο
    try {
        int concertId = Integer.parseInt(concertIdStr);
        ConcertDAO concertDAO = new ConcertDAO();
        
        
        List<Concert> allConcerts = concertDAO.getAllConcerts();
        for (Concert c : allConcerts) {
            if (c.getConcertId() == concertId) {
                concert = c;
                break;
            }
        }
        
        if (concert == null) {
            error = "Concert not found.";
        }
    } catch (NumberFormatException e) {
        error = "Invalid concert ID format.";
    }
}

if (isPost) {
    if (concertIdStr == null || concertIdStr.trim().isEmpty()) { // <-- Διορθωμένο
        error = "No concert selected.";
    } else if (concert == null) {
        error = "Concert not found.";
    } else {
        int tickets = 1;
        try { 
            tickets = Integer.parseInt(request.getParameter("tickets")); 
            if (tickets < 1) tickets = 1;
            if (tickets > 10) tickets = 10;
        } catch(Exception e) { 
            tickets = 1; 
        }

        if (concert.getAvailableSeats() < tickets) {
            error = "Not enough available seats. Only " + concert.getAvailableSeats() + " seats left.";
        } else {
            ReservationDAO dao = new ReservationDAO();
            ReservationDAO.ReservationResult r = dao.makeReservationFromWebsite(userEmail, Integer.parseInt(concertIdStr), tickets);
            
            if (r.ok) {
                success = "Reservation successful! Your reservation ID is: " + r.reservationId;
                concert.setAvailableSeats(concert.getAvailableSeats() - tickets);
            } else {
                error = r.message;
            }
        }
    }
}
%>

<!DOCTYPE html>
<html lang="el">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>ShowTime – Make Reservation</title>
    <link rel="stylesheet" href="css/ShowTime_style.css">
    <style>
        .pill {
            display: inline-block;
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.875rem;
            margin-left: 10px;
            font-weight: 600;
        }
        .pill.available {
            background-color: #d4edda;
            color: #155724;
        }
        .pill.sold-out {
            background-color: #f8d7da;
            color: #721c24;
        }
        .meta-label {
            font-size: 0.875rem;
            color: #666;
            margin-bottom: 0.5rem;
            font-weight: 500;
        }
        .meta-value {
            font-size: 1.125rem;
            font-weight: 600;
            color: #111;
        }
    </style>
</head>
<body>
    <header id="siteHeader">
        <div class="topbar container">
            <a class="brand" href="CustomerHomePage.jsp" aria-label="Home page">
                <img id="logoImg" src="images/ShowTime logo.png" alt="ShowTime logo" />
                <span class="title">ShowTime</span>
            </a>
            <div class="actions">
                <div class="auth-buttons">
                    <a class="iconbtn" href="CustomerHomePage.jsp">Back to Concerts</a>
                    <a class="iconbtn" href="logout.jsp">Log Out</a>
                </div>
            </div>
        </div>
    </header>

    <main class="container">
        <h1 class="title-xl" style="margin-bottom: 10px;">Reservation</h1>
        <p class="muted" style="margin-bottom: 30px;">
            <% if (concert != null) { %>
                Complete your reservation for: <strong><%= concert.getTitle() %></strong>
            <% } else { %>
                Select a concert to make a reservation
            <% } %>
        </p>

        <% if (!error.isEmpty()) { %>
            <div class="signup-error-message" style="margin: 20px 0;">
                <%= error %>
            </div>
        <% } %>

        <% if (!success.isEmpty()) { %>
            <div style="background:#d4edda;color:#155724;padding:20px;border-radius:12px;margin:20px 0;border:2px solid #c3e6cb;">
                <h3 style="margin-top:0;">✓ Reservation Successful!</h3>
                <p><%= success %></p>
                <p>You will be redirected to the homepage shortly...</p>
            </div>
            
            <script>
                setTimeout(function(){ 
                    window.location.href="CustomerHomePage.jsp"; 
                }, 3000);
            </script>
        <% } %>

        <% if (success.isEmpty()) { %>
            <div class="grid" style="grid-template-columns: 1fr 1fr; gap: 30px;">
                
                <div class="card" style="padding: 0;">
                    <% if (concert != null) { 
                        String imageUrl = concert.getImageUrl() != null && !concert.getImageUrl().trim().isEmpty() 
                            ? concert.getImageUrl() : "";
                    %>
                        <% if (!imageUrl.isEmpty()) { %>
                            <img src="<%= imageUrl %>" alt="<%= concert.getTitle() %>" style="width:100%; height:200px; object-fit:cover;">
                        <% } else { %>
                            <div style="background: linear-gradient(135deg, var(--fuchsia-light), var(--fuchsia)); height:200px; display:flex; align-items:center; justify-content:center; color:white;">
                                <h2><%= concert.getArtist() %></h2>
                            </div>
                        <% } %>
                        
                        <div class="p" style="padding: 20px;">
                            <div class="title-lg" style="margin-bottom: 10px;">
                                <%= concert.getTitle() %>
                                <span class="pill <%= concert.getAvailableSeats() > 0 ? "available" : "sold-out" %>">
                                    <%= concert.getAvailableSeats() > 0 ? concert.getAvailableSeats() + " seats left" : "Sold Out" %>
                                </span>
                            </div>
                            
                            <div class="muted" style="margin-bottom: 15px;">
                                <%= concert.getArtist() %> • 
                                <%= concert.getVenue() != null ? concert.getVenue() : "Location TBA" %>
                            </div>
                            
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin-bottom: 20px;">
                                <div>
                                    <div class="meta-label">Date</div>
                                    <div class="meta-value"><%= concert.getFormattedDate() != null ? concert.getFormattedDate() : "TBA" %></div>
                                </div>
                                <div>
                                    <div class="meta-label">Time</div>
                                    <div class="meta-value"><%= concert.getFormattedTime() != null ? concert.getFormattedTime() : "TBA" %></div>
                                </div>
                            </div>
                            
                            <div style="background: var(--card); padding: 15px; border-radius: 12px; margin-top: 15px;">
                                <div class="meta-label">Price per ticket</div>
                                <div class="meta-value" style="font-size: 1.5rem; color: var(--fuchsia);">
                                    <%= concert.getFormattedPrice() != null ? concert.getFormattedPrice() : "€0.00" %>
                                </div>
                            </div>
                        </div>
                    <% } else { %>
                        <div class="p" style="padding: 30px; text-align: center;">
                            <h3>No Concert Selected</h3>
                            <p>Please select a concert from the homepage to make a reservation.</p>
                            <a href="CustomerHomePage.jsp" class="solid" style="display: inline-block; margin-top: 15px;">
                                Browse Concerts
                            </a>
                        </div>
                    <% } %>
                </div>
                
                <!-- Η φόρμα κράτησης -->
                <div>
                    <div class="card" style="padding: 25px;">
                        <h2 style="margin-top: 0; margin-bottom: 20px; color: var(--fuchsia);">
                            Complete Your Reservation
                        </h2>
                        
                        <% if (concert != null && concert.getAvailableSeats() > 0) { %>
                            <form method="POST">
                                <input type="hidden" name="concertId" value="<%= concertIdStr %>">
                                
                                <div style="margin-bottom: 25px;">
                                    <label style="display: block; margin-bottom: 8px; color: var(--fuchsia); font-weight: 600;">
                                        Number of Tickets
                                    </label>
                                    <select name="tickets" style="width:100%; padding:12px; border-radius:8px; border:2px solid var(--border);">
                                        <% 
                                            int maxTickets = Math.min(concert.getAvailableSeats(), 10);
                                            for(int i = 1; i <= maxTickets; i++) { 
                                        %>
                                            <option value="<%=i%>"><%=i%> ticket<%= i > 1 ? "s" : "" %></option>
                                        <% } %>
                                    </select>
                                    <p class="muted" style="margin-top: 5px; font-size: 0.9rem;">
                                        Maximum <%= maxTickets %> tickets per reservation
                                    </p>
                                </div>
                                
                                <div style="background: var(--card); padding: 20px; border-radius: 12px; margin-bottom: 25px;">
                                    <div style="display: flex; justify-content: space-between; margin-bottom: 10px;">
                                        <span>Price per ticket:</span>
                                        <span><%= concert.getFormattedPrice() != null ? concert.getFormattedPrice() : "€0.00" %></span>
                                    </div>
                                    <div style="display: flex; justify-content: space-between; font-weight: 600;">
                                        <span>Total amount:</span>
                                        <span id="totalAmount"><%= concert.getFormattedPrice() != null ? concert.getFormattedPrice() : "€0.00" %></span>
                                    </div>
                                </div>
                                
                                <div style="margin-bottom: 20px;">
                                    <label style="display: block; margin-bottom: 8px; color: var(--fuchsia); font-weight: 600;">
                                        Your Email (for confirmation)
                                    </label>
                                    <input type="email" value="<%= userEmail %>" readonly
                                           style="width:100%; padding:12px; border-radius:8px; border:2px solid var(--border); background-color: #f8f9fa;">
                                    <p class="muted" style="margin-top: 5px; font-size: 0.9rem;">
                                        Confirmation will be sent to this email
                                    </p>
                                </div>
                                
                                <button type="submit" class="solid"
                                        style="width:100%; padding:15px; font-size:1.1rem;">
                                    Confirm Reservation
                                </button>
                            </form>
                            
                            <script>
                                document.addEventListener('DOMContentLoaded', function() {
                                    const ticketSelect = document.querySelector('select[name="tickets"]');
                                    const totalAmountSpan = document.getElementById('totalAmount');
                                    const priceText = '<%= concert.getFormattedPrice() != null ? concert.getFormattedPrice() : "€0.00" %>';
                                    const priceMatch = priceText.match(/[\d,.]+/);
                                    const pricePerTicket = priceMatch ? parseFloat(priceMatch[0].replace(',', '.')) : 0;
                                    
                                    function updateTotal() {
                                        const tickets = parseInt(ticketSelect.value);
                                        const total = pricePerTicket * tickets;
                                        totalAmountSpan.textContent = '€' + total.toFixed(2);
                                    }
                                    
                                    ticketSelect.addEventListener('change', updateTotal);
                                    updateTotal();
                                });
                            </script>
                            
                        <% } else if (concert != null && concert.getAvailableSeats() <= 0) { %>
                            <div style="text-align: center; padding: 20px;">
                                <h3 style="color: #721c24;">Sold Out</h3>
                                <p>This concert is currently sold out. Please check back later or browse other concerts.</p>
                                <a href="CustomerHomePage.jsp" class="solid" style="display: inline-block; margin-top: 15px;">
                                    Find Other Concerts
                                </a>
                            </div>
                        <% } %>
                    </div>
                    
                    <div class="card" style="padding: 20px; margin-top: 20px; background-color: #fff9fb; border: 2px solid #ffccd5;">
                        <h4 style="margin-top: 0; color: var(--fuchsia);">Important Information</h4>
                        <ul style="padding-left: 20px; margin-bottom: 0;">
                            <li>Reservations are final and non-refundable</li>
                            <li>Please arrive at least 30 minutes before the show</li>
                            <li>Your reservation confirmation will be sent via email</li>
                            <li>Present your reservation ID at the entrance</li>
                        </ul>
                    </div>
                </div>
            </div>
        <% } %>
    </main>

    <footer class="container">
        <p>&copy; 2025 ShowTime. All rights reserved.</p>
    </footer>
</body>
</html>
