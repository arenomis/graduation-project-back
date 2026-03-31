<%@ Page Language="C#" AutoEventWireup="true" %>
<%
    //Dictionary<string,string> userInfo = FastComands.getAuth(Request,Session,Response);
    //if(userInfo==null) return;
    Response.ContentType = "application/json";
    var masters = PostGreDataBaseWorker.Select(@"
    Select 
    * 
    from 
    masters
    ");
    List<Dictionary<string,object>> masters_list = new List<Dictionary<string,object>>();
    foreach(var master in masters){
        var masterObj = master.ToDictionary(item=>item.Key, item =>(object)item.Value);
        masters_list.Add(masterObj);
    }
    Response.Write(FastComands.json_encode(masters_list));
    return;
    
    
    
    
    
    
    
    
    
    
    %>