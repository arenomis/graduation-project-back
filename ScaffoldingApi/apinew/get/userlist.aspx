<%@ Import Namespace="System.Reflection" %>
<%@ Import Namespace="Newtonsoft.Json.Linq" %>

<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";


    var users = PostGreDataBaseWorker.Select(@"
        SELECT 
             user_id
            ,user_login
            ,user_first
            ,user_mid
            ,user_last
			,user_spec
            ,dep
            ,(select count(sc_creator_id) from sc where sc_creator_id = user_id and sc.active) as sc_count
        FROM 
            users
    ");

    List<Dictionary<string, object>> user_list = new List<Dictionary<string, object>>();

    foreach (var user in users) {
        var userObj = user.ToDictionary(item => item.Key, item => (object)item.Value);
        user_list.Add(userObj);
    }
    Response.Write(FastComands.json_encode(user_list));
    return;

%>