<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>

<%
    string base64string = Request.Headers["Authorization"];
    if (base64string == null) {
        Response.StatusCode = 401;
        return;
    }

    Dictionary<string, string> user = base64string.reLogin(Session);
    if (user != null) {
	
		int userId = Int32.Parse(user["user_id"]);
		
        dynamic userRights = PostGreDataBaseWorker.Select(@" SELECT rights FROM roles, user_roles WHERE roles.role_id = user_roles.role_id and user_roles.user_id = @user_id", new Dictionary<string, dynamic>() { 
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
        if (Session != null) {
            if (Session["user"] == null) {
                user["rights"] = null;
                Session["user"] = user;
            }
            Response.SetCookie(
                new HttpCookie(
                    "AuthCookie",
                    FastComands.base64_encode(base64string.XorEncryct(Request.UserHostAddress.Split('.').Last())))

                );
            return;
        }
    } else
        Response.StatusCode = 401;
%>