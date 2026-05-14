<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%
String adminSession = (String) session.getAttribute("admin");
if (adminSession == null || !adminSession.equals("loggedIn")) {
    response.sendRedirect("adminLogin.jsp");
    return;
}
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Panel - GEASS</title>
</head>
<body bgcolor="white">

<!-- Top Bar -->
<table width="100%" bgcolor="#C83232" cellpadding="12" cellspacing="0">
    <tr>
        <td>
            <font color="white" size="4"><b>Admin Panel - Menu and Feedback Management</b></font>
        </td>
        <td align="right">
            <a href="index.jsp" style="color:white;">Home</a>
            &nbsp;&nbsp;
            <a href="AdminLogoutServlet" style="color:white;">Logout</a>
        </td>
    </tr>
</table>

<br>

<!-- Tabs -->
<%
String tab = request.getParameter("tab");
if (tab == null) tab = "menu";
%>
<table cellpadding="0" cellspacing="0" style="margin-left:16px;">
    <tr>
        <td>
            <a href="admin.jsp?tab=menu"
               style="padding:10px 22px; background:<%= "menu".equals(tab) ? "#C83232" : "#ddd" %>;
                      color:<%= "menu".equals(tab) ? "white" : "black" %>;
                      text-decoration:none; font-weight:bold; font-size:14px;
                      border:1px solid #ccc; display:inline-block;">
                Menu Management
            </a>
        </td>
        <td>
            <a href="admin.jsp?tab=feedback"
               style="padding:10px 22px; background:<%= "feedback".equals(tab) ? "#C83232" : "#ddd" %>;
                      color:<%= "feedback".equals(tab) ? "white" : "black" %>;
                      text-decoration:none; font-weight:bold; font-size:14px;
                      border:1px solid #ccc; display:inline-block;">
                Feedback History
            </a>
        </td>
    </tr>
</table>

<hr style="margin:0 0 16px 0;">

