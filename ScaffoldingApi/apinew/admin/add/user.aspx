<%@ Page Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();

    Dictionary<string, string> currentUser = FastComands.getAuth(Request, Session, Response);
    if (currentUser == null)     
	{ 
        Response.StatusCode = 401;
        return; 
    }
	
    if (Request.Form["user_login"] == null || Request.Form["user_pass"] == null)
    { 
        Response.StatusCode = 400; 
        return; 
    }
	
	if (Request.Form["user_login"] == "" || Request.Form["user_pass"] == "")
    { 
        Response.StatusCode = 400; 
        return; 
    }

    if (Request.Form["role_id"] == null || Request.Form["employee_id"] == null) 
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

    try 
    {
		int employeeId = Int32.Parse(Request.Form["employee_id"]);
		string findUserEmployeeIdQuery = "SELECT * FROM users WHERE employee_id = @employee_id";
		dynamic existedUserEmployeeId = PostGreDataBaseWorker.Select(findUserEmployeeIdQuery, new Dictionary<string, dynamic>() { 
			{ "@employee_id", employeeId }
		});

		string userLogin = Request.Form["user_login"];
		string findUserLoginQuery = "SELECT * FROM users WHERE lower(user_login) = lower(@user_login)";
		dynamic existedUserLogin = PostGreDataBaseWorker.Select(findUserLoginQuery, new Dictionary<string, dynamic>() { 
		   { "@user_login", userLogin }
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
			
        int userId = PostGreDataBaseWorker.ExecuteNonQuery(@"
            INSERT INTO users (user_first, user_last, user_mid, user_login, user_pass, user_spec, dep, user_phone, employee_id)
            VALUES (@user_first, @user_last, @user_mid, @user_login, @user_pass, @user_spec, @dep, @user_phone, @employee_id)
            ", true, new Dictionary<string, dynamic>() {
                { "@user_first",    Request.Form["user_first"]  },
                { "@user_last",     Request.Form["user_last"]   },
                { "@user_mid",      Request.Form["user_mid"]    },
                { "@user_login",    Request.Form["user_login"]  },
                { "@user_pass",     Request.Form["user_pass"]   },
                { "@user_spec",     Request.Form["user_spec"]   },
                { "@dep",           (int) dep                   },
                { "@user_phone",    Request.Form["user_phone"]  },
                { "@employee_id",   Int32.Parse(Request.Form["employee_id"])  }
            });

         PostGreDataBaseWorker.ExecuteNonQuery(@"
            INSERT INTO user_roles (user_id, role_id)
            VALUES (@user_id, @role_id)
            ", true, new Dictionary<string, dynamic>() {
                { "@user_id",   userId  },
                { "@role_id",   roleId  }
            });
			
		string res = $"Пользователь {Request.Form["user_last"]} {Request.Form["user_first"][0]}.{Request.Form["user_mid"][0]}. успешно добавлен";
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