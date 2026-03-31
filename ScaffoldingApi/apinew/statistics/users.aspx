<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    
	try 
	{
		Response.ContentType = "application/json";
		Response.Write(FastComands.json_encode(
			PostGreDataBaseWorker.Select("SELECT active, COUNT(*) FROM public.users GROUP BY active")));
			
		return;
	}
	catch(Exception e) 
	{
		Response.Write(e.Message);
		return;
	}
%>