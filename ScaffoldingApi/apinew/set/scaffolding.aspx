<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";

    if (Request.Form["state"] == null || Request.Form["new_step"] == null || Request.Form["sc_id"] == null || Request.Form["state_changed"] == null) { Response.StatusCode = 400; return; }
    if (!Rights.canAddStep(Request.Form["new_step"], Int32.Parse(Request.Form["sc_id"]), Int32.Parse(userInfo["user_id"]))) { Response.StatusCode = 403; return; }

    int sc_id = PostGreDataBaseWorker.ExecuteNonQuery(@"
        UPDATE
            sc
        SET
            state = @state,
            current_step = @new_step,
            state_changed = @state_changed
        WHERE
            sc_id = @sc_id
        ",true, new Dictionary<string, dynamic>() {
        { "@state", Request.Form["state"]  },
        { "@new_step", Request.Form["new_step"]  },
        { "@state_changed", Request.Form["state_changed"]  },
        { "@sc_id", Int32.Parse(Request.Form["sc_id"])  }
    });

    var users = PostGreDataBaseWorker.Select(@"SELECT user_login FROM users");
    foreach (var user_el in users) {
        if (WebSocket.connectedClients.ContainsKey(user_el["user_login"])) {
            WebSocket.connectedClients[user_el["user_login"]].Send("update_sc",
            FastComands.json_encode("{sc_id: " + Int32.Parse(Request.Form["sc_id"]) + ",state: " + Request.Form["state"] + "}"));
        }
    }
    Response.Write(sc_id);
    return;

%>