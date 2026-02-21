package dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReservationDAO {

    private static final String URL =
        "jdbc:mysql://195.251.249.131:3306/ismgroup38?useSSL=false&serverTimezone=UTC";
    private static final String USER = "ismgroup38";
    private static final String PASS = "q4z#dr";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (Exception e) {
            throw new RuntimeException("MySQL driver not found", e);
        }
    }

    private static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }

    /* =========================================================
       INNER CLASS: ReservationResult
       ========================================================= */
    public static class ReservationResult {
        public boolean ok;
        public int reservationId;
        public String message;
    }

    /* =========================================================
       INNER CLASS: ReservationDetails
       ========================================================= */
    public static class ReservationDetails {
        public int reservationId;
        public Timestamp reservationDate;
        public double price;
        public String concertTitle;
        public String artist;
        public Date concertDate;
        public String venue;

        public int getReservationId() { return reservationId; }
        public Timestamp getReservationDate() { return reservationDate; }
        public double getPrice() { return price; }
        public String getConcertTitle() { return concertTitle; }
        public String getArtist() { return artist; }
        public Date getConcertDate() { return concertDate; }
        public String getVenue() { return venue; }

        public String getFormattedPrice() {
            return String.format("€%.2f", price);
        }
        public String getFormattedReservationDate() {
            if (reservationDate == null) return "";
            java.text.SimpleDateFormat sdf =
                new java.text.SimpleDateFormat("MMM dd, yyyy HH:mm");
            return sdf.format(reservationDate);
        }
        public String getFormattedConcertDate() {
            if (concertDate == null) return "";
            java.text.SimpleDateFormat sdf =
                new java.text.SimpleDateFormat("MMM dd, yyyy");
            return sdf.format(concertDate);
        }
    }

    /* =========================================================
       DB CONNECTION
       ========================================================= */
    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASS);
    }

    /* =========================================================
       CREATE RESERVATION (USED BY JSP)
       ========================================================= */
    public ReservationResult makeReservationFromWebsite(
            String userEmail, int concertId, int tickets) {

        ReservationResult result = new ReservationResult();

        if (isBlank(userEmail) || tickets < 1) {
            result.ok = false;
            result.message = "Invalid reservation data.";
            return result;
        }

        String sql =
            "INSERT INTO reservations (user_id, concert_id, reservation_date, price) " +
            "SELECT u.user_id, ?, NOW(), ? * c.price " +
            "FROM users u JOIN concerts c " +
            "WHERE u.email = ? AND c.concert_id = ?";

        try (Connection conn = getConnection();
             PreparedStatement ps =
                 conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, concertId);
            ps.setInt(2, tickets);
            ps.setString(3, userEmail);
            ps.setInt(4, concertId);

            int affected = ps.executeUpdate();
            if (affected == 0) {
                result.ok = false;
                result.message = "Reservation failed.";
                return result;
            }

            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    result.reservationId = rs.getInt(1);
                }
            }

            result.ok = true;
            return result;

        } catch (SQLException e) {
            e.printStackTrace();
            result.ok = false;
            result.message = "Database error.";
            return result;
        }
    }

    /* =========================================================
       GET USER RESERVATIONS
       ========================================================= */
    public List<ReservationDetails> getUserReservations(String userEmail) {
        List<ReservationDetails> reservations = new ArrayList<>();

        String sql =
            "SELECT r.reservation_id, r.reservation_date, r.price, " +
            "c.title, c.artist, c.concert_date, c.venue " +
            "FROM reservations r " +
            "JOIN users u ON r.user_id = u.user_id " +
            "JOIN concerts c ON r.concert_id = c.concert_id " +
            "WHERE u.email = ? " +
            "ORDER BY r.reservation_date DESC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, userEmail);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ReservationDetails rd = new ReservationDetails();
                    rd.reservationId = rs.getInt("reservation_id");
                    rd.reservationDate = rs.getTimestamp("reservation_date");
                    rd.price = rs.getDouble("price");
                    rd.concertTitle = rs.getString("title");
                    rd.artist = rs.getString("artist");
                    rd.concertDate = rs.getDate("concert_date");
                    rd.venue = rs.getString("venue");
                    reservations.add(rd);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return reservations;
    }
}
