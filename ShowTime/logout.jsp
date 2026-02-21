<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <% session.invalidate(); response.setHeader("Cache-Control","no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma","no-cache"); response.setDateHeader("Expires", 0);
        response.sendRedirect("HomePage.jsp");
        %>