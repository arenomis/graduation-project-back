using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.SessionState;

/// <summary>
/// Summary description for MobileMenu
/// </summary>
/// 
public enum UserRole
{
    Viewing = 1, // Просмотр
    Declarant = 5, // Заявитель
    Executor = 8, // Исполнитель
    Executor_CREO = 9, // Исполнитель ЦРЭО
    Executor_KRMC = 10, // Исполнитель КРМЦ
    Auditor = 11, // Аудитор
    Full_control = 101 // Полный контроль
}
public enum Department
{
    Any = 0, 
    RSC = 1, // РСЦ
    CREO = 2, // ЦРЭО
    KRMC = 3, // КРМЦ-2
}

public static class UserClass
{

    public class UserStruct
    {
        public string user_id;
        public string user_login;
        public string user_first;
        public string user_last;
        public string user_mid;
        public string user_phone;
        public string user_workplace;
        public string user_spec;
        public string user_pass;
        public string user_image_file_id;

        public Dictionary<string, UserStruct> ContactList = new Dictionary<string, UserStruct>();
        public static Dictionary<string, UserStruct> ChatList = new Dictionary<string, UserStruct>();
        static UserStruct()
        {
            var userLogins = PostGreDataBaseWorker.Select(@"
                SELECT
	                  user_login
	                , user_id
	                , user_first
	                , user_mid
	                , user_last
	                , user_image_file_id
                FROM
                    Users");
            Dictionary<string, object> resp = new Dictionary<string, object>();

        }
    }
    public static int Insert(this UserStruct newUser, int? creator = null)
    {
        int user_id = PostGreDataBaseWorker.ExecuteNonQuery(@"
            INSERT INTO USERS (
                user_login,
                user_first,
                user_mid,
                user_last,
                user_pass,
                user_phone
            )
            VALUES (
                '" + newUser.user_login + @"',
                '" + newUser.user_first + @"',
                '" + newUser.user_mid + @"',
                '" + newUser.user_last + @"',
                '" + newUser.user_pass.GetMd5Hash() + @"',
                '" + newUser.user_phone + @"'
            )", true);
        PostGreDataBaseWorker.ExecuteNonQuery(@"
            INSERT INTO role_users (
                user_id,
                role_id
            )
            VALUES (
                " + user_id + @",
                2
            )");
        return user_id;
    }
    public static int Update(int user_id, Dictionary<string, string> updUserStruct)
    {
        string setSet = "";
        foreach (var pair in updUserStruct)
            setSet += ","+pair.Key + "='" + pair.Value + "'";
        if (setSet.Length > 0)
            setSet = setSet.Remove(0, 1);
        PostGreDataBaseWorker.ExecuteNonQuery(@"
            UPDATE
                users
            SET
                "+ setSet + @"
            WHERE
                user_id = " + user_id);

        return user_id;
    }
}
