import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;


@WebServlet("/MenuServlet")
public class MenuServlet extends HttpServlet {

    static final String DB_URL  = "jdbc:mysql://localhost:3306/mess_system"
            + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    static final String DB_USER = "root";
    static final String DB_PASS = "R00t@Secure#2026"; // add your mysql password here

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String action  = request.getParameter("action");
        String menuIdStr = request.getParameter("menu_id");
        String day     = request.getParameter("day");
        String dish    = request.getParameter("dish");

        HttpSession session = request.getSession();

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(
                DB_URL, DB_USER, DB_PASS);

            if ("save".equals(action)) {
                if (menuIdStr == null || menuIdStr.trim().isEmpty()) {
                    // ADD new item
                    PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO menu (day, dish) VALUES (?, ?)");
                    ps.setString(1, day);
                    ps.setString(2, dish);
                    ps.executeUpdate();
                    ps.close();
                    session.setAttribute("statusMsg",
                        "Added: " + dish + " on " + day);
                    session.setAttribute("statusType", "ok");
                } else {
                    // UPDATE existing item
                    PreparedStatement ps = conn.prepareStatement(
                        "UPDATE menu SET day = ?, dish = ? WHERE menu_id = ?");
                    ps.setString(1, day);
                    ps.setString(2, dish);
                    ps.setInt(3, Integer.parseInt(menuIdStr.trim()));
                    ps.executeUpdate();
                    ps.close();
                    session.setAttribute("statusMsg",
                        "Updated successfully!");
                    session.setAttribute("statusType", "ok");
                }

            } else if ("delete".equals(action)) {
                if (menuIdStr != null && !menuIdStr.trim().isEmpty()) {
                    PreparedStatement ps = conn.prepareStatement(
                        "DELETE FROM menu WHERE menu_id = ?");
                    ps.setInt(1, Integer.parseInt(menuIdStr.trim()));
                    ps.executeUpdate();
                    ps.close();
                    session.setAttribute("statusMsg",
                        "Deleted successfully!");
                    session.setAttribute("statusType", "ok");
                }
            }

            conn.close();

        } catch (Exception e) {
            session.setAttribute("statusMsg",
                "Error: " + e.getMessage());
            session.setAttribute("statusType", "err");
        }

        response.sendRedirect("admin.jsp?tab=menu");
    }
}