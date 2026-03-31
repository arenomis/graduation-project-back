<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";

    if (Request.Form["file_id"] == null) { Response.StatusCode = 400; return; }
    var file_id = Int32.Parse(Request.Form["file_id"]);

    
    MessageClass.MessageFile file = MessageClass.MessageFile.GetById(file_id);
    file.Remove();

    int success = PostGreDataBaseWorker.ExecuteNonQuery(@"
        DELETE FROM files
        WHERE file_id = " + file_id + @"
    ");

    if (success == 1) {
        if (WebSocket.connectedClients.ContainsKey(userInfo["user_login"])) {
            WebSocket.connectedClients[userInfo["user_login"]]
                .Send("deleted_file", "{\"file_id\":" + file_id + "}");
        }
        Response.Write(file_id);
    } else {
        Response.StatusCode = 404;
    }
    return;

%>