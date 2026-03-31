<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>
<form>
    <table>
        <tr><td>Имя пользователя</td></tr>
        <tr><td><input type="text" required class="form-control" id="userName"></td></tr>
        <tr><td>Пароль</td></tr>
        <tr><td><input type="password" required class="form-control" id="userPass"></td></tr>
        <tr><td><hr></td></tr>
        <tr><td><input type="submit" class="btn-info form-control" value="Войти" onclick="Login()"></td></tr>
    </table>
</form>
<script>
    function Login() {
        $.ajax({
            url: BaseURL + "Code_Behind/User/login",
            async: false,
            timeout: 1500,
            method: "POST",
            headers: {
                "Authorization":"Basic " + utoa($("#userName").val() + ":" + $("#userPass").val())
            },
            success: function () {
                document.location.replace(BaseURL);
            },
        });
    }
    ReDraw();
</script>