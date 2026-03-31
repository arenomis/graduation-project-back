<%@ Page Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";

    if (Request.Form["oldPass"] == null || Request.Form["newPass"] == null) { Response.StatusCode = 400; return; }

    string currentPassHash = PostGreDataBaseWorker.Select("SELECT user_pass FROM users WHERE user_id = " + userInfo["user_id"])[0]["user_pass"];
    if (Request.Form["oldPass"].GetMd5Hash() == currentPassHash) {
        PostGreDataBaseWorker.ExecuteNonQuery(@"
            UPDATE users SET user_pass = @password WHERE user_id = @user_id
            ", false, new Dictionary<string, dynamic>() {
            { "@password", Request.Form["newPass"].GetMd5Hash()  },
            { "@user_id", Int32.Parse(userInfo["user_id"])  }
        });
        Response.StatusCode = 200;
    } else {
        Response.StatusCode = 403;
    }
    return;
%>