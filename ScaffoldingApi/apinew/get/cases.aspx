<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;

    if (Request.Form["sc_id"] == null) { Response.StatusCode = 400; return; }
    int sc_id = Int32.Parse(Request.Form["sc_id"]);
    var dc = PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE sc_id = " + sc_id );

    Response.Write(FastComands.json_encode(dc));
%>