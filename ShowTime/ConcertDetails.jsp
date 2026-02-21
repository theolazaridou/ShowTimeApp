<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="dao.ConcertDAO, model.Concert, java.util.List" %>
<%
    response.setHeader("Cache-Control","no-store, no-cache, must-revalidate, max-age=0");
    response.setHeader("Pragma","no-cache");
    response.setDateHeader("Expires", 0);

    boolean loggedIn = "true".equals(String.valueOf(session.getAttribute("isLoggedIn")))
                      && session.getAttribute("userEmail") != null;
    
    String userRole = (String) session.getAttribute("userRole");
    if (loggedIn && userRole == null) {
        userRole = "customer";
    }
    
    if (!loggedIn) {
        session.removeAttribute("isLoggedIn");
        session.removeAttribute("userEmail");
        session.removeAttribute("userFirstName");
        session.removeAttribute("userLastName");
        session.removeAttribute("userRole");
    }
    
    
    String referrer = request.getHeader("Referer");
    String homePage = "HomePage.jsp";
    
    if (referrer != null) {
        if (referrer.contains("AdminHomePage.jsp")) {
            homePage = "AdminHomePage.jsp";
        } else if (referrer.contains("CustomerHomePage.jsp")) {
            homePage = "CustomerHomePage.jsp";
        } else if (referrer.contains("HomePage.jsp")) {
            homePage = "HomePage.jsp";
        }
    }
    
    
    if (referrer == null || referrer.trim().isEmpty()) {
        if ("admin".equals(userRole)) {
            homePage = "AdminHomePage.jsp";
        } else if ("customer".equals(userRole)) {
            homePage = "CustomerHomePage.jsp";
        }
    }
    
    
    String idParam = request.getParameter("id");
    Concert concert = null;
    
    if (idParam != null && !idParam.trim().isEmpty()) {
        try {
            int concertId = Integer.parseInt(idParam);
            ConcertDAO dao = new ConcertDAO();
            List<Concert> concerts = dao.getAllConcerts();
            for (Concert c : concerts) {
                if (c.getConcertId() == concertId) {
                    concert = c;
                    break;
                }
            }
        } catch (NumberFormatException e) {
            // Invalid ID format
        }
    }
%>
<!DOCTYPE html>
<html lang="en">

