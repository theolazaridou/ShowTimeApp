<%@ page import="dao.ReservationDAO" %>
<%@ page import="dao.ReservationDAO.ReservationDetails" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
String userRole = (String) session.getAttribute("userRole");
String userEmail = (String) session.getAttribute("userEmail");

if (userRole == null || !"customer".equals(userRole) || userEmail == null) {
    response.sendRedirect("loginpage.jsp?redirect=MyReservations.jsp");
    return;
}

ReservationDAO dao = new ReservationDAO();
List<ReservationDetails> reservations = dao.getUserReservations(userEmail);
%>

<!DOCTYPE html>
<html lang="el">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>ShowTime – My Reservations</title>
    <link rel="stylesheet" href="css/ShowTime_style.css">
    <style>
        /* Στυλ για τις κάρτες κρατήσεων */
        .reservation-card {
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 20px;
            margin-bottom: 20px;
            background: white;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .reservation-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        .reservation-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 15px;
            padding-bottom: 15px;
            border-bottom: 1px solid var(--border);
        }
        .reservation-id {
            font-size: 0.85rem;
            color: #666;
            background: var(--card);
            padding: 4px 10px;
            border-radius: 20px;
            font-weight: 500;
        }
        .concert-title {
            font-size: 1.3rem;
            font-weight: 700;
            color: var(--fuchsia);
            margin: 10px 0 5px 0;
        }
        .concert-artist {
            font-size: 1rem;
            color: var(--muted);
            margin-bottom: 5px;
        }
        .reservation-details {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 15px;
        }
        .detail-item {
            display: flex;
            flex-direction: column;
            padding: 12px;
            background: var(--card);
            border-radius: 8px;
        }
        .detail-label {
            font-size: 0.8rem;
            color: var(--muted);
            margin-bottom: 5px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .detail-value {
            font-size: 1rem;
            font-weight: 600;
            color: var(--text);
        }
        .no-reservations {
            text-align: center;
            padding: 60px 20px;
            color: var(--muted);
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
                    <a class="iconbtn" href="CustomerHomePage.jsp">Browse Concerts</a>
                    <a class="iconbtn" href="logout.jsp">Log Out</a>
                </div>
            </div>
        </div>
    </header>

    <main class="container">
        <h1 class="title-xl" style="margin-bottom: 10px;">My Reservations</h1>
        <p class="muted" style="margin-bottom: 30px;">
            View all your concert reservations
        </p>

        <% if (reservations.isEmpty()) { %>
            <div class="no-reservations">
                <div style="font-size: 4rem; margin-bottom: 20px; color: #ddd;">🎵</div>
                <h3>No Reservations Yet</h3>
                <p>You haven't made any reservations yet. Start exploring concerts!</p>
                <a href="CustomerHomePage.jsp" class="solid" style="display: inline-block; margin-top: 20px; padding: 12px 30px;">
                    Browse Concerts
                </a>
            </div>
        <% } else { %>
            <% for (ReservationDetails reservation : reservations) { %>
            <div class="reservation-card">
                <div class="reservation-header">
                    <div style="flex: 1;">
                        <div class="reservation-id">Reservation #<%= reservation.getReservationId() %></div>
                        <div class="concert-title"><%= reservation.getConcertTitle() %></div>
                        <div class="concert-artist">by <%= reservation.getArtist() %></div>
                    </div>
                </div>
                
                <div class="reservation-details">
                    <div class="detail-item">
                        <span class="detail-label">Reservation Date</span>
                        <span class="detail-value"><%= reservation.getFormattedReservationDate() %></span>
                    </div>
                    <div class="detail-item">
                        <span class="detail-label">Concert Date</span>
                        <span class="detail-value"><%= reservation.getFormattedConcertDate() %></span>
                    </div>
                    <div class="detail-item">
                        <span class="detail-label">Venue</span>
                        <span class="detail-value"><%= reservation.getVenue() %></span>
                    </div>
                    <div class="detail-item">
                        <span class="detail-label">Status</span>
                        <span class="detail-value" style="color: #38a169;">Confirmed ✓</span>
                    </div>
                </div>
            </div>
            <% } %>
        <% } %>
    </main>

    <footer class="container" style="text-align: center; padding: 20px; margin-top: 40px; color: var(--muted);">
        <p>&copy; 2025 ShowTime. All rights reserved.</p>
    </footer>
</body>
</html>
