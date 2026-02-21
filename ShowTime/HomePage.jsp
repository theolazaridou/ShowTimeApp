<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="dao.ConcertDAO, model.Concert, java.util.List" %>
<%
    ConcertDAO concertDAO = new ConcertDAO();
    List<Concert> concerts = concertDAO.getAllConcerts();
%>
<!DOCTYPE html>
<html lang="el">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>ShowTime – Concerts</title>
<link rel="stylesheet" href="css/ShowTime_style.css">
</head>
<body>

<header id="siteHeader">
    <div class="topbar container">
        <a class="brand" href="HomePage.jsp" aria-label="Home page">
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
                <a href="signup.jsp" class="solid" id="signupBtn">Sign up</a>
                <a href="loginpage.jsp" class="ghost" id="loginBtn">Login</a>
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
            if (availableSeats <= 0) {
                status = "Sold Out";
            }
            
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
              <%= artist %> •
              <%= venue %> •
              <%= formattedDate %>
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
                <a href="loginpage.jsp?concertId=<%= concertId %>">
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
      const day = ('0' + date.getDate()).slice(-2);
      const month = ('0' + (date.getMonth() + 1)).slice(-2);
      const year = date.getFullYear();
      return day + '/' + month + '/' + year;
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
    const totalCards = document.querySelectorAll('#homeCards .card').length;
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
