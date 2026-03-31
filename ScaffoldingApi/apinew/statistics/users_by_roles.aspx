<%@ Page Language="C#" AutoEventWireup="true" %>

<%
	try 
	{
		Response.ContentType = "application/json";
		Response.Write(FastComands.json_encode(
			PostGreDataBaseWorker.Select("SELECT (SELECT name FROM roles WHERE role_id = user_roles.role_id), COUNT(*) as cnt FROM user_roles WHERE (SELECT active FROM users WHERE user_id = user_roles.user_id) = True GROUP BY role_id")));
			
		return;
	}
	catch(Exception e) 
	{
		Response.Write(e.Message);
		return;
	}
%>