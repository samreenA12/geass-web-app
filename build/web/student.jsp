<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<!DOCTYPE html>
<html>
<head>
    <title>Student Portal - GEASS</title>
</head>
<body bgcolor="white">

<!-- Top Bar -->
<table width="100%" bgcolor="#00468C" cellpadding="12" cellspacing="0">
    <tr>
        <td>
            <font color="white" size="4"><b>Student Portal - Weekly Mess Menu</b></font>
        </td>
        <td align="right">
            <a href="index.jsp" style="color:white;">Back to Home</a>
        </td>
    </tr>
</table>

<br>

<!-- Day Filter -->
<form method="get" action="student.jsp">
    <table cellpadding="6" style="margin-left:16px;">
        <tr>
            <td><b>Filter by Day:</b></td>
            <td>
                <select name="day" style="padding:5px; font-size:14px;">
                    <option value="All Days"  <%= "All Days".equals(request.getParameter("day"))  || request.getParameter("day")==null ? "selected" : "" %>>All Days</option>
                    <option value="Monday"    <%= "Monday".equals(request.getParameter("day"))    ? "selected" : "" %>>Monday</option>
                    <option value="Tuesday"   <%= "Tuesday".equals(request.getParameter("day"))   ? "selected" : "" %>>Tuesday</option>
                    <option value="Wednesday" <%= "Wednesday".equals(request.getParameter("day")) ? "selected" : "" %>>Wednesday</option>
                    <option value="Thursday"  <%= "Thursday".equals(request.getParameter("day"))  ? "selected" : "" %>>Thursday</option>
                    <option value="Friday"    <%= "Friday".equals(request.getParameter("day"))    ? "selected" : "" %>>Friday</option>
                    <option value="Saturday"  <%= "Saturday".equals(request.getParameter("day"))  ? "selected" : "" %>>Saturday</option>
                    <option value="Sunday"    <%= "Sunday".equals(request.getParameter("day"))    ? "selected" : "" %>>Sunday</option>
                </select>
            </td>
            <td>
                <button type="submit"
                        style="padding:6px 16px; background:#00468C; color:black; font-weight:bold; border:1px solid #ccc; cursor:pointer;">
                    Show Menu
                </button>
            </td>
        </tr>
    </table>
</form>

<br>

<!-- Menu Table -->
<%
String selectedDay = request.getParameter("day");
if (selectedDay == null) selectedDay = "All Days";

Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/mess_system?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
        "root", "R00t@Secure#2026");

    String sql;
    if ("All Days".equals(selectedDay)) {
        sql = "SELECT * FROM menu ORDER BY FIELD(day,'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday')";
        ps = conn.prepareStatement(sql);
    } else {
        sql = "SELECT * FROM menu WHERE day = ?";
        ps = conn.prepareStatement(sql);
        ps.setString(1, selectedDay);
    }
    rs = ps.executeQuery();
%>

<table border="1" cellpadding="10" cellspacing="0" width="90%"
       style="margin-left:16px; border-collapse:collapse;">
    <tr bgcolor="#00468C">
        <th style="color:white; width:50px;">No.</th>
        <th style="color:white; width:130px;">Day</th>
        <th style="color:white;">Dish / Menu Item</th>
    </tr>

<%
    int count = 1;
    boolean hasRows = false;
    while (rs.next()) {
        hasRows = true;
        String rowColor = (count % 2 == 0) ? "#f9f9f9" : "white";
%>
    <tr bgcolor="<%= rowColor %>">
        <td align="center"><%= count++ %></td>
        <td><%= rs.getString("day") %></td>
        <td>&nbsp;&nbsp;<%= rs.getString("dish") %></td>
    </tr>
<%
    }
    if (!hasRows) {
%>
    <tr>
        <td colspan="3" align="center" style="color:gray; padding:16px;">
            No menu items found for this day.
        </td>
    </tr>
<%
    }
%>
</table>

<%
} catch (Exception e) {
%>
    <p style="color:red; margin-left:16px;">Database Error: <%= e.getMessage() %></p>
<%
} finally {
    if (rs   != null) try { rs.close();   } catch(Exception ex){}
    if (ps   != null) try { ps.close();   } catch(Exception ex){}
    if (conn != null) try { conn.close(); } catch(Exception ex){}
}
%>

<br>

<!-- Feedback Section -->
<table width="90%" style="margin-left:16px;" cellpadding="6">
    <tr>
        <td bgcolor="#e8e8e8" style="border-top:3px solid #00468C; padding:10px;">
            <b style="color:#00468C; font-size:15px;">Submit Your Feedback</b>
        </td>
    </tr>
</table>

<%
String successMsg = (String) session.getAttribute("successMsg");
String errorMsg   = (String) session.getAttribute("errorMsg");
if (successMsg != null) {
    session.removeAttribute("successMsg");
%>
    <p style="color:green; margin-left:16px;"><b><%= successMsg %></b></p>
<% } %>
<% if (errorMsg != null) {
    session.removeAttribute("errorMsg");
%>
    <p style="color:red; margin-left:16px;"><b><%= errorMsg %></b></p>
<% } %>

<form action="FeedbackServlet" method="post">
    <table cellpadding="8" style="margin-left:16px;">
        <tr>
            <td><b>Select Dish:</b></td>
            <td>
                <select name="dish" style="padding:5px; font-size:13px; width:180px;" required>
                    <option value="">-- Select Dish --</option>
<%
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection c2 = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/mess_system?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
        "root", "R00t@Secure#2026");
    Statement st2 = c2.createStatement();
    ResultSet rs2 = st2.executeQuery(
        "SELECT DISTINCT dish FROM menu ORDER BY dish");
    while (rs2.next()) {
%>
                    <option value="<%= rs2.getString("dish") %>">
                        <%= rs2.getString("dish") %>
                    </option>
<%
    }
    rs2.close(); st2.close(); c2.close();
} catch(Exception e) {}
%>
                </select>
            </td>

            <td><b>Rating (1-5):</b></td>
            <td>
                <select name="rating" style="padding:5px; font-size:13px; width:60px;">
                    <option value="1">1</option>
                    <option value="2">2</option>
                    <option value="3">3</option>
                    <option value="4">4</option>
                    <option value="5">5</option>
                </select>
            </td>

            <td><b>Comment:</b></td>
            <td>
                <input type="text" name="comment"
                       style="padding:5px; font-size:13px; width:180px;"
                       placeholder="Optional comment"/>
            </td>

            <td>
                <button type="submit"
                        style="padding:7px 18px; background:#007800; color:black; font-weight:bold; border:1px solid #ccc; cursor:pointer; font-size:13px;">
                    Submit Feedback
                </button>
            </td>
        </tr>
    </table>
</form>

<br><br>

</body>
</html>
