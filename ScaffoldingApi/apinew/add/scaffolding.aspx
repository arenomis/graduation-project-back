<%@ Page Language="C#" AutoEventWireup="true" %>

<%  System.Diagnostics.Debugger.Break();
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";
    if (Request.Form["scaffold"] == null) { Response.StatusCode = 400; return; }
    var new_sc = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(Request.Form["scaffold"]);

    if (!Rights.canAddScaffolding(new_sc["scenario_name"].Value, Int32.Parse(userInfo["user_id"]))) { Response.StatusCode = 403; return; }

    var sc_name = "";
    if (new_sc["sc_name"] != null) sc_name = new_sc["sc_name"].Value;
    int sc_id = PostGreDataBaseWorker.ExecuteNonQuery(@"
        INSERT INTO sc (sc_creator_id, sc_name, sc_x, sc_y, scenario_name)
        VALUES (@user_id, @sc_name, @sc_x, @sc_y, @scenario_name)
        ", true, new Dictionary<string, dynamic>() {
        { "@user_id", Int32.Parse(userInfo["user_id"])  },
        { "@sc_name", sc_name  },
        { "@sc_x", new_sc["sc_x"].Value.ToString(System.Globalization.CultureInfo.InvariantCulture)  },
        { "@sc_y", new_sc["sc_y"].Value.ToString(System.Globalization.CultureInfo.InvariantCulture)  },
        { "@scenario_name", new_sc["scenario_name"].Value  }
    });

    var sc = PostGreDataBaseWorker.Select(@"SELECT * FROM " + "\"v_sclist\"" + @" WHERE sc_id = " + sc_id);

    var users = PostGreDataBaseWorker.Select(@"SELECT user_login FROM users");
    foreach (var user_el in users) {
        if (WebSocket.connectedClients.ContainsKey(user_el["user_login"])) {
            WebSocket.connectedClients[user_el["user_login"]].Send("new_sc",
                FastComands.json_encode(sc));
        }
    }

    Response.Write(sc_id);
    return;

%>