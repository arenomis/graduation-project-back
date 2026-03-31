<%@ Page Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();
	try 
	{
	    Dictionary<string, string> currentUser = FastComands.getAuth(Request, Session, Response);
		if (currentUser == null)     
		{ 
			Response.StatusCode = 401;
			return; 
		}
	
		// if (Request.Form["AuthKey"] != Config.AdminPass) 
		{
			// Response.StatusCode = 401; 
			// return;
		// }

	    if (Request.Form["employee_id"] == null || Request.Form["employee_id"] == "") 
		{ 
			Response.StatusCode = 400;
			return; 
		}

		System.Net.WebRequest req = System.Net.WebRequest.Create($"http://diagserv.usc-service.ru:5555/users/{Request.Form["employee_id"]}/department");

		req.Method = "GET";
		req.Timeout = 600000;
		req.Credentials = new System.Net.NetworkCredential(Config.userName, Config.password, Config.domain);
		req.ContentType = "application/json";

		System.Net.HttpWebResponse res = (System.Net.HttpWebResponse)req.GetResponse();
		System.IO.Stream ReceiveStream = res.GetResponseStream();

		System.IO.StreamReader sr = new System.IO.StreamReader(ReceiveStream, Encoding.UTF8);

		Char[] read = new char[256];
		int count = sr.Read(read, 0, 256);
		string Out = String.Empty;
		while (count > 0)
		{
			String str = new String(read, 0, count);
			Out += str;
			count = sr.Read(read, 0, 256);
		}
		
		if (res.StatusCode != System.Net.HttpStatusCode.OK) 
		{
			Response.Clear();
			Response.ContentType = "application/json; charset=utf-8";
			
			Response.StatusCode = (int)res.StatusCode;
			Response.TrySkipIisCustomErrors = true;

			Response.Write("{\"message\":" + "\"" + Out + "\"" + "}");
			return;
		}
  
		Response.Write(Out);
		return;
	}
	catch (Exception e) {
		Response.Clear();
		Response.ContentType = "application/json; charset=utf-8";
			
		string err = e.Message;
		Response.StatusCode = 500;
		Response.TrySkipIisCustomErrors = true;

		Response.Write("{\"message\":" + "\"" + err + "\"" + "}");
		return;
	}
%>

