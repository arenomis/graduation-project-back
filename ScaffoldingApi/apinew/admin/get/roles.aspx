<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    
	Dictionary<string, string> currentUser = FastComands.getAuth(Request, Session, Response);
    if (currentUser == null)     
	{ 
        Response.StatusCode = 401;
        return; 
    }
	
    Response.ContentType = "application/json";

    Response.Write(FastComands.json_encode(
        PostGreDataBaseWorker.Select("SELECT role_id, name FROM roles WHERE active is TRUE")
    ));

    return;
%>