using System.Net;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using System.Text;

public static class SMS {

    public static Dictionary<string, string> SendedSMS = new Dictionary<string, string>();
    public static Dictionary<string, DateTime> lastmesses = new Dictionary<string, DateTime>();

    public static void Send(string Number, string Text, bool save = false, bool ignorable = false) {
        Task task = Task.Run(() => {
            Number = PhoneFormer(Number);
             Number = PhoneFormer(Number);
            var client = new WebClient();
            //client.Headers.Add("Content-Type", "application/x-www-form-urlencoded");
            if (ignorable) {
                if (lastmesses.ContainsKey(Number))
                    if ((DateTime.Now - lastmesses[Number]).Hours < 2)
                        return;
                lastmesses[Number] = DateTime.Now;
            }
            Text = "ЖЦЛ\n\r" + Text;
            string ans = "";
            try {

                //client.Proxy = new WebProxy("usc-proxy.hq.corp.mmk.chel.su", 8080);

                //client.Method = "Get";
                //  var ans = 1;//  client.UploadString("http://10.11.13.59/sms/index.php", "tel=" + Number + "&mes=" + FastComands.uri_encode(Text));
                //1; //
                //var str = "http://mcommunicator.ru/m2m/m2m_api.asmx/SendMessage?" + "msid=7" + Number +
                //"&password=f530728de7bf182ec8409a48af0724db&naming=OCK&login=osk&message=" + FastComands.uri_encode(Text);

                //ans = client.DownloadString(str);
				client.Encoding = Encoding.UTF8;
				client.Headers.Add("Content-Type","application/json;charset=UTF-8");

                // ans = client.UploadString("http://10.9.54.49/communicator/Sms/send", FastComands.json_encode(new { phone = Number, text = Text }));
                ans = client.UploadString("http://10.9.54.49/communicator/Sms/sen", FastComands.json_encode(new { phone=Number, text=Text }));
				
                if (save) {
                    SendedSMS[Number] = Text;
                }

                System.IO.Directory.CreateDirectory(Config.BasePath + "/sms");
                System.IO.File.AppendAllText(
                        Config.BasePath + "/sms/"
                        + DateTime.Now.ToString("yyyy-MM-dd"),
                        "\r\n\r\n" + DateTime.Now.ToString("HH-mm-ss") +
                        "\r\n" + Number + "\t\t" + FastComands.json_encode(ans) + "\t\t" + Text
                        );
            } catch {

            }
        });   
    }

    public static bool Check(string Number, string Text) {
        try {
            Number = PhoneFormer(Number);
            if (SendedSMS.ContainsKey(Number) && SendedSMS[Number] == Text)
                return true;
        } catch {
        }
        return false;
    }

    static string PhoneFormer(string Number) {
        if (Number.StartsWith("7"))
            Number = Number.Remove(0, 1);
        return Number;
    }
}