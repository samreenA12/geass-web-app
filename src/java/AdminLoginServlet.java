import java.io.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;


@WebServlet("/AdminLoginServlet")
public class AdminLoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String password = request.getParameter("password");

        if ("admin123".equals(password)) {
            // Set session and go to admin panel
            HttpSession session = request.getSession();
            session.setAttribute("admin", "loggedIn");
            response.sendRedirect("admin.jsp");
        } else {
            // Wrong password - go back to login with error
            request.setAttribute("error",
                "Wrong password! Please try again. Hint: admin123");
            RequestDispatcher rd =
                request.getRequestDispatcher("adminLogin.jsp");
            rd.forward(request, response);
        }
    }
}