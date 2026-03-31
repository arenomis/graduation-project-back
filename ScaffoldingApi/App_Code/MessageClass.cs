using Fleck;
using Newtonsoft.Json;
using System;
using System.IO;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Text;
using System.Net;

/// <summary>
/// Summary description for MessageClass
/// </summary>
public static class MessageClass {
    public class MessageStruct {
        public string message_text;
        public int message_id;
        public DateTime message_created;
        public UserClass.UserStruct message_author;
        public MessageFile attachment;
    }

    public class MessageFile {
        public int file_id;
        public string ContentType;
        public int ContentLength;
        public string FileName;
        public Stream InputStream;

        public Dictionary<string, object> ToJson() {
            return new Dictionary<string, object>() {
                { "file_id", file_id },
                { "file_type", ContentType },
                { "file_size", ContentLength },
                { "file_name", FileName }
            };
        }

        public static MessageFile GetById(int file_id) {
            var file = PostGreDataBaseWorker.Select(@"SELECT * FROM files WHERE file_id = " + file_id)[0];

            return new MessageFile() {
                file_id = file_id,
                FileName = file["file_name"],
                ContentType = file["file_type"],
                ContentLength = Int32.Parse(file["file_size"])
            };
        }

        public bool Send(string sc_id, string user_id) {
            try {
                string query = @"
                    INSERT INTO
                        files
                    (
                        sc_id,
                        user_id,
                        file_type,
                        file_size,
                        file_name
                    )
	                VALUES (
                        " + sc_id + @",
                        " + user_id + @",
                        '" + ContentType + @"',
                        " + ContentLength + @",
                        '" + FileName + @"'
                    );";

                file_id = PostGreDataBaseWorker.ExecuteNonQuery(query, true);
                using (var file = File.Create(Path.Combine(Config.FileStorage, file_id.ToString()))) {
                    int restLength = ContentLength;
                    try { file.SetLength(0); } catch { }
                    int read;
                    byte[] buffer = new byte[ContentLength];
                    try {
                        while (restLength > 0 && (read = InputStream.Read(buffer, 0, Math.Min(buffer.Length, (int)restLength))) > 0) {
                            file.Write(buffer, 0, read);
                            restLength -= read;
                        }
                    } catch (Exception e) {
                    }
                }
                return true;
            } catch {
                return false;
            }
        }
        public Stream Download() {
            return new FileStream(Path.Combine(Config.FileStorage, file_id.ToString()), FileMode.Open);
        }
        public void Remove() {
            try {
                File.Delete(Path.Combine(Config.FileStorage, file_id.ToString()));
            } catch { }
        }
        public int Attach(string sc_id, string user_id) {
            return NewMessage(sc_id, user_id, "", this);
        }
    }
    public static int NewMessage(string sc_id, string message_author_id, string message_text, MessageFile MessFile = null) {

        string roleSql = "";
        var role = PostGreDataBaseWorker.Select(@"
            SELECT role_id FROM role_users 
            WHERE user_id = " + message_author_id
        )[0];

        if (new string[] { "7" }.Contains(role["role_id"])) {
            roleSql = "OR 1 = 1";
        }

        if ((PostGreDataBaseWorker.Select(@"
            SELECT
	            CU.chat_id
	            ,user_id
            FROM
	            Chat_User as CU join scaffoldings on scaffoldings.chat_active in (1,2,4) and CU.chat_id = scaffoldings.chat_id
            WHERE
	            CU.chat_id = " + sc_id + @"
	            AND (user_id = " + message_author_id + roleSql + @")
            ").Count >= 1)

                || (PostGreDataBaseWorker.Select(@"
            SELECT
                chat_id
            FROM
                scaffoldings
            WHERE
	            chat_id = " + sc_id + @"
	            AND chat_active = 3
                AND chat_author = " + message_author_id + @"
            ").Count >= 1)) {
            int message_id = PostGreDataBaseWorker.ExecuteNonQuery(@"
                INSERT INTO Messages (
                    message_author,
                    message_text
                )
                VALUES (
                    " + message_author_id + @"
                    ,'" + message_text + @"'
                )
                ", true);
            if (MessFile != null) {
                PostGreDataBaseWorker.ExecuteNonQuery(@"
                UPDATE
                    Messages 
                SET 
                    message_file_id=" + MessFile.file_id + @"
                WHERE
                    message_id = " + message_id + @"
                ");
            }

            int link_id = PostGreDataBaseWorker.ExecuteNonQuery(@"
                INSERT INTO Mess_Chat (
                    chat_id,
                    message_id
                )
                VALUES (
                    " + sc_id + @"
                    ," + message_id + @"
                )
                ", true);

            var author = WebSocket.connectedClients.Where(user => user.Value.UserSession["user_id"] == message_author_id).ToList();
            if (author.Count == 0) {
                var authorSelect = PostGreDataBaseWorker.Select(@"
                SELECT
                    user_id,
                    user_login,
                    user_first,
                    user_mid,
                    user_last
                FROM
                    Users
                WHERE
                    user_id = " + message_author_id);
                var record = authorSelect[0];
                if (WebSocket.connectedClients.ContainsKey(authorSelect[0]["user_login"])) {
                    var client = WebSocket.connectedClients[record["user_login"]];
                    client.UserSession["user_id"] = record["user_id"];
                    client.UserSession["user_login"] = record["user_login"];
                    client.UserSession["user_first"] = record["user_first"];
                    client.UserSession["user_mid"] = record["user_mid"];
                    client.UserSession["user_last"] = record["user_last"];
                } else {
                    WebSocket.connectedClients[authorSelect[0]["user_login"]] = new WebSocket.ChatClient() {
                        UserSession = new Dictionary<string, string>()
                        {
                            { "user_id" , record["user_id"] },
                            { "user_login" , record["user_login"]},
                            { "user_first" , record["user_first"]},
                            { "user_mid" , record["user_mid"]},
                            { "user_last" , record["user_last"]}
                        }
                    };
                }

                author.Add(new KeyValuePair<string, WebSocket.ChatClient>(record["user_login"], WebSocket.connectedClients[authorSelect[0]["user_login"]]));
            }
            var scaffolding = PostGreDataBaseWorker.Select(@"
                SELECT
                    chat_name,
                    chat_active
                FROM
                    scaffoldings
                WHERE
                    chat_id = " + sc_id);
            //WebSocket.connectedClients.Send("gotNewMessage", "120");
            message_text = FastComands.Trybase64_decode(message_text);
            string message_preview = message_text;

            if (MessFile != null) {
                message_preview = "<i><i class=\"fas fa-file\"></i> Файл</i>";
                if (MessFile.ContentType.StartsWith("image"))
                    message_preview = "<i><i class=\"fas fa-image\"></i> Изображение</i>";
                if (MessFile.ContentType.StartsWith("video"))
                    message_preview = "<i><i class=\"fas fa-video\"></i> Видео</i>";
                if (MessFile.ContentType.StartsWith("audio"))
                    message_preview = "<i><i class=\"fas fa-volume-up\"></i> Аудио</i>";
            }
            message_text = message_text.Replace("\n", "<br />");
            message_text = FastComands.base64_encode(message_text);
            UpdateCursor(sc_id, message_author_id, message_id.ToString());

            Dictionary<string, object> sv = new Dictionary<string, object>() {
                {"chat_id", sc_id },
                {"chat_name", scaffolding[0]["chat_name"] },
                {"message_text", message_text},
                {"message_preview", message_preview},
                {"message_created", DateTime.Now.ToString()},
                {"message_id", message_id.ToString()},
                {"user_login", author[0].Value.UserSession["user_login"] },
                {"user_id", author[0].Value.UserSession["user_id"] },
                {"user_author", author[0].Value.UserSession["user_login"]}
            };
            if (MessFile != null) {
                if (File.Exists(Path.Combine(Config.FileStorage, MessFile.file_id.ToString()))) {
                    sv["attachment"] = MessFile.ToJson();
                    if (MessFile.ContentType.StartsWith("image")) {
                        System.Drawing.Image img = System.Drawing.Image.FromFile(Path.Combine(Config.FileStorage, MessFile.file_id.ToString()));
                        ((Dictionary<string, object>)sv["attachment"])["picSize"] = new Dictionary<string, int>() { { "Width", img.Width }, { "Height", img.Height } };
                    }
                }
            }
            string notString = "Новое сообщение!";
            SendToChat(sc_id, "new_mess", sv);
            if (scaffolding[0]["chat_active"] == "1") {
                var sess = author[0].Value.UserSession;
                notString = (sess["user_first"].Length > 1 ? sess["user_first"][0] + "." : "") + (sess["user_mid"].Length > 1 ? sess["user_mid"][0] + ". " : "") + sess["user_last"] + " : " + notString;
            }
            //if (DateTime.Now.Hour < 17 && DateTime.Now.Hour>7)
            //Notify(chat_id, notString, message_author_id);
            return message_id;
        } else
            return -1;
    }
    public static object NewMessage(IWebSocketConnection clientsocket, WSMessageStruct message) {
        Dictionary<string, string> RequestData = JsonConvert.DeserializeObject<Dictionary<string, string>>(message.body);
        string message_text = RequestData["message_text"];
        string message_author_id = message.UserInfo["user_id"];
        string sc_id = RequestData["chat_id"];
        return NewMessage(sc_id, message_author_id, message_text);
    }
    public static object Messread(IWebSocketConnection clientsocket, WSMessageStruct message) {
        Dictionary<string, string> RequestData = JsonConvert.DeserializeObject<Dictionary<string, string>>(message.body);
        string user_id = message.UserInfo["user_id"];
        string sc_id = RequestData["chat_id"];
        string mess_id = RequestData["mess_id"];
        UpdateCursor(sc_id, user_id, mess_id);
        return null;
    }
    public static object Typing(IWebSocketConnection clientsocket, WSMessageStruct message) {
        Dictionary<string, string> RequestData = JsonConvert.DeserializeObject<Dictionary<string, string>>(message.body);
        string user_id = message.UserInfo["user_id"];
        string sc_id = RequestData["chat_id"];

        var scaffolding = PostGreDataBaseWorker.Select(@"
                SELECT
                    chat_name
                FROM
                    scaffoldings
                WHERE
                    chat_id = " + sc_id);

        var cuser = PostGreDataBaseWorker.Select(@"
                SELECT
                    user_login
                FROM
                    users
                WHERE
                    user_id = " + user_id);

        var users = PostGreDataBaseWorker.Select(@"
                SELECT DISTINCT
                    U.user_id,
                    U.user_login,
                    U.user_first,
                    U.user_mid,
                    U.user_last
                FROM
                    Chat_User AS CU RIGHT OUTER JOIN
                    Users AS U ON CU.user_id = U.user_Id LEFT OUTER JOIN
                    Chat_Group AS CG INNER JOIN
                    Group_User AS GU ON CG.group_id = GU.group_id ON U.user_Id = GU.user_id
                WHERE
                    (CU.chat_id = " + sc_id + @") OR
                    (CG.chat_id = " + sc_id + @")");

        foreach (var user in users) {
            if (WebSocket.connectedClients.ContainsKey(user["user_login"])/* && user["user_id"] != message_author_id*/)
                WebSocket.connectedClients[user["user_login"]].Send("typing",
                    JsonConvert.SerializeObject(new Dictionary<string, string>() {
                        {"chat_id", sc_id },
                        {"chat_name", scaffolding[0]["chat_name"] },
                        {"user_id", user_id },
                        {"user_login", cuser[0]["user_login"] }
                    })/*, clientsocket*/);
        }
        return null;
    }
    public static object LoadMessage(IWebSocketConnection clientsocket, WSMessageStruct message) {
        try {
            Dictionary<string, string> RequestData = JsonConvert.DeserializeObject<Dictionary<string, string>>(message.body);
            string user_id = message.UserInfo["user_id"];
            string sc_id = RequestData["chat_id"];
            string mess_id;
            RequestData.TryGetValue("mess_id", out mess_id);
            string count = RequestData["count"];

            string roleSql = "";
            var role = PostGreDataBaseWorker.Select(@"
                SELECT role_id FROM role_users 
                WHERE user_id = " + user_id
            )[0];

            if (new string[] { "7", "6", "2" }.Contains(role["role_id"])) {
                roleSql = "OR 1 = 1";
            }
            bool sc_User = PostGreDataBaseWorker.Select(@"
                        SELECT
	                        chat_id
	                        ,user_id
                        FROM
	                        Chat_User
                        WHERE
	                        chat_id = " + sc_id + @"
	                        AND user_id = " + user_id + roleSql + @"
                        ").Count > 0;

            bool sc_Group = PostGreDataBaseWorker.Select(@"
                        SELECT
                            Users.user_Id,
                            Chat_Group.group_id
                        FROM
                            Chat_Group INNER JOIN
                            Group_User ON Chat_Group.group_id = Group_User.group_id RIGHT OUTER JOIN
                            Users ON Group_User.user_id = Users.user_Id
                        WHERE
	                        chat_id = " + sc_id + @"
	                        AND Users.user_id = " + user_id + roleSql + @"
                        ").Count > 0;

            bool sc_Public = PostGreDataBaseWorker.Select(@"
                        SELECT
                            chat_id
                        FROM
                            scaffoldings
                        WHERE
	                        chat_id = " + sc_id + @"
	                        AND chat_active = 4
                        ").Count > 0;

            if (sc_User || sc_Group || sc_Public) {
                List<Dictionary<string, string>> sc_Messages;
                if (mess_id == null) {
                    sc_Messages = PostGreDataBaseWorker.Select(@"
                    SELECT
                        user_login
                        ,user_id
                        ,message_id
                        ,message_created
                        ,message_text
                        ,message_file_id
                    FROM
	                    V_Messages
                    WHERE
	                    chat_id = " + sc_id + @"
	                    and user_login is not null
                    ORDER BY
	                    message_created DESC
                        limit " + count + @"
                    ");
                } else {
                    sc_Messages = PostGreDataBaseWorker.Select(@"
                        SELECT
                            user_login
                            ,user_id
                            ,message_id
                            ,message_created
                            ,message_text
                            ,message_file_id
                        FROM
	                        V_Messages
                        WHERE
                            message_id < " + mess_id + @"
	                        AND chat_id = " + sc_id + @"
                        ORDER BY
	                        message_created DESC
                            limit " + count + @" 
                        ");
                }
                var mess_cursor = PostGreDataBaseWorker.Select(@"
                    SELECT message_id
                        FROM chat_cursor
                    WHERE
	                    chat_id = " + sc_id + @"
	                    AND user_id != " + user_id + @"
                    ORDER BY
	                    message_id DESC
                    LIMIT 1
                    ");

                int lastMessID = -1;
                if (mess_cursor.Count == 1)
                    lastMessID = int.Parse(mess_cursor[0]["message_id"]);

                List<Dictionary<string, object>> sc_MessagesOBJ = new List<Dictionary<string, object>>();
                foreach (var mess in sc_Messages) {
                    mess["message_text"] = FastComands.Trybase64_decode(mess["message_text"]).Replace("\n", "<br />");
                    Dictionary<string, object> messOBJ = mess.ToDictionary(pair => pair.Key, pair => (object)pair.Value);
                    if (false && sc_Public)
                        messOBJ["user_login"] = "";
                    if (lastMessID < int.Parse(mess["message_id"]))
                        messOBJ["read"] = "0";
                    else
                        messOBJ["read"] = "1";


                    if (mess["message_file_id"].Length > 0) {
                        MessageFile messageFile = MessageClass.MessageFile.GetById(Int32.Parse(mess["message_file_id"]));
                        if (File.Exists(Path.Combine(Config.FileStorage, messageFile.file_id.ToString()))) {
                            messOBJ["attachment"] = messageFile.ToJson();
                            if (messageFile.ContentType.StartsWith("image")) {
                                System.Drawing.Image img = System.Drawing.Image.FromFile(Path.Combine(Config.FileStorage, messageFile.file_id.ToString()));
                                ((Dictionary<string, object>)messOBJ["attachment"])["picSize"] = new Dictionary<string, int>() { { "Width", img.Width }, { "Height", img.Height } };
                            }
                        }
                    }
                    /*
                    if (mess["message_text"].Length > 0)
                    switch (mess["message_text"][0])
                    {
                        case ('\u010F'):
                            mess["message_text"] = "<i class='fileatt'>" + mess["message_text"].Remove(0, 1) + "</i>";
                            mess["message_text"] = mess["message_text"].Replace("src=\"code", "src=\"/code").Replace("href=\"code", "href=\"/code");
                            break;
                        case ('\u010A'):
                            mess["message_text"] = "<i class='imageatt'>" + mess["message_text"].Remove(0, 1) + "</i>";
                            mess["message_text"] = mess["message_text"].Replace("src=\"code", "src=\"/code").Replace("href=\"code", "href=\"/code");
                            break;
                        case ('\u010C'):
                            mess["message_text"] = "<i class='videoatt'>" + mess["message_text"].Remove(0, 1) + "</i>";
                            mess["message_text"] = mess["message_text"].Replace("src=\"code", "src=\"/code").Replace("href=\"code", "href=\"/code");
                            break;
                        case ('\u010B'):
                            mess["message_text"] = "<i class='audioatt'>" + mess["message_text"].Remove(0, 1) + "</i>";
                            mess["message_text"] = mess["message_text"].Replace("src=\"code", "src=\"/code").Replace("href=\"code", "href=\"/code");
                            break;
                    }*/

                    sc_MessagesOBJ.Add(messOBJ);
                }
                //
                clientsocket.Send("loaded_mess", JsonConvert.SerializeObject(new Dictionary<string, object>() { { "chat_id", sc_id }, { "messages", sc_MessagesOBJ } }));

                if (sc_Messages.Count == 0)
                    return false;
                string lastMessId = sc_Messages[0]["message_id"];
                UpdateCursor(sc_id, user_id, lastMessId);
            }
        } catch (Exception exc) { clientsocket.Send(exc.Message, exc.StackTrace); }
        return false;
    }
    static void UpdateCursor(string sc_Id, string userId, string messId) {
        List<Dictionary<string, string>> currentCursor = PostGreDataBaseWorker.Select(@"
                SELECT
                    user_id,
                    chat_id,
                    message_id
                FROM
	                chat_cursor
                WHERE
                    user_id = " + userId + @"
                    AND chat_id = " + sc_Id + @"
;");
        if ((currentCursor.Count > 0 ? currentCursor[0]["message_id"] : "") == messId) return;
        PostGreDataBaseWorker.ExecuteNonQuery(@"
                DELETE FROM
                    chat_cursor
	            WHERE
                    user_id = " + userId + @"
                    AND chat_id = " + sc_Id + @";");
        var newcursors = new List<int>() { currentCursor.Count > 0 ? Int32.Parse(currentCursor[0]["message_id"]) : 0, Int32.Parse(messId) };
        newcursors.Sort();

        PostGreDataBaseWorker.ExecuteNonQuery(@"
                INSERT INTO
                    chat_cursor
	            (
                    user_id,
                    chat_id,
                    message_id
                )
                VALUES (
                    " + userId + @",
                    " + sc_Id + @",
                    " + newcursors[1] + @"
                );");
        SendToRest(sc_Id, userId, "mess_read", new Dictionary<string, string>() {
            { "chat_id", sc_Id },
            { "message_id", newcursors[1].ToString() },
            { "user_id", userId }
        });
    }
    static void SendToChat(string sc_id, string header, object toSend) {
        var users = PostGreDataBaseWorker.Select(@"
                SELECT DISTINCT
                    U.user_id,
                    U.user_login,
                    U.user_first,
                    U.user_mid,
                    U.user_last,
                    U.user_key
                FROM
                    Chat_User AS CU RIGHT OUTER JOIN
                    Users AS U ON CU.user_id = U.user_Id LEFT OUTER JOIN
                    Chat_Group AS CG INNER JOIN
                    Group_User AS GU ON CG.group_id = GU.group_id ON U.user_Id = GU.user_id
                WHERE
                    (CU.chat_id = " + sc_id + @") OR
                    (CG.chat_id = " + sc_id + @")");

        foreach (var user in users) {
            if (WebSocket.connectedClients.ContainsKey(user["user_login"]))
                WebSocket.connectedClients[user["user_login"]].Send(header,
                    JsonConvert.SerializeObject(toSend));
        }
    }
    static void SendToRest(string sc_id, string user_id, string header, object toSend) {
        var users = PostGreDataBaseWorker.Select(@"
                SELECT DISTINCT
                    U.user_id,
                    U.user_login,
                    U.user_first,
                    U.user_mid,
                    U.user_last
                FROM
                    Chat_User AS CU RIGHT OUTER JOIN
                    Users AS U ON CU.user_id = U.user_Id LEFT OUTER JOIN
                    Chat_Group AS CG INNER JOIN
                    Group_User AS GU ON CG.group_id = GU.group_id ON U.user_Id = GU.user_id
                WHERE
                    ((CU.chat_id = " + sc_id + @")
                    OR (CG.chat_id = " + sc_id + @")
                    AND U.user_id != " + user_id + @")");

        foreach (var user in users) {
            if (WebSocket.connectedClients.ContainsKey(user["user_login"])/* && user["user_id"] != message_author_id*/)
                WebSocket.connectedClients[user["user_login"]].Send(header,
                    JsonConvert.SerializeObject(toSend)/*, clientsocket*/);
        }
    }
    static void Notify(string sc_id, string message, string message_author_id) {
        var users = PostGreDataBaseWorker.Select(@"
                SELECT DISTINCT
                    U.user_id,
                    U.user_key
                FROM
                    Chat_User AS CU RIGHT OUTER JOIN
                    Users AS U ON CU.user_id = U.user_Id LEFT OUTER JOIN
                    Chat_Group AS CG INNER JOIN
                    Group_User AS GU ON CG.group_id = GU.group_id ON U.user_Id = GU.user_id
                WHERE
                    ((CU.chat_id = " + sc_id + @") OR
                    (CG.chat_id = " + sc_id + @")) AND U.user_id != " + message_author_id);
        var sc_name = PostGreDataBaseWorker.Select(@"
            SELECT 
	            chat_id, 
	            chat_name
            FROM 
                v_user_chat_list
            WHERE
                chat_id = " + sc_id)[0]["chat_name"];
        System.IO.Directory.CreateDirectory(Config.BasePath + "/notifies");
        /* System.IO.File.AppendAllText(
                 Config.BasePath + "/notifies/"
                 + DateTime.Now.ToString("yyyy-MM-dd"),
                 "\r\n\r\n" + DateTime.Now.ToString("HH-mm-ss") +
                 "\r\n" + sc_name + "\t\t" + message
                 );
         */
        foreach (var user in users) {
            string user_key = user["user_id"];
            var note = new Dictionary<string, object>()
            {
                {
                    "notification", new Dictionary<string, object>()
                    {
                        { "title", sc_name},
                        { "body", message},
                        { "sound", "default"},
                        { "click_action", "FCM_PLUGIN_ACTIVITY"},
                        { "icon", "fcm_push_icon"}
                    }
                },{
                    "data", new Dictionary<string, object>()
                    {
                        { "chat_id", sc_id}
                    }
                },
                { "to", "/topics/" + user_key },
                { "priority", "high" },
                { "restricted_package_name", "ru.usc.chat" },

            };
            string utf8str = JsonConvert.SerializeObject(note);
            var utf8bytes = Encoding.UTF8.GetBytes(utf8str);

            System.IO.File.AppendAllText(
                Config.BasePath + "/notifies/"
                + DateTime.Now.ToString("yyyy-MM-dd"),
                "\r\n\r\n" + DateTime.Now.ToString("HH-mm-ss") +
                "\r\n" + sc_name + "\t\t" + utf8str
                );

            /*
            var Request = (HttpWebRequest)WebRequest.Create("https://fcm.googleapis.com/fcm/send");
            Request.Headers.Add("Authorization", "key=AAAA9MBsiis:APA91bEp0MTnUHVorlIk_4rZJiQnB8u7yZXjbz4nmFImpDgZLDvQyI-UfBRWbsPsV45xTrIk9591VlW7xHDldN10YBJS9Kl1e_XtlU5OEo7MvSFDHaIYrVA4U1qSlYm1QzRxwqIofRLRBMQDYszzR1kUvTmWIeaRTw");
            Request.Headers.Add("Content-Type", "application/json");
            Stream rStream = Request.GetRequestStream();
            rStream.Write(utf8bytes, 0, utf8bytes.Length);
            Request.GetResponse();*/

            var client = new System.Net.WebClient();
            client.Headers.Add("Authorization", "key=AAAA9MBsiis:APA91bEp0MTnUHVorlIk_4rZJiQnB8u7yZXjbz4nmFImpDgZLDvQyI-UfBRWbsPsV45xTrIk9591VlW7xHDldN10YBJS9Kl1e_XtlU5OEo7MvSFDHaIYrVA4U1qSlYm1QzRxwqIofRLRBMQDYszzR1kUvTmWIeaRTw");
            client.Headers.Add("Content-Type", "application/json");
            client.Encoding = Encoding.UTF8;
            client.UploadData("https://fcm.googleapis.com/fcm/send", utf8bytes);
        }
    }
}