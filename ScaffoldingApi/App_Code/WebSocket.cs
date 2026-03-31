using Fleck;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Configuration;
using Newtonsoft.Json;
using System.Threading.Tasks;
using System.Security.Cryptography.X509Certificates;
using System.Threading;

public class WSMessageStruct {
    public string header;
    public string sessid;
    public string body;
    private Dictionary<string, string> _UserInfo;
    public Dictionary<string, string> UserInfo {
        get {
            if (_UserInfo == null) {
                _UserInfo = new Dictionary<string, string>();
                try {
                    //foreach (var val in (Dictionary<string, string>)AuthConfig.SessionList["sessid"]["user"])
                    //    _UserInfo[val.Key] = val.Value;
                    _UserInfo = ((Dictionary<string, string>)AuthConfig.SessionList[sessid]["user"]);
                    string rights = PostGreDataBaseWorker.Select(@"
                                SELECT rights FROM roles, user_roles
                                WHERE roles.role_id = user_roles.role_id and user_roles.user_id = " + _UserInfo["user_id"]
                    )[0]["rights"];
                    _UserInfo["rights"] = rights;
                } catch (Exception exc) {
                    return new Dictionary<string, string>() {
                        { "mess", exc.Message },
                        { "stack", exc.StackTrace },
                        { "Con1", /*AuthConfig.SessionList.ContainsKey*/(sessid)},
                        { "Con2", String.Join(", ", AuthConfig.SessionList.Keys)}

                    };
                }
            }
            return _UserInfo;
        }
    }
}
/// <summary>
/// Summary description for WebSocket
/// </summary>
public static class WebSocket {
    public enum SocketType { Open, Secured }

    public static Task Send(this IWebSocketConnection socket, string header, string body) {
        return socket.Send(
                    JsonConvert.SerializeObject(new Dictionary<string, string>() {
                        { "header", header },
                        { "body", body }
                    }));
    }
    public static void Send(this KeyValuePair<string, ChatClient> connectedClient, string header, string body) {
        connectedClient.Value.Send(header, body);
    }

    public static void Send(this Dictionary<string, ChatClient> connectedClients, string header, string body) {
        foreach (var client in connectedClients)
            client.Send(header, body);
    }

    public class ChatClient {
        public List<IWebSocketConnection> Connection = new List<IWebSocketConnection>();
        public void Send(string head, string body, IWebSocketConnection exceptSocket = null) {
            foreach (var socket in Connection)
                if (socket != exceptSocket)
                    socket.Send(
                        JsonConvert.SerializeObject(new Dictionary<string, string>() {
                        { "header", head },
                        { "body", body }
                        }));
        }

        public Dictionary<string, string> UserSession;
    }
    public static Dictionary<string, ChatClient> connectedClients = new Dictionary<string, ChatClient>();

    static object Login(IWebSocketConnection clientsocket, WSMessageStruct message) {
        string user_login = message.UserInfo["user_login"];
        if (!connectedClients.ContainsKey(message.UserInfo["user_login"])) {
            connectedClients.Send("user_online", message.UserInfo["user_id"]);
            connectedClients.Add(user_login, new ChatClient() {
                UserSession = message.UserInfo
            });
        }
        connectedClients[user_login].Connection.Add(clientsocket);

        //clientsocket.Send("tvoyaSessia", connectedClients[user_login].UserSession["user_login"]);
        string user_ids = "";
        foreach (var client in connectedClients)
            user_ids += "," + client.Value.UserSession["user_id"];
        if (user_ids.Length > 0)
            user_ids = user_ids.Remove(0, 1);

