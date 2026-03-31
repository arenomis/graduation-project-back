<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>
    <%
        Dictionary<string, string> userInfo = (Dictionary<string, string>)Session["user"];
        if ((PostGreDataBaseWorker.Select(@"
SELECT
	chat_id
	,user_id
FROM
	chat_user
WHERE
	chat_id = " + Request.QueryString["chatId"] + @"
	AND user_id = " + userInfo["user_id"] + @"
").Count >= 1)
        ||
        (PostGreDataBaseWorker.Select(@"
SELECT
    Users.user_Id,
    chat_group.group_id
FROM
    Chat_Group INNER JOIN
    Group_User ON Chat_Group.group_id = Group_User.group_id RIGHT OUTER JOIN
    Users ON Group_User.user_id = Users.user_Id
WHERE
	chat_id = " + Request.QueryString["chatId"] + @"
	AND Users.user_id = " + userInfo["user_id"] + @"
").Count >= 1)
        )
        {
            var chatInfo = PostGreDataBaseWorker.Select(@"
SELECT
    chat_name
FROM
	chats
WHERE
	chat_id = " + Request.QueryString["chatId"] + @"
")[0];
    %>
<style>

tbody {
    display:block;
    overflow:auto;
}
thead, tfoot, tbody tr {
    display:table;
    width:100%;
    table-layout:fixed;/* even columns width , fix width of table too*/
}
.message {
    width: 100%;
    height: auto;
    float: left;
    margin: 5px 0 5px 0;
}

.message.my {
    float: right;
    text-align: right;
}

.message.notfirst {
    margin: 0 0 5px 0;
}

.message.notfirst .muser {
    opacity: 0;
}

.muser {
    width: 40px;
    height: 40px;
    float: inherit;
    margin: 0 5px 0 5px;
    border-radius: 20px;
}

.mbody {
    background-color: #fffafa;
    width: auto;
    max-width: 270px;
    word-wrap: break-word;
    height: auto;
    position: relative;
    float: inherit;
    border-radius: 15px;
    padding: 10px 10px 0 10px;
    transition: all 0.3 ease;
}

.mfio {
    text-decoration: underline;
    font-size: 13px;
}

.message.notfirst .mfio {
    display: none;
}

.message.my .mbody {
    background-color: #e7ecfd;
}

.mcheck {
    width: 30px;
    height: 30px;
    float: inherit;
    position: relative;
    border-radius: 15px;
    margin: 5px;
}

.message.check .mcheck {
    background-color: white;
}

.mcheck:hover {
    background-color: yellow;
}

.mtime {
    float: right;
    font-size: 11px;
    padding-bottom: 4px;
}

.message.my .mtime {
    float: left;
}
.fileform { 
    width: 40px; 
    height: 40px;  
    cursor: pointer; 
    overflow: hidden; 
    position: relative; 
    padding:0;
    float: left;
}
.fileform .selectbutton { 
    height: 40px; 
    width: 40px; 
    <%--background: url(https://image.flaticon.com/icons/svg/202/202515.svg) no-repeat; --%>
    background-size: 30px; 
    background-position: center;
    border-radius: 2px; 
    overflow: hidden; 
}
.fileform input {
    width: 40px;
    height: 40px;
    position: absolute;
    top: 0;
    opacity: 0;
}
.textarea {
    border: none;
    resize: none; 
    margin: 3px;
    width: 100%;
    float :left;
}
.send {
    <%--background: url(https://image.flaticon.com/icons/svg/786/786407.svg) no-repeat;--%>
    height: 40px; 
    width: 40px; 
    background-size: 30px; 
    background-position: center;
    float: left;
    cursor: pointer; 
}
.smile {
    <%--background: url(https://image.flaticon.com/icons/svg/747/747571.svg) no-repeat;--%>
    height: 40px; 
    width: 40px; 
    background-size: 30px; 
    background-position: center;
    float: left;
    cursor: pointer; 
}
.smile:active,
.smile:hover,
.send:active,
.send:hover,
.fileform:hover,
.fileform:hover {
     box-shadow: inset 0 0 5px 2px #282a2d;    
}
#mesbody {
    background-image: url(/images/bg.jpg);
}
</style>
<table id="mes" class="fh">
    <thead id="meshead">
        <%-- 
        <tr><td><hr></td><td><hr></td><td><hr></td></tr>
        <tr>
            <td style="width:20%;">
                <input type="button" class="form-control btn-default" nofw="1" style="display:inline-block;" value="&larr; к чатам" onclick="GoToPage('Pages/Messages/ChatList')">
            </td>
            <td>
                <input type="button" class="form-control btn-info" onclick="Refresh()" value="Обновить страницу">
            </td>
            <td "width:30%;">
                <span class="b" style="display:inline-block;float:right;">Чат "<%= chatMessages[0]["chat_name"]%>"</span>
            </td>
        </tr>
        <tr><td><hr></td><td><hr></td><td><hr></td></tr>--%>
        <tr><td ><input type="button" class="form-control btn-default" nofw="1" style="display:inline-block;width:100px" value="&larr; к чатам" onclick="GoToPage('Pages/Messages/ChatList')">
            <span class="b fh" style="display:inline-block;float:right;line-height: 1em;">Чат "<%= chatInfo["chat_name"]%>"</span></td></tr>
        <tr>
            <td>
                <input type="button" class="form-control btn-info" onclick="Refresh()" value="Обновить страницу">
            </td>
        </tr>
        <tr><td><hr></td></tr>
    </thead>
    <tbody id="mesbody" style="display:none">
        <%--
            Dictionary<string, string> prev = new Dictionary<string, string>();
            prev["user_login"] = null;
            foreach (var message in chatMessages) if (message["message_text"] != "")
                { %>
                <tr><td><div class='message<%= (prev["user_login"] == message["user_login"] ? " notfirst" : "") %> <%= (userInfo["user_login"] == message["user_login"] ? " my" : "") %>' login="<%= message["user_login"] %>">
                    <img class='muser' src="<%=""/* message["user_image"] */%>">
                    <div class='mbody'>
                        <div class="mfio"><%= message["user_first"][0] + "." + message["user_mid"][0] + ". " + message["user_last"] + ":" %></div>
                        <div class='mtext'><%= FastComands.Trybase64_decode(message["message_text"]).Replace("\n", "<br />") %></div> 
                        <div class='mattachments'></div>
                        <div class='mtime'><%= message["message_created"] %></div>
                    </div>
                    <div class="mcheck"></div>
                </div></td></tr>
            <%
                prev = message;
            }
        --%>
    </tbody>
    <tfoot id="mesfoot">
        <tr><td><hr></td></tr>
        <tr>
            <td>
                <table style="border-top: solid #31b0d5 1px">
                    <tr>
                        <td style="width:40px;">
                            <div class="fileform">
                                <div class='selectbutton' id='selectbutton'></div>
                                <input accept='image/*,video/*,audio/*' type='file' name='upload' id='upload' multiple='multiple'>
                            </div>
                        </td>
                        <td><textarea id="newmessage" <%--onfocus="textAreaFocus(event)"--%> placeholder="Сообщение.." class='textarea'></textarea></td>
                        <td style="width:40px;"><div class="smile" onclick="ToggleSmiles()"></div></td>
                        <td style="width:40px;"><div class="send" onclick="SendMess()"></div></td>
                    </tr>
                </table>
            </td>
            <%--<td>
                <div class="karkasTd fw">
                    <textarea id="newmessage" rows="2" class="form-control"></textarea>
                    <hr>
                    <input type="button" class="form-control" nofw="1" onclick="" value="Скрепка" style="display:inline-block;width:40px">
                    <input type="button" class="form-control" nofw="1" onclick="ToggleSmiles()" value="[smile]" style="display:inline-block;width:40px">
                    <input type="button" class="form-control" nofw="1" onclick="SendMess()" value="^" style="display:inline-block;float:right;width:40px;">
                </div>
            </td>--%>
        </tr>
        <tr class="smiling" style="display:none"><td><hr></td></tr>
        <tr class="smiling" style="display:none">
            <td>
                <div class="karkasTd">
                    <div id="smileList" class="form-control" style="max-height:120px; overflow-y:auto"></div>
                </div>
            </td>
        </tr>
    </tfoot>
</table>
<script>
    $('.selectbutton').css('background', 'url(' + attachLogo + ') no-repeat center');
    $('.smile').css('background', 'url(' + smileLogo + ') no-repeat center');
    $('.send').css('background', 'url(' + sendLogo + ') no-repeat center');
    $('.selectbutton, .smile, .send').css('background-size', '30px');
    /*function textAreaFocus(event) {
        if ($(".smiling").is(':visible')) {
            ToggleSmiles();
        }
    }*/
    var mesheight = 0;
    function Refresh2() {
        GoToPage('pages/messages/chat?chatId=<%=Request.QueryString["chatId"]%>')
    }
    function SendMess() {
        
        
        if (/\S/.test($(".textarea").val())) {
            $.ajax({
                url: BaseURL + "Code_Behind/messages/new",
                async: false,
                method: "POST",
                data: {
                    chat_id:<%=Request.QueryString["chatId"]%>,
                    message_text: utoa($("#newmessage").val())
                },
                success: function (htmlCode) {
                    //Refresh();
                },
                error: function () {
                }
            });
            <%--SendToSocket("new_mess", {
                user_id:<%=userInfo["user_id"]%>,
                chat_id:<%=Request.QueryString["chatId"]%>,
                message_text: utoa($(".textarea").val())
            })--%>
            // string is not empty and not just whitespace
            //  console.log(utoa($("#newmessage").val()));
            $(".textarea").val("");
            <%--//UpdateChat(<%=Request.QueryString["chatId"]%>, new Date().toLocaleString(), "", $("#newmessage").val());--%>
        }
    }
    var colcount = 0;
    function ToggleSmiles() {
        var height = $("#mesbody").parent().height();
        $('.smiling').toggle();
        if (!colcount) {
            UpdateSmileList();
        }
        $("#mesbody").outerHeight(height - $("#meshead").outerHeight() - $("#mesfoot").outerHeight() - 5);
        <%--//mesheight = $("#mes").height();--%>
    }
    function UpdateSmileList() {
        colcount = Math.trunc($("#smileList").width() / 60);
        let colw = Math.trunc($("#smileList").width() / colcount);
        //console.log(colcount);
        let colind = 0;
        smilelist = "<table><tr>";
        for (smileName in smiles) {
            if (colind == colcount) {
                smilelist += "</tr><tr>";
                colind = 0;
            } colind++;
            smilelist += "<td align='center' class='smilebtn' smilename='"+smileName+"' style='width:" + colw + "px'>" + smiles[smileName] + "</td>";
        }
        smilelist += "</tr></table>";
        //console.log(smilelist);
        $("#smileList").html(smilelist);
        $(".smilebtn").click(function () {
            let mestext = $("#newmessage").val();
            let indexOf = $("#newmessage").prop('selectionStart');
            mestext = mestext.insertInside(indexOf, 0, $(this).attr("smilename"));
            $("#newmessage").val(mestext);
        })
    }
    ReDraw();
    $(document.body).resize(function () {
        $("#mesbody").outerHeight(height - $("#meshead").outerHeight() - $("#mesfoot").outerHeight() - 3);
    })
    SmileDecode();
    /**/
   // UpdateSmileList();
    mesheight = $("#mes").height();
    $("#mesbody").outerHeight($("#mesbody").parent().height() - $("#meshead").outerHeight() - $("#mesfoot").outerHeight() - 2);
    $("#mesbody").show();
    //$('#mesbody').scrollIntoView();
    
    function newRecord(message_created, message_text, user_login, previousAuthor) {
        //console.log(message_created + " " + message_text + " " + user_login);
        var notfirst = previousAuthor == user_login ? ' notfirst' : '';
        return "<tr><td><div class='message" + (user_login == '<%=userInfo["user_login"]%>' ? " my" : "") + notfirst + "' login=" + user_login + ">"+
                "<img class='muser' src='"+(userInfos[user_login].user_image || defaultUserLogo )+"'>"+
                "<div class='mbody'>"+
                    "<div class='mfio'>" + userInfos[user_login].user_first[0] + "." + userInfos[user_login].user_mid[0] + ". " + userInfos[user_login].user_last + "</div>"+
                    "<div class='mtext'>" + (message_text) + "</div>"+
                    "<div class='mattachments'></div>"+
                    "<div class='mtime'>" + message_created + "</div>"+
                "</div>" +
                "<div class='mcheck'></div>" +
            "</div></td></tr>";

    };
    UpdateChat = function (messages) {
        //  console.log("Chat.aspx/UpdateChat");
        let html = "";
        let previousAuthor = null;
        Object.values(messages).reverse().forEach(function (message) {
            html += newRecord(message['message_created'], (message['message_text']), message['user_login'], previousAuthor);
            previousAuthor = message['user_login'];
        });
        $("#mesbody").html(html);
        $('#mesbody').children().last()[0].scrollIntoView();
        SmileDecode();
        UpdateChat = function (chat_id, message_created, user_author, message_text, user_login, user_image) {
        //console.log(1);
        if (chat_id == <%=Request.QueryString["chatId"]%>) { 
            $("#alertPanel").hide();
        var notfirst = $('#mesbody').children().last().find('.message').attr('login') == user_login ? ' notfirst' : '';
        newMesasgeAlert =
            "<tr><td><div class='message" + (user_login == '<%=userInfo["user_login"]%>' ? " my" : "") + notfirst + "' login=" + user_login + ">"+
                "<img class='muser' src='"+(userInfos[user_login].user_image || defaultUserLogo )+"'>"+
                "<div class='mbody'>"+
                    "<div class='mfio'>" + user_author + "</div>"+
                    "<div class='mtext'>" + message_text + "</div>"+
                    "<div class='mattachments'></div>"+
                    "<div class='mtime'>" + message_created + "</div>"+
                "</div>" +
                "<div class='mcheck'></div>" +
            "</div></td></tr>";
            <%--/*'<tr><td><div style="margin-top:5px" class="karkasTd">'
            + '<div class="karkasTop b form-control" style="font-weight: bold;">'
            + '<span>' + user_author + '</span>'
            + '<span style="float:right">' + message_created + '</span>'
            + '</div>'
            + '<div style="padding:3px 3px 3px 15px">'
            + '<span class="form-control mestext">' + message_text + '</span>'
            + '</div>'
            + '</div></td></tr>';*/--%>
        //console.log(2);
        $("#mesbody").append(newMesasgeAlert);
        $('#mesbody').children().last()[0].scrollIntoView();
        SmileDecode();
        //console.log(3);
        };
    };
    }
    SendToSocket("load_mess", {
        user_id:<%=userInfo["user_id"]%>,
        chat_id:<%=Request.QueryString["chatId"]%>,
        count: 10
    })
</script>

<%}%>