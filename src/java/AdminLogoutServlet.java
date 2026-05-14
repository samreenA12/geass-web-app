import java.io.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;


@WebServlet("/AdminLogoutServlet")
public class AdminLogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // Clear the session
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }

        // Go back to home page
        response.sendRedirect("index.jsp");
    }
}