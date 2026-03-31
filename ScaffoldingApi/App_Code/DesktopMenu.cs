using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.SessionState;

/// <summary>
/// Summary description for MobileMenu
/// </summary>
public static class DesktopMenu
{
    public static string UlLiMenuDT(this HttpSessionState Session)
    {
        string menu = "<ul id='menu'>";
        Dictionary<string, string> userInfo = (Dictionary<string, string>)Session["user"];
        if (userInfo != null)
        {
            PostGreDataBaseWorker.ExecuteNonQuery("INSERT INTO Login_Users (user_id) VALUES ('" + userInfo["user_id"] + "')");
            var permissions = PostGreDataBaseWorker.Select(@"
SELECT DISTINCT
    folder_name
    ,node_name
	,node_link
FROM
    V_Perm_User
WHERE
	user_id = " + userInfo["user_id"] + @"
ORDER BY
    folder_name
    ,node_name
");
            Dictionary<string, List<int>> dzerevo = new Dictionary<string, List<int>>();
            for (int i = 0; i < permissions.Count; i++)
            {
                var permission = permissions[i];
                string fname = permission["folder_name"].ToString();
                if (!dzerevo.ContainsKey(fname))
                    dzerevo.Add(fname, new List<int>());
                dzerevo[fname].Add(i);
            }
            foreach (var node in dzerevo)
            {
                menu += "<li>" + node.Key + "<ul>";
                foreach (int node_i in node.Value)
                    menu += "<li><a class='mobilemenu' link='" + permissions[node_i]["node_link"] + "'>" + permissions[node_i]["node_name"] + "</a></li>";
                menu += "</ul></li>";
            }
            //menu += "<li><a onclick='Logout()'>Выход</a></li>";
        }
            menu += "</ul>";
        menu += @"
            <script>
                $('#menu').cookcodesmenu({";
        if (userInfo != null)
            menu += @"label: '" + userInfo["user_first"][0] + "." + userInfo["user_mid"][0] + ". " + userInfo["user_last"] + " (" + userInfo["user_login"] + ")" + @"',";
        else
        menu += @"label: 'Вход в чат',";
        menu += @"brand:'<img style=" + "\"height:51px\"" + " src=" + "\"Images/USC_LOGO.png\"" + @">'
                });
                $('.mobilemenu').click(function() {
                    //console.log($(this));
                    if ($(this).attr('link') == '') return;
                    GoToPage($(this).attr('link'));
                    return; $.ajax({
                        url: BaseURL + $(this).attr('link'),
                        async: false,
                        success: function(htmlCode) {
                            $('#mainPage').html(htmlCode);
                        }
                    })
                })


            function Logout() {
                $.ajax({
                    url: BaseURL + 'User/logout',
                    async: false,
                    timeout: 1500,
                    success: function() {
                        document.location.replace(BaseURL);
                    },
                });
            }
            </script>
";
        return menu;
    }
}