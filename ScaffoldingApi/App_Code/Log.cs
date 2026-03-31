using Newtonsoft.Json.Linq;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;
using System.Xml.Linq;

/// <summary> 
/// Класс для работы с правами пользователей
/// </summary> 
public static class Log {
    private readonly static object logLock = new object();
    
    public static void Error(string message) {
        System.IO.Directory.CreateDirectory(Config.BasePath + "logs");
        lock (logLock) {
            System.IO.File.AppendAllText(
            Config.BasePath + "logs/"
            + DateTime.Now.ToString("yyyy-MM-dd"),
            "\r\n\r\n" + DateTime.Now.ToString("HH-mm-ss") +
            "\r\n !!ERROR: " + message
            );
        }
    }
    public static void Info(string message) {
        System.IO.Directory.CreateDirectory(Config.BasePath + "logs");
        lock (logLock) {
            System.IO.File.AppendAllText(
            Config.BasePath + "logs/"
            + DateTime.Now.ToString("yyyy-MM-dd"),
            "\r\n" + DateTime.Now.ToString("HH-mm-ss") +
            " @INFO: " + message
            );
        }
    }
}
