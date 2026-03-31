<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";
    object locker = 0;
    if (Request.Form["sc_id"] == null) { Response.StatusCode = 400; return; }
    int sc_id = Int32.Parse(Request.Form["sc_id"]);

    int success = PostGreDataBaseWorker.ExecuteNonQuery(@"
        UPDATE public.sc
        SET active = false
        WHERE sc_id = " + sc_id + @"
    ");
    Log.Info("Удалил пользователь " + userInfo["user_login"] + "; ФИО: "+ userInfo["user_first"]+" " +userInfo["user_mid"] +" "+userInfo["user_last"]+"; ск номер:"+sc_id);

    if (success == 1) {
        var users = PostGreDataBaseWorker.Select("SELECT user_login FROM users");
        foreach (var user_el in users) {
            if (WebSocket.connectedClients.ContainsKey(user_el["user_login"])) {
                WebSocket.connectedClients[user_el["user_login"]]
                    .Send("deleted_sc", "{\"sc_id\":" + sc_id + "}");
            }
        }
        Response.Write(sc_id);
    } else {
        Response.StatusCode = 404;
    }
    return;

%>