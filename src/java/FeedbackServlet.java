import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;


@WebServlet("/FeedbackServlet")
public class FeedbackServlet extends HttpServlet {

    static final String DB_URL  = "jdbc:mysql://localhost:3306/mess_system"
            + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    static final String DB_USER = "root";
    static final String DB_PASS = "R00t@Secure#2026"; 

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String dish    = request.getParameter("dish");
        String ratingStr = request.getParameter("rating");
        String comment = request.getParameter("comment");

        HttpSession session = request.getSession();

        if (dish == null || dish.trim().isEmpty()) {
            session.setAttribute("errorMsg", "Please select a dish.");
            response.sendRedirect("student.jsp");
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(
                DB_URL, DB_USER, DB_PASS);

            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO feedback (dish, rating, comment_text) "
                + "VALUES (?, ?, ?)");
            ps.setString(1, dish.trim());
            ps.setInt(2, Integer.parseInt(ratingStr));
            ps.setString(3,
                (comment == null || comment.trim().isEmpty())
                ? null : comment.trim());
            ps.executeUpdate();
            ps.close();
            conn.close();

            session.setAttribute("successMsg",
                "Feedback submitted successfully for: "
                + dish + " (" + ratingStr + " stars)");

        } catch (Exception e) {
            session.setAttribute("errorMsg",
                "Error saving feedback: " + e.getMessage());
        }

        response.sendRedirect("student.jsp");
    }
}