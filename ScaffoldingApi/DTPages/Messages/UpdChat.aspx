<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>
    <%
        Dictionary<string, string> userInfo = (Dictionary<string, string>)Session["user"];
        if (userInfo == null)
        {
            Response.StatusCode = 401;
            return;
        }
        
        string chat_id = Request.QueryString["chat_id"];

        var chatInfo = PostGreDataBaseWorker.Select(@"
SELECT
	chat_author
	,chat_created
	,chat_name
	,chat_active
FROM
    Chats
WHERE
	chat_id = "+chat_id+@"
")[0];
        %>
<table>
    <tr><td><input type="button" class="form-control btn-default" nofw="1" style="display:inline-block;width:100px" value="&larr; к чатам" onclick="GoToPage('Pages/Messages/ModChatsList')">
        <span class="b" style="display:inline-block;float:right;">Редактирование чата "<%=chatInfo["chat_name"] %>"</span></td></tr>
    <tr>
        <td>
            <input type="button" class="form-control btn-info" onclick="Refresh()" value="Обновить страницу">
        </td>
    </tr>
    <tr>
        <td>
            <input type="button" class="form-control btn-success" onclick="UpdChat()" value="Сохранить чат">
        </td>
    </tr>
    <tr><td><hr></td></tr>
    <tr><td>Название чата</td></tr>
    <tr><td><input type="text" class="form-control" id="chat_name" value="<%=chatInfo["chat_name"] %>"></td></tr>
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
                    var userList = PostGreDataBaseWorker.Select(@"
                SELECT
                    U.user_id,
                    CU.chat_id,
                    U.user_login,
                    U.user_first,
                    U.user_mid,
                    U.user_last,
                    U.user_image
                FROM
                    Chat_User AS CU RIGHT OUTER JOIN
                    Users AS U ON CU.user_id = U.user_Id AND CU.chat_id = "+chat_id);
                    
                    foreach (var user in userList) {%>
                        <tr class="saf_row add_user" user_id="<%= user["user_id"] %>" style="border:solid 1px gray">
                            <td style="padding: 6px 12px;"><%= user["user_login"] %></td>
                            <td style="padding: 6px 12px;"><%= user["user_first"] + " " + user["user_mid"] + " " + user["user_last"] %>
                            </td>
                            <td class="user_status" style="padding: 6px 12px;color:green; <%=user["chat_id"] ==""? "display:none":"" %>">
                                Выбран
                            </td>
                        </tr>
                    <%}; %>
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
                    var groupList = PostGreDataBaseWorker.Select(@"
                    SELECT
                        COUNT(Gu.user_id) AS user_count,
                        G.group_image,
                        G.group_name,
                        G.group_id,
                        CG.chat_id
                    FROM
                        Groups AS G INNER JOIN
                        Group_User AS Gu ON G.group_id = Gu.group_id LEFT OUTER JOIN
                        Chat_Group AS CG ON G.group_id = CG.group_id AND CG.chat_id = "+chat_id+@"
                    GROUP BY
                        G.group_image,
                        G.group_name,
                        G.group_id,
                        CG.chat_id");
                %>
                <% foreach (var group in groupList) {%>
                    <tr class="saf_row add_group" group_id="<%= group["group_id"] %>" style="border:solid 1px gray">
                        <td style="padding: 6px 12px;"><%= group["group_name"] %></td>
                        <td style="padding: 6px 12px;">Всего <%= group["user_count"] %></td>
                        <td class="group_status" style="padding: 6px 12px;color:green; <%=group["chat_id"] ==""? "display:none":"" %>">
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

    function UpdChat() {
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
        updChatStruct = {
            "chat_id": <%=chat_id%>,
            "chat_name": chat_name,
            "groups_ids": groups_add,
            "users_ids": users_add
        };
        $.ajax({
            url: BaseURL + "Code_Behind/Chats/Update",
            method: "POST",
            data: {
                "updChatStruct": JSON.stringify(updChatStruct)
            },
            success: function() {
                Refresh();
            }
        })
       // console.log(updChatStruct);
    }
    ReDraw();
</script>