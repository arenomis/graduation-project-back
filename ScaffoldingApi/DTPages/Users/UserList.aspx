<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>
<table>
    <tr><th colspan="3">Список пользователей чата</th></tr>
    <tr class="saf_row"><td>Логин</td><td>И.О.Фамилия</td><td>Последний Вход</td></tr>
    <%
        var userLogins = PostGreDataBaseWorker.Select(@"
SELECT
    user_login
    ,user_first
    ,user_mid
    ,user_last
    ,user_created
    ,user_creator
    ,user_lastlogin
FROM V_User_List");
    %>
    <% foreach (var login in userLogins) {%>
        <tr class="saf_row">
            <td><%= login["user_login"] %></td>
            <td><%= login["user_first"][0]+"."+login["user_mid"][0]+". "+login["user_last"] %></td>
            <td><%=login["user_lastlogin"]%></td></tr>
    <%} %>
</table>
<script>
    ReDraw();
</script>