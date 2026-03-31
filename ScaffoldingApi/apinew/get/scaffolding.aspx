<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";

    if (Request.Form["sc_id"] == null) { Response.StatusCode = 400; return; }
    int sc_id = Int32.Parse(Request.QueryString["sc_id"]);

    var scaffolds = PostGreDataBaseWorker.Select(@"
        SELECT 
            *
        FROM 
            " + "\"v_sclist2\"" + @"
        WHERE
            sc_id = " + sc_id + @"
    ");

    List<Dictionary<string, object>> sclist = new List<Dictionary<string, object>>();

    foreach (var sc in scaffolds) {
        var scObj = sc.ToDictionary(item => item.Key, item => (object)item.Value);
        var dcs = PostGreDataBaseWorker.Select(@"
            SELECT
                dc_id, step, dc_content
            FROM
                document_cases
            WHERE
                sc_id = " + scObj["sc_id"] + @"
        ");
        var dc_list = new Dictionary<string, Dictionary<string, string>>();

        foreach (var dc in dcs) {
            if (!dc_list.ContainsKey(dc["step"]))
                dc_list.Add(dc["step"], dc);
        }
        scObj["dc"] = dc_list;
        sclist.Add(scObj);
    }

    if (sclist.Count() == 0) Response.StatusCode = 404;
    else Response.Write(FastComands.json_encode(sclist));

    return;
%>