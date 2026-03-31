<%@ Page Language="C#" AutoEventWireup="true" %>

<%
	try 
	{
		Response.ContentType = "application/json";
		Response.Write(FastComands.json_encode(
			PostGreDataBaseWorker.Select("SELECT extract(year from sc_created) as created_year, count(*) as cnt FROM sc GROUP BY created_year ORDER BY created_year")));
		
		return;
	}
	catch (Exception e) 
	{
		Response.Write(e.Message);
		return;
	}
%>