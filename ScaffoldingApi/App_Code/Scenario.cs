using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;
using System.Xml.Linq;

/// <summary> 
/// Класс работы со сценарием документооборота
/// </summary> 
public static class Scenario {
    public static dynamic json;
    public static string BasePath;
    public static void Configurate() { 
        BasePath = AppDomain.CurrentDomain.BaseDirectory; 
        string JSONscenarioString = File.ReadAllText(BasePath + "scenario.json");
        json = Newtonsoft.Json.JsonConvert.DeserializeObject<dynamic>(JSONscenarioString);
    }
}