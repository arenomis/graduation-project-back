<%@ Page Language="C#" AutoEventWireup="true" %>

<%

    Dictionary<string, string> currentUser = FastComands.getAuth(Request, Session, Response);
    if (currentUser == null)     
	{ 
        Response.StatusCode = 401;
        return; 
    }
	
    // if (Request.Form["AuthKey"] != Config.AdminPass) { Response.StatusCode = 401; return; }
    Response.Write("ok");
    return;

%>