<!-- ========== MENU MANAGEMENT TAB ========== -->
<% if ("menu".equals(tab)) { %>

<%
String statusMsg  = (String) session.getAttribute("statusMsg");
String statusType = (String) session.getAttribute("statusType");
if (statusMsg != null) {
    session.removeAttribute("statusMsg");
    session.removeAttribute("statusType");
}
%>

<% if (statusMsg != null) { %>
    <p style="color:<%= "ok".equals(statusType) ? "green" : "red" %>; margin-left:16px;">
        <b><%= statusMsg %></b>
    </p>
<% } %>

<table width="98%" cellpadding="10" cellspacing="10" style="margin-left:8px;">
<tr valign="top">

    <!-- Left: Form -->
    <td width="40%" bgcolor="#f8f8f8" style="border:1px solid #ccc;">
        <b style="color:#00468C; font-size:15px;">Add / Update Menu Item</b>
        <br><br>

        <form action="MenuServlet" method="post">
            <input type="hidden" name="action" value="save"/>
            <input type="hidden" name="menu_id" id="menu_id" value=""/>

            <table cellpadding="6">
                <tr>
                    <td><b>Day:</b></td>
                    <td>
                        <select name="day" id="daySelect"
                                style="padding:5px; font-size:13px; width:180px;">
                            <option value="Monday">Monday</option>
                            <option value="Tuesday">Tuesday</option>
                            <option value="Wednesday">Wednesday</option>
                            <option value="Thursday">Thursday</option>
                            <option value="Friday">Friday</option>
                            <option value="Saturday">Saturday</option>
                            <option value="Sunday">Sunday</option>
                        </select>
                    </td>
                </tr>
                <tr>
                    <td><b>Dish Name:</b></td>
                    <td>
                        <input type="text" name="dish" id="dishInput"
                               style="padding:5px; font-size:13px; width:180px;"
                               placeholder="Enter dish name" required/>
                    </td>
                </tr>
                <tr>
                    <td colspan="2">
                        <button type="submit"
                                style="padding:7px 18px; background:#009600; color:black; font-weight:bold; border:1px solid #ccc; cursor:pointer;">
                            Add
                        </button>
                        &nbsp;
                        <button type="button"
                                style="padding:7px 18px; background:#E07800; color:black; font-weight:bold; border:1px solid #ccc; cursor:pointer;"
                                onclick="document.getElementById('menu_id').value != '' ? this.form.submit() : alert('Click a row from the table first!')">
                            Update
                        </button>
                        &nbsp;
                        <button type="button"
                                style="padding:7px 18px; background:#888; color:black; font-weight:bold; border:1px solid #ccc; cursor:pointer;"
                                onclick="clearForm()">
                            Clear
                        </button>
                    </td>
                </tr>
            </table>
        </form>

        <br>
        <hr>
        <br>

        <!-- Delete form -->
        <form action="MenuServlet" method="post" id="deleteForm">
            <input type="hidden" name="action"  value="delete"/>
            <input type="hidden" name="menu_id" id="delete_id" value=""/>
            <button type="button"
                    style="padding:8px; width:100%; background:#C83232; color:black; font-weight:bold; border:1px solid #ccc; cursor:pointer; font-size:13px;"
                    onclick="deleteRow()">
                Delete Selected Row
            </button>
        </form>
    </td>

    <!-- Right: Menu Table -->
    <td width="60%">
        <b style="color:#00468C; font-size:14px;">
            Current Menu List &nbsp;
            <small style="color:gray; font-weight:normal;">(click any row to edit)</small>
        </b>
        <br><br>

        <table border="1" cellpadding="8" cellspacing="0"
               width="100%" style="border-collapse:collapse;">
            <tr bgcolor="#C83232">
                <th style="color:white; width:40px;">ID</th>
                <th style="color:white; width:100px;">Day</th>
                <th style="color:white;">Dish</th>
            </tr>
<%
Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/mess_system?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
        "root", "R00t@Secure#2026");
    ps = conn.prepareStatement(
        "SELECT * FROM menu ORDER BY FIELD(day,'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday')");
    rs = ps.executeQuery();
    int rowNum = 1;
    while (rs.next()) {
        int id     = rs.getInt("menu_id");
        String day = rs.getString("day");
        String dish= rs.getString("dish");
        String bg  = (rowNum % 2 == 0) ? "#f9f9f9" : "white";
%>
            <tr bgcolor="<%= bg %>"
                onclick="fillForm(<%= id %>,'<%= day %>','<%= dish.replace("'","\\'") %>')"
                style="cursor:pointer;"
                onmouseover="this.bgcolor='#ffe0e0'"
                onmouseout="this.bgcolor='<%= bg %>'">
                <td align="center"><%= id %></td>
                <td><%= day %></td>
                <td><%= dish %></td>
            </tr>
<%
        rowNum++;
    }
} catch(Exception e) {
%>
            <tr><td colspan="3" style="color:red;">Error: <%= e.getMessage() %></td></tr>
<%
} finally {
    if (rs   != null) try { rs.close();   } catch(Exception ex){}
    if (ps   != null) try { ps.close();   } catch(Exception ex){}
    if (conn != null) try { conn.close(); } catch(Exception ex){}
}
%>
        </table>
    </td>

</tr>
</table>

<script>
function fillForm(id, day, dish) {
    document.getElementById('menu_id').value   = id;
    document.getElementById('dishInput').value = dish;
    var sel = document.getElementById('daySelect');
    for (var i = 0; i < sel.options.length; i++) {
        if (sel.options[i].value === day) {
            sel.selectedIndex = i; break;
        }
    }
}
function clearForm() {
    document.getElementById('menu_id').value   = '';
    document.getElementById('dishInput').value = '';
    document.getElementById('daySelect').selectedIndex = 0;
}
function deleteRow() {
    var id = document.getElementById('menu_id').value;
    if (id === '') { alert('Please click a row from the table first!'); return; }
    if (confirm('Are you sure you want to delete this item?')) {
        document.getElementById('delete_id').value = id;
        document.getElementById('deleteForm').submit();
    }
}
</script>

<% } %>

