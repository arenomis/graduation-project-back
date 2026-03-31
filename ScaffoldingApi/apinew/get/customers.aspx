<%@ Page Language="C#" AutoEventWireup="true" %>
<%
    //Dictionary<string,string> userInfo = FastComands.getAuth(Request,Session,Response);
    //if(userInfo==null) return;
    Response.ContentType = "application/json";
    var customers = PostGreDataBaseWorker.Select(@"
    Select 
    id_real,name_customers, ways, nodes, type
    from 
    customers
    
    ");
    List<Dictionary<string,object>> customer_list = new List<Dictionary<string,object>>();
    foreach(var customer in customers){
        var customerObj = customer.ToDictionary(item=>item.Key, item =>(object)item.Value);
        customer_list.Add(customerObj);
    }
    Response.Write(FastComands.json_encode(customer_list));
    return;
    
    
    %>