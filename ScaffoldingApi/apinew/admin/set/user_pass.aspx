<%@ Page Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();

    Dictionary<string, string> currentUser = FastComands.getAuth(Request, Session, Response);
    if (currentUser == null)     
	{ 
        Response.StatusCode = 401;
        return; 
    }
	
    if (Request.Form["user_pass"] == null && Request.Form["user_pass"].Trim() == "") { Response.StatusCode = 400; return; }

    int userId = Int32.Parse(Request.Form["user_id"]);
    int success = PostGreDataBaseWorker.ExecuteNonQuery(@"UPDATE users SET user_pass = @user_pass WHERE user_id = @user_id"
    , false, new Dictionary<string, dynamic>() {
        { "@user_pass", Request.Form["user_pass"] },
        { "@user_id",   userId }
    });
	
	if (success == -1)
	{
		Response.StatusCode = 400;
		return;
	}
	
	string findUserQuery = "SELECT * FROM users WHERE user_id = @user_id";
	dynamic existedUser = PostGreDataBaseWorker.Select(findUserQuery, new Dictionary<string, dynamic>() { 
		{ "@user_id", userId }
	});
	
	if (existedUser.Count != 0) 
	{
		dynamic userInfo = existedUser[0];
	
		
		Response.Clear();
		Response.ContentType = "application/json; charset=utf-8";
		
		string message = $"Пароль пользователя {userInfo["user_login"]} успешно изменён";
		Response.Write("{\"message\":" + "\"" + message + "\"" + "}");
		return;
	}
	
	Response.StatusCode = 400;
    return;

%>

