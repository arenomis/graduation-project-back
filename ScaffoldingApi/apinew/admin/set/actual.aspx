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

		string allUserEmployeeIdQuery = "SELECT user_id, employee_id FROM users WHERE active = True";
		dynamic allUserEmployeeIdList = PostGreDataBaseWorker.Select(allUserEmployeeIdQuery);
	    foreach(Dictionary<string, string> userEmployeeIdDict in allUserEmployeeIdList)
        {
			long employeeId = Int64.Parse(userEmployeeIdDict["employee_id"]);
			int userId = Int32.Parse(userEmployeeIdDict["user_id"]);

			System.Net.WebRequest req = System.Net.WebRequest.Create($"http://diagserv.usc-service.ru:5555/users/{userEmployeeIdDict["employee_id"]}/department");

			req.Method = "GET";
			req.Timeout = 600000;
            req.Credentials = new System.Net.NetworkCredential(Config.userName, Config.password, Config.domain);
			req.ContentType = "application/json";

			System.Net.WebResponse res = req.GetResponse();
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
  
			string userSpec = Out;

			int success = PostGreDataBaseWorker.ExecuteNonQuery("UPDATE users SET user_spec = @user_spec WHERE user_id = @user_id",
			false, new Dictionary<string, dynamic>() {
				{ "@user_spec",  userSpec },
				{ "@user_id",  userId } 
			});
		}
	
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

