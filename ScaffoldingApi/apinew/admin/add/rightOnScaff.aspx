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
	
	if (Request.Form["reason"] == "")
    { 
        Response.StatusCode = 400; 
        return; 
    }

    try 
    {
		string findScId = "SELECT * FROM sc WHERE sc_id = @sc_id";
		dynamic existedSc = PostGreDataBaseWorker.Select(findScId, new Dictionary<string, dynamic>() { 
		   { "@sc_id", Int32.Parse(Request.Form["sc_id"]) }
		});
		
		string findUserId = "SELECT * FROM users WHERE user_id = @user_id";
		dynamic existedUser = PostGreDataBaseWorker.Select(findScId, new Dictionary<string, dynamic>() { 
		   { "@user_id", Int32.Parse(Request.Form["user_id"]) }
		});
		
		string findRights = "SELECT * FROM sc_rights WHERE user_id = @user_id and sc_id = @sc_id";
		dynamic existedRights = PostGreDataBaseWorker.Select(findRights, new Dictionary<string, dynamic>() { 
		   { "@user_id", Int32.Parse(Request.Form["user_id"]) },
		   { "@sc_id", Int32.Parse(Request.Form["sc_id"]) },
		});
	  
		string message = null;
		if (existedSc.Count == 0) 
			message = $"Заявки №{Request.Form["sc_id"]} не существует.";
		else if (existedUser.Count == 0)
			message = $"Указанный пользователь не существует.";
		else if (existedRights.Count > 0)
			message = $"Права на заявку №{Request.Form["sc_id"]} для указанного пользователя уже существуют.";

		if (message != null)
		{
			Response.Clear();
			Response.ContentType = "application/json; charset=utf-8";
			Response.StatusCode = 400;

			if (existedRights.Count > 0)
				Response.StatusCode = 409;
			
			Response.TrySkipIisCustomErrors = true;
				
			Response.Write("{\"message\":" + "\"" + message + "\"" + "}");
			return;
		}
		
        int rightId = PostGreDataBaseWorker.ExecuteNonQuery(@"
            INSERT INTO sc_rights (user_id, sc_id, reason)
            VALUES (@user_id, @sc_id, @reason)
            ", true, new Dictionary<string, dynamic>() {
                { "@user_id",   Int32.Parse(Request.Form["user_id"])  },
                { "@sc_id",     Int32.Parse(Request.Form["sc_id"])   },
                { "@reason",    Request.Form["reason"] }
            });


		string res = $"Права на заявку №{Request.Form["sc_id"]} для пользователя с id: {Request.Form["user_id"]} успешно добавлены";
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