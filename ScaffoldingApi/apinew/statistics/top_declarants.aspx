<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    try 
	{
		if (Request.Form["limits"] == null) { Response.StatusCode = 400; return; }
		Response.ContentType = "application/json";
		
		int limits = Int32.Parse(Request.Form["limits"]);

		Response.Write(FastComands.json_encode(
			PostGreDataBaseWorker.Select("SELECT (SELECT (user_last || ' ' || LEFT(user_first, 1) || '. ' || LEFT(user_mid, 1) || '.') as fullname  from users where user_id = sc_creator_id), COUNT(*) as cnt from sc  WHERE (SELECT active from users where user_id = sc_creator_id) = True GROUP BY sc_creator_id ORDER BY cnt DESC LIMIT @limits;", new Dictionary<string, dynamic>() {
				{ "@limits", limits  }
			})));
		
		return;
	}
	catch (Exception e) 
	{
		Response.Write(e.Message);
		return;
	}
%>

