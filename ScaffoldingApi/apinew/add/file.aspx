<%@ Page Language="C#" AutoEventWireup="true" %>
<%
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";
    
    List<int> file_ids = new List<int>();
    foreach (string fileName in Request.Files.AllKeys) {
        MessageClass.MessageFile file = new MessageClass.MessageFile();
        file.ContentType = Request.Files[fileName].ContentType;
        file.ContentLength = Request.Files[fileName].ContentLength;
        file.FileName = Request.Files[fileName].FileName.Replace(",", "_");
        file.InputStream = Request.Files[fileName].InputStream;
        file.Send(Request.QueryString["sc_id"], userInfo["user_id"]);
        file_ids.Add(file.file_id);
    }
    
    var files = PostGreDataBaseWorker.Select(@"
        SELECT
            sc_id,
            file_id,
            user_id,
            file_type,
            file_size,
            file_name
        FROM
            files
        WHERE
            file_id in (" + String.Join(", ", file_ids.ToArray()) + @")
    ");

    Response.Write(FastComands.json_encode(files));
    return;
%>