        connectedClients[user_login].Send("all_logins", "[" + user_ids + "]");
        return message.UserInfo["user_login"];
    }
    static object UserInfo(IWebSocketConnection clientsocket, WSMessageStruct message) {
        Dictionary<string, Dictionary<string, string>> resp = new Dictionary<string, Dictionary<string, string>>();
        foreach (var client in connectedClients) {
            resp[client.Key] = new Dictionary<string, string>();
            resp[client.Key]["user_id"] = client.Value.UserSession["user_id"];
            resp[client.Key]["user_login"] = client.Value.UserSession["user_login"];
            resp[client.Key]["user_first"] = client.Value.UserSession["user_first"];
            resp[client.Key]["user_mid"] = client.Value.UserSession["user_mid"];
            resp[client.Key]["user_last"] = client.Value.UserSession["user_last"];
            resp[client.Key]["CountConnect"] = client.Value.Connection.Count.ToString();
        }
        clientsocket.Send("user_list", JsonConvert.SerializeObject(resp));
        return null;
    }
    static object Logout(IWebSocketConnection clientsocket, WSMessageStruct message) {
        return 1;
    }

    static Dictionary<string, Func<IWebSocketConnection, WSMessageStruct, object>> eventHandlers = new Dictionary<string, Func<IWebSocketConnection, WSMessageStruct, object>>()
    {
        { "new_mess", MessageClass.NewMessage },
        { "load_mess", MessageClass.LoadMessage },
        { "login", Login },
        { "logout", Logout },
        { "typing", MessageClass.Typing },
        { "mess_read", MessageClass.Messread },
        { "UserInfo", UserInfo }
    };

