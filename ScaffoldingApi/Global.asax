<%@ Application Language="C#" %>
<%@ Import Namespace="Usc_Chat" %>
<%@ Import Namespace="System.Web" %>
<%@ Import Namespace="System.Web.Routing" %>
<%@ Import Namespace="System.Web.Http" %>
<%@ Import Namespace="System.Web.Mvc" %>
<%@ Import Namespace="System.Web.Optimization" %>
<%@ Import Namespace="ScaffoldingApi" %>
<script RunAt="server">

    void Application_Start(object sender, EventArgs e) {
     //   AreaRegistration.RegisterAllAreas();
     //   GlobalConfiguration.Configure(WebApiConfig.Register);
     //   FilterConfig.RegisterGlobalFilters(GlobalFilters.Filters);
        Usc_Chat.RouteConfig.RegisterRoutes(RouteTable.Routes);
     //   ScaffoldingApi.RouteConfig.RegisterRoutes(RouteTable.Routes);
     //   BundleConfig.RegisterBundles(BundleTable.Bundles);
        Config.Configurate();
        Scenario.Configurate(); 
        try { WebSocket.Start(); } catch { /* WS не должен ронять весь сайт */ }
    }
    void Application_BeginRequest(object sender, EventArgs e) {
        var context = HttpContext.Current;
        var response = context.Response;

        // enable CORS
        if (Request.Headers["Origin"] != null) {
            this.Application_PreRequestHandlerExecute();
            response.AddHeader("Access-Control-Allow-Origin", Request.Headers["Origin"]);
            response.AddHeader("X-Frame-Options", "ALLOW-FROM *");
            response.AddHeader("Access-Control-Allow-Methods", "GET, POST");
            response.AddHeader("Access-Control-Allow-Headers", "Content-Type, Accept, Authorization");
            response.AddHeader("Access-Control-Allow-Credentials", "true");
            response.AddHeader("Access-Control-Max-Age", "1728000");

            if (context.Request.HttpMethod == "OPTIONS") {
                /*response.AddHeader("Access-Control-Allow-Methods", "GET, POST");
                response.AddHeader("Access-Control-Allow-Headers", "Content-Type, Accept, Authorization");
                response.AddHeader("Access-Control-Allow-Credentials", "true");
                response.AddHeader("Access-Control-Max-Age", "1728000");
                */
                response.End();
            }
        }
    }
    void Application_End(object sender, EventArgs e) {
    }

    void Application_Error(object sender, EventArgs e) {
        Exception exc = Server.GetLastError();

        //if (exc is HttpUnhandledException)
        {


            System.IO.Directory.CreateDirectory(Config.BasePath + "errors");

            System.IO.File.AppendAllText(
                Config.BasePath + "errors/" 
                + DateTime.Now.ToString("yyyy-MM-dd"),
                "\r\n\r\n" + DateTime.Now.ToString("HH-mm-ss") +
                "\r\n" + exc.Message +
                "\r\n" + exc.StackTrace
                );
            throw new Exception(exc.ToString());

        }
    }
    protected void Session_Start(Object sender, EventArgs e) {
        HttpContext.Current.Session["init"] = 0;
    }
    protected void Application_PreRequestHandlerExecute() {
        //bool savedSession = false;
        //if (HttpContext.Current.Session != null)
        //    if (HttpContext.Current.Session["user"] == null || !AuthConfig.SessionList.ContainsKey(HttpContext.Current.Session.SessionID)) {
        //        Response.Headers.Add("Con0", savedSession ? "1" : "0");
        //        if (Request.Cookies["AuthCookie"] != null) {
        //            Response.Headers.Add("Con1", AuthConfig.SessionList.ContainsKey(HttpContext.Current.Session.SessionID) ? "1" : "0");
        //            //try {
        //            //    //string Base64Enc = FastComands.base64_decode(Request.Cookies["AuthCookie"].Value).XorEncryct(Request.UserHostAddress.Split('.').Last());
        //            //    //AuthConfig.reLogin(Base64Enc, HttpContext.Current.Session, Request);
        //            //} catch {

        //            //}
        //        } else if (!AuthConfig.SessionList.ContainsKey(HttpContext.Current.Session.SessionID)) {

        //        }
        //        Response.Headers.Add("Relogin", "1");
        //        return;
        //    }
    }

</script>