<!-- ========== FEEDBACK HISTORY TAB ========== -->
<% if ("feedback".equals(tab)) { %>

<div style="margin:0 16px;">
    <b style="color:#00468C; font-size:15px;">Student Feedback History</b>
    <br><br>

    <!-- Search -->
    <form method="get" action="admin.jsp">
        <input type="hidden" name="tab" value="feedback"/>
        <table cellpadding="6">
            <tr>
                <td><b>Search by dish:</b></td>
                <td>
                    <input type="text" name="search"
                           style="padding:5px; font-size:13px; width:180px;"
                           value="<%= request.getParameter("search") != null ? request.getParameter("search") : "" %>"
                           placeholder="Type dish name"/>
                </td>
                <td>
                    <button type="submit"
                            style="padding:6px 14px; background:#00468C; color:black; font-weight:bold; border:1px solid #ccc; cursor:pointer;">
                        Search
                    </button>
                </td>
                <td>
                    <a href="admin.jsp?tab=feedback">
                        <button type="button"
                                style="padding:6px 14px; background:#888; color:black; font-weight:bold; border:1px solid #ccc; cursor:pointer;">
                            Show All
                        </button>
                    </a>
                </td>
            </tr>
        </table>
    </form>

    <br>

    <!-- Feedback Table -->
    <table border="1" cellpadding="8" cellspacing="0"
           width="100%" style="border-collapse:collapse;">
        <tr bgcolor="#00468C">
            <th style="color:white; width:40px;">No.</th>
            <th style="color:white;">Dish</th>
            <th style="color:white; width:70px;">Rating</th>
            <th style="color:white; width:90px;">Stars</th>
            <th style="color:white;">Comment</th>
            <th style="color:white; width:160px;">Date and Time</th>
        </tr>
<%
String search = request.getParameter("search");
if (search == null) search = "";

Connection conn2 = null;
PreparedStatement ps2 = null;
ResultSet rs2 = null;
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn2 = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/mess_system?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
        "root", "R00t@Secure#2026");

    String sql2 = search.isEmpty()
        ? "SELECT * FROM feedback ORDER BY feedback_id DESC"
        : "SELECT * FROM feedback WHERE dish LIKE ? ORDER BY feedback_id DESC";
    ps2 = conn2.prepareStatement(sql2);
    if (!search.isEmpty()) ps2.setString(1, "%" + search + "%");
    rs2 = ps2.executeQuery();

    int count = 1;
    boolean hasRows = false;
    while (rs2.next()) {
        hasRows = true;
        int rating = rs2.getInt("rating");
        StringBuilder stars = new StringBuilder();
        for (int i = 1; i <= 5; i++) {
            stars.append(i <= rating ? "* " : "- ");
        }
        String comment = rs2.getString("comment_text");
        String time    = rs2.getString("submitted_at");
        String rowBg   = (count % 2 == 0) ? "#f9f9f9" : "white";
%>
        <tr bgcolor="<%= rowBg %>">
            <td align="center"><%= count++ %></td>
            <td><%= rs2.getString("dish") %></td>
            <td align="center"><%= rating %> / 5</td>
            <td style="color:#E0A000;"><%= stars.toString().trim() %></td>
            <td><%= comment != null ? comment : "-" %></td>
            <td style="font-size:12px;"><%= time != null ? time : "-" %></td>
        </tr>
<%
    }
    if (!hasRows) {
%>
        <tr>
            <td colspan="6" align="center" style="color:gray; padding:16px;">
                No feedback found.
            </td>
        </tr>
<%
    }
} catch(Exception e) {
%>
        <tr>
            <td colspan="6" style="color:red;">Error: <%= e.getMessage() %></td>
        </tr>
<%
} finally {
    if (rs2   != null) try { rs2.close();   } catch(Exception ex){}
    if (ps2   != null) try { ps2.close();   } catch(Exception ex){}
    if (conn2 != null) try { conn2.close(); } catch(Exception ex){}
}
%>
    </table>

    <!-- Summary -->
    <br>
<%
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection c3 = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/mess_system?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
        "root", "R00t@Secure#2026");
    Statement st3 = c3.createStatement();
    ResultSet r3  = st3.executeQuery(
        "SELECT COUNT(*) as total, AVG(rating) as avg FROM feedback");
    if (r3.next()) {
%>
    <p style="color:gray; font-size:13px;">
        Total Feedback: <b><%= r3.getInt("total") %></b>
        &nbsp;&nbsp;|&nbsp;&nbsp;
        Average Rating: <b><%= String.format("%.2f", r3.getDouble("avg")) %> / 5.00</b>
    </p>
<%
    }
    r3.close(); st3.close(); c3.close();
} catch(Exception e) {}
%>
</div>

<% } %>

</body>
</html>
