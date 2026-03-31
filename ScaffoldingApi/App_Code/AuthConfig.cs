using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.SessionState;
// using Microsoft.AspNet.Membership.OpenAuth;

public static class AuthConfig {
    private static Dictionary<string, string> awaitingUsers = new Dictionary<string, string>();

    public static void RegisterOpenAuth() { 
    }

    public static Dictionary<string, string> reLogin(this string base64string, HttpSessionState Session) {
        string[] credent = FastComands.base64_decode(base64string.Split(' ')[1]).Split(':');
        List<Dictionary<string, string>> users = PostGreDataBaseWorker.Select(@"
            SELECT
                user_id,
                user_login,
                user_first,
                user_mid,
                user_last,
                active,
				employee_id,
                user_spec,
                dep
            FROM
                USERS
            WHERE
                LOWER(user_login)=LOWER(@login) 
                AND
                LOWER(user_pass)=LOWER(@password)", new Dictionary<string, dynamic>() { { "@login", credent[0] }, { "@password", credent[1].GetMd5Hash() } });

        if (users.Count > 0) {
            users[0]["token"] = FastComands.getRandomString(64);
            Session["user"] = users[0];
            SessionList[Session.SessionID] = Session;
            users[0]["SESSID"] = Session.SessionID;
            return users[0];
        } else
            return null;
    }
    public static Dictionary<string, string> domainLogin(this string token, HttpSessionState Session, HttpRequest request) {
        if(awaitingUsers.ContainsKey(token))
        {
            string user_id = awaitingUsers[token];
            Log.Info("domainLogin user_id=" + user_id);
            if (user_id != null)
            {
                List<Dictionary<string, string>> users = PostGreDataBaseWorker.Select(@"
                    SELECT user_id, user_login, user_first, user_mid, user_last, active, dep, employee_id, user_spec FROM users WHERE user_id = @user_id 
                ", new Dictionary<string, dynamic>() { { "@user_id", Int32.Parse(user_id) } });
                if (users.Count == 1)
                {
                    users[0]["token"] = token;
                    Session["user"] = users[0];
                    SessionList[Session.SessionID] = Session;
                    users[0]["SESSID"] = Session.SessionID;
                    return users[0];
                }
                else
                    return null;
            }
        }
        return null;
    }

    public static string domainToken(HttpRequest Request, HttpResponse Response, HttpSessionState Session) {
        //name=Копылов+Кирилл+Александрович&id=164830&company=ООО+ОБЪЕДИНЕННАЯ+СЕРВИСНАЯ+КОМПАНИЯ&extension=&department=ООО+"ОСК"|УПРАВЛЕНИЕ
        try
        {
            string user_id;
            var request_id = Request["id"];
            List<Dictionary<string, string>> users = PostGreDataBaseWorker.Select(@"
            SELECT user_id FROM users WHERE employee_id = @employee_id and active = True
        ", new Dictionary<string, dynamic>() { { "@employee_id", Int32.Parse(request_id) } });
            if (users.Count > 0)
            {
                user_id = users[0]["user_id"];
            }
            else
            {
                Response.StatusCode = 400; 
                return null;
            }

            string token = FastComands.getRandomString(128);
            awaitingUsers.Add(token, user_id);

            return token;
        }
        catch (Exception ex) 
        { 
            Console.Write(ex.Message); 
            return null; 
        }
    }
    public static Dictionary<string, HttpSessionState> SessionList = new Dictionary<string, HttpSessionState>(StringComparer.OrdinalIgnoreCase);
}


/*
10-26-43 @INFO: запрошено 	 get_token.aspx name=Копылов+Кирилл+Александрович&id=164830&company=ООО+ОБЪЕДИНЕННАЯ+СЕРВИСНАЯ+КОМПАНИЯ&extension=&department=ООО+"ОСК"|УПРАВЛЕНИЕ
10-26-43 @INFO: SQL SELECT : SELECT count(user_id) as count FROM users WHERE employee_id = @employee_id
10-26-43 @INFO: SQL SELECT SUCCESS
10-26-43 @INFO: SQL SELECT : SELECT count(user_id) as count FROM users WHERE employee_id = @employee_id
10-26-43 @INFO: SQL SELECT SUCCESS
10-26-43 @INFO: завершено 	 get_token.aspx

10-26-44 @INFO: запрошено 	 domain_login.aspx token=PwM)lzA19xRaEVaryUuR%23%24e(eNjrEJm16%24%24uUvTFQ*ju1kx3rGO%40qqFUIORNGQtwAQUIZmN30f0%24Ir*%40Xf)(%24sHMnYc5T5))BujiFeb4%23L%23BpJBXQXxhQv%40P88c1AHg%40
10-26-44 @INFO: SQL SELECT : 
            SELECT
                user_id,
                user_login,
                user_first,
                user_mid,
                user_last,
                active,
                dep
            FROM
                users
            WHERE
                employee_id  = @employee_id
                
10-26-44 @INFO: SQL SELECT SUCCESS
10-26-44 @INFO: SQL SELECT : 
            SELECT rights FROM roles, user_roles
            WHERE roles.role_id = user_roles.role_id and user_roles.user_id = 157
10-26-44 @INFO: SQL SELECT SUCCESS
10-26-44 @INFO: успешно 	 domain_login.aspx
10-26-48 @INFO: SQL SELECT : 
                                SELECT rights FROM roles, user_roles
                                WHERE roles.role_id = user_roles.role_id and user_roles.user_id = 157
10-26-48 @INFO: SQL SELECT SUCCESS
*/
