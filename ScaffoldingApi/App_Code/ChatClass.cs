using System;
using System.Collections.Generic;
using System.Linq;

/// <summary>
/// Summary description for Class1
/// </summary>
public static class ChatClass
{


    public class ChatStruct
    {
        public int chat_id;
        public string chat_name;
        public string scaffolding_name = "";
        public string chat_type;
        public string chat_public;
        public string chat_image = "default";
        public int chat_image_file_id;
        public int[] groups_ids;
        public int[] users_ids;
        public UserClass.UserStruct chat_creator;
        public MessageClass.MessageStruct last_message;

        public static Dictionary<int, ChatStruct> ChatList = new Dictionary<int, ChatStruct>();
        static ChatStruct()
        {
            var userChats = PostGreDataBaseWorker.Select(@"
                SELECT
                    chat_id,
                    message_id,
                    message_created,
                    message_text,
                    user_login, 
                    chat_name,
                    scaffolding_name,
                    chat_image,
                    chat_image_file_id,
                    chat_active,
                    message_file_id
                FROM
                    v_chat_list;
            ");
            List<Dictionary<string, object> > chlist = new List<Dictionary<string, object>>();

            foreach (var chat in userChats)
            {
                MessageClass.MessageFile file = null; ;
                if (chat["message_file_id"].Length > 0)
                {
                    file = MessageClass.MessageFile.GetById(Int32.Parse(chat["message_file_id"]));
                }

                var usersInChats = PostGreDataBaseWorker.Select(@"
                    SELECT
                        user_id
	                FROM
                        chat_user
                    WHERE
                        chat_id = " + chat["chat_id"] + @";
                ");
                var chatObj = chat.ToDictionary(item => item.Key, item => (object)item.Value);
                chatObj["message_text"] = FastComands.Trybase64_decode(chat["message_text"]);
                List<int> users_ids = new List<int>();
                foreach (var user in usersInChats)
                    users_ids.Add(Int32.Parse(user["user_id"]));
                chatObj["users"] = users_ids;
                if (file != null)
                    chatObj["attachment"] = file.ToJson();
                chlist.Add(chatObj);
            }
        }
    }

    static object chatCreate = new object();
    public static int AddChat(newChat chatStruct, int type, int user_id)
    {
        lock (chatCreate)
        {
            int chat_id;
            switch (type)
            {
                case (2):
                    {
                        var excChat = PostGreDataBaseWorker.Select(@"
                    SELECT
	                    CU1.user_id AS src_user_id,
	                    CU2.user_id AS dst_user_id,
	                    scaffoldings.chat_id
                    FROM
	                    Chat_User AS CU1 JOIN Chat_User AS CU2
	                    ON CU1.user_id <> CU2.user_id AND CU1.chat_id = CU2.chat_id JOIN scaffoldings 
	                    ON scaffoldings.chat_id = CU1.chat_id AND scaffoldings.chat_active=2
                    WHERE
                        CU1.user_id = " + chatStruct.users_ids[0] + @"
                        AND CU2.user_id = " + chatStruct.users_ids[1] + @"
                    ");
                        if (excChat.Count > 0)
                        {
                            return Convert.ToInt32(excChat[0]["chat_id"]);
                        }
                    }
                    break;
                case (3):
                    {
                        var excChat = PostGreDataBaseWorker.Select(@"
                            SELECT
	                            scaffoldings.chat_id
	                            ,cu_src.user_id AS src_user_id
	                            ,cu_dst.user_id AS dst_user_id
                            FROM
	                            scaffoldings 
	                            JOIN chat_user AS cu_src
		                            ON scaffoldings.chat_id = cu_src.chat_id
		                            AND scaffoldings.chat_author = cu_src.user_id
		                            AND scaffoldings.chat_active = 3
	                            JOIN chat_user AS cu_dst
		                            ON scaffoldings.chat_id = cu_dst.chat_id
		                            AND scaffoldings.chat_author != cu_dst.user_id
                            WHERE
                                cu_src.user_id = " + user_id + @"
                                AND cu_dst.user_id = " + chatStruct.users_ids[1] + @"
                            ");
                        if (excChat.Count > 0)
                        {
                            chat_id = Convert.ToInt32(excChat[0]["chat_id"]);
                            return chat_id;
                        }
                    }
                    break;
            }

            chat_id = PostGreDataBaseWorker.ExecuteNonQuery(@"
                INSERT INTO scaffoldings (
                    chat_author
                    ,chat_name
                    ,scaffolding_name
                    ,chat_image
                    ,chat_active
                )
                VALUES (
                    " + user_id + @"
                    ,'" + chatStruct.chat_name + @"'
                    ,'" + chatStruct.scaffolding_name + @"'
                    ,'" + chatStruct.chat_image + @"'
                    ," + type + @"
                )
                ", true);
            foreach (var trg_id in chatStruct.users_ids)
                PostGreDataBaseWorker.ExecuteNonQuery(@"
                    INSERT INTO Chat_User (
                        chat_id
                        ,user_id
                    )
                    VALUES (
                        " + chat_id + @",
                        " + trg_id + @"
                    )");
            return chat_id;
        }
    }
}
