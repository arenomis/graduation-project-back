<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    try 
	{
		Response.ContentType = "application/json";
		Response.Write(FastComands.json_encode(
			PostGreDataBaseWorker.Select("SELECT extract(year from sc_created) as created_year, current_step, count(*) as cnt FROM sc WHERE (current_step = 'mounted' OR current_step = 'accept_square') AND active = True GROUP BY created_year, current_step ORDER BY created_year;")));
	
		return;
	}
	catch(Exception e) 
	{
		Response.Write(e.Message);
		return;
	}
%>