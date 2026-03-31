<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>
<style>
.chat {
  margin: 5px;
    height: fit-content;
    float: left;
    width: calc(100% - 10px);
    border-bottom: solid #5bc0de 1px;
}
.chat_head {
  float: left;
  margin: 5px;
  width: calc(100% - 80px);
}
.chat_logo {
  width: 60px;
  margin: 5px;
  float: left;
}
.user_mess {
  float: left;
  width: calc(100% - 80px);
}
.mtext {
  float: left;
    margin-top: -6px;
    margin-left: 10px;
}
.user_pic {
  float: left;
  width: 30px;
  height: 30px;
  border-radius: 15px;
}
.user_pic img {
    width: inherit;
    height:inherit;
  border-radius: 15px;
}
.chat_name {
  float: left;
}
.m_time {  
  float: right;
}
.user_name {
  float: left;
  text-decoration: underline;
    margin-top: -6px;
    margin-left: 5px;
}
</style>
<table>
    <tr><th colspan="3">Список Ваших переписок</th></tr>
    <tr>
        <td>
            <input type="button" class="form-control btn-info" onclick="Refresh()" value="Обновить страницу">
        </td>
    </tr>
    <%
        Dictionary<string, string> userInfo = (Dictionary<string, string>)Session["user"];
        var userChats = PostGreDataBaseWorker.Select(@"
SELECT
	V_Chat_List.message_text,
    coalesce(V_Chat_List.message_created,clock_timestamp()) as message_created,
	V_Chat_List.user_login,
	V_Chat_List.chat_id,
	V_Chat_List.chat_name,
	V_Chat_List.chat_image
FROM
	V_Chat_List INNER JOIN
    Chat_User ON V_Chat_List.chat_id = Chat_User.chat_id
WHERE
	Chat_User.user_id = " + userInfo["user_id"] + @"
UNION DISTINCT
SELECT
    V_Chat_List.message_text,
    coalesce(V_Chat_List.message_created,clock_timestamp()) as message_created,
    V_Chat_List.user_login,
    V_Chat_List.chat_id,
	V_Chat_List.chat_name,
	V_Chat_List.chat_image
FROM
    V_Chat_List INNER JOIN
    Chat_Group INNER JOIN
    Group_User ON Chat_Group.group_id = Group_User.group_id ON V_Chat_List.chat_id = Chat_Group.chat_id INNER JOIN
    Users ON Group_User.user_id = Users.user_Id
WHERE
	Users.user_id = "+userInfo["user_id"]+@"
");
        userChats = userChats.OrderByDescending(chat => DateTime.Parse(chat["message_created"])).ToList();

        foreach (var chat in userChats) {%>
        <tr>
            <td>
                <div class="chat" chat="<%=chat["chat_id"] %>">
                    <div class="chat_logo"><img src="<%= chat["chat_image"] %>"></div>
                    <div class="chat_head">
                        <div class="chat_name"><b><%= chat["chat_name"] %></b></div>
                        <div class="m_time"><%= chat["message_created"] %></div>
                    </div>
                    <div login="<%= chat["user_login"]%>" class="user_mess">
                        <div class="user_pic"><img src=""></div>
                        <div class="user_name"></div><br />
                        <%
                            string mes = FastComands.Trybase64_decode(chat["message_text"]);
                            if (mes.Contains('\n'))
                                mes = mes.Remove(mes.IndexOf('\n'));
                            %>
                        <div class="mtext"><%= mes.Length > 27 ? mes.Substring(0, 27) + "..." : mes%></div>
                    </div>
                </div>
                <%--<div style="margin-top:15px" class="karkasTd" chat="<%=chat["chat_id"] %>">
                    <div class="karkasTop b chatheader form-control" chatid="<%=chat["chat_id"] %>">
                        <span class="chat_name"><%= chat["chat_name"] %></span>
                        <span class="message_created" style="float:right"><%= chat["message_created"] %></span>
                    </div>
                    <div style="padding:3px 3px 3px 15px">
                        <% if (chat["message_text"] != "") { %>
                        <span class="form-control mestext message_text" style="display:inline-block;width:calc(100% - 100px)"><%= FastComands.Trybase64_decode(chat["message_text"]).Replace("\n", "<br />") %></span>
                        <span login="<%= chat["user_login"]%>" class="b user_author" style="display:inline-block;float:right;width:80px"><%= chat["user_login"] /*+ "." + chat["user_mid"][0] + ". " + chat["user_last"]*/ %></span>
                        <%} %>
                    </div>
                </div>--%>
            </td>
        </tr>
    <%} %>
</table>
<script>
    $('.chat_logo img').each(function (ind, el) {
        if ($(el).attr('src') == 'default')
            $(el).attr('src', defaultGroupLogo);
    })
    $('.user_mess').each(function (ind, el) {
        let user = userInfos[$(el).attr('login')];
        let pic = $(el).find('.user_pic img');
        let name = $(el).children('.user_name');
        name.text(user.user_first[0] + '.' + user.user_mid[0] + '. ' + user.user_last + ':');
        pic.attr('src', (user.user_image || 'default') == 'default' ? defaultUserLogo : user.user_image);

    });
    $(".chat").unbind('click');
    $(".chat").click(function () {
        GoToPage("pages/messages/chat?chatId=" + $(this).attr("chat"));
    });
    
    $(".chatheader").unbind('click');
    $(".chatheader").click(function () {
        GoToPage("pages/messages/chat?chatId=" + $(this).attr("chatid"));
    });
    UpdateChat = function (chat_id, message_created, user_author, message_text) {
        let divchat = $("div[chat='" + chat_id + "']");
        let user = userInfos[user_author];
        divchat.children('.user_name').text(user.user_first[0] + '.' + user.user_mid[0] + '. ' + user.user_last + ':');
        divchat.find('.user_pic img').attr('src', (user.user_image || 'default') == 'default' ? defaultUserLogo : user.user_image);
        divchat.find(".mtext").html(message_text);
        divchat.find(".m_time").html(message_created);
    };
    ReDraw();
    SmileDecode();
</script>