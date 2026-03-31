using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

/// <summary>
/// Summary description for JSON_Classes
/// </summary>
/// 
public class Sc_struct {
    public string sc_name = "";
    public string sc_building_date;
    public double sc_x;
    public double sc_y;

    public static Sc_struct From_json(string json_string) {
        return JsonConvert.DeserializeObject<Sc_struct>(json_string);
    }
}

public class Field_struct {
    public string sc_name = "";
    public double sc_x;
    public double sc_y;

    public static Field_struct From_json(string json_string) {
        return JsonConvert.DeserializeObject<Field_struct>(json_string);
    }
}
public class newChat {
    public string chat_name;
    public string scaffolding_name = "";
    public string chat_building_date;
    public string chat_image = "default";
    public int[] groups_ids;
    public int[] users_ids;

    public static newChat json_decode(string json_string) {
        return JsonConvert.DeserializeObject<newChat>(json_string);
    }
}
public class updChat {
    public string chat_name;
    public string scaffolding_name = "";
    public string chat_image = "default";
    public int chat_image_file_id = -1;
    public int chat_id;
    public int[] groups_ids;
    public int[] users_ids;

    public static updChat json_decode(string json_string) {
        return JsonConvert.DeserializeObject<updChat>(json_string);
    }
}
public class newGroup {
    public string group_name;
    public string group_image = "default";
    public int[] users_ids;

    public static newGroup json_decode(string json_string) {
        return JsonConvert.DeserializeObject<newGroup>(json_string);
    }
}
public class updGroup {
    public string group_name;
    public string group_image = "default";
    public int group_id;
    public int[] users_ids;

    public static updGroup json_decode(string json_string) {
        return JsonConvert.DeserializeObject<updGroup>(json_string);
    }
}