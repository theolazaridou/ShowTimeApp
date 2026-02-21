<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="dao.ConcertDAO, model.Concert, java.util.List" %>
<%@ page import="dao.ReservationDAO, dao.ReservationDAO.ReservationDetails" %>
<%
String userRole = (String) session.getAttribute("userRole");
if (userRole == null || !"customer".equals(userRole)) {
    response.sendRedirect("loginpage.jsp");
    return;
}

String userEmail = (String) session.getAttribute("userEmail");
int reservationCount = 0;
if (userEmail != null) {
    ReservationDAO reservationDAO = new ReservationDAO();
    List<ReservationDetails> userReservations = reservationDAO.getUserReservations(userEmail);
    reservationCount = userReservations != null ? userReservations.size() : 0;
}

ConcertDAO concertDAO = new ConcertDAO();
List<Concert> concerts = concertDAO.getAllConcerts();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>ShowTime – Concerts</title>
<link rel="stylesheet" href="css/ShowTime_style.css">
<style>
/* Badge για αριθμό κρατήσεων */
.badge {
    background-color: var(--fuchsia);
    color: white;
    border-radius: 50%;
    font-size: 0.8rem;
    font-weight: bold;
    min-width: 20px;
    height: 20px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    margin-left: 6px;
    padding: 0 6px;
}

/* Ειδοποιήσεις */
.notification {
    position: fixed;
    top: 20px;
    right: 20px;
    background: #4CAF50;
    color: white;
    padding: 15px 20px;
    border-radius: 8px;
    z-index: 1000;
    box-shadow: 0 4px 12px rgba(0,0,0,0.15);
    animation: slideIn 0.3s ease;
    font-weight: 500;
}

@keyframes slideIn {
    from { transform: translateX(100%); opacity: 0; }
    to { transform: translateX(0); opacity: 1; }
}

/* Header κουμπιά */
.auth-buttons {
    display: flex;
    align-items: center;
    gap: 10px;
}

.auth-buttons a.iconbtn {
    display: inline-flex;
    align-items: center;
    white-space: nowrap; /* Κείμενο σε μία γραμμή */
    text-decoration: none;
    color: inherit;
    padding: 6px 12px;
    border-radius: 4px;
    font-weight: 500;
    font-size: 0.95rem;
    gap: 6px; /* Απόσταση μεταξύ icon, κειμένου και badge */
}

.auth-buttons a.iconbtn svg {
    display: inline-flex;
}

