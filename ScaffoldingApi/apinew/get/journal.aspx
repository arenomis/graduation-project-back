<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";
    
    if (Request.Form["sc_id"] == null) { Response.StatusCode = 400; return; }
    //if (!Rights.canAddStep("mounted", Int32.Parse(Request.Form["sc_id"]), Int32.Parse(userInfo["user_id"]))) { Response.StatusCode = 403; return; }
    int sc_id = Int32.Parse(Request.Form["sc_id"]);
    var journal = PostGreDataBaseWorker.Select("SELECT * FROM journal WHERE sc_id = " + sc_id);

    Response.Write(FastComands.json_encode(journal));
    return;

%>