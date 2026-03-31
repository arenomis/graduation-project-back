using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;
using System.Security.Cryptography;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using System.Web.UI;
using System.IO;
using System.Web.UI.WebControls;
using System.ComponentModel;

/// <summary>
/// Summary description for FastComands
/// </summary>
public static class FastComands {
    public static Dictionary<string, string> getAuth(HttpRequest Request, System.Web.SessionState.HttpSessionState Session, HttpResponse Response) {
        Dictionary<string, string> userInfo;

        try {
            var authKey = Request["AuthKey"]; // Request.Params
            if (!string.IsNullOrEmpty(authKey)) {
                userInfo = (Dictionary<string, string>)AuthConfig.SessionList[authKey]["user"];
            } else {
                userInfo = null;
            }
        } catch {
            userInfo = null;
        }

        if (userInfo == null) {
            try {
                userInfo = (Dictionary<string, string>)Session["user"];
            } catch {
                userInfo = null;
            }
        }

        if (userInfo == null) {
            string base64string = Request.Headers["Authorization"];
            if (!string.IsNullOrEmpty(base64string)) {
                userInfo = base64string.reLogin(Session);
            }
        }

        if (userInfo == null) {
            try {
                var cookie = Request.Cookies["AuthCookie"]; 
                if (cookie != null && !string.IsNullOrEmpty(cookie.Value)) {
                    var decoded = base64_decode(cookie.Value);
                    string[] ipParts = Request.UserHostAddress != null ? Request.UserHostAddress.Split('.') : null;
                    string key = (ipParts != null && ipParts.Length > 0) ? ipParts[ipParts.Length - 1] : null;
                    if (!string.IsNullOrEmpty(key)) {
                        var originalHeader = decoded.XorEncryct(key); 
                        if (!string.IsNullOrEmpty(originalHeader)) {
                            userInfo = originalHeader.reLogin(Session);
                        }
                    }
                }
            } catch {
            }
        }

        if (userInfo == null) {
            Response.StatusCode = 401;
        }
        return userInfo;
    }



    public static string At(this string[] array, int index) {
        try {
            return array[index];
        } catch {
            return null;
        }
    }
    public static string html_encode(string decoded) {
        return System.Web.HttpUtility.HtmlEncode(decoded);
    }

    public static string html_decode(string encoded) {
        return System.Web.HttpUtility.HtmlDecode(encoded);
    }

    public static string base64_encode(string decoded) {
        return Convert.ToBase64String(Encoding.UTF8.GetBytes(decoded));
    }
    public static string base64_encode(byte[] decoded) {
        return Convert.ToBase64String(decoded);
    }

    public static string json_encode(object obj) {
        return JsonConvert.SerializeObject(obj, Formatting.Indented);
    }
    public static T json_decode<T>(string obj) {
        return JsonConvert.DeserializeObject<T>(obj);
    }
    public static JObject json_decode(string json_string) {
        return JObject.Parse(json_string);
    }

    public static string base64_decode(string encoded) {
        return Encoding.UTF8.GetString(Convert.FromBase64String(encoded));
    }
    public static string Trybase64_decode(string encoded) {
        try {
            return Encoding.UTF8.GetString(Convert.FromBase64String(encoded));
        } catch {
            return encoded;
        }
    }
    public static string uri_decode(string encoded) {
        return System.Web.HttpUtility.UrlDecode(encoded);
        //return Encoding.UTF8.GetString(Convert.FromBase64String(encoded));
    }
    public static string uri_encode(string decoded) {
        return System.Web.HttpUtility.UrlEncode(decoded);
    }

    public static IEnumerable<Dictionary<string, string>> Sort(this IEnumerable<Dictionary<string, string>> data, string orderByString) {
        var orderBy =
           orderByString.Split(',').Select(
              s => s.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries))
              .Select(a => new { Field = a[0], Descending = "desc".Equals(a[1], StringComparison.InvariantCultureIgnoreCase) })
              .ToList();
        if (orderBy.Count == 0)
            return data;
        // First one is OrderBy or OrderByDescending.
        IOrderedEnumerable<Dictionary<string, string>> ordered =
           orderBy[0].Descending ? data.OrderByDescending(d => d[orderBy[0].Field]) : data.OrderBy(d => d[orderBy[0].Field]);
        for (int i = 1; i < orderBy.Count; i++) {
            // Rest are ThenBy or ThenByDescending.
            var orderClause = orderBy[i];
            ordered =
               orderBy[i].Descending ? ordered.ThenByDescending(d => d[orderClause.Field]) : ordered.ThenBy(d => d[orderClause.Field]);
        }
        return ordered;
    }

    public static string XorEncryct(this string open, string key) {
        var result = new StringBuilder();

        for (int c = 0; c < open.Length; c++)
            result.Append((char)((uint)open[c] ^ (uint)key[c % key.Length]));

        return result.ToString();
    }

    public static string SQLFormatDate(this DateTime dateTime) {
        return dateTime.Year.ToString().PadLeft(4, '0') + "-" + dateTime.Month.ToString().PadLeft(2, '0') + "-" + dateTime.Day.ToString().PadLeft(2, '0');
    }

    public static string SQLFormatDateTime(this DateTime dateTime) {
        return SQLFormatDate(dateTime) + " " + dateTime.Hour.ToString().PadLeft(2, '0') + "-" + dateTime.Minute.ToString().PadLeft(2, '0') + "-" + dateTime.Second.ToString().PadLeft(2, '0');
    }

    public static string DBToString(this object obj, Type colType) {
        try {
            switch (colType.Name) {
                case ("!!!!DateTime"):
                    return (Convert.ToDateTime(obj.ToString())).SQLFormatDateTime();
                default:
                    return obj.ToString();
            }
        } catch {
            return obj.ToString();
        }
    }

    public static void ExpireAllCookies() {
        if (HttpContext.Current != null) {
            int cookieCount = HttpContext.Current.Request.Cookies.Count;
            for (var i = 0; i < cookieCount; i++) {
                var cookie = HttpContext.Current.Request.Cookies[i];
                if (cookie != null) {
                    var expiredCookie = new HttpCookie(cookie.Name) {
                        Expires = DateTime.Now.AddDays(-1),
                        Domain = cookie.Domain
                    };
                    HttpContext.Current.Response.Cookies.Add(expiredCookie); // overwrite it
                }
            }

            // clear cookies server side
            HttpContext.Current.Request.Cookies.Clear();
        }
    }

    static MD5 md5Hash = MD5.Create();

    public static string GetMd5Hash(this string input) {
        byte[] data = md5Hash.ComputeHash(Encoding.UTF8.GetBytes(input));
        StringBuilder sBuilder = new StringBuilder();
        for (int i = 0; i < data.Length; i++) {
            sBuilder.Append(data[i].ToString("x2"));
        }
        return sBuilder.ToString();
    }

    public static string getRandomString(int length) {
        const string allowedChars = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz$$$$$^^^^^*****~~~~~~";
        char[] chars = new char[length];
        Random rnd = new Random();
        for (int i = 0; i < length; i++) {
            chars[i] = allowedChars[rnd.Next(allowedChars.Length)];
        }
        return new string(chars, 0, length);
    }

    public static string GetSize(int byteCount, int iter = 0) {
        string[] sizes = { "Байт", "КБ", "МБ", "ГБ", "ТБ", "Б" };
        if (byteCount > 1024)
            return GetSize(byteCount / 1024, iter + 1);
        return (int)(byteCount * 100) / 100.0 + sizes[iter];
    }


}