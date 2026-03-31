<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>
    <%
        Dictionary<string, string> userInfo = (Dictionary<string, string>)Session["user"];
        if (userInfo == null)
        {
            Response.StatusCode = 401;
            return;
        }
        %>
<table>
    <tr><td><input type="button" class="form-control btn-default" nofw="1" style="display:inline-block;width:100px" value="&larr; к чатам" onclick="GoToPage('Pages/Messages/ModChatsList')">
        <span class="b" style="display:inline-block;float:right;">Добавление нового чата</span></td></tr>
    <tr>
        <td>
            <input type="button" class="form-control btn-info" onclick="Refresh()" value="Обновить страницу">
        </td>
    </tr>
    <tr>
        <td>
            <input type="button" class="form-control btn-success" onclick="AddChat()" value="Добавить чат">
        </td>
    </tr>
    <tr><td><hr></td></tr>
    <tr><td>Название чата</td></tr>
    <tr><td><input type="text" class="form-control" id="chat_name"></td></tr>
        <tr><td><hr></td></tr>
    <tr><th>Допуск для пользователей</th></tr>
    <tr><td>Найти пользователя</td></tr>
    <tr><td><input type="text" class="form-control" id="user_name"></td></tr>
    <tr><td>Выбрать пользователей</td></tr>
    <tr>
        <th>
            <table class="karkasTd">
                <thead>
                    <tr class="saf_row karkasTop">
                        <th style="padding: 6px 12px; border-radius: 4px 0px 0px 4px;">Логин</th>
                        <th style="padding: 6px 12px; border-radius: 0px 4px 4px 0px;">ФИО</th>
                        <th></th>
                    </tr>
                </thead>
                <tbody>
                <%
                    var userLogins = PostGreDataBaseWorker.Select(@"
                SELECT
                    user_id
                    ,user_login
                    ,user_first
                    ,user_mid
                    ,user_last
                    ,user_created
                    ,user_creator
                    ,user_lastlogin
                FROM V_User_List");
                %>
                <% foreach (var login in userLogins) {%>
                    <tr class="saf_row add_user" user_id="<%= login["user_id"] %>" style="border:solid 1px gray">
                        <td style="padding: 6px 12px;"><%= login["user_login"] %></td>
                        <td style="padding: 6px 12px;">
                            <%= login["user_first"][0]+" " +login["user_mid"]+" "+login["user_last"] %>
                        </td>
                        <td class="user_status" style="padding: 6px 12px;color:green; display:none">
                            Выбран
                        </td>
                    </tr>
    <%} %>
                </tbody>
            </table>
        </td>
    </tr>
    <tr><td><hr></td></tr>
    <tr><th>Допуск для групп</th></tr>
    <tr><td>Найти группу</td></tr>
    <tr><td><input type="text" class="form-control" id="group_name"></td></tr>
    <tr><td>Выбрать группы</td></tr>
    <tr>
        <th>
            <table class="karkasTd">
                <thead>
                    <tr class="saf_row karkasTop">
                        <th style="padding: 6px 12px; border-radius: 4px 0px 0px 4px;">Группа</th>
                        <th style="padding: 6px 12px; border-radius: 0px 4px 4px 0px;">Пользователей</th>
                        <th></th>
                    </tr>
                </thead>
                <tbody>
                <%
                    var groups = PostGreDataBaseWorker.Select(@"
                SELECT
	                group_id
	                ,user_count
                    ,group_name
                    ,group_image
                FROM
	                V_Group_List");
                %>
                <% foreach (var group in groups) {%>
                    <tr class="saf_row add_group" group_id="<%= group["group_id"] %>" style="border:solid 1px gray">
                        <td style="padding: 6px 12px;"><%= group["group_name"] %></td>
                        <td style="padding: 6px 12px;">Всего <%= group["user_count"] %></td>
                        <td class="group_status" style="padding: 6px 12px;color:green; display:none">
                            Выбрана
                        </td>
                    </tr>
    <%} %>
                </tbody>
            </table>
        </td>
    </tr>

</table>
<script>
    $('.add_user').click(function () {
        $(this).children(".user_status").toggle();
    })
    $('.add_group').click(function () {
        $(this).children(".group_status").toggle();
    })

    function AddChat() {
        chat_name = $("#chat_name").val();
        groups_add = [];
        $(".add_group").each(function () {
            if ($(this).children(".group_status").css("display") != "none") {
                groups_add.push($(this).attr("group_id"));
            }
        });
        users_add = [];
        $(".add_user").each(function () {
            if ($(this).children(".user_status").css("display") != "none") {
                users_add.push($(this).attr("user_id"));
            }
        });
        newChatStruct = {
            "chat_name": chat_name,
            "groups_ids": groups_add,
            "users_ids": users_add
        };
        $.ajax({
            url: BaseURL + "Code_Behind/Chats/New",
            method: "POST",
            data: {
                "newChatStruct": JSON.stringify(newChatStruct)
            },
            success: function() {
                Refresh();
            }
        })
        console.log(newChatStruct);
    }
    ReDraw();
</script>