package dao;

import model.Concert;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ConcertDAO {

    private Connection getConnection() throws SQLException {
        String url = "jdbc:mysql://195.251.249.131:3306/ismgroup38?useUnicode=true&characterEncoding=UTF-8&useSSL=false&serverTimezone=UTC";
        String user = "ismgroup38";
        String pass = "q4z#dr";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL Driver not found", e);
        }

        return DriverManager.getConnection(url, user, pass);
    }

    // ================= ADD CONCERT =================
    public boolean addConcert(Concert concert) {
        String sql = "INSERT INTO concerts " +
                "(title, artist, concert_date, concert_time, price, available_seats, " +
                "venue, city, image_url, details) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setString(1, concert.getTitle());
            stmt.setString(2, concert.getArtist());
            stmt.setDate(3, concert.getConcertDate());
            stmt.setTime(4, concert.getConcertTime());
            stmt.setDouble(5, concert.getPrice());
            stmt.setInt(6, concert.getAvailableSeats());
            stmt.setString(7, concert.getVenue());
            stmt.setString(8, concert.getCity());
            stmt.setString(9, concert.getImageUrl());
            stmt.setString(10, concert.getDetails());

            stmt.executeUpdate();

            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) {
                    concert.setConcertId(rs.getInt(1));
                }
            }

            return true;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // ================= GET ALL CONCERTS =================
    public List<Concert> getAllConcerts() {
        List<Concert> concerts = new ArrayList<>();

        String sql = "SELECT concert_id, title, artist, concert_date, concert_time, " +
                     "price, available_seats, venue, city, image_url, details " +
                     "FROM concerts ORDER BY concert_date DESC, concert_time DESC";

        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Concert c = new Concert();
                c.setConcertId(rs.getInt("concert_id"));
                c.setTitle(rs.getString("title"));
                c.setArtist(rs.getString("artist"));
                c.setConcertDate(rs.getDate("concert_date"));
                c.setConcertTime(rs.getTime("concert_time"));
                c.setPrice(rs.getDouble("price"));
                c.setAvailableSeats(rs.getInt("available_seats"));
                c.setVenue(rs.getString("venue"));
                c.setCity(rs.getString("city"));
                c.setImageUrl(rs.getString("image_url"));
                c.setDetails(rs.getString("details"));

                concerts.add(c);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return concerts;
    }
}