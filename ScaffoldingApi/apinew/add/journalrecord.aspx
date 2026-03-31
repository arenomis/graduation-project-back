<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";

    if (Request.Form["sc_id"] == null || Request.Form["message"] == null) { Response.StatusCode = 400; return; }
    //if (!Rights.canAddStep("mounted", Int32.Parse(Request.Form["sc_id"]), Int32.Parse(userInfo["user_id"]))) { Response.StatusCode = 403; return; }

    int journal_message_id = PostGreDataBaseWorker.ExecuteNonQuery(@"
            INSERT INTO 
                journal (sc_id, message, user_id, in_name, datetime)
            VALUES (@sc_id::int, @message::text, @user_id::int, @in_name::text,  @datetime::TIMESTAMP WITH TIME ZONE)
            ", true, new Dictionary<string, dynamic>() {
                    { "@sc_id", Request.Form["sc_id"]},
                    { "@message", Request.Form["message"]},
                    { "@in_name", Request.Form["in_name"]},
                    { "@datetime", Request.Form["datetime"]},
                    { "@user_id", userInfo["user_id"]}
                }
        );

    var journal_message = PostGreDataBaseWorker.Select("SELECT * FROM journal WHERE id = @journal_message_id", new Dictionary<string, dynamic>() { { "@journal_message_id", journal_message_id } })[0];


    var users = PostGreDataBaseWorker.Select(@"SELECT user_login FROM users");
    foreach (var user_el in users) {
        if (WebSocket.connectedClients.ContainsKey(user_el["user_login"])) {
            WebSocket.connectedClients[user_el["user_login"]].Send("added_record",
               FastComands.json_encode(journal_message));
        }
    }

    Response.Write(FastComands.json_encode(journal_message));
    return;
%>