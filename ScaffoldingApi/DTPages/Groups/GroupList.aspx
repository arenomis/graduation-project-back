<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>
<table>
    <tr><th colspan="3">Список Ваших групп</th></tr>
    <tr>
        <td>
            <input type="button" class="form-control btn-info" onclick="Refresh()" value="Обновить страницу">
        </td>
    </tr>
    
    <%
        Dictionary<string, string> userInfo = (Dictionary<string, string>)Session["user"];
        var userGroups = PostGreDataBaseWorker.Select(@"
SELECT
	V_Group_List.group_name,
	V_Group_List.user_count,
	V_Group_List.group_image,
	V_Group_List.group_id
FROM
	Group_User INNER JOIN
	V_Group_List ON Group_User.group_id = V_Group_List.group_id
WHERE
	(Group_User.active = 1)
	AND (V_Group_List.active = 1)
	AND (Group_User.user_id = " + userInfo["user_id"] + @")
");
        if (userGroups.Count > 0)
        foreach (var group in userGroups) {%>
        <tr>
            <td>
                <div style="margin-top:15px" class="karkasTd" group="<%=group["group_id"] %>">
                    <div class="karkasTop b groupheader form-control" groupId="<%=group["group_id"] %>">
                        <span class="group_name"><%= group["group_name"] %></span>
                    </div>
                    <div style="padding:3px 3px 3px 15px">
                    </div>
                </div>
            </td>
        </tr>
    <%}
        else {%>
        <tr>
            <th>
                Вы не состоите ни в одной группе
            </th>
        </tr>
    <%}
        var userRSVP = PostGreDataBaseWorker.Select(@"
SELECT
    group_name,
    group_id,
    fromuser_login,
    touser_id,
    fromuser_id,
    group_image
FROM
    v_group_rsvp
WHERE
	touser_id = " + userInfo["user_id"] + @"
");
        if (userRSVP.Count > 0)
        {%>
    <tr><th colspan="3"><hr></th></tr>
    <tr><th colspan="3">Приглашения в группы</th></tr>
    <%
            foreach (var group in userRSVP)
            {%>
        <tr>
            <td>
                <div style="margin-top:15px" class="karkasTd" group="<%=group["group_id"] %>">
                    <div class="karkasTop b groupRSVPheader form-control" groupId="<%=group["group_id"] %>">
                        <span class="group_name"><%= group["group_name"] %></span>
                    </div>
                    <div style="padding:3px 3px 3px 15px">
                    </div>
                </div>
            </td>
        </tr>
    <%}
    }
    else
    {%>
        <tr>
            <th>
                Вы не состоите ни в одной группе
            </th>
        </tr>
    <%} %>
</table>
<script>
    $(".groupheader").unbind('click');
    $(".groupheader").click(function () {
        GoToPage("pages/groups/group?groupId=" + $(this).attr("groupId"));
    });
    UpdateChat = function (chat_id, message_created, user_author, message_text) {
        divchat = $("div[chat='" + chat_id + "']");
        divchat.find(".user_author").html(user_author);
        divchat.find(".message_text").html(message_text);
        divchat.find(".message_created").html(message_created);
    };
    ReDraw();
    SmileDecode();
</script>