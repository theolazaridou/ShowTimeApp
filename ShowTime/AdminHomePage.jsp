<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="dao.ConcertDAO, model.Concert, java.util.List, java.text.*" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (userRole == null || !"admin".equals(userRole)) {
        response.sendRedirect("loginpage.jsp");
        return;
    }

    ConcertDAO concertDAO = new ConcertDAO();
    List<Concert> concerts = concertDAO.getAllConcerts();
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy");
    SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm");
%>
<!DOCTYPE html>
<html lang="el">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>ShowTime - Admin Home Page</title>
<link rel="stylesheet" href="css/ShowTime_style.css">

<style>
.topbar .actions .iconbtn {
    color: #ff1493;
    background: #fafafa;
    border: 1px solid #eee;
    border-radius: 12px;
    padding: 0.6rem 1rem;
    display: inline-flex;
    align-items: center;
    gap: 8px;
    font-weight: 600;
    text-decoration: none;
    height: 42px;
    transition: all 0.3s ease;
}

.concert-image {
    width: 100%;
    height: 200px;
    object-fit: cover;
    border-radius: 8px 8px 0 0;
}

.no-image {
    width: 100%;
    height: 200px;
    background: linear-gradient(135deg, #ff1493, #ff69b4);
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
    font-weight: bold;
    border-radius: 8px 8px 0 0;
}

.concert-price {
    color: #ff1493;
    font-weight: bold;
    font-size: 1.2em;
    margin: 10px 0;
}

.seat-indicator {
    display: inline-block;
    padding: 3px 8px;
    border-radius: 4px;
    font-size: 0.8em;
    margin-left: 10px;
}

.seats-available { background: #d4edda; color: #155724; }
.seats-low { background: #fff3cd; color: #856404; }
.seats-none { background: #f8d7da; color: #721c24; }

.row { display: flex; gap: 10px; }

.admin-btn {
    background: #ff1493;
    color: white;
    border: none;
    border-radius: 6px;
    padding: 6px 12px;
    cursor: pointer;
}

.admin-btn:hover { background: #ff3399; }

.empty-message {
    text-align: center;
    padding: 40px;
    color: #666;
    font-size: 1.2em;
    grid-column: 1 / -1;
}

.success-notification {
    position: fixed;
    top: 20px;
    right: 20px;
    background-color: #4CAF50;
    color: white;
    padding: 15px 20px;
    border-radius: 8px;
    z-index: 9999;
    box-shadow: 0 4px 12px rgba(0,0,0,0.2);
}

.filter-buttons {
    display: flex;
    gap: 10px;
}
</style>
</head>

<body>

<%
String successMsg = (String) session.getAttribute("successMessage");
if (successMsg != null) {
    session.removeAttribute("successMessage");
%>
<div class="success-notification">
    <%= successMsg %>
</div>
<script>
    setTimeout(() => {
        document.querySelector('.success-notification')?.remove();
    }, 5000);
</script>
<% } %>

<header id="siteHeader">
<div class="topbar container">
  <a class="brand" href="AdminHomePage.jsp">
    <img src="images/ShowTime logo.png" alt="ShowTime logo">
    <span class="title">ShowTime</span>
  </a>

  <div class="actions">
    <form id="topSearch" class="searchbar">
      <input id="topSearchInput" type="search" placeholder="Search artist, title, city...">
      <button type="submit">Search</button>
    </form>
    
    <div style="display: flex; gap: 10px;">
      <a class="iconbtn" href="AddConcert.jsp">Add Concert</a>
      <a class="iconbtn" href="logout.jsp">Logout</a>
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

  <input id="filterDate" type="date">

  <div class="filter-buttons">
    <button id="applyFiltersBtn" type="button">Apply Filters</button>
    <button id="resetFiltersBtn" type="button">Reset All</button>
  </div>
</div>

<div class="grid cards" id="adminCards">
<% if (concerts.isEmpty()) { %>
  <div class="empty-message">
    <h3>No concerts available</h3>
  </div>
<% } else {
   for (Concert concert : concerts) {
       String seatClass = "seats-available";
       String seatText = concert.getAvailableSeats() + " seats";
       if (concert.getAvailableSeats() <= 0) {
           seatClass = "seats-none";
           seatText = "Sold Out";
       } else if (concert.getAvailableSeats() <= 10) {
           seatClass = "seats-low";
           seatText = "Few left!";
       }
       
       // Format date and time
       String formattedDate = "";
       String formattedTime = "";
       if (concert.getConcertDate() != null) {
           formattedDate = dateFormat.format(concert.getConcertDate());
       }
       if (concert.getConcertTime() != null) {
           formattedTime = timeFormat.format(concert.getConcertTime());
       }
       
       // Format price
       String formattedPrice = String.format("%.2f €", concert.getPrice());
       
       String concertId = String.valueOf(concert.getConcertId());
       String title = concert.getTitle() != null ? concert.getTitle() : "No title";
       String artist = concert.getArtist() != null ? concert.getArtist() : "Unknown artist";
       String venue = concert.getVenue() != null ? concert.getVenue() : "Location unavailable";
%>

<article class="card"
         data-concert-id="<%= concertId %>"
         data-artist="<%= artist.toLowerCase() %>"
         data-title="<%= title.toLowerCase() %>"
         data-city="<%= venue.toLowerCase() %>"
         data-date="<%= formattedDate.toLowerCase() %>">
  
  <% if (concert.getImageUrl() != null && !concert.getImageUrl().isEmpty()) { %>
    <img src="<%= concert.getImageUrl() %>" class="concert-image" alt="<%= title %> - <%= artist %>">
  <% } else { %>
    <div class="no-image"><%= artist %></div>
  <% } %>

  <div class="p">
    <div class="title-lg">
      <%= title %>
      <span class="seat-indicator <%= seatClass %>"><%= seatText %></span>
    </div>

    <div class="muted">
      <%= artist %> •
      <%= venue %> •
      <%= formattedDate %>
      <% if (!formattedTime.isEmpty()) { %> • <%= formattedTime %> <% } %>
    </div>

    <div class="concert-price">
      <%= formattedPrice %>
    </div>

    <div class="row" style="justify-content:flex-end;">
      <a href="ConcertDetails.jsp?id=<%= concert.getConcertId() %>">
        <button class="admin-btn">Details</button>
      </a>
    </div>
  </div>
</article>

<% } } %>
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

  function applyAllFilters() {
    const cityFilter = document.getElementById('filterCity').value.toLowerCase();
    const dateFilter = document.getElementById('filterDate').value;
    const searchInput = document.getElementById('topSearchInput').value.toLowerCase();
    const cards = document.querySelectorAll('#adminCards .card');
    let visibleCount = 0;

    function formatDateForFilter(dateString) {
      if (!dateString) return '';
      const date = new Date(dateString);
      if (isNaN(date)) return '';
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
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
      if (searchInput) {
        const searchText = (artist + ' ' + title + ' ' + city).toLowerCase();
        if (!searchText.includes(searchInput)) visible = false;
      }

      if (visible) {
        card.style.display = '';
        visibleCount++;
      } else card.style.display = 'none';
    });

    updateCounter(visibleCount);
  }

  function resetFilters() {
    document.getElementById('filterCity').value = '';
    document.getElementById('filterDate').value = '';
    document.getElementById('topSearchInput').value = '';
    applyAllFilters();
  }

  function updateCounter(count) {
    const totalCards = document.querySelectorAll('#adminCards .card').length;
    const counterElements = document.querySelectorAll('.concert-counter');
    counterElements.forEach(element => {
      if (element.parentElement.tagName === 'FOOTER') {
        element.textContent = count < totalCards
          ? `Showing ${count} out of ${totalCards} concerts`
          : `Showing ${totalCards} out of ${totalCards} concerts`;
      }
    });
  }

  document.addEventListener('DOMContentLoaded', function() {
    document.getElementById('applyFiltersBtn')?.addEventListener('click', applyAllFilters);
    document.getElementById('resetFiltersBtn')?.addEventListener('click', resetFilters);
    document.getElementById('filterCity')?.addEventListener('change', applyAllFilters);
    document.getElementById('filterDate')?.addEventListener('change', applyAllFilters);
    document.getElementById('topSearchInput')?.addEventListener('input', applyAllFilters);
    document.querySelector('#topSearch')?.addEventListener('submit', function(e) {
      e.preventDefault();
      applyAllFilters();
    });
  });
</script>

</body>
</html>