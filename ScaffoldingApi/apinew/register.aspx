<%@ Page Language="C#" AutoEventWireup="true" %>

<%    
    string[] numbers =  {
      "18777","147185","119143","110092","92920","164830", "105465", "137959", "71072", "111524", "6228", "138076", "109057", "21372", "123501", "105391", "3499", "9605", "30750", "10689", "30698", "108571", "22282", "22420", "25939", "30942", "11048", "145954", "104323", "111976", "146813", "9246", "11974", "11940", "9612", "108505", "105811", "24302", "105454", "132396", "109353", "17909", "12196", "22787", "110240", "14547", "18122", "107815", "22359", "113007", "6293", "19016", "23888", "11253", "144366", "55306", "69787", "116827", "11442", "22049", "51154", "9627", "20011", "99929", "135664", "108586", "19339", "110463", "106446", "147058", "22198", "110401", "30947", "144336", "108017", "120822", "147181", "144875", "50840", "121133", "145074", "10627", "147174", "144847", "146732", "16376", "115183", "64611", "16493", "60134", "124135", "48642", "144663", "144748", "144849", "48010", "141030", "144473", "48945", "50463", "145077", "119172", "21914", "129704", "21269", "4442", "148093", "110316", "113812", "21885", "113897", "140650", "64752", "147877", "147719", "152413", "81128", "23494", "128203", "102291", "21513", "112849", "145386", "47658", "20337", "18286",
    };



    Response.ContentType = "application/json";
    if (Request.Form["first_name"] == null || Request.Form["last_name"] == null || Request.Form["mid_name"] == null || Request.Form["number"] == null
     || Request.Form["user_login"] == null || Request.Form["password"] == null) { Response.StatusCode = 400; return; }
    
    if (!numbers.Contains(Request.Form["number"].Trim())) { Response.StatusCode = 400; return; }

    int checkLogin = Int32.Parse(PostGreDataBaseWorker.Select("SELECT count(*) FROM users where user_login = @user_login",
        new Dictionary<string, dynamic>() {
            { "@user_login", Request.Form["user_login"] }
        }
    )[0]["count"]);

    if (checkLogin > 0) { Response.StatusCode = 409; return; }

    int user_id = PostGreDataBaseWorker.ExecuteNonQuery(@"
        INSERT INTO users (user_login, user_first, user_last, user_mid, user_pass, user_key, unconfirmed)
        VALUES (@user_login, @user_first, @user_last, @user_mid, @user_pass, @user_key, 'True')
    ", true, new Dictionary<string, dynamic>() {
        { "@user_login" ,    Request.Form["user_login"] },
        { "@user_first" ,    Request.Form["first_name"] },
        { "@user_last"  ,    Request.Form["last_name"]  },
        { "@user_mid"   ,    Request.Form["mid_name"]   },
        { "@user_pass"  ,    Request.Form["password"].GetMd5Hash()   },
        { "@user_key"   ,    Request.Form["number"]     }
    });

    PostGreDataBaseWorker.ExecuteNonQuery(@"INSERT INTO user_roles (user_id, role_id) VALUES (@user_id, @role_id) ", true,
        new Dictionary<string, dynamic>() { { "@user_id", user_id }, { "@role_id", 5 } });

    var user = PostGreDataBaseWorker.Select("SELECT user_login FROM users WHERE user_id = " + user_id);

    var users = PostGreDataBaseWorker.Select("SELECT user_login FROM users");
    foreach (var user_el in users) {
        if (WebSocket.connectedClients.ContainsKey(user_el["user_login"])) {
            WebSocket.connectedClients[user_el["user_login"]].Send("new_user",
                FastComands.json_encode(user));
        }
    }

    Response.Write(user);
    return;

%>