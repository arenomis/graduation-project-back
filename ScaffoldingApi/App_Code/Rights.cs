using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;
using System.Xml.Linq;

/// <summary> 
/// Класс для работы с правами пользователей
/// </summary> 
public static class Rights {
    public static int getRights(int user_id) {
        var user_rights = PostGreDataBaseWorker.Select(@"
            SELECT rights FROM roles, user_roles
            WHERE roles.role_id = user_roles.role_id and user_roles.user_id = " + user_id
        )[0]["rights"]; ;
        return Int32.Parse(user_rights);
    }
    public static bool available(string right, int user_id) {
        int user_rights = getRights(user_id);
        return Convert.ToBoolean(
            Convert.ToBoolean(Int32.Parse(Scenario.json["rights"][right].Value))
            ? user_rights & 1 << Int32.Parse(Scenario.json["rights"][right].Value)
            : 0);
    } 

    public static bool canAddStep(string new_step, int sc_id, int user_id) {
        var query_result = PostGreDataBaseWorker.Select(@"SELECT scenario_name, current_step FROM sc WHERE sc_id = " + sc_id + @"");
        if (query_result.Count() == 0) return false;

        string scenario_name = query_result[0]["scenario_name"];
        string old_step = query_result[0]["current_step"];
        if (old_step == "0") {
            if (Scenario.json["scenarios"][scenario_name]["start_step"].Value != new_step)
                return false;
        } else {
            bool isNext = false;
            foreach (var next in Scenario.json["scenarios"][scenario_name]["steps"][old_step]["next"]) {
                if (next.Value == new_step)
                    isNext = true;
            }
            if (!isNext) return false;
        }
        return available(scenario_name + "/" + new_step, user_id);
    }

    public static bool canAddScaffolding(string scenario_name, int user_id) {
        return available(scenario_name + "/" + Scenario.json["scenarios"][scenario_name]["start_step"].Value, user_id);
    }
    public static bool canDeleteScaffolding(string scenario_name, int user_id) {
        return available(scenario_name + "/" + Scenario.json["scenarios"][scenario_name]["start_step"].Value, user_id);
    }
}
