<%@ Page Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();

    try 
	{
		Response.ContentType = "application/json; charset=utf-8";

		Dictionary<string, string> currentUser = FastComands.getAuth(Request, Session, Response);
		if (currentUser == null)     
		{ 
			Response.StatusCode = 401;
			return; 
		}

        if (Request.Form["user_id"] == "" || Request.Form["user_id"] == null) 
		{ 
			Response.StatusCode = 400;
			return; 
		}
		
		if (Request.Form["role_id"] == "" || Request.Form["role_id"] == null) 
		{ 
			Response.StatusCode = 400;
			return; 
		}
		
        if (Request.Form["employee_id"] == "" || Request.Form["employee_id"] == null)
		{ 
			Response.StatusCode = 400; 
			return; 
		}    

		if (Request.Form["user_first"] == null || Request.Form["user_mid"] == null || Request.Form["user_last"] == null) 
		{ 
			Response.StatusCode = 400; 
			return;
		}
		
		if (Request.Form["user_first"] == "" || Request.Form["user_mid"] == "" || Request.Form["user_last"] == "") 
		{ 
			Response.StatusCode = 400; 
			return;
		}		
		
		int userId = Int32.Parse(Request.Form["user_id"]);
		
	    int employeeId = Int32.Parse(Request.Form["employee_id"]);
		string findUserEmployeeIdQuery = "SELECT * FROM users WHERE employee_id = @employee_id AND user_id != @user_id";
		dynamic existedUserEmployeeId = PostGreDataBaseWorker.Select(findUserEmployeeIdQuery, new Dictionary<string, dynamic>() { 
			{ "@employee_id", employeeId },
			{ "@user_id", userId }
		});

		string userLogin = Request.Form["user_login"];
		string findUserLoginQuery = "SELECT * FROM users WHERE lower(user_login) = lower(@user_login) AND user_id != @user_id";
		dynamic existedUserLogin = PostGreDataBaseWorker.Select(findUserLoginQuery, new Dictionary<string, dynamic>() { 
		   { "@user_login", userLogin },
		   { "@user_id", userId }
		});
	  
		string message = null;
		if (existedUserEmployeeId.Count != 0 && existedUserLogin.Count != 0) 
			message = $"Логин {userLogin} и личный номер {employeeId} уже используются.";
		else if (existedUserEmployeeId.Count != 0)
			message = $"Пользователь с личным номером {employeeId} уже существует.";
		else if (existedUserLogin.Count != 0) 
			message = $"Пользователь с логином {userLogin} уже существует.";

		if (message != null)
		{
			Response.Clear();
			Response.ContentType = "application/json; charset=utf-8";
			Response.StatusCode = 409;
			Response.TrySkipIisCustomErrors = true;
				
			Response.Write("{\"message\":" + "\"" + message + "\"" + "}");
			return;
		}
		
        Department dep = Department.Any;
        int roleId = Int32.Parse(Request.Form["role_id"]);
        UserRole role = (UserRole) roleId;

        if (role == UserRole.Executor || role == UserRole.Auditor) 
            dep = Department.RSC;
        else if (role == UserRole.Executor_CREO) 
            dep = Department.CREO;
	    else if (role == UserRole.Executor_KRMC) 
            dep = Department.KRMC;
		else if (role == UserRole.Full_control)
		    dep = Department.RSC;
			
        PostGreDataBaseWorker.ExecuteNonQuery(@"
            UPDATE users SET 
                            user_first = @user_first,
                            user_last = @user_last,
                            user_mid = @user_mid,
                            user_login = @user_login,
                            user_spec = @user_spec,
                            user_phone = @user_phone,
                            dep = @dep,
                            employee_id = @employee_id
            WHERE user_id = @user_id
        ", false, new Dictionary<string, dynamic>() {
            { "@user_first",        Request.Form["user_first"]                  },
            { "@user_last",         Request.Form["user_last"]                   },
            { "@user_mid",          Request.Form["user_mid"]                    },
            { "@user_login",        Request.Form["user_login"]                  },
            { "@user_spec",    		Request.Form["user_spec"]              		},
            { "@user_phone",        Request.Form["user_phone"]                  },
            { "@employee_id",       Int32.Parse(Request.Form["employee_id"])    },
            { "@dep",               (int) dep                                   },
            { "@user_id",           userId                                     }
        });

        int rolesCount = Int32.Parse(PostGreDataBaseWorker.Select(@"SELECT count(*) from user_roles WHERE user_id = " + userId)[0]["count"]);
        if (rolesCount > 0)
            PostGreDataBaseWorker.ExecuteNonQuery(@"UPDATE user_roles SET role_id = " + roleId + " WHERE user_id = " + userId);
        else 
            PostGreDataBaseWorker.ExecuteNonQuery(@"INSERT INTO user_roles (role_id, user_id) VALUES (" + roleId + "," + userId + ")", true);
		
		Response.Clear();
		Response.ContentType = "application/json; charset=utf-8";
		
	    message = $"Данные пользователя успешно изменены";
		Response.Write("{\"message\":" + "\"" + message + "\"" + "}");
		
        return;
    }
    catch(Exception e) 
    {
		Response.Clear();
		Response.ContentType = "application/json; charset=utf-8";
		Response.StatusCode = 400;
		Response.TrySkipIisCustomErrors = true;
		
        Response.Write(e.Message);
        return;
    }
%>

