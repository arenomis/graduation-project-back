<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    
	Dictionary<string, string> currentUser = FastComands.getAuth(Request, Session, Response);
    if (currentUser == null)     
	{ 
        Response.StatusCode = 401;
        return; 
    }
	
    Response.ContentType = "application/json";

/* Только активные пользователи
    Response.Write(FastComands.json_encode(
        PostGreDataBaseWorker.Select("SELECT users.*, user_roles.role_id, roles.name FROM (users LEFT JOIN user_roles USING (user_id)) LEFT JOIN roles USING (role_id) WHERE users.active is True ORDER BY user_id")
    ));
*/

    Response.Write(FastComands.json_encode(
        PostGreDataBaseWorker.Select("SELECT users.user_id, users.user_login, users.user_first, users.user_mid, users.user_last, users.user_phone, users.user_spec, users.dep, users.employee_id, users.active, user_roles.role_id, roles.name FROM (users LEFT JOIN user_roles USING (user_id)) LEFT JOIN roles USING (role_id) ORDER BY user_id")
    ));
	
    return;
%>