<%@ Page Language="C#" AutoEventWireup="true" %>
    <%
        Dictionary<string, string> userInfo = (Dictionary<string, string>)Session["user"];
        if (userInfo == null)
        {
            Response.StatusCode = 401;
            return;
        }
        var thisUser = PostGreDataBaseWorker.Select(@"
            SELECT
	            user_login
	            ,user_first
	            ,user_mid
	            ,user_last
	            ,user_created
	            ,user_creator
	            ,user_Id
	            ,user_phone
            FROM
	            users
            WHERE
	            user_id = " + userInfo["user_id"])[0];
        %>
<table>
    <tr>
        <td>
            <input type="button" class="form-control btn-info" onclick="Refresh()" value="Обновить страницу">
        </td>
    </tr>
    <tr><th>Моя страница</th></tr>
    <tr><th><img id="user_image" style="max-width:70%"</th></tr>
    <tr><td>Имя для входа</td></tr>
    <tr><td><input type="text" disabled="disabled" class="form-control" id="user_login" style="width:10px" value="<%= thisUser["user_login"] %>"></td></tr>
    <tr><td><hr></td></tr>
    <tr><td>Фамилия</td></tr>
    <tr><td><input type="text" class="form-control" autocomplete="family-name" id="user_last" style="width:10px" value="<%= thisUser["user_last"] %>"></td></tr>
    <tr><td>Имя</td></tr>
    <tr><td><input type="text" class="form-control" autocomplete="given-name" id="user_first" style="width:10px" value="<%= thisUser["user_first"] %>"></td></tr>
    <tr><td>Отчество</td></tr>
    <tr><td><input type="text" class="form-control" autocomplete="additional-name" id="user_mid" style="width:10px" value="<%= thisUser["user_mid"] %>"></td></tr>
    <tr><td><hr></td></tr>
    <tr><td>Номер телефона</td></tr>
    <tr><td><input type="text" class="form-control" id="user_phone" style="width:10px" value="<%= thisUser["user_phone"] %>"></td></tr>
    <tr><td><hr></td></tr>
    <tr>
        <td>
            <input type="button" id="btnUpdUser" style="display:none" class="form-control btn-success" onclick="UpdateMyInfo()" value="Обновить информацию">
        </td>
    </tr>
</table>
<input type="file" id="loadFile" accept="image/*" onchange="previewFile()" style="display:none">
<script>
    var fieldsToChange = {};
    $("input").on("input", function () {
        fieldsToChange[$(this).prop("id")] = $(this).val();
        $("#btnUpdUser").show();
    });

    $("#user_image").click(function () {
        $("#loadFile").trigger("click");
    });
    function previewFile() {
        var preview = document.querySelector("#user_image");
        var file    = document.querySelector("#loadFile").files[0];
        var reader  = new FileReader();

        reader.onloadend = function () {
            //  console.log(reader.result);
            preview.src = reader.result;
            fieldsToChange["user_image"] = reader.result;
            $("#btnUpdUser").show();
        }

        if (file) {
            reader.readAsDataURL(file);
        } else {
            preview.src = "";
        }
    }

    function getBase64(file) { var reader = new FileReader(); reader.readAsDataURL(file); reader.onload = function () { console.log(reader.result); }; reader.onerror = function (error) { console.log("Error: ", error); }; }

    $("#user_phone").mask('+7(999) 999-9999', {
        completed: function () {
            let str = this.val();
            let ans = '';
            for (let i = 0; i < str.length; i++)
                if (str[i] >= '0' && str[i] <= '9')
                    ans += str[i];
            fieldsToChange["user_phone"] = ans;
            $("#btnUpdUser").show();
        }
    });
    $("#user_image").attr("src", userInfos["<%= thisUser["user_login"] %>"].user_image);
    function UpdateMyInfo() {
        console.log(fieldsToChange);
        $("#btnUpdUser").hide();

        $.ajax({
            url: BaseURL + "Code_Behind/User/Update",
                method: "POST",
                data: {
                    "updUserInfo": JSON.stringify(fieldsToChange)
                },
                success: function() {
                    Refresh();
                }
        })
    }
    ReDraw();
</script>