.auth-buttons a.iconbtn .badge {
    display: inline-flex;
    align-items: center;
    justify-content: center;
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
            <form id="topSearch" class="searchbar" role="search">
                <input id="topSearchInput" type="search" placeholder="Search artist, title, city..."
                       aria-label="Search concerts" />
                <button type="submit">Search</button>
            </form>

            <div class="auth-buttons" id="authButtons">
                <!-- My Reservations με εικονίδιο καλαθιού και badge -->
                <a class="iconbtn reservations" href="MyReservations.jsp" id="reservationsLink">
                    <!-- Καλάθι SVG -->
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="20" height="20">
                        <path d="M6 6h15l-1.5 9h-13L4 2H1" />
                        <circle cx="9" cy="20" r="1" />
                        <circle cx="18" cy="20" r="1" />
                    </svg>
                    My Reservations
                    <!-- Badge με αριθμό κρατήσεων -->
                    <span class="badge" id="cartBadge"><%= reservationCount %></span>
                </a>

                <a class="iconbtn" href="logout.jsp">Log Out</a>
            </div>
        </div>
    </div>
</header>

<main class="container">
  <section id="page-home">

    <div class="filters" aria-label="Filters">
      <select id="filterCity">
        <option value="">All cities</option>
        <option>Athens</option>
        <option>Thessaloniki</option>
        <option>Patras</option>
        <option>Irakleion</option>
        <option>Kalamata</option>
      </select>

      <input id="filterDate" type="date" />

      <div class="filter-buttons">
        <button id="applyFiltersBtn" type="button">Apply Filters</button>
        <button id="resetFiltersBtn" type="button">Reset All</button>
      </div>
    </div>

    <div class="grid cards" id="homeCards">
      <% if (concerts.isEmpty()) { %>
        <div class="empty-message">
          <h3>No concerts available</h3>
          <p>Check back later for upcoming concerts!</p>
        </div>
      <% } else { %>
        <% for (Concert concert : concerts) {
            String concertId = String.valueOf(concert.getConcertId());
            String title = concert.getTitle() != null ? concert.getTitle() : "No title";
            String artist = concert.getArtist() != null ? concert.getArtist() : "Unknown artist";
            String venue = concert.getVenue() != null ? concert.getVenue() : "Location unavailable";
            
            String status = "Available";
            int availableSeats = concert.getAvailableSeats();
            if (availableSeats <= 0) status = "Sold Out";
            
            String imageUrl = concert.getImageUrl() != null ? concert.getImageUrl() : "";
            String formattedDate = concert.getFormattedDate() != null ? concert.getFormattedDate() : "";
            String formattedTime = concert.getFormattedTime() != null ? concert.getFormattedTime() : "";
            String formattedPrice = concert.getFormattedPrice() != null ? concert.getFormattedPrice() : "€0.00";
        %>
        <article class="card"
                 data-concert-id="<%= concertId %>"
                 data-artist="<%= artist.toLowerCase() %>"
                 data-title="<%= title.toLowerCase() %>"
                 data-city="<%= venue.toLowerCase() %>"
                 data-date="<%= formattedDate.toLowerCase() %>">
          
          <% if (imageUrl != null && !imageUrl.trim().isEmpty()) { %>
            <img src="<%= imageUrl %>" alt="<%= title %> - <%= artist %>" class="concert-image" />
          <% } else { %>
            <div class="no-image">
              <%= !artist.isEmpty() ? artist : title %>
            </div>
          <% } %>
          
          <div class="p">
            <div class="title-lg">
              <%= title %>
              <span class="concert-status <%= "Available".equalsIgnoreCase(status) ? "status-available" : "status-soldout" %>">
                <%= "Available".equalsIgnoreCase(status) ? "Available" : "Sold Out" %>
              </span>
            </div>
            
            <div class="muted">
              <%= artist %> • <%= venue %> • <%= formattedDate %>
              <% if (!formattedTime.isEmpty()) { %> • <%= formattedTime %> <% } %>
            </div>
            
            <div class="concert-price" style="margin: 10px 0;">
              <%= formattedPrice %>
            </div>
            
            <div class="space"></div>
            <div class="row" style="justify-content:flex-end;align-items:center">
              <a href="ConcertDetails.jsp?id=<%= concertId %>">
                <button class="ghost" type="button">More Details</button>
              </a>
              <% if ("Available".equalsIgnoreCase(status) && availableSeats > 0) { %>
                <a href="Reservation.jsp?concertId=<%= concertId %>">
                  <button type="button">Reserve</button>
                </a>
              <% } else { %>
                <button type="button" disabled style="background-color: #6c757d; color: white; cursor: not-allowed;">
                  Sold Out
                </button>
              <% } %>
            </div>
          </div>
        </article>
        <% } %>
      <% } %>
    </div>
  </section>
</main>

<footer class="container">
  <p>&copy; 2025 ShowTime. All rights reserved.</p>
  <div class="concert-counter">
    Showing <%= concerts.size() %> out of <%= concerts.size() %> concerts
  </div>
</footer>

<script>
function updateReservationBadge() {
    const xhr = new XMLHttpRequest();
    xhr.open('GET', 'GetReservationCountServlet?email=<%= userEmail %>', true);
    xhr.onload = function() {
        if (xhr.status === 200) {
            const count = parseInt(xhr.responseText.trim()) || 0;
            const badge = document.getElementById('cartBadge');
            if (badge) badge.textContent = count;
        }
    };
    xhr.onerror = function() { console.error('Error fetching reservation count'); };
    xhr.send();
}

function showNotification(message, type = 'success') {
    const colors = { success: '#4CAF50', error: '#f44336', info: '#2196F3', warning: '#ff9800' };
    const notification = document.createElement('div');
    notification.className = 'notification';
    notification.textContent = message;
    notification.style.backgroundColor = colors[type] || colors.success;
    document.body.appendChild(notification);
    setTimeout(() => {
        notification.style.opacity = '0';
        notification.style.transform = 'translateX(100%)';
        setTimeout(() => { if (notification.parentNode) notification.parentNode.removeChild(notification); }, 300);
    }, 3000);
}

function applyAllFilters() {
    const cityFilter = document.getElementById('filterCity').value.toLowerCase();
    const dateFilter = document.getElementById('filterDate').value;
    const searchInput = document.getElementById('topSearchInput').value.toLowerCase();
    const cards = document.querySelectorAll('#homeCards .card');
    let visibleCount = 0;

    function formatDateForFilter(dateString) {
        if (!dateString) return '';
        const date = new Date(dateString);
        if (isNaN(date)) return '';
        const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
        return months[date.getMonth()] + ' ' + date.getDate() + ', ' + date.getFullYear();
    }

    const formattedDateFilter = formatDateForFilter(dateFilter).toLowerCase();

    cards.forEach(card => {
        const artist = card.getAttribute('data-artist') || '';
        const title = card.getAttribute('data-title') || '';
        const city = card.getAttribute('data-city') || '';
        const date = card.getAttribute('data-date') || '';
        let visible = true;

        if (cityFilter && !city.includes(cityFilter)) visible = false;
        if (formattedDateFilter && !date.includes(formattedDateFilter)) visible = false;
        if (searchInput && !(artist + ' ' + title + ' ' + city).toLowerCase().includes(searchInput)) visible = false;

        card.style.display = visible ? '' : 'none';
        if (visible) visibleCount++;
    });

    const totalCards = cards.length;
    document.querySelectorAll('.concert-counter').forEach(el => {
        el.textContent = visibleCount < totalCards ? `Showing ${visibleCount} out of ${totalCards} concerts` : `Showing ${totalCards} out of ${totalCards} concerts`;
    });
}

function resetFilters() {
    document.getElementById('filterCity').value = '';
    document.getElementById('filterDate').value = '';
    document.getElementById('topSearchInput').value = '';
    applyAllFilters();
}

document.addEventListener('DOMContentLoaded', function() {
    updateReservationBadge();
    document.getElementById('applyFiltersBtn')?.addEventListener('click', applyAllFilters);
    document.getElementById('resetFiltersBtn')?.addEventListener('click', resetFilters);
    document.getElementById('filterCity')?.addEventListener('change', applyAllFilters);
    document.getElementById('filterDate')?.addEventListener('change', applyAllFilters);
    document.getElementById('topSearchInput')?.addEventListener('input', applyAllFilters);
    document.querySelector('#topSearch')?.addEventListener('submit', function(e) { e.preventDefault(); applyAllFilters(); });

    setInterval(() => { if (!document.hidden) updateReservationBadge(); }, 30000);
    document.addEventListener('visibilitychange', function() { if (!document.hidden) updateReservationBadge(); });
});
</script>

</body>
</html>
