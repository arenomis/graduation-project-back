<%@ Page Language="C#" AutoEventWireup="true" %>

<% System.Diagnostics.Debugger.Break();
try{
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";

    if (Request.Form["sc_id"] == null || Request.Form["new_step"] == null || Request.Form["case_data"] == null) { Response.StatusCode = 400; return; }
    if (!Rights.canAddStep(Request.Form["new_step"], Int32.Parse(Request.Form["sc_id"]), Int32.Parse(userInfo["user_id"]))) { Response.StatusCode = 403; return; }

    int dc_id = PostGreDataBaseWorker.ExecuteNonQuery(@" 
        INSERT INTO 
            document_cases (sc_id, dc_content, step, user_id)
            VALUES (@sc_id, @case_data::json, @new_step, @user_id)"
    , true, new Dictionary<string, dynamic>() {
        { "@sc_id", Int32.Parse(Request.Form["sc_id"])  },
        { "@case_data", Request.Form["case_data"]  },
        { "@new_step", Request.Form["new_step"]  },
        { "@user_id", Int32.Parse(userInfo["user_id"])  }
    });

    PostGreDataBaseWorker.ExecuteNonQuery(@"
        UPDATE sc SET current_step = @new_step WHERE sc_id = @sc_id"
        , false, new Dictionary<string, dynamic>() {
        { "@sc_id", Int32.Parse(Request.Form["sc_id"])  },
        { "@new_step", Request.Form["new_step"]  }
    });

    var dc = PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE dc_id = " + dc_id)[0];
    var scenario_name = PostGreDataBaseWorker.Select("SELECT scenario_name FROM sc WHERE sc_id = " + Int32.Parse(Request.Form["sc_id"]))[0]["scenario_name"];
    dc["scenario_name"] = scenario_name;

    var users = PostGreDataBaseWorker.Select(@"SELECT user_login FROM users");
    foreach (var user_el in users) {
        if (WebSocket.connectedClients.ContainsKey(user_el["user_login"])) {
            WebSocket.connectedClients[user_el["user_login"]].Send("added_case",
               FastComands.json_encode(dc));
        }
    }

    Response.Write(dc);

    try {
        if (scenario_name == "full") {
			 if (Request.Form["new_step"] == "cancel_admin2") {
                 


                dynamic mount_response_json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(Request.Form["case_data"]);
                int keyre = PostGreDataBaseWorker.ExecuteNonQuery(@" INSERT INTO list_reasons (reason, author, sc_id)
                                                        VALUES (@reason, @author, @sc_id)"
                                                        , true, new Dictionary<string, dynamic>() {
                                                        { "@reason", mount_response_json["request_reason"].Value  },
                                                        { "@author", userInfo["user_last"] + " " + userInfo["user_first"][0] + "." + userInfo["user_mid"][0] + "."  },
                                                        { "@sc_id", Int32.Parse(Request.Form["sc_id"] )  }
                                                        });
                
                string subject = "";
                string body = "";
                subject += Request.Form["sc_id"]+":Заявка на согласование монтажа неинвентарных лесов ";
                
                
                try { body += "\r\nот : " + userInfo["user_last"] + " " + userInfo["user_first"][0] + "." + userInfo["user_mid"][0] + "."; } catch { }
                body+="\r\nПричина: "+mount_response_json["request_reason"].Value;
                //request_reason
                 
                PostGreDataBaseWorker.ExecuteNonQuery(@"DELETE FROM document_cases WHERE sc_id = @sc_id AND step=@step AND dc_id<>@dc_id"
                                                        , false, new Dictionary<string, dynamic>() {
                                                        { "@sc_id", Int32.Parse(Request.Form["sc_id"] )  },
                                                        { "@step", "cancel_admin2"  },
                                                        { "@dc_id", dc_id }
                     });
                dynamic json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE step = 'mount_request' AND sc_id = @sc_id::int", new Dictionary<string, dynamic>() { { "@sc_id", Request.Form["sc_id"] } })[0]["dc_content"]);
                string text = ""; 
				string textsms = "";
                try { text += "\r\n" + (json["priority"].Value == "1" ? "" : json["priority"].Value == "2" ? "⚡Срочная" : "⚡⚠️Аварийная"); } catch { }
                try { text += "\r\nЗаявка №"+Request.Form["sc_id"]; } catch { }
                try { text += "\r\nЗаказчик: " + Scenario.json["customers"][json["customer"].Value]["name"].Value; } catch { }
                try { text += "\r\nЦех: " + Scenario.json["customers"][json["shop"].Value]["name"].Value; } catch { }
                try { text += "\r\nТреб.дата: " + json["request_date"].Value; } catch { }
                try { text += "\r\nТип: " + Scenario.json.scenarios.full.steps.mount_request.fields.type.options[json["type"].Value].label.Value; } catch { }
                try { text += "\r\nПлощадь: " + json["square"].Value + " м²"; } catch { }
                try { text += "\r\nКонтакт: " + json["contacts"].Value; } catch { }
                body += text;
                body += "\r\n\r\n Ссылка на ЖЦЛ: http://10.9.54.49:9080/login" ;
                subject+= " ("+json["name"].Value+")";
				textsms += "\r\nЗаявка №"+Request.Form["sc_id"] +" "+json["name"];
                string BasePath = AppDomain.CurrentDomain.BaseDirectory;
                string JSONconfigString =System.IO.File.ReadAllText(BasePath + "config.json");
                Dictionary<string, string> config = FastComands.json_decode<Dictionary<string, string>>(JSONconfigString);
                var dateString = config["autoVerificationBegin"] ;
                var dateString2 = config["autoVerificationEnd"] ;
                DateTime dateBegin = DateTime.Parse(dateString, System.Globalization.CultureInfo.InvariantCulture);
                DateTime dateEnd = DateTime.Parse(dateString2, System.Globalization.CultureInfo.InvariantCulture);
                
                if (config["autoVerification"] == "true" && (DateTime.Now>dateBegin) && (DateTime.Now<dateEnd))
                 {
					var textM  = new
                    {
                        request_reason = config["autoVerificationText"]
                    };
					try{
							int dc_id2 = PostGreDataBaseWorker.ExecuteNonQuery(@" 
                                                          INSERT INTO 
                                                          document_cases (sc_id, dc_content, step, user_id)
                                                          VALUES (@sc_id, @case_data::jsonb, @new_step, @user_id::int)"
                                                             , true, new Dictionary<string, dynamic>() {
                                                          { "@sc_id", Int32.Parse(Request.Form["sc_id"])   },
                                                          { "@case_data",  Newtonsoft.Json.JsonConvert.SerializeObject(textM)},
                                                          { "@new_step", "cancel_admin3" },
                                                          { "@user_id", config["autoVerificationID"]  }
                                                      });

							PostGreDataBaseWorker.ExecuteNonQuery(@"
                                                         UPDATE sc SET current_step = @new_step WHERE sc_id = @sc_id"
                                                            , false, new Dictionary<string, dynamic>() {
                                                         { "@sc_id", Int32.Parse(Request.Form["sc_id"])  },
                                                         { "@new_step", "cancel_admin3"  }
                                         });
						
										 
						var dca = PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE dc_id = " + dc_id2)[0];
						var scenario_name1 = PostGreDataBaseWorker.Select("SELECT scenario_name FROM sc WHERE sc_id = " + Int32.Parse(Request.Form["sc_id"]))[0]["scenario_name"];
						dca["scenario_name"] = scenario_name1;
                        foreach (var user_el in users)
                        {
                            if (WebSocket.connectedClients.ContainsKey(user_el["user_login"]))
                            {
                                WebSocket.connectedClients[user_el["user_login"]].Send("added_case",
                                   FastComands.json_encode(dca));
                            }
                        }
					
						} catch (Exception e) {
								System.IO.File.WriteAllText("E:\\ScafErrors\\Error" + Request.Form["sc_id"] + ".txt", e.Message);
								throw e;
						}		 
                 }
                 else
                  {
               		Config.client.SendMessage(subject,body); 
					//SMS.Send("9128057737", textsms); Залавин 20.10.2025 По заявке NaumenHelpDesk
					SMS.Send("9048197787", textsms);
                //SMS.Send("9514786846", textsms);
					SMS.Send("9048145815", textsms);
					SMS.Send("9226983225", textsms);
                  }
                
            }

            if (Request.Form["new_step"] == "cancel_admin4") {
                PostGreDataBaseWorker.ExecuteNonQuery(@"DELETE FROM document_cases WHERE sc_id = @sc_id AND step=@step AND dc_id<>@dc_id"
                                                      , false, new Dictionary<string, dynamic>() {
                                                      { "@sc_id", Int32.Parse(Request.Form["sc_id"] )  },
                                                      { "@step", "cancel_admin4"  },
                                                      { "@dc_id", dc_id }
                                                      });
            }
		
            if (Request.Form["new_step"] == "mount_request") {
                dynamic json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(Request.Form["case_data"]);
                string text = "";
                try { text += "\n\r" + (json["priority"].Value == "1" ? "" : json["priority"].Value == "2" ? "⚡Срочная" : "⚡⚠️Аварийная"); } catch { }
                try { text += "\n\rМонтаж."; } catch { }
                try { text += "\n\rЗаявка №"+Request.Form["sc_id"]+" от: " + userInfo["user_last"] + " " + userInfo["user_first"][0] + "." + userInfo["user_mid"][0] + "."; } catch { }
                try { text += "\n\rЗаказчик: " + Scenario.json["customers"][json["customer"].Value]["name"].Value; } catch { }
                try { text += "\n\rЦех: " + Scenario.json["customers"][json["shop"].Value]["name"].Value; } catch { }
                try { text += "\n\rТреб.дата: " + json["request_date"].Value; } catch { }
                try { text += "\n\rТип: " + Scenario.json.scenarios.full.steps.mount_request.fields.type.options[json["type"].Value].label.Value; } catch { }
                try { text += "\n\rПлощадь: " + json["square"].Value + " м²"; } catch { }
                try { text += "\n\rКонтакт: " + json["contacts"].Value; } catch { }
				  string tel_nachalnik = "9823015121";
				   string tel = "";
                int id_dep =  Int32.Parse(json["dep"].Value);
                switch (id_dep)
                {
                    case 1: tel = "9823015121"; break;
                    case 2: tel = "9642470943"; break;
					case 3: tel = "9048101730"; break;

                    default:
                        break;
                }
                SMS.Send(tel, text);
                //SMS.Send(tel_nachalnik, text);
            }
            if (Request.Form["new_step"] == "mount_response") {
                dynamic mount_request_json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE step = 'mount_request' AND sc_id = @sc_id", new Dictionary<string, dynamic>() { { "@sc_id", Int32.Parse(Request.Form["sc_id"]) } })[0]["dc_content"]);
                dynamic mount_response_json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(Request.Form["case_data"]);
                string text = "";
                try { text += "\n\r" + mount_request_json["priority"].Value == "1" ? "" : mount_request_json["priority"].Value == "2" ? "⚡Срочная" : "⚡⚠️Аварийная"; } catch { }
                try { text += "\n\rМонтаж."; } catch { }
                try { text += "\n\rЗаявка №"+Request.Form["sc_id"]+" от: " + userInfo["user_last"] + " " + userInfo["user_first"][0] + "." + userInfo["user_mid"][0] + "."; } catch { }
                try { text += "\n\rЗаказчик: " + Scenario.json["customers"][mount_request_json["customer"].Value]["name"].Value; } catch { }
                try { text += "\n\rЦех: " + Scenario.json["customers"][mount_request_json["shop"].Value]["name"].Value; } catch { }
                try { text += "\n\rПлан.дата: " + mount_response_json["planned_date"].Value; } catch { }
                try { text += "\n\rТип: " + Scenario.json.scenarios.full.steps.mount_response.fields.type.options[mount_response_json["type"].Value].label.Value; } catch { }
                try { text += "\n\rПлощадь: " + mount_request_json["square"].Value + " м²"; } catch { }
                try { text += "\n\rКонтакт: " + mount_request_json["contacts"].Value; } catch { }

                int master_id = Int32.Parse(mount_response_json["master"].Value);
                string tel = "";
                switch (master_id) {
                    case 1: tel = "9823015121"; break;
					case 2: tel = "9191202703"; break;
					case 3: tel = "9823378505"; break;
					case 4: tel = "9068713202"; break;
					case 5: tel = "9292363363"; break;
					case 6: tel = "9085896541"; break;
					case 7: tel = "9068726718"; break;
					case 8: tel = "9000967789"; break; 
					case 9: tel = ""; break;
					case 10: tel = ""; break;
					case 11: tel = "9507368596"; break;
					case 12: tel = "9048042111"; break;
					case 13: tel = "9514823005"; break;
					case 14: tel = "9642461546"; break;
					case 15: tel = "9068994477"; break;
					case 16: tel = "9068980808"; break;
					case 17: tel = "9507318985"; break;
					case 18: tel = "9511105604"; break; 
					case 19: tel = "9193308128"; break;
					case 20: tel = "9080656973"; break;
					case 21: tel = "9678670123"; break;
                    default:
                        break;
                }

              // tel = "9128047445";
                SMS.Send(tel, text);
            }
            if (Request.Form["new_step"] == "dismant_request") {
                dynamic mount_request_json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE step = 'mount_request' AND sc_id = @sc_id", new Dictionary<string, dynamic>() { { "@sc_id", Int32.Parse(Request.Form["sc_id"]) } })[0]["dc_content"]);
                dynamic mount_response_json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE step = 'mount_response' AND sc_id = @sc_id", new Dictionary<string, dynamic>() { { "@sc_id", Int32.Parse(Request.Form["sc_id"]) } })[0]["dc_content"]);
                dynamic dismant_request_json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(Request.Form["case_data"]);
                string text = "";
                try { text += "\n\r" + mount_request_json["priority"].Value == "1" ? "" : mount_request_json["priority"].Value == "2" ? "⚡Срочная" : "⚡⚠️Аварийная"; } catch { }
                try { text += "\n\rДемонтаж."; } catch { }
                try { text += "\n\rЗаявка №"+Request.Form["sc_id"]+" от: " + userInfo["user_last"] + " " + userInfo["user_first"][0] + "." + userInfo["user_mid"][0] + "."; } catch { }
                try { text += "\n\rЗаказчик: " + Scenario.json["customers"][mount_request_json["customer"].Value]["name"].Value; } catch { }
                try { text += "\n\rЦех: " + Scenario.json["customers"][mount_request_json["shop"].Value]["name"].Value; } catch { }
                try { text += "\n\rТреб.дата: " + dismant_request_json["request_dismantling_date"].Value; } catch { }
                try { text += "\n\rТип: " + Scenario.json.scenarios.full.steps.mount_response.fields.type.options[mount_response_json["type"].Value].label.Value; } catch { }
                try { text += "\n\rПлощадь: " + mount_request_json["square"].Value + " м²"; } catch { }
                try { text += "\n\rКонтакт: " + mount_request_json["contacts"].Value; } catch { }

                //string tel = "9128047445";
                  string tel = "";
                int id_dep =  Int32.Parse(mount_request_json["dep"].Value);
                switch (id_dep)
                {//9000909916
                    case 1: tel = "9823015121"; break;
                    case 2: tel = "9642470943"; break;
					case 3: tel = "9048101730"; break;

                    default:
                        break;
                }
                SMS.Send(tel, text);
            }
            if (Request.Form["new_step"] == "dismant_response") {
                dynamic mount_request_json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE step = 'mount_request' AND sc_id = @sc_id", new Dictionary<string, dynamic>() { { "@sc_id", Int32.Parse(Request.Form["sc_id"]) } })[0]["dc_content"]);
                dynamic mount_response_json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(PostGreDataBaseWorker.Select("SELECT * FROM document_cases WHERE step = 'mount_response' AND sc_id = @sc_id", new Dictionary<string, dynamic>() { { "@sc_id", Int32.Parse(Request.Form["sc_id"]) } })[0]["dc_content"]);
                dynamic dismant_response_json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(Request.Form["case_data"]);
                string text = "";
                try { text += "\n\r" + (mount_request_json["priority"].Value == "1" ? "" : mount_request_json["priority"].Value == "2" ? "⚡Срочная" : "⚡⚠️Аварийная"); } catch { }
                try { text += "\n\rДемонтаж."; } catch { }
                try { text += "\n\rЗаявка №"+Request.Form["sc_id"]+" от: " + userInfo["user_last"] + " " + userInfo["user_first"][0] + "." + userInfo["user_mid"][0] + "."; } catch { }
                try { text += "\n\rЗаказчик: " + Scenario.json["customers"][mount_request_json["customer"].Value]["name"].Value; } catch { }
                try { text += "\n\rЦех: " + Scenario.json["customers"][mount_request_json["shop"].Value]["name"].Value; } catch { }
                try { text += "\n\rПлан.дата: " + dismant_response_json["planned_dismantling_date"].Value; } catch { }
                try { text += "\n\rТип: " + Scenario.json.scenarios.full.steps.mount_response.fields.type.options[mount_response_json["type"].Value].label.Value; } catch { }
                try { text += "\n\rПлощадь: " + mount_request_json["square"].Value + " м²"; } catch { }
                try { text += "\n\rКонтакт: " + mount_request_json["contacts"].Value; } catch { }

                int master_id = Int32.Parse(dismant_response_json["master"].Value);
                string tel = "";
                switch (master_id) {
                    case 1: tel = "9823015121"; break;
					case 2: tel = "9191202703"; break;
					case 3: tel = "9823378505"; break;
					case 4: tel = "9068713202"; break;
					case 5: tel = "9292363363"; break;
					case 6: tel = "9085896541"; break;
					case 7: tel = "9068726718"; break;
					case 8: tel = "9000967789"; break; 
					case 9: tel = ""; break;
					case 10: tel = ""; break;
					case 11: tel = "9507368596"; break;
					case 12: tel = "9048042111"; break;
					case 13: tel = "9514823005"; break;
					case 14: tel = "9642461546"; break;
					case 15: tel = "9068994477"; break;
					case 16: tel = "9068980808"; break;
					case 17: tel = "9507318985"; break;
					case 18: tel = "9511105604"; break; 
					case 19: tel = "9193308128"; break;
					case 20: tel = "9080656973"; break;
					case 21: tel = "9678670123"; break;
                    default:
                        break;
                }
                //убрать
               // tel = "9128047445";
                SMS.Send(tel, text);
            }
        }
    } catch {

    }


    /*
"masters": {
    "1": "Аманжулов Н.А.",
    "2": "Наумов С.А.",
    "3": "Шиллер С.Р.",
    "4": "Миндияров Н.А.",
    "5": "Ершов Е.Ю.",
    "6": "Сальников  Е. Н."
  }
 89823015121
 89191202703  
 89823378505
 89068713202
 89292363363
 89085896541
 9068726718;
 9000967789;






     */
    return;
	
	} catch (Exception e) {
		System.IO.File.WriteAllText("E:\\ScafErrors\\Error" + Request.Form["sc_id"] + ".txt", e.Message);
		throw e;
	}

%>