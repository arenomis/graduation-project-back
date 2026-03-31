<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();

    if (Request.Form["token"] == null) { Response.StatusCode = 400; return; }

    Log.Info("запрошено \t domain_login.aspx" + Request.Form.ToString());
    Dictionary<string, string> user = Request.Form["token"].domainLogin(Session, Request);
    if (user != null) {
		int userId = Int32.Parse(user["user_id"]);
		
        dynamic userRights = PostGreDataBaseWorker.Select(@"
            SELECT rights FROM roles, user_roles
            WHERE roles.role_id = user_roles.role_id and user_roles.user_id = @user_id ", new Dictionary<string, dynamic>() { 
            { "@user_id", userId }
		});
		
		if (userRights.Count != 0)
			user["rights"] = userRights[0]["rights"];
		else 
			user["rights"] = "0";
			
		dynamic userRoles = PostGreDataBaseWorker.Select(@"SELECT roles.name FROM user_roles, roles WHERE user_roles.user_id = @user_id AND user_roles.role_id = roles.role_id", new Dictionary<string, dynamic>() { 
            { "@user_id", userId }
		});
	   
		if (userRoles.Count != 0)
			user["role_name"] = userRoles[0]["name"];
		else 
			user["role_name"] = "Неизвестная роль";
		
        Response.ContentType = "application/json";
        Response.Write(FastComands.json_encode(user));
        if (user["active"] == "True")
            Response.StatusCode = 200;
        else
            Response.StatusCode = 403;

        if (true || Session != null) {
            if (true || Session["user"] == null) {
                user["rights"] = null;
                Session["user"] = user;
            }
            Response.SetCookie(
                new HttpCookie(
                    "AuthCookie",
                    FastComands.base64_encode(user["token"].XorEncryct(Request.UserHostAddress.Split('.').Last()))
            ));
            Log.Info("успешно \t domain_login.aspx");
            return;
        }
    } else
        Response.StatusCode = 401;
    Log.Info("завершено 401 \t domain_login.aspx");
%>