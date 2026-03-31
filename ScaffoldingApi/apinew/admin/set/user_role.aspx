<%@ Page Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();
    
	Dictionary<string, string> currentUser = FastComands.getAuth(Request, Session, Response);
    if (currentUser == null)     
	{ 
        Response.StatusCode = 401;
        return; 
    }
	
    Response.ContentType = "application/json";
    
    if (Request.Form["user_id"] == null || Request.Form["role_id"] == null) { Response.StatusCode = 400; return; }

    PostGreDataBaseWorker.ExecuteNonQuery(@"
        UPDATE user_roles SET role_id = @role_id WHERE user_id = @user_id
        ", true, new Dictionary<string, dynamic>() {
            { "@role_id",   Int32.Parse(Request.Form["user_id"])  },
            { "@user_id",   Int32.Parse(Request.Form["role_id"])   }
        });

    Response.Write("ok");
    return;
%>