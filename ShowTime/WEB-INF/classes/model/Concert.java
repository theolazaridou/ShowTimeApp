package model;

import java.sql.Date;
import java.sql.Time;
import java.text.SimpleDateFormat;
import java.text.NumberFormat;
import java.util.Locale;

public class Concert {

    private int concertId;
    private String title;
    private String artist;
    private Date concertDate;
    private Time concertTime;
    private double price;
    private int availableSeats;
    private String venue;
    private String city;
    private String imageUrl;
    private String details;

    // Constructor χωρίς ορίσματα
    public Concert() {
    }

    // Constructor με ορίσματα
    public Concert(String title, String artist, Date concertDate, Time concertTime,
                   double price, int availableSeats, String venue, String city,
                   String imageUrl, String details) {
        this.title = title;
        this.artist = artist;
        this.concertDate = concertDate;
        this.concertTime = concertTime;
        this.price = price;
        this.availableSeats = availableSeats;
        this.venue = venue;
        this.city = city;
        this.imageUrl = imageUrl;
        this.details = details;
    }

    // ===== GETTERS =====
    public int getConcertId() {
        return concertId;
    }

    public String getTitle() {
        return title;
    }

    public String getArtist() {
        return artist;
    }

    public Date getConcertDate() {
        return concertDate;
    }

    public Time getConcertTime() {
        return concertTime;
    }

    public double getPrice() {
        return price;
    }

    public int getAvailableSeats() {
        return availableSeats;
    }

    public String getVenue() {
        return venue;
    }

    public String getCity() {
        return city;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public String getDetails() {
        return details;
    }

    // ===== SETTERS =====
    public void setConcertId(int concertId) {
        this.concertId = concertId;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public void setArtist(String artist) {
        this.artist = artist;
    }

    public void setConcertDate(Date concertDate) {
        this.concertDate = concertDate;
    }

    public void setConcertTime(Time concertTime) {
        this.concertTime = concertTime;
    }

    public void setPrice(double price) {
        this.price = price;
    }

    public void setAvailableSeats(int availableSeats) {
        this.availableSeats = availableSeats;
    }

    public void setVenue(String venue) {
        this.venue = venue;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public void setDetails(String details) {
        this.details = details;
    }
    
    // ===== FORMATTED METHODS FOR JSP =====
    public String getFormattedDate() {
        if (concertDate == null) return "";
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
        return sdf.format(concertDate);
    }
    
    public String getFormattedTime() {
        if (concertTime == null) return "";
        SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
        return sdf.format(concertTime);
    }
    
    public String getFormattedPrice() {
        NumberFormat formatter = NumberFormat.getCurrencyInstance(Locale.GERMANY);
        return formatter.format(price).replace("€", "") + " €";
    }
    
    @Override
    public String toString() {
        return "Concert [id=" + concertId + ", title=" + title + ", artist=" + artist + 
               ", date=" + concertDate + ", city=" + city + "]";
    }
}