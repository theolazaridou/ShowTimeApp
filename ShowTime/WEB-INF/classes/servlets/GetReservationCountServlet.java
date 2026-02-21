package servlets;

import dao.ReservationDAO;
import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

public class GetReservationCountServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String email = request.getParameter("email");
        if (email == null) {
            email = (String) request.getSession().getAttribute("userEmail");
        }
        
        if (email != null) {
            ReservationDAO dao = new ReservationDAO();
            int count = dao.getReservationCount(email);
            response.setContentType("text/plain");
            response.getWriter().write(String.valueOf(count));
        } else {
            response.getWriter().write("0");
        }
    }
}
