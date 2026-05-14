<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Login - GEASS</title>
</head>
<body bgcolor="#f0f0f0">

<br><br>
<center>
    <h2 style="color:#C83232;">Admin Login</h2>

    <% String error = (String) request.getAttribute("error");
       if (error != null) { %>
        <p style="color:red;"><%= error %></p>
    <% } %>

    <br>
    <form action="AdminLoginServlet" method="post">
        <table cellpadding="8">
            <tr>
                <td><b>Enter Password:</b></td>
                <td>
                    <input type="password" name="password"
                           style="width:200px; padding:6px; font-size:14px;"
                           placeholder="Enter admin password" required/>
                </td>
            </tr>
            <tr>
                <td colspan="2" align="center">
                    <br>
                    <button type="submit"
                            style="width:200px; height:38px; font-size:14px; font-weight:bold; background-color:#C83232; color:black; border:1px solid #ccc; cursor:pointer;">
                        Login
                    </button>
                </td>
            </tr>
        </table>
    </form>

    <br>
    <a href="index.jsp" style="color:#00468C;">Back to Home</a>
</center>

</body>
</html>
