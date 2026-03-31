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
    <tr><td><input type="button" class="form-control btn-default" nofw="1" style="display:inline-block;width:100px" value="&larr; к группам" onclick="GoToPage('Pages/Messages/ModChatsList')">
        <span class="b" style="display:inline-block;float:right;">Добавление новой группы</span></td></tr>
    <tr>
        <td>
            <input type="button" class="form-control btn-info" onclick="Refresh()" value="Обновить страницу">
        </td>
    </tr>
    <tr>
        <td>
            <input type="button" class="form-control btn-success" onclick="AddGroup()" value="Добавить чат">
        </td>
    </tr>
    <tr><td><hr></td></tr>
    <tr><td>Название группы</td></tr>
    <tr><td><input type="text" class="form-control" id="group_name"></td></tr>
    <tr><td>Изображение</td></tr>
    <tr><th>
        <img id="group_image" style="max-width:70%">
        <input type="file" id="loadFile" accept="image/*" onchange="previewFile()" value="Изображение">
    </th></tr>
    <tr><td><hr></td></tr>
    <tr><th>Пригласить пользователей</th></tr>
    <tr><td>Найти пользователя</td></tr>
    <tr><td><input type="text" class="form-control" id="user_name"></td></tr>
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
                FROM V_User_List");
                %>
                <% foreach (var login in userLogins) {%>
                    <tr class="saf_row add_user" user_id="<%= login["user_id"] %>" style="border:solid 1px gray">
                        <td style="padding: 6px 12px;"><%= login["user_login"] %></td>
                        <td style="padding: 6px 12px;">
                            <%= login["user_first"][0]+" " +login["user_mid"][0]+" "+login["user_last"] %>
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
</table>
<script>
    $('.add_user').click(function () {
        $(this).children(".user_status").toggle();
    })
    var newGroupStruct = {};
    function AddGroup() {
        group_name = $("#group_name").val();
        users_add = [];
        $(".add_user").each(function () {
            if ($(this).children(".user_status").css("display") != "none") {
                users_add.push($(this).attr("user_id"));
            }
        });
        newGroupStruct["group_name"] = group_name;
        newGroupStruct["users_ids"] = users_add;
        
        $.ajax({
            url: BaseURL + "Code_Behind/Groups/New",
            method: "POST",
            data: {
                "newGroupStruct": JSON.stringify(newGroupStruct)
            },
            success: function() {
                Refresh();
            }
        })
    }
    ReDraw();

    $("#group_image").click(function () {
        $("#loadFile").trigger("click");
    });
    function previewFile() {
        var preview = document.querySelector("#group_image");
        var file    = document.querySelector("#loadFile").files[0];
        var reader  = new FileReader();

        reader.onloadend = function () {
            preview.src = reader.result;
            newGroupStruct["group_image"] = reader.result;
        }

        if (file) {
            reader.readAsDataURL(file);
        } else {
            preview.src = "";
        }
    }

    function getBase64(file) { var reader = new FileReader(); reader.readAsDataURL(file); reader.onload = function () { console.log(reader.result); }; reader.onerror = function (error) { console.log("Error: ", error); }; }


</script>