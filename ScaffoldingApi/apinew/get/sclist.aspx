<%@ Import Namespace="System.Reflection" %>
<%@ Import Namespace="Newtonsoft.Json.Linq" %>

<%@ Page Language="C#" AutoEventWireup="true" %>

<%
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response); 
    if (userInfo == null) return;
    Response.ContentType = "application/json";
    
    string filter = "";
    if (Request.Form["steps"] != null) {
        var filtersObj = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(Request.Form["steps"]);
        List<string> steps = new List<string>();

        foreach (var stepObj in filtersObj) {
            string step_key = stepObj.Name;

            var step_token = stepObj.Value as Newtonsoft.Json.Linq.JObject;
            if (step_token == null) continue;

            var showToken = step_token["show"];
            bool show = false;
            if (showToken != null && showToken.Type == Newtonsoft.Json.Linq.JTokenType.Boolean)
                show = (bool)showToken;
            else if (showToken != null && showToken.Type == Newtonsoft.Json.Linq.JTokenType.String)
                show = showToken.ToString().ToLower() == "true";

            if (show) steps.Add("'" + step_key + "'");

            foreach (Newtonsoft.Json.Linq.JProperty fieldObj in step_token.Properties()) {
                string field_key = fieldObj.Name;
                Newtonsoft.Json.Linq.JToken field_value = fieldObj.Value;
                if (field_key != "show") {

                    string type = null;
                    try
                    {
                        var stepsConfig = Scenario.json.scenarios.full.steps as Newtonsoft.Json.Linq.JObject;
                        if (stepsConfig != null && stepsConfig[step_key] != null)
                        {
                            var stepConfig = stepsConfig[step_key] as Newtonsoft.Json.Linq.JObject;
                            var fieldsConfig = stepConfig?["fields"] as Newtonsoft.Json.Linq.JObject;
                            var fieldConfig = fieldsConfig?[field_key] as Newtonsoft.Json.Linq.JObject;
                            var filterToken = fieldConfig?["filter"];
                            if (filterToken != null)
                                type = filterToken.ToString();
                        }
                    }
                    catch { type = null; }

                    if (String.IsNullOrEmpty(type)) continue;

                    switch (type) {
                        case "options":
                            {
                                string inClause = null;

                                if (field_value != null && field_value.Type != Newtonsoft.Json.Linq.JTokenType.Null)
                                {
                                    if (field_value.Type == Newtonsoft.Json.Linq.JTokenType.Array)
                                    {
                                        List<string> optionValues = new List<string>();
                                        foreach (var v in (Newtonsoft.Json.Linq.JArray)field_value)
                                        {
                                            var val = v.ToString();
                                            if (!string.IsNullOrEmpty(val))
                                                optionValues.Add("'" + val.Replace("'", "''") + "'");
                                        }
                                        if (optionValues.Count > 0)
                                            inClause = String.Join(",", optionValues);
                                    }
                                    else
                                    {
                                        var raw = field_value.ToString();
                                        if (!string.IsNullOrEmpty(raw))
                                        {
                                            if (raw.Contains("'")) inClause = raw;
                                            else inClause = "'" + raw.Replace("'", "''") + "'";
                                        }
                                    }
                                }

                                if (!string.IsNullOrEmpty(inClause))
                                {
                                    filter += " AND jsonb_extract_path_text(("
                                        + "select dc_content from document_cases as dc "
                                        + "where dc.sc_id = vs.sc_id and ((step = 'mounted' and scenario_name = 'main') or (step = '" + step_key + "' and scenario_name = 'full')) "
                                        + "order by dc_id desc limit 1"
                                        + "), '" + field_key + "') in (" + inClause + ")";
                                }
                            }
                            break;
                        case "date/from_to": {
                                var dateExtract = "jsonb_extract_path_text((select dc_content from document_cases as dc where dc.sc_id = vs.sc_id and ((step = '" + step_key + "') or (step = '" + step_key + "i') or (step = '" + step_key + "n')) order by dc_id desc limit 1), '" + field_key + "')";

                                if (field_value == null || field_value.Type != Newtonsoft.Json.Linq.JTokenType.Object) break;
                                Newtonsoft.Json.Linq.JObject date = (Newtonsoft.Json.Linq.JObject)field_value;
                                filter += " AND " + dateExtract + " != '' "; 
                                if (date["from"] != null && date["to"] != null) {
                                    //filter += " AND sc_building_date BETWEEN '" + date["from"] + "' AND  '" + date["to"] + "'";
                                    filter += " AND " + dateExtract + "::date BETWEEN '" + date["from"]  + "'::date AND  '" + date["to"] + "'::date";
                                }else
                                if (date["from"] != null && date["to"] == null) {
                                    //filter += " AND sc_building_date >= '" + date["from"] + "'";
                                            
                                    filter += " AND " + dateExtract + "::date >= '" + date["from"] + "'::date";
                                }else
                                if (date["from"] == null && date["to"] != null) {
                                    //filter += " AND sc_building_date <= '" + date["to"] + "'";
                                    filter += " AND " + dateExtract + "::date <= '" + date["to"] + "'::date";
                                }
                                break;
                            }
                        default:
                            break;
                    }
                }
           }
        }
        
        if (steps.Count() > 0) {
            filter += " AND current_step in (" + String.Join(",", steps) + ")";
        }
    }

    if (Request.Form["users"] != null) {
        filter += " AND user_id in (" + Request.Form["users"] + ")";
    }
    if (Request.Form["deps"] != null) {
        filter += " AND dep  in (" + Request.Form["deps"] + ")";
    }
		
    if (filter.Length > 4) filter = " WHERE " + filter.Substring(4);
	
    var scaffolds = PostGreDataBaseWorker.Select(@"
        SELECT 
             *
        FROM 
            " + "\"v_sclist2\" as vs" + @"
            " + filter + @"
    ");


    List<Dictionary<string, object>> sc_list = new List<Dictionary<string, object>>();
    if (scaffolds.Count > 0) {

        string sc_ids = "";
        foreach (var sc in scaffolds) {
            sc_ids += "'" + sc["sc_id"] + "',";
        }
        sc_ids = sc_ids.Substring(0, sc_ids.Length - 1);
        var dcs = PostGreDataBaseWorker.Select(@"
                SELECT
                    *
                FROM
                    document_cases
                WHERE
                    sc_id in (" + sc_ids + @")
            ");
			
        var sc_rights = PostGreDataBaseWorker.Select(@"
                SELECT
                    *
                FROM
                    sc_rights
                WHERE
                    sc_id in (" + sc_ids + @")
            ");
			
        foreach (var sc in scaffolds) {
            var scObj = sc.ToDictionary(item => item.Key, item => (object)item.Value);
            var dc_list = new Dictionary<string, Dictionary<string, string>>();
			
            foreach (var dc in dcs) {
                if (dc["sc_id"] == sc["sc_id"] && !dc_list.ContainsKey(dc["step"]))
                    dc_list.Add(dc["step"], dc);
            }
			
            scObj["dc"] = dc_list;

			var sc_rights_list = new List<Dictionary<string, string>>();
			
			
			foreach (var right in sc_rights) {
			    if (right["sc_id"] == sc["sc_id"]) {

					var user_right = new Dictionary<string, string>();
					
					user_right.Add("user_id", right["user_id"]);
					user_right.Add("reason", right["reason"]);
					user_right.Add("active", right["active"]);

					sc_rights_list.Add(user_right);
				}
            }
			
			
			scObj["sc_rights"] = sc_rights_list;
	
			sc_list.Add(scObj);
        }
    }

    Response.Write(FastComands.json_encode(sc_list));

    return;

%>