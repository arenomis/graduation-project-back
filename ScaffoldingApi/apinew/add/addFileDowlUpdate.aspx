<%@ Page Language="C#" AutoEventWireup="true" %>

<%  System.Diagnostics.Debugger.Break();
    string postresponse;
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";

    if (Request.Form["sc_id"] == null || Request.Form["case_data"] == null) { Response.StatusCode = 400; return; }
    int sc_id = Int32.Parse(Request.Form["sc_id"]);
    var dc = PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE sc_id = " + sc_id);

    try
    {
        string[] case_tag = new [] {Request.Form["tag"]};
        string step = Request.Form["step"];
        string case_data = Request.Form["case_data"];

        PostGreDataBaseWorker.ExecuteNonQuery(@"
        UPDATE document_cases SET dc_content = jsonb_set(dc_content, @case_tag, @case_data::jsonb) WHERE sc_id = @sc_id and step=@step"
             , false, new Dictionary<string, dynamic>() {
        { "@sc_id", sc_id  },
        { "@step", step },
        { "@case_tag", case_tag },
        { "@case_data", case_data }
        });
       
    var drc = PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE sc_id = @sc_id and step=@step"
             ,  new Dictionary<string, dynamic>() {
        { "@sc_id", sc_id  },
        { "@step", Request.Form["step"]  }
         })[0];
    var scenario_name = PostGreDataBaseWorker.Select("SELECT scenario_name FROM sc WHERE sc_id = " + Int32.Parse(Request.Form["sc_id"]))[0]["scenario_name"];
    drc["scenario_name"] = scenario_name;

    var users = PostGreDataBaseWorker.Select(@"SELECT user_login FROM users");
    foreach (var user_el in users) {
        if (WebSocket.connectedClients.ContainsKey(user_el["user_login"])) {
            WebSocket.connectedClients[user_el["user_login"]].Send("updated_case",
               FastComands.json_encode(drc));
        }
    }

    }
    catch {
       
    }
    return;
%>