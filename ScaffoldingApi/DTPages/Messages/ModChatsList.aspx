<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>
    <%
        Dictionary<string, string> userInfo = (Dictionary<string, string>)Session["user"];
        %>
<table>
    <tr><td ><input type="button" class="form-control btn-default" nofw="1" style="display:inline-block;width:100px" value="&larr; к чатам" onclick="GoToPage('Pages/Messages/ChatList')">
        <span class="b" style="display:inline-block;float:right;">Управление чатами</span></td></tr>
    <tr><td><input type="button" class="form-control btn-info" onclick="Refresh()" value="Обновить страницу"></td></tr>
    <tr><td><input type="button" class="form-control btn-info" onclick="GoToPage('Pages/Messages/NewChat')" value="Новый чат"></td></tr>
    <tr><td><hr></td></tr>
    <tr><th>Список переписок</th></tr>
    <%
        var ChatList = PostGreDataBaseWorker.Select(@"
SELECT
	group_count
	,user_count
	,mess_count
	,chat_id
	,chat_name
	,chat_created
	,user_login
	,user_first
	,user_mid
	,user_last
	,message_created
	,chat_author
FROM
	V_Chat_Manage");
        foreach (var Chat in ChatList) { %>
        <tr class="karkasTd "><td>
            <div class="karkasTop b form-control chatheader"><span class="chat_name"><%= Chat["chat_name"] %></span></div>
            <div style="padding:3px 10px 3px 10px; display:none" class="chatbody">
                <div class="form-control">
                    <table>
                        <tr><td>Создан</td></tr>
                        <tr><td><input type="text" class="form-control" value="<%= Chat["chat_created"] %>"></td></tr>
                        <tr><td>Пользователем</td></tr>
                        <tr><td><input type="text" class="form-control" value="<%= Chat["user_first"][0]+"."+Chat["user_mid"][0]+". "+ Chat["user_last"] +" ("+Chat["user_login"]+")" %>"></td></tr>
                        <tr><td>Сообщений</td></tr>
                        <tr><td><input type="text" class="form-control" value="<%= Chat["mess_count"] %>"></td></tr>
                        <tr><td>Последнее</td></tr>
                        <tr><td><input type="text" class="form-control" value="<%= Chat["message_created"] %>"></td></tr>
                        <tr><td><hr></td></tr>
                        <tr><td><input type="button" class="form-control btn-danger" onclick="DeleteChat(<%= Chat["chat_id"] %>)" value="Удалить чат"></td></tr>
                        <tr><td><hr></td></tr>
                        <tr><td><input type="button" class="form-control btn-info" onclick="GoToPage('Pages/Messages/UpdChat?chat_id=<%= Chat["chat_id"] %>')" value="Редактировать чат"></td></tr>
                    </table>
                </div>
            </div>
        </td></tr>

    <%
        }
    %>

</table>
<script>
    $(".chatheader").click(function () {
        $(this).parent().children(".chatbody").toggle();
        ReDraw();
    })
    function DeleteChat(chat_id) {
        $.ajax({
            url: BaseURL + "Code_Behind/Chats/Delete",
            method:"POST",
            async: false,
            data: {
                "chat_id": chat_id
            },
            success: function () {
                Refresh();;
            }
        })
    }
</script>