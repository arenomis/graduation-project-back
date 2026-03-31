<%@ Page Language="C#" AutoEventWireup="true" %>
<%
    if (Request.QueryString["file_id"] == null) {Response.StatusCode = 400; return;}
    int file_id = Int32.Parse(Request.QueryString["file_id"]);
    var file = PostGreDataBaseWorker.Select(@"
        SELECT
            file_type,
            file_size,
            file_name
        FROM 
            files
        WHERE
            file_id = " + file_id + @"
    ")[0];

    Response.ContentType = file["file_type"];
    
    string safeFileName = file["file_name"].Replace(",", "_").Replace("\"", "\\\"");
    Response.AppendHeader("content-disposition", "attachment; filename=\"" + safeFileName + "\"");

    string filePath = System.IO.Path.Combine(Config.FileStorage, file_id.ToString());
    if (!System.IO.File.Exists(filePath)) {
        Response.StatusCode = 404;
        return;
    }
    Response.WriteFile(filePath);
    Response.End();
%>