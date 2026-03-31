<%@ Page Language="C#" AutoEventWireup="true" %>
<table>
    <tr><th>Регистрация нового пользователя</th></tr>
    <tr><td>Имя для входа</td></tr>
    <tr><td><input type="text" class="form-control" id="user_login" style="width:10px"></td></tr>
    <tr><td><hr></td></tr>
    <tr><td>Фамилия</td></tr>
    <tr><td><input type="text" class="form-control" id="user_last" style="width:10px"></td></tr>
    <tr><td>Имя</td></tr>
    <tr><td><input type="text" class="form-control" id="user_first" style="width:10px"></td></tr>
    <tr><td>Отчество</td></tr>
    <tr><td><input type="text" class="form-control" id="user_mid" style="width:10px"></td></tr>
    <tr><td>Пароль</td></tr>
    <tr><td><input type="text" class="form-control" id="user_pass" style="width:10px"></td></tr>
    <tr><td>Номер телефона</td></tr>
    <tr><td><input type="text" class="form-control" id="user_phone" style="width:10px"></td></tr>
    <tr><td><hr></td></tr>
    <tr><td><input type="button" id="btn_new_user" class="form-control btn-default" value="Зарегестрированть" style="width:10px"></td></tr>
</table>
<script>
    $("#btn_new_user").click(function() {
        $.ajax({
            url: BaseURL + "Code_Behind/User/Register",
            method: "POST",
            data: {
                "user_login":$("#user_login").val(),
                "user_first":$("#user_first").val(),
                "user_mid":$("#user_mid").val(),
                "user_last":$("#user_last").val(),
                "user_pass":$("#user_pass").val(),
                "user_phone":$("#user_phone").val()
            }
        })
    });
    $("#user_phone").mask('+7(999) 999-9999', {
        completed: function () {
            let str = this.val();
            let ans = '';
            for (let i = 0; i < str.length; i++)
                if (str[i] >= '0' && str[i] <= '9')
                    ans += str[i];
        }
    });
    ReDraw();
</script>