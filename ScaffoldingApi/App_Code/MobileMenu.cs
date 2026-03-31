using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.SessionState;

/// <summary>
/// Summary description for MobileMenu
/// </summary>
public static class MobileMenu
{

    public static string UlLiMenu(this HttpSessionState Session)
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
	,folder_order
	,node_order
FROM
    V_Perm_User
WHERE
	user_id = " + userInfo["user_id"] + @"
ORDER BY folder_order, node_order;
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
            menu += "<span class='username'>" + userInfo["user_first"][0] + "." + userInfo["user_mid"][0] + ". " + userInfo["user_last"] + " (" + userInfo["user_login"] + ")</span>";
            foreach (var node in dzerevo)
            {
                menu += "<li><label>" + node.Key + "</label><ul>";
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
               
            string logo = @"<div class='logo'>
  <svg version='1.1' width='100%' height='100%' preserveAspectRatio='xMidYMid meet' viewBox='0 0 100 100'>
    <g transform='matrix(1 0 0 1 20 5)' stroke-width='3'>
      <path d='M 0 6 L 0 18 L 8.52513 26.5251M 14.5 29 C 14.5 30.933 12.933 32.5 11 32.5 C 9.067 32.5 7.5 30.933 7.5 29 C 7.5 27.067 9.067 25.5 11 25.5 C 12.933 25.5 14.5 27.067 14.5 29' transform='matrix(1 0 0 1 36 54)' fill='none'></path>
      <path d='M 0 7 L 0 29.5M 3.5 33 C 3.5 34.933 1.933 36.5 0 36.5 C -1.933 36.5 -3.5 34.933 -3.5 33 C -3.5 31.067 -1.933 29.5 0 29.5 C 1.933 29.5 3.5 31.067 3.5 33' transform='matrix(1 0 0 1 31 54)' fill='none'></path>
      <path d='M 0 8 L 0 18 L 12.7228 22.7711M 19.5 24 C 19.5 25.933 17.933 27.5 16 27.5 C 14.067 27.5 12.5 25.933 12.5 24 C 12.5 22.067 14.067 20.5 16 20.5 C 17.933 20.5 19.5 22.067 19.5 24' transform='matrix(1 0 0 1 41 49)' fill='none'></path>
      <path d='M 0 6 L 0 18 L -8.63496 27.42M -7.5 30 C -7.5 31.933 -9.067 33.5 -11 33.5 C -12.933 33.5 -14.5 31.933 -14.5 30 C -14.5 28.067 -12.933 26.5 -11 26.5 C -9.067 26.5 -7.5 28.067 -7.5 30' transform='matrix(1 0 0 1 26 54)' fill='none'></path>
      <path d='M 0 3 L 0 13 L -13.7636 18.6674M -13.5 20 C -13.5 21.933 -15.067 23.5 -17 23.5 C -18.933 23.5 -20.5 21.933 -20.5 20 C -20.5 18.067 -18.933 16.5 -17 16.5 C -15.067 16.5 -13.5 18.067 -13.5 20' transform='matrix(1 0 0 1 21 54)' fill='none'></path>
      <path d='M 0 14 L 0 22 L 13.5 22M 20.5 22 C 20.5 23.933 18.933 25.5 17 25.5 C 15.067 25.5 13.5 23.933 13.5 22 C 13.5 20.067 15.067 18.5 17 18.5 C 18.933 18.5 20.5 20.067 20.5 22' transform='matrix(1 0 0 1 46 39)' fill='none'></path>
      <path d='M 0 10 L 0 17 L -12.5 17M -12.5 17 C -12.5 18.933 -14.067 20.5 -16 20.5 C -17.933 20.5 -19.5 18.933 -19.5 17 C -19.5 15.067 -17.933 13.5 -16 13.5 C -14.067 13.5 -12.5 15.067 -12.5 17' transform='matrix(1 0 0 1 16 44)' fill='none'></path>
      <path d='M 6.44365 52.0668 C 2.46243 46.5473 0 38.9223 0 30.5 C 0 13.6553 9.84974 0 22 0 C 34.1503 0 44 13.6553 44 30.5 C 44 38.9223 41.5376 46.5473 37.5563 52.0668 L 6.44365 52.0668' transform='matrix(1 0 0 1 9 0)'></path>
      <path d='M 28 13 C 28 20.1797 21.732 26 14 26 C 6.26801 26 0 20.1797 0 13 C 0 5.8203 6.26801 0 14 0 C 21.732 0 28 5.8203 28 13' fill='rgb(255,255,255)' transform='matrix(1 0 0 1 31 24)'></path>
      <path d='M 7 3.5 C 7 5.433 5.433 7 3.5 7 C 1.567 7 0 5.433 0 3.5 C 0 1.567 1.567 0 3.5 0 C 5.433 0 7 1.567 7 3.5' transform='matrix(1 0 0 1 36 38)' fill='none'></path>
      <path d='M 27 13 C 27 20.1797 20.9558 26 13.5 26 C 6.04416 26 0 20.1797 0 13 C 0 5.8203 6.04416 0 13.5 0 C 20.9558 0 27 5.8203 27 13' fill='rgb(255,255,255)' transform='matrix(1 0 0 1 4 24)'></path>
      <path d='M 7 3.5 C 7 5.433 5.433 7 3.5 7 C 1.567 7 0 5.433 0 3.5 C 0 1.567 1.567 0 3.5 0 C 5.433 0 7 1.567 7 3.5' transform='matrix(1 0 0 1 19 38)' fill='none'></path>
    </g>
  </svg>
</div>";
            menu += @"brand: atob('" + FastComands.base64_encode(logo) + @"')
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