    static WebSocketServer wssv;
    static WebSocketServer wsssv;
    static public Dictionary<IWebSocketConnection, SocketType> allSockets;
    static public string sCommand = "";
    static public string sourceIP = "";
    static public string sProp = "";
    static int _started = 0;
    public static void Start() {

        if (Interlocked.Exchange(ref _started, 1) == 1) return;
        allSockets = new Dictionary<IWebSocketConnection, SocketType>();

        try {
            wssv = new WebSocketServer("ws://0.0.0.0:" + Config.WebSocketPort);
            wsssv = new WebSocketServer("wss://0.0.0.0:" + Config.WebSocketSSLPort);
        } catch (Exception e) {
            Log.Info("WebSocket init failed: " + e.Message);
            Interlocked.Exchange(ref _started, 0);
            return;
        }

        try {
            wssv.Start(socket => {
            socket.OnOpen = () => {
                allSockets.Add(socket, SocketType.Open);
                socket.Send("login", allSockets.Keys.ToList().IndexOf(socket).ToString());
            };
            socket.OnClose = () => {
                foreach (var client in connectedClients) {
                    if (client.Value.Connection.Contains(socket)) {
                        client.Value.Connection.Remove(socket);
                        if (client.Value.Connection.Count == 0) {
                            connectedClients.Send("user_offline", client.Value.UserSession["user_id"]);
                            connectedClients.Remove(client.Key);
                            break;
                        }
                    }
                }
                allSockets.Remove(socket);
            };
            socket.OnMessage = message => {
                WSMessageStruct messageStruct = JsonConvert.DeserializeObject<WSMessageStruct>(message);

                socket.Send("{\"header\":\"user_info\", \"body\":" + JsonConvert.SerializeObject(messageStruct.UserInfo) + "}"); ;
                try {
                    eventHandlers[messageStruct.header](socket, messageStruct);
                } catch (Exception e) {
                    socket.Send("{\"EXC\":{'mess':'" + e.Message + "', 'header':'" + messageStruct.header + "', 'stack':'" + e.StackTrace + "'}}");
                }
                //Send(message, socket.ConnectionInfo.ClientIpAddress + ":" + socket.ConnectionInfo.ClientPort, "");
            };
            socket.OnBinary = message => {

            };
            socket.OnError = message => {
                try {
                    foreach (var client in connectedClients) {
                        if (client.Value.Connection.Contains(socket)) {
                            client.Value.Connection.Remove(socket);
                            if (client.Value.Connection.Count == 0) {
                                connectedClients.Remove(client.Key);
                                connectedClients.Send("user_offline", client.Value.UserSession["user_id"]);
                            }
                        }
                    }
                    allSockets.Remove(socket);
                } catch {

                }
                string sIP = socket.ConnectionInfo.ClientIpAddress + ":" + socket.ConnectionInfo.ClientPort;
            };
            });
        } catch (System.Net.Sockets.SocketException se) {
            Log.Info("WebSocket ws bind failed (port in use?): " + se.Message);
            Interlocked.Exchange(ref _started, 0);
            return;
        } catch (Exception e) {
            Log.Info("WebSocket ws start failed: " + e.Message);
            Interlocked.Exchange(ref _started, 0);
            return;
        }

        try {
            wsssv.Certificate = new X509Certificate2(Config.BasePath + "ssl/chat49.pfx", "password");
            wsssv.Start(socket => {
            socket.OnOpen = () => {
                System.IO.Directory.CreateDirectory(Config.BasePath + "wsss/");
                System.IO.File.AppendAllText(Config.BasePath + "wsss/" + DateTime.Now.ToString("yyyy-MM-dd"), "\r\n\r\n" + DateTime.Now.ToString("HH:mm:ss") + "\r\n\t" + FastComands.json_encode(socket));

                allSockets.Add(socket, SocketType.Secured);
                socket.Send("login", allSockets.Keys.ToList().IndexOf(socket).ToString());
            };
            socket.OnClose = () => {

                foreach (var client in connectedClients) {
                    if (client.Value.Connection.Contains(socket)) {
                        client.Value.Connection.Remove(socket);
                        if (client.Value.Connection.Count == 0) {
                            connectedClients.Remove(client.Key);
                            connectedClients.Send("user_offline", client.Value.UserSession["user_id"]);
                        }
                    }
                }
                allSockets.Remove(socket);
            };
            socket.OnMessage = message => {
                WSMessageStruct messageStruct = JsonConvert.DeserializeObject<WSMessageStruct>(message);
                socket.Send(JsonConvert.SerializeObject(messageStruct.UserInfo)); ;
                try {
                    eventHandlers[messageStruct.header](socket, messageStruct);
                } catch (Exception e) {
                    socket.Send("{\"EXC\":{'mess':'" + e.Message + "', 'header':'" + messageStruct.header + "', 'stack':'" + e.StackTrace + "'}}");
                }
                //Send(message, socket.ConnectionInfo.ClientIpAddress + ":" + socket.ConnectionInfo.ClientPort, "");
            };
            socket.OnBinary = message => {

            };
            socket.OnError = message => {
                try {
                    foreach (var client in connectedClients) {
                        if (client.Value.Connection.Contains(socket)) {
                            client.Value.Connection.Remove(socket);
                            if (client.Value.Connection.Count == 0) {
                                connectedClients.Remove(client.Key);
                                connectedClients.Send("user_offline", client.Value.UserSession["user_id"]);
                            }
                        }
                    }
                    allSockets.Remove(socket);
                } catch {

                }
                string sIP = socket.ConnectionInfo.ClientIpAddress + ":" + socket.ConnectionInfo.ClientPort;
                System.IO.Directory.CreateDirectory(Config.BasePath + "wsss/");
                System.IO.File.AppendAllText(Config.BasePath + "wsss/" + DateTime.Now.ToString("yyyy-MM-dd"), "\r\n\r\n" + DateTime.Now.ToString("HH:mm:ss") + "\r\n\terror" + message);
            };
            System.IO.Directory.CreateDirectory(Config.BasePath + "wsss/");
            System.IO.File.AppendAllText(Config.BasePath + "wsss/" + DateTime.Now.ToString("yyyy-MM-dd"), "\r\n\r\n" + DateTime.Now.ToString("HH:mm:ss") + "\r\n\t" + FastComands.json_encode(socket));
            });
        } catch (System.Net.Sockets.SocketException se) {
            Log.Info("WebSocket wss bind failed (port in use?): " + se.Message);
            // ws уже поднят, поэтому не сбрасываем _started
        } catch (Exception e) {
            Log.Info("WebSocket wss start failed: " + e.Message);
        }
        System.IO.Directory.CreateDirectory(Config.BasePath + "wsss/");
        System.IO.File.AppendAllText(Config.BasePath + "wsss/" + DateTime.Now.ToString("yyyy-MM-dd"), "\r\n\r\n" + DateTime.Now.ToString("HH:mm:ss") + "\r\n\t" + FastComands.json_encode(wsssv.IsSecure));

    }

}