<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>ShowTime – Concert Details</title>

  
  <script>
    window.SERVER_LOGGED_IN = ("<%= loggedIn %>" === "true");
    window.HOME_PAGE = "<%= homePage %>";
    window.USER_ROLE = "<%= userRole != null ? userRole : "" %>";
  </script>

  <style>
    :root { --fuchsia:#ff1493; --fuchsia-600:#e01283; --text:#111; --muted:#666; --bg:#fff; --card:#fafafa; --border:#eee; }
    *{box-sizing:border-box}
    html,body{margin:0;padding:0;background:var(--bg);color:var(--text);font-family:Inter,system-ui,Segoe UI,Roboto,Helvetica,Arial,sans-serif}
    a{color:var(--fuchsia);text-decoration:none}
    a:hover{text-decoration:underline}
    button{cursor:pointer;border:0;border-radius:12px;padding:.7rem 1rem;font-weight:600;background:var(--fuchsia);color:#fff}
    button.ghost{background:transparent;color:var(--fuchsia);border:2px solid var(--fuchsia)}
    button:disabled{opacity:.5;cursor:not-allowed}
    input,select{width:100%;padding:.75rem;border:1px solid var(--border);border-radius:12px;background:#fff}
    input:focus,select:focus,textarea:focus{outline:2px solid var(--fuchsia);outline-offset:1px}
    .container{max-width:1100px;margin:0 auto;padding:16px}
    header{position:sticky;top:0;z-index:10;background:#fff;border-bottom:1px solid var(--border)}
    .topbar{display:flex;align-items:center;gap:16px;padding:12px 16px}
    .brand{display:flex;align-items:center;gap:12px;min-width:220px}
    .brand img{width:72px;height:72px;object-fit:cover;border-radius:50%;border:2px solid var(--border);background:#fff;box-shadow:0 2px 8px rgba(0,0,0,.1)}
    .brand .title{font-weight:800;letter-spacing:.2px}
    .searchbar{flex:1;display:flex;gap:8px}
    .searchbar input{flex:1}
    .actions{display:flex;gap:8px;align-items:center;flex-wrap:nowrap}

    
    .nav-btn {
      color: var(--text);
      text-decoration: none;
      font-weight: 600;
      padding: 0.6rem 1rem;
      border-radius: 8px;
      transition: all 0.2s ease;
      white-space: nowrap;
    }
    
    .nav-btn:hover {
      color: var(--fuchsia);
      text-decoration: none;
      background-color: rgba(255, 20, 147, 0.05);
    }
    
    .nav-btn.active {
      color: var(--fuchsia);
      font-weight: 700;
    }
    
    
    .search-btn {
      background: var(--fuchsia);
      color: white;
      border: none;
      border-radius: 12px;
      padding: 0.6rem 1.2rem;
      font-weight: 600;
      cursor: pointer;
      transition: background 0.2s ease;
    }
    
    .search-btn:hover {
      background: var(--fuchsia-600);
      text-decoration: none;
    }

    .hidden{display:none !important}

    main{padding:24px 16px}
    .card{border:1px solid var(--border);background:#fff;border-radius:16px;overflow:hidden;display:flex;flex-direction:column}
    .card img{width:100%;aspect-ratio:16/9;object-fit:contain;background:#fff}
    .card .p{padding:12px 14px}
    .muted{color:var(--muted)}
    .row{display:flex;gap:12px}
    .row.wrap{flex-wrap:wrap}
    .space{height:16px}
    .pill{display:inline-flex;align-items:center;gap:8px;padding:6px 10px;border:1px solid var(--border);border-radius:999px;background:var(--card);font-size:.9rem}
    .title-xl{font-size:1.6rem;font-weight:800}
    .title-lg{font-size:1.25rem;font-weight:800}
    .hint{font-size:.9rem;color:var(--muted)}
    .split{display:grid;grid-template-columns:1fr;gap:14px}
    @media(min-width:860px){.split{grid-template-columns:1fr 1fr}}
    footer{border-top:1px solid var(--border);padding:14px 16px;color:var(--muted)}
    .desc{white-space:pre-wrap;line-height:1.6}
    .error{text-align:center;padding:60px 20px;color:var(--muted)}
    .error h2{color:var(--fuchsia);margin-bottom:16px}
    .back-btn{margin-bottom:20px}
    
    .action-buttons {
      display: flex;
      gap: 12px;
      margin-top: 20px;
    }
    
    
    .status-badge {
      display: inline-block;
      padding: 4px 12px;
      border-radius: 999px;
      font-size: 0.8rem;
      font-weight: 600;
      margin-left: 10px;
      vertical-align: middle;
    }
    .status-available { background: #4CAF50; color: white; }
    .status-soldout { background: #f44336; color: white; }
    .status-cancelled { background: #ff9800; color: white; }
    
    
    .admin-info {
      background: #f0f8ff;
      border: 1px solid #add8e6;
      border-radius: 8px;
      padding: 12px;
      margin: 15px 0;
    }
    
    
    .soldout-message {
      background: #fff5f5;
      border: 1px solid #fecaca;
      border-radius: 8px;
      padding: 20px;
      text-align: center;
      margin: 20px 0;
    }
    
    
    .admin-action-buttons {
      display: flex;
      gap: 12px;
      margin-top: 20px;
      justify-content: flex-end;
    }
    
    
    .reserve-btn {
      background: var(--fuchsia);
      color: white;
      border: none;
      border-radius: 12px;
      padding: 0.8rem 1.5rem;
      font-weight: 600;
      cursor: pointer;
      transition: background 0.2s ease;
      font-size: 1rem;
    }
    
    .reserve-btn:hover {
      background: var(--fuchsia-600);
    }
    
    .more-concerts-btn {
      background: transparent;
      color: var(--fuchsia);
      border: 2px solid var(--fuchsia);
      border-radius: 12px;
      padding: 0.8rem 1.5rem;
      font-weight: 600;
      cursor: pointer;
      transition: all 0.2s ease;
      font-size: 1rem;
    }
    
    .more-concerts-btn:hover {
      background: rgba(255, 20, 147, 0.05);
    }
  </style>
</head>

<body>
  <header id="siteHeader">
    <div class="topbar container">
      <a class="brand" id="homeLink" href="<%= homePage %>" aria-label="Go to Home">
        <img id="logoImg" src="images/ShowTime logo.png" alt="ShowTime logo" />
        <span class="title">ShowTime</span>
      </a>

      <form id="topSearch" class="searchbar" role="search">
        <input id="topSearchInput" type="search" placeholder="Search artist, title, city…" aria-label="Search concerts" />
        <button class="search-btn" type="submit">Search</button>
      </form>

      <div class="actions" id="headerActions">
        <% if (!loggedIn) { %>
          
          <a class="nav-btn" id="registerBtn" href="signup.jsp">Sign Up</a>
          <a class="nav-btn" id="loginBtn" href="loginpage.jsp">Log In</a>
        <% } else if ("customer".equals(userRole)) { %>
          
          <a class="nav-btn" id="reservationsBtn" href="Reservation.jsp" title="Reservations">Reservations</a>
          <a class="nav-btn" id="signOutBtn" href="logout.jsp" title="Log Out">Log Out</a>
        <% } else if ("admin".equals(userRole)) { %>
          
          <a class="nav-btn" id="addConcertBtn" href="AddConcert.jsp" title="Add Concert">Add Concert</a>
          <a class="nav-btn" id="signOutBtn" href="logout.jsp" title="Log Out">Log Out</a>
        <% } %>
      </div>
    </div>
  </header>

  <main class="container">
    <section id="page-details">
      <div class="back-btn">
        <a id="backHomeLink" href="<%= homePage %>"><button class="ghost" type="button">← Back to Concerts</button></a>
      </div>

      <div id="concert-container">
        <% if (concert == null) { %>
          <div class="error">
            <h2>Concert Not Found</h2>
            <p>The concert you're looking for doesn't exist or the ID is incorrect.</p>
            <a href="<%= homePage %>"><button style="margin-top: 20px;" type="button">Return to Home Page</button></a>
          </div>
        <% } else {
          
          int availableSeats = concert.getAvailableSeats();
          String status = "Available";
          String statusClass = "status-available";
          String seatsText = "Available";
          
          if (availableSeats <= 0) {
            status = "Sold Out";
            statusClass = "status-soldout";
            seatsText = "Sold Out";
          } else if (availableSeats <= 10) {
            seatsText = "Limited seats";
          }
          
          boolean isAvailable = "Available".equals(status) && availableSeats > 0;
          
          boolean showToCustomer = isAvailable || "admin".equals(userRole);
          
          
          String priceText = concert.getFormattedPrice() != null ? concert.getFormattedPrice() : "Free Entry";
          
          
          String dateText = concert.getFormattedDate() != null ? concert.getFormattedDate() : "Date not available";
          String timeText = concert.getFormattedTime() != null ? concert.getFormattedTime() : "Time not available";
        %>
        
        <% if (!showToCustomer && "customer".equals(userRole)) { %>
          
          <div class="soldout-message">
            <h2>This concert is sold out</h2>
            <p>Unfortunately, there are no available seats for this concert.</p>
            <a href="<%= homePage %>"><button style="margin-top: 20px;" type="button">Browse Available Concerts</button></a>
          </div>
        <% } else { %>
          <div class="split">
            <div class="card">
              <% if (concert.getImageUrl() != null && !concert.getImageUrl().isEmpty()) { %>
                <img src="<%= concert.getImageUrl() %>" alt="<%= concert.getTitle() %> - <%= concert.getArtist() %>" />
              <% } else { %>
                <div style="width:100%;aspect-ratio:16/9;background:linear-gradient(135deg,#ff1493,#ff69b4);display:flex;align-items:center;justify-content:center;color:#fff;font-size:1.5rem;font-weight:bold;">
                  <%= concert.getArtist() %>
                </div>
              <% } %>
            </div>
            
            <div class="card">
              <div class="p">
                <div class="title-xl">
                  <%= concert.getTitle() %>
                  <span class="status-badge <%= statusClass %>"><%= status %></span>
                </div>
                <div class="muted"><%= concert.getArtist() %></div>
                <div class="space"></div>

                <div class="row wrap">
                  <div class="pill">City: <strong><%= concert.getVenue() != null ? concert.getVenue() : "Location not available" %></strong></div>
                  <div class="pill">Date: <strong><%= dateText %></strong></div>
                  <div class="pill">Time: <strong><%= timeText %></strong></div>
                </div>

                <!-- Admin-only information -->
                <% if ("admin".equals(userRole)) { %>
                  <div class="admin-info">
                    <div><strong>Admin Information:</strong></div>
                    <div>Available Seats: <strong><%= availableSeats %></strong></div>
                    <div>Concert ID: <strong><%= concert.getConcertId() %></strong></div>
                  </div>
                <% } %>

                <div class="space"></div>

                <% if (concert.getDetails() != null && !concert.getDetails().trim().isEmpty()) { %>
                  <p class="desc"><%= concert.getDetails().replace("\n", "<br>") %></p>
                  <div class="space"></div>
                <% } %>

                <div class="row" style="align-items:center;justify-content:space-between">
                  <div class="title-lg"><%= priceText %></div>
                  
                  <% if ("admin".equals(userRole)) { %>

                    <div class="admin-action-buttons">
                      <a href="<%= homePage %>">
                        <button class="reserve-btn" type="button">More Concerts</button>
                      </a>
                    </div>
                  <% } else { %>
                  
                    <div class="action-buttons">
                      <% if (isAvailable) { %>
                        <% if (loggedIn && "customer".equals(userRole)) { %>
                          <a href="Reservation.jsp?concertId=<%= concert.getConcertId() %>">
                            <button class="reserve-btn" type="button">Reserve Now</button>
                          </a>
                        <% } else if (!loggedIn) { %>
                          <a href="loginpage.jsp?redirect=Reservation.jsp?concertId=<%= concert.getConcertId() %>">
                            <button class="reserve-btn" type="button">Login to Reserve</button>
                          </a>
                        <% } %>
                      <% } else { %>
                        <button class="reserve-btn" type="button" disabled>Sold Out</button>
                      <% } %>
                      <a href="<%= homePage %>">
                        <button class="more-concerts-btn" type="button">More Concerts</button>
                      </a>
                    </div>
                  <% } %>
                </div>

                <div class="hint" style="margin-top:8px">Reservation only — pay at venue if required.</div>
              </div>
            </div>
          </div>
        <% } %>
        <% } %>
      </div>
    </section>
  </main>

  <footer class="container">
    <p>&copy; 2025 ShowTime. All rights reserved.</p>
  </footer>

  <script>
    const PUBLIC_HOME   = "HomePage.jsp";
    const CUSTOMER_HOME = "CustomerHomePage.jsp";
    const ADMIN_HOME    = "AdminHomePage.jsp";
    const LOGIN_PAGE    = "loginpage.jsp";

    function isUserLoggedIn(){ return window.SERVER_LOGGED_IN === true; }
    
    function getHomeUrl(){ 
      // Use the server-determined home page
      return window.HOME_PAGE || PUBLIC_HOME;
    }

    function applyHomeLinks(){
      const homeUrl = getHomeUrl();
      document.getElementById("homeLink").href = homeUrl;
      document.getElementById("backHomeLink").href = homeUrl;
    }

    function setupSearch(){
      const searchForm = document.getElementById("topSearch");
      if (searchForm) {
        searchForm.addEventListener("submit",(e)=>{
          e.preventDefault();
          const term = (document.getElementById("topSearchInput").value || "").trim();
          const homeUrl = getHomeUrl();
          location.href = term ? `${homeUrl}?search=${encodeURIComponent(term)}` : homeUrl;
        });
      }
    }

    document.addEventListener("DOMContentLoaded", ()=>{
      applyHomeLinks();
      setupSearch();
    });
  </script>
</body>
</html>