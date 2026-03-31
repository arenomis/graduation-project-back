<%@ Page Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();

    Dictionary<string, string> currentUser = FastComands.getAuth(Request, Session, Response);
    if (currentUser == null)     
	{ 
        Response.StatusCode = 401;
        return; 
    }
	
    if (Request.Form["sc_id"] == null || Request.Form["user_id"] == null)
    { 
        Response.StatusCode = 400; 
        return; 
    }
	
    try 
    {
		string findRights = "SELECT * FROM sc_rights WHERE user_id = @user_id and sc_id = @sc_id";
		dynamic existedRights = PostGreDataBaseWorker.Select(findRights, new Dictionary<string, dynamic>() { 
		   { "@user_id", Int32.Parse(Request.Form["user_id"]) },
		   { "@sc_id", Int32.Parse(Request.Form["sc_id"]) },
		});
	  
		string message = null;
		if (existedRights.Count == 0)
			message = $"Прав на заявку №{Request.Form["sc_id"]} у пользователя с id: {Request.Form["user_id"]} не существует.";

		if (message != null)
		{
			Response.Clear();
			Response.ContentType = "application/json; charset=utf-8";
			Response.StatusCode = 400;
			
			Response.TrySkipIisCustomErrors = true;
				
			Response.Write("{\"message\":" + "\"" + message + "\"" + "}");
			return;
		}
		
        PostGreDataBaseWorker.ExecuteNonQuery(@"
            UPDATE sc_rights SET active = False WHERE user_id = @user_id AND sc_id = @sc_id
            ", true, new Dictionary<string, dynamic>() {
                { "@user_id",   Int32.Parse(Request.Form["user_id"])  },
                { "@sc_id",     Int32.Parse(Request.Form["sc_id"])   }
            });


		string res = $"Права на заявку №{Request.Form["sc_id"]} для пользователя с id: {Request.Form["user_id"]} успешно отменены";
		string json = "{\"message\":" + "\"" + res + "\"" + "}";
		Response.Clear();
		Response.ContentType = "application/json; charset=utf-8";
        Response.Write(json);

        return;
    }
    catch (Exception e) 
    {
        Response.Write(e.Message);
        return;
    }
%>