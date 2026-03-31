using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.Mail;
using System.Collections.ObjectModel;
using System.Security;
using Newtonsoft.Json;

/// <summary>
/// Summary description for Configuration
/// </summary>
/// 
class dc
{
    public string request_reason;
    
    public dc(string Request_reason)
    {
        request_reason = Request_reason;
        
    }
}
public static class Config {
    public static string ConnectionString;
    public static string PGSQLConnectionString;
    public static string FileStorage;
    public static string AdminPass;
    public static string BasePath;
    public static string domain_auth_url;
    public static int WebSocketPort;
    public static int WebSocketSSLPort;

   

    public static string userName;
    public static string password;
    public static string domain;
    public static string url;
    public static string mail;
    public static string nameFolderJCL;
	public static string nameFolderError;
    public static string[] email;
    public static string[] keyTrue;
    public static string[] keyTFalse;
    public static ExchangeClient client;

    public static void Configurate() {
        BasePath = AppDomain.CurrentDomain.BaseDirectory;
        string JSONconfigString = File.ReadAllText(BasePath + "config.json");
        Dictionary<string, string> config = FastComands.json_decode<Dictionary<string, string>>(JSONconfigString);
        ConnectionString = config["conStr"];
        PGSQLConnectionString = "Host=" + config["db_host"] + ";Username=" + config["db_user"] + ";Password=" + config["db_pass"] + ";Database=" + config["db_name"] + ";Port=" + config["db_port"];
        FileStorage = config["fileStorage"];
        AdminPass = config["admin_pass"];

        userName = config["userName"];
        password = config["password"];
        domain = config["domain"];

        WebSocketPort = Convert.ToInt32(config["wsPort"]);
        WebSocketSSLPort = Convert.ToInt32(config["wssPort"]);
        configExchange clientConfig = new configExchange();

        clientConfig.userName = config["userName"];
        clientConfig.password = config["password"];
        clientConfig.domain = config["domain"];
        clientConfig.url = config["url"];
        clientConfig.mail = config["mail"];
        clientConfig.nameFolderJCL = config["nameFolderJCL"];
		clientConfig.nameFolderError = config["nameFolderError"];
        clientConfig.email = config["email"].Split(new char[] { ' ', ',' }, System.StringSplitOptions.RemoveEmptyEntries); 
        clientConfig.keyemail = config["keyemail"].Split(new char[] { ' ', ',' }, System.StringSplitOptions.RemoveEmptyEntries);
        clientConfig.keyTrue = config["keyTrue"].Split(new char[] { ' ', ',' }, System.StringSplitOptions.RemoveEmptyEntries);
        clientConfig.keyTFalse = config["keyFalse"].Split(new char[] { ' ', ',' }, System.StringSplitOptions.RemoveEmptyEntries);

        client = new ExchangeClient(clientConfig);
        client.MessageRecieved += ClientMessage;
        client.SartupExchangeClient();
        Directory.CreateDirectory(FileStorage);
    }

    private static void ClientMessage(object sender, string m)
    {
       
        string[] request= m.Split(':');

        if (request[0] != "error")
        {
            var current_step = PostGreDataBaseWorker.Select("SELECT current_step FROM sc WHERE sc_id = " + Int32.Parse(request[0]));

            if (current_step.Count!= 0)
            {
                var currentStep = current_step[0]["current_step"];

               
                 if (request.Length > 2 && request[2] == "true" && currentStep == "cancel_admin2")
                 {
                    
                    dc weatherForecast = new dc(request[3]);
                    string jsonString= JsonConvert.SerializeObject(weatherForecast); 
                     int dc_id = PostGreDataBaseWorker.ExecuteNonQuery(@" 
                                                          INSERT INTO 
                                                          document_cases (sc_id, dc_content, step, user_id)
                                                          VALUES (@sc_id, @case_data::jsonb, @new_step, @user_id::int)"
                                                          , true, new Dictionary<string, dynamic>() {
                                                          { "@sc_id", Int32.Parse(request[0])  },
                                                          { "@case_data",  jsonString },
                                                          { "@new_step", "cancel_admin3" },
                                                          { "@user_id", request[1]  }
                                                            });

                     PostGreDataBaseWorker.ExecuteNonQuery(@"
                                                         UPDATE sc SET current_step = @new_step WHERE sc_id = @sc_id"
                                                         , false, new Dictionary<string, dynamic>() {
                                                         { "@sc_id", Int32.Parse(request[0])  },
                                                          { "@new_step", "cancel_admin3"  }
                                                         });
                  }

                 if (request.Length > 2 && request[2] == "false" && currentStep == "cancel_admin2")
                 {
                    dc weatherForecast = new dc(request[3]);
                    string jsonString = JsonConvert.SerializeObject(weatherForecast);
                    int dc_id = PostGreDataBaseWorker.ExecuteNonQuery(@" 
                                                       INSERT INTO 
                                                       document_cases (sc_id, dc_content, step, user_id)
                                                       VALUES (@sc_id, @case_data::jsonb, @new_step, @user_id::int)"
                                                        , true, new Dictionary<string, dynamic>() {
                                                        { "@sc_id", Int32.Parse(request[0])  },
                                                        { "@case_data",  jsonString },
                                                        { "@new_step", "cancel_admin4"  },
                                                        { "@user_id", request[1]   }
                      });

                    PostGreDataBaseWorker.ExecuteNonQuery(@"
                                                            DELETE FROM document_cases WHERE sc_id = @sc_id AND step=@step AND dc_id<>@dc_id"
                                                               , false, new Dictionary<string, dynamic>() {
                                                           { "@sc_id", Int32.Parse(request[0] )  },
                                                           { "@step", "cancel_admin4"  },
                                                           { "@dc_id", dc_id }
                                                                     });
                    PostGreDataBaseWorker.ExecuteNonQuery(@"
                                                     UPDATE sc SET current_step = @new_step WHERE sc_id = @sc_id"
                                                     , false, new Dictionary<string, dynamic>() {
                                                    { "@sc_id", Int32.Parse(request[0])  },
                                                    { "@new_step", "cancel_admin4"  }
                        });

                 }


               

            }
        }
		
    }

    
    
    
 }
