<%@ Page Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();
	try {
	
	    Dictionary<string, string> currentUser = FastComands.getAuth(Request, Session, Response);
		if (currentUser == null)     
		{ 
			Response.StatusCode = 401;
			return; 
		}
	
		if (Request.Form["user_id"] == null || Request.Form["user_id"] == "") 
		{ 
			Response.StatusCode = 400;
			return; 
		}

		int userId = Int32.Parse(Request.Form["user_id"]);
		
		string findUserQuery = "SELECT * FROM users WHERE user_id = @user_id";
		dynamic existedUser = PostGreDataBaseWorker.Select(findUserQuery, new Dictionary<string, dynamic>() { 
			{ "@user_id", userId }
		});
		
		if (existedUser.Count != 0) 
		{
			dynamic userInfo = existedUser[0];
			
			string findUserDuplicateLoginQuery = "SELECT * FROM users WHERE lower(user_login) = lower(@user_login) AND user_id != @user_id AND active = True";
			dynamic existedUserLogin = PostGreDataBaseWorker.Select(findUserDuplicateLoginQuery, new Dictionary<string, dynamic>() { 
				{ "@user_login", userInfo["user_login"] },
				{ "@user_id", userId }
			});

			string findUserDuplicateEmployeeIdQuery = "SELECT * FROM users WHERE employee_id = @employee_id AND user_id != @user_id AND active = True";
			dynamic existedUserEmployeeId = PostGreDataBaseWorker.Select(findUserDuplicateEmployeeIdQuery, new Dictionary<string, dynamic>() { 
				{ "@employee_id", Int32.Parse(userInfo["employee_id"])},
				{ "@user_id", userId }
			});

			string message = null;
			if (existedUserLogin.Count != 0 && existedUserEmployeeId.Count != 0) 
				message = $"Логин {userInfo["user_login"]} и личный номер {userInfo["employee_id"]} уже используются активным пользователем.";
			else if (existedUserEmployeeId.Count != 0)
				message = $"Активный пользователь с личным номером {userInfo["employee_id"]} уже существует.";
			else if (existedUserLogin.Count != 0) 
				message = $"Активный пользователь с логином {userInfo["user_login"]} уже существует.";
			
			if (message != null)
			{				
				Response.Clear();
				Response.ContentType = "application/json; charset=utf-8";
				Response.StatusCode = 409;
				Response.TrySkipIisCustomErrors = true;
					
				Response.Write("{\"message\":" + "\"" + message + "\"" + "}");
				return;
			}

			int success = PostGreDataBaseWorker.ExecuteNonQuery(@"UPDATE users SET active = True WHERE user_id = @user_id", false, new Dictionary<string, dynamic>() {
				{ "@user_id",   userId }
			});

			Response.Clear();
			Response.ContentType = "application/json; charset=utf-8";
			
			message = $"Пользователь {userInfo["user_last"]} {userInfo["user_first"][0]}.{userInfo["user_mid"][0]}. восстановлен";
			Response.Write("{\"message\":" + "\"" + message + "\"" + "}");
			return;
		}
		
		Response.StatusCode = 400;
		return;
	}
	catch (Exception e) {
		Response.Clear();
		Response.ContentType = "application/json; charset=utf-8";
			
		string err = "Ошибка при восстановлении пользователя.";
		Response.StatusCode = 500;
		Response.TrySkipIisCustomErrors = true;

		Response.Write("{\"message\":" + "\"" + err + "\"" + "}");
		return;
	}
%>

