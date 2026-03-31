<%@ Page Title="Log in" Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();

    Log.Info("запрошено \t get_token.aspx" + Request.Form.ToString());
    //if (Request.Form["id"] == null || Request.Form["name"] == null) { Response.StatusCode = 400; return; }


    string token = AuthConfig.domainToken(Request, Response, Session);
    Response.Write(token);
    Log.Info("token \t " + token);

    Log.Info("завершено \t get_token.aspx");
%>