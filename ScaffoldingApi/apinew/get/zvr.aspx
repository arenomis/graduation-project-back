<%@ Import Namespace="System.Reflection" %>
<%@ Import Namespace="Newtonsoft.Json.Linq" %>

<%@ Page Language="C#" AutoEventWireup="true" %>

<%
try
    {
    Dictionary<string, string> userInfo = FastComands.getAuth(Request, Session, Response);
    if (userInfo == null) return;
    Response.ContentType = "application/json";
    int shop;
    if(Request.QueryString["month"]!=null )//&& Request.QueryString["shop"] != null )//&& )
    {
        DateTime dateTime;
        List<Dictionary<string, dynamic>> id_shops = Newtonsoft.Json.JsonConvert.DeserializeObject < List<Dictionary<string, dynamic>>>("[{\"ORGANIZATIONID\":9119,\"ORGANIZATIONNAME\":\"\u0410\u04132:\u0410\u0413\u041b\u041e\u0426\u0415\u0425 \u0413\u041e\u041f\",\"MVZ\":4},{\"ORGANIZATIONID\":9386,\"ORGANIZATIONNAME\":\"\u0410\u04253:\u0426\u0415\u0425\u041e\u0412\u041e\u0419 \u0421\u041a\u041b\u0410\u0414 \u0410\u0425\u041e\",\"MVZ\":434},{\"ORGANIZATIONID\":50104,\"ORGANIZATIONNAME\":\"\u041030:\u0413\u0430\u0437\u043e\u0441\u043f\u0430\u0441\u0430\u0442\u0435\u043b\u044c\u043d\u0430\u044f \u0441\u043b\u0443\u0436\u0431\u0430 - disc\",\"MVZ\":396},{\"ORGANIZATIONID\":50105,\"ORGANIZATIONNAME\":\"\u041031:\u0426\u0435\u043d\u0442\u0440 \u043e\u0431\u0435\u0441\u043f\u0435\u0447\u0435\u043d\u0438\u044f \u044d\u043d\u0435\u0440\u0433\u043e\u0440\u0435\u0441\u0443\u0440\u0441\u0430\u043c\u0438 - disc\",\"MVZ\":403},{\"ORGANIZATIONID\":50107,\"ORGANIZATIONNAME\":\"\u041033:\u0423\u043f\u0440\u0430\u0432\u043b\u0435\u043d\u0438\u0435 \u043f\u0435\u0440\u0441\u043f\u0435\u043a\u0442\u0438\u0432\u043d\u043e\u0433\u043e \u0440\u0430\u0437\u0432\u0438\u0442\u0438\u044f \u0438 \u0442\u0435\u0445\u043d\u0438\u0447\u0435\u0441\u043a\u043e\u0433\u043e \u043f\u0435\u0440\u0435\u0432\u043e\u043e\u0440\u0443\u0436\u0435\u043d\u0438\u044f - disc\",\"MVZ\":383},{\"ORGANIZATIONID\":50108,\"ORGANIZATIONNAME\":\"\u041034:\u0423\u043f\u0440\u0430\u0432\u043b\u0435\u043d\u0438\u0435 \u0431\u0435\u0437\u043e\u043f\u0430\u0441\u043d\u043e\u0441\u0442\u0438 - disc\",\"MVZ\":389},{\"ORGANIZATIONID\":50110,\"ORGANIZATIONNAME\":\"\u041036:\u041e\u0422\u041a - disc\",\"MVZ\":395},{\"ORGANIZATIONID\":50111,\"ORGANIZATIONNAME\":\"\u041037:\u0423\u043f\u0440\u0430\u0432\u043b\u0435\u043d\u0438\u0435 \u043f\u0435\u0440\u0441\u043e\u043d\u0430\u043b\u0430 \u0438 \u0441\u043e\u0446\u0438\u0430\u043b\u044c\u043d\u044b\u0445 \u043f\u0440\u043e\u0433\u0440\u0430\u043c\u043c - disc\",\"MVZ\":383},{\"ORGANIZATIONID\":50112,\"ORGANIZATIONNAME\":\"\u041038:\u042d\u043d\u0435\u0440\u0433\u043e\u0446\u0435\u0445 - disc\",\"MVZ\":393},{\"ORGANIZATIONID\":50829,\"ORGANIZATIONNAME\":\"\u041039:\u0426\u0435\u043d\u0442\u0440\u0430\u043b\u044c\u043d\u0430\u044f \u0437\u0430\u0432\u043e\u0434\u0441\u043a\u0430\u044f \u043b\u0430\u0431\u043e\u0440\u0430\u0442\u043e\u0440\u0438\u044f - disc\",\"MVZ\":394},{\"ORGANIZATIONID\":50113,\"ORGANIZATIONNAME\":\"\u041050:\u0421\u0442\u0430\u043b\u0435\u043f\u0440\u043e\u0432\u043e\u043b\u043e\u0447\u043d\u043e\u0435 \u043f\u0440\u043e\u0438\u0437\u0432\u043e\u0434\u0441\u0442\u0432\u043e - disc\",\"MVZ\":385},{\"ORGANIZATIONID\":50114,\"ORGANIZATIONNAME\":\"\u041051:\u041f\u0440\u043e\u0438\u0437\u0432\u043e\u0434\u0441\u0442\u0432\u043e \u043a\u0440\u0435\u043f\u0435\u0436\u0430 - disc\",\"MVZ\":386},{\"ORGANIZATIONID\":50115,\"ORGANIZATIONNAME\":\"\u041052:\u041a\u0430\u043b\u0438\u0431\u0440\u043e\u0432\u043e\u0447\u043d\u044b\u0439 \u0446\u0435\u0445 - disc\",\"MVZ\":387},{\"ORGANIZATIONID\":50116,\"ORGANIZATIONNAME\":\"\u041053:\u0418\u043d\u0441\u0442\u0440\u0443\u043c\u0435\u043d\u0442\u0430\u043b\u044c\u043d\u044b\u0439 \u0446\u0435\u0445 - disc\",\"MVZ\":391},{\"ORGANIZATIONID\":50117,\"ORGANIZATIONNAME\":\"\u041054:\u041f\u0440\u043e\u0438\u0437\u0432\u043e\u0434\u0441\u0442\u0432\u043e \u0432\u044b\u0441\u043e\u043a\u043e\u0443\u0433\u043b\u0435\u0440\u043e\u0434\u0438\u0441\u0442\u043e\u0439 \u043f\u0440\u043e\u0432\u043e\u043b\u043e\u043a\u0438 \u0438 \u043a\u0430\u043d\u0430\u0442\u043e\u0432 - disc\",\"MVZ\":384},{\"ORGANIZATIONID\":50118,\"ORGANIZATIONNAME\":\"\u041055:\u0426\u0435\u0445 \u043f\u043e\u0434\u0433\u043e\u0442\u043e\u0432\u043a\u0438 \u043f\u0440\u043e\u0438\u0437\u0432\u043e\u0434\u0441\u0442\u0432\u0430 - disc\",\"MVZ\":390},{\"ORGANIZATIONID\":50119,\"ORGANIZATIONNAME\":\"\u041056:\u0421\u0442\u0430\u043b\u0435\u043f\u0440\u043e\u0432\u043e\u043b\u043e\u0447\u043d\u043e-\u043a\u0430\u043d\u0430\u0442\u043d\u044b\u0439 \u0446\u0435\u0445 - disc\",\"MVZ\":388},{\"ORGANIZATIONID\":50121,\"ORGANIZATIONNAME\":\"\u041071:\u0426\u0435\u043d\u0442\u0440 \u043e\u0442\u0433\u0440\u0443\u0437\u043a\u0438 \u0433\u043e\u0442\u043e\u0432\u043e\u0439 \u043f\u0440\u043e\u0434\u0443\u043a\u0446\u0438\u0438 - disc\",\"MVZ\":392},{\"ORGANIZATIONID\":9022,\"ORGANIZATIONNAME\":\"\u0412\u0426\u0416:\u0412\u0410\u0413\u041e\u041d\u041d\u042b\u0419 \u0426\u0415\u0425\",\"MVZ\":0},{\"ORGANIZATIONID\":9120,\"ORGANIZATIONNAME\":\"\u0413\u04102:\u0413\u0410\u0417\u041e\u0412\u042b\u0419 \u0426\u0415\u0425\",\"MVZ\":206},{\"ORGANIZATIONID\":9388,\"ORGANIZATIONNAME\":\"\u0413\u0421\u0416:\u0413\u0420\u0423\u0417\u041e\u0412\u0410\u042f \u0421\u041b\u0423\u0416\u0411\u0410\",\"MVZ\":509},{\"ORGANIZATIONID\":9389,\"ORGANIZATIONNAME\":\"\u0413\u0421\u0421:\u0413\u0421\u0421\",\"MVZ\":217},{\"ORGANIZATIONID\":9146,\"ORGANIZATIONNAME\":\"\u0414\u041e2:\u0414\u0420\u041e\u0411\u0418\u041b\u042c\u041d\u041e-\u041e\u0411\u0416\u0418\u0413\u041e\u0412\u042b\u0419 \u0426\u0415\u0425\",\"MVZ\":6},{\"ORGANIZATIONID\":9129,\"ORGANIZATIONNAME\":\"\u0414\u04262:\u0414\u041e\u041c\u0415\u041d\u041d\u042b\u0419 \u0426\u0415\u0425\",\"MVZ\":60},{\"ORGANIZATIONID\":9384,\"ORGANIZATIONNAME\":\"\u0418\u04223:\u0414\u0418\u0422\",\"MVZ\":425},{\"ORGANIZATIONID\":52679,\"ORGANIZATIONNAME\":\"\u041813: \u0421\u043b\u0443\u0436\u0431\u0430 \u043a\u0430\u0447\u0435\u0441\u0442\u0432\u0430 \u0438 \u0438\u043d\u0436\u0438\u043d\u0438\u0440\u0438\u043d\u0433\u0430 (\u0421\u041a\u0418) \u041c\u0420\u041a\",\"MVZ\":313},{\"ORGANIZATIONID\":52680,\"ORGANIZATIONNAME\":\"\u041819: \u041f\u0440\u043e\u0435\u043a\u0442\u043d\u043e-\u043a\u043e\u043d\u0441\u0442\u0440\u0443\u043a\u0442\u043e\u0440\u0441\u043a\u0438\u0439 \u043e\u0442\u0434\u0435\u043b (\u041f\u041a\u041e) \u041c\u0420\u041a\",\"MVZ\":319},{\"ORGANIZATIONID\":52681,\"ORGANIZATIONNAME\":\"\u041820: \u0423\u043f\u0440\u0430\u0432\u043b\u0435\u043d\u0438\u0435 \u041c\u0420\u041a\",\"MVZ\":320},{\"ORGANIZATIONID\":52683,\"ORGANIZATIONNAME\":\"\u041822: \u0426\u0435\u0445 \u043f\u043e\u0434\u0433\u043e\u0442\u043e\u0432\u043a\u0438 \u043f\u0440\u043e\u0438\u0437\u0432\u043e\u0434\u0441\u0442\u0432\u0430 (\u0426\u041f\u041f) \u041c\u0420\u041a (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435)\",\"MVZ\":321},{\"ORGANIZATIONID\":52684,\"ORGANIZATIONNAME\":\"\u041830: \u0426\u0420\u041c\u041e-1 \u041c\u0420\u041a (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435)\",\"MVZ\":310},{\"ORGANIZATIONID\":52685,\"ORGANIZATIONNAME\":\"\u041831: \u041b\u0438\u0442\u0435\u0439\u043d\u044b\u0439 \u0446\u0435\u0445 (\u041b\u0426) \u041c\u0420\u041a (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435)\",\"MVZ\":301},{\"ORGANIZATIONID\":52686,\"ORGANIZATIONNAME\":\"\u041832: \u0412\u0430\u043b\u044c\u0446\u0435\u0448\u043b\u0438\u0444\u043e\u0432\u0430\u043b\u044c\u043d\u044b\u0439 \u0446\u0435\u0445 (\u0412\u0428\u0426) \u041c\u0420\u041a (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435)\",\"MVZ\":302},{\"ORGANIZATIONID\":52687,\"ORGANIZATIONNAME\":\"\u041834: \u041c\u0435\u0445\u0430\u043d\u0438\u0447\u0435\u0441\u043a\u0438\u0439 \u0446\u0435\u0445 (\u041c\u0426) \u041c\u0420\u041a (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435)\",\"MVZ\":304},{\"ORGANIZATIONID\":52688,\"ORGANIZATIONNAME\":\"\u041835: \u041a\u0443\u0437\u043d\u0435\u0447\u043d\u043e-\u043f\u0440\u0435\u0441\u0441\u043e\u0432\u044b\u0439 \u0443\u0447\u0430\u0441\u0442\u043e\u043a \u041c\u0420\u041a (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435)\",\"MVZ\":304},{\"ORGANIZATIONID\":52689,\"ORGANIZATIONNAME\":\"\u041836: \u0426\u0435\u0445 \u043c\u0435\u0442\u0430\u043b\u043b\u043e\u043a\u043e\u043d\u0441\u0442\u0440\u0443\u043a\u0446\u0438\u0439 (\u0426\u041c\u041a) \u041c\u0420\u041a (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435)\",\"MVZ\":306},{\"ORGANIZATIONID\":52690,\"ORGANIZATIONNAME\":\"\u041838: \u0426\u0420\u041c\u041e-2 \u041c\u0420\u041a (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435)\",\"MVZ\":308},{\"ORGANIZATIONID\":52691,\"ORGANIZATIONNAME\":\"\u041839: \u0426\u0420\u041c\u041e-3 \u041c\u0420\u041a (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435)\",\"MVZ\":309},{\"ORGANIZATIONID\":9131,\"ORGANIZATIONNAME\":\"\u041a\u041a2:\u041a\u041a\u0426\",\"MVZ\":78},{\"ORGANIZATIONID\":13566,\"ORGANIZATIONNAME\":\"\u041a\u041f2:\u041a\u041e\u041f\u0420\u041e\u0412\u042b\u0419 \u0426\u0415\u0425\",\"MVZ\":75},{\"ORGANIZATIONID\":9132,\"ORGANIZATIONNAME\":\"\u041a\u04212:\u041a\u0418\u0421\u041b\u041e\u0420\u041e\u0414\u041d\u042b\u0419 \u0426\u0415\u0425\",\"MVZ\":208},{\"ORGANIZATIONID\":9390,\"ORGANIZATIONNAME\":\"\u041a\u04252:\u041a\u0425\u041f(\u041a\u041e\u041a\u0421\u041e\u0425\u0418\u041c\u0418\u0427\u0415\u0421\u041a\u041e\u0415 \u041f\u0420-\u0412\u041e)\",\"MVZ\":30},{\"ORGANIZATIONID\":10826,\"ORGANIZATIONNAME\":\"\u041a12:\u0426\u0415\u0425\u041e\u0412\u041e\u0419 \u0421\u041a\u041b\u0410\u0414 \u041a\u041e\u041a\u0421\u041e\u0412\u041e\u0413\u041e \u0426\u0415\u0425\u0410 1\",\"MVZ\":33},{\"ORGANIZATIONID\":9016,\"ORGANIZATIONNAME\":\"\u041b\u041a\u0416:\u041b\u041e\u041a\u041e\u041c\u041e\u0422\u0418\u0412\u041d\u042b\u0419 \u0426\u0415\u0425\",\"MVZ\":501},{\"ORGANIZATIONID\":21729,\"ORGANIZATIONNAME\":\"\u041b\u041f2:\u041f\u0420\u041e\u0418\u0417\u0412\u041e\u0414\u0421\u0422\u0412\u041e \u041c\u0415\u0422\u0410\u041b\u041b\u0410 \u0421 \u041f\u041e\u041a\u0420\u042b\u0422\u0418\u0415\u041c\",\"MVZ\":129},{\"ORGANIZATIONID\":21618,\"ORGANIZATIONNAME\":\"\u041b\u04222:\u041f\u0420\u041e\u0418\u0417\u0412\u041e\u0414\u0421\u0422\u0412\u041e \u0422\u041e\u041b\u0421\u0422\u041e\u041b\u0418\u0421\u0422\u041e\u0412\u041e\u0413\u041e \u041f\u0420\u041e\u041a\u0410\u0422\u0410\",\"MVZ\":108},{\"ORGANIZATIONID\":9133,\"ORGANIZATIONNAME\":\"\u041b12:\u041b\u041f\u0426-10\",\"MVZ\":120},{\"ORGANIZATIONID\":14049,\"ORGANIZATIONNAME\":\"\u041b22:\u041b\u041f\u0426-11\",\"MVZ\":121},{\"ORGANIZATIONID\":9134,\"ORGANIZATIONNAME\":\"\u041b42:\u041b\u041f\u0426-4\",\"MVZ\":114},{\"ORGANIZATIONID\":9136,\"ORGANIZATIONNAME\":\"\u041b52:\u041b\u041f\u0426-5\",\"MVZ\":115},{\"ORGANIZATIONID\":9127,\"ORGANIZATIONNAME\":\"\u041b82:\u041b\u041f\u0426-8\",\"MVZ\":118},{\"ORGANIZATIONID\":9166,\"ORGANIZATIONNAME\":\"\u041c\u04262:\u042d\u041b\u0415\u041a\u0422\u0420\u041e\u0421\u0422\u0410\u041b\u0415\u041f\u041b\u0410\u0412\u0418\u041b\u042c\u041d\u042b\u0419 \u0426\u0415\u0425\",\"MVZ\":71},{\"ORGANIZATIONID\":21725,\"ORGANIZATIONNAME\":\"\u041d\u04222:\u041d\u0430\u0443\u0447\u043d\u043e-\u0442\u0435\u0445\u043d\u0438\u0447\u0435\u0441\u043a\u0438\u0439 \u0446\u0435\u043d\u0442\u0440\",\"MVZ\":478},{\"ORGANIZATIONID\":9407,\"ORGANIZATIONNAME\":\"\u041e\u041a\u041f:\u041e\u041a\u041a \u0418 \u041f\u041f\",\"MVZ\":455},{\"ORGANIZATIONID\":9541,\"ORGANIZATIONNAME\":\"\u041e\u041e\u0421:\u041e\u041e\u041e\u0421\",\"MVZ\":466},{\"ORGANIZATIONID\":50038,\"ORGANIZATIONNAME\":\"\u041e02:2280000 (228) \u0423\u043f\u0440\u0430\u0432\u043b\u0435\u043d\u0438\u0435\",\"MVZ\":228},{\"ORGANIZATIONID\":50039,\"ORGANIZATIONNAME\":\"\u041e03:6890101 \u041f\u0440\u043e\u0435\u043a\u0442\u043d\u044b\u0439 \u043e\u0442\u0434\u0435\u043b\",\"MVZ\":689},{\"ORGANIZATIONID\":50040,\"ORGANIZATIONNAME\":\"\u041e04:645 \u0421\u041f\u041f\",\"MVZ\":645},{\"ORGANIZATIONID\":50041,\"ORGANIZATIONNAME\":\"\u041e05:646 \u0426\u0435\u0445 \u041a\u0418\u041f\u0438\u0410\",\"MVZ\":646},{\"ORGANIZATIONID\":50042,\"ORGANIZATIONNAME\":\"\u041e06:662 \u0426\u0435\u0445 \u0412\u0435\u043d\u0442\u0438\u043b\u044f\u0446\u0438\u0438\",\"MVZ\":662},{\"ORGANIZATIONID\":50043,\"ORGANIZATIONNAME\":\"\u041e07:665 \u042d\u0420\u0426\",\"MVZ\":665},{\"ORGANIZATIONID\":50044,\"ORGANIZATIONNAME\":\"\u041e08:667 \u0426\u0420\u042d\u041c\u0426\",\"MVZ\":667},{\"ORGANIZATIONID\":50045,\"ORGANIZATIONNAME\":\"\u041e09:676 \u0420\u0435\u043c\u043e\u043d\u0442\u043d\u043e-\u0441\u0442\u0440\u043e\u0438\u0442\u0435\u043b\u044c\u043d\u044b\u0439 \u0446\u0435\u0445\",\"MVZ\":676},{\"ORGANIZATIONID\":50046,\"ORGANIZATIONNAME\":\"\u041e10:644  \u042d\u043d\u0435\u0440\u0433\u043e\u0441\u0435\u0440\u0432\u0438\u0441\",\"MVZ\":644},{\"ORGANIZATIONID\":50047,\"ORGANIZATIONNAME\":\"\u041e11:647 \u041a\u0420\u0426\",\"MVZ\":647},{\"ORGANIZATIONID\":50048,\"ORGANIZATIONNAME\":\"\u041e12:648 \u041a\u0420\u0426 1\",\"MVZ\":648},{\"ORGANIZATIONID\":50049,\"ORGANIZATIONNAME\":\"\u041e13:649 \u041a\u0420\u0426 2\",\"MVZ\":649},{\"ORGANIZATIONID\":50050,\"ORGANIZATIONNAME\":\"\u041e14:651 \u0414\u043e\u043c\u043d\u0430\u0441\u0435\u0440\u0432\u0438\u0441\",\"MVZ\":651},{\"ORGANIZATIONID\":50051,\"ORGANIZATIONNAME\":\"\u041e15:652 \u0414\u043e\u043c\u043d\u0430\u0440\u0435\u043c\u043e\u043d\u0442\",\"MVZ\":652},{\"ORGANIZATIONID\":50052,\"ORGANIZATIONNAME\":\"\u041e16:653 \u0421\u0442\u0430\u043b\u044c\u0441\u0435\u0440\u0432\u0438\u0441 \u2116 1\",\"MVZ\":653},{\"ORGANIZATIONID\":50053,\"ORGANIZATIONNAME\":\"\u041e17:654 \u0421\u0442\u0430\u043b\u044c\u0441\u0435\u0440\u0432\u0438\u0441 \u21162\",\"MVZ\":654},{\"ORGANIZATIONID\":50054,\"ORGANIZATIONNAME\":\"\u041e18:655 \u041f\u0440\u043e\u043a\u0430\u0442\u0441\u0435\u0440\u0432\u0438\u0441 \u21161\",\"MVZ\":655},{\"ORGANIZATIONID\":50055,\"ORGANIZATIONNAME\":\"\u041e19:656 \u041f\u0440\u043e\u043a\u0430\u0442\u0441\u0435\u0440\u0432\u0438\u0441 \u21162\",\"MVZ\":656},{\"ORGANIZATIONID\":50056,\"ORGANIZATIONNAME\":\"\u041e20:657 \u041f\u0440\u043e\u043a\u0430\u0442\u0441\u0435\u0440\u0432\u0438\u0441 \u21163\",\"MVZ\":657},{\"ORGANIZATIONID\":50057,\"ORGANIZATIONNAME\":\"\u041e21:658 \u041f\u0440\u043e\u043a\u0430\u0442\u0441\u0435\u0440\u0432\u0438\u0441 \u21164\",\"MVZ\":658},{\"ORGANIZATIONID\":50058,\"ORGANIZATIONNAME\":\"\u041e22:661 \u0421\u043b\u0443\u0436\u0431\u0430 \u0422\u041e \u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0445 \u0446\u0435\u0445\u043e\u0432\",\"MVZ\":661},{\"ORGANIZATIONID\":50059,\"ORGANIZATIONNAME\":\"\u041e23:663 \u0426\u0420\u042d\u041e\",\"MVZ\":663},{\"ORGANIZATIONID\":50060,\"ORGANIZATIONNAME\":\"\u041e24:664 \u0420\u041c\u0426\",\"MVZ\":664},{\"ORGANIZATIONID\":50061,\"ORGANIZATIONNAME\":\"\u041e25:666 \u0423\u0447\u0430\u0441\u0442\u043e\u043a \u043f\u043e \u0440\u0435\u043c\u043e\u043d\u0442\u0443 \u0438 \u043e\u0431\u0441\u043b\u0443\u0436\u0438\u0432\u0430\u043d\u0438\u044e \u043c\u0435\u0442\u0430\u043b\u043b\u0443\u0440\u0433\u0438\u0447\u0435\u0441\u043a\u043e\u0433\u043e \u043e\u0431\u043e\u0440\u0443\u0434\u043e\u0432\u0430\u043d\u0438\u044f \u0414\u043e\u043c\u0435\u043d\u043d\u043e\u0433\u043e \u0446\u0435\u0445\u0430\",\"MVZ\":666},{\"ORGANIZATIONID\":50062,\"ORGANIZATIONNAME\":\"\u041e26:672 \u0426\u0420\u041c\u041e-9\",\"MVZ\":672},{\"ORGANIZATIONID\":50063,\"ORGANIZATIONNAME\":\"\u041e27:673 \u0426\u0420\u041c\u041e-4\",\"MVZ\":673},{\"ORGANIZATIONID\":50064,\"ORGANIZATIONNAME\":\"\u041e28:674 \u0426\u0420\u041c\u041f\",\"MVZ\":674},{\"ORGANIZATIONID\":50065,\"ORGANIZATIONNAME\":\"\u041e29:679 \u041a\u0420\u041c\u0426 \u2116 1\",\"MVZ\":679},{\"ORGANIZATIONID\":50066,\"ORGANIZATIONNAME\":\"\u041e30:680 \u041a\u0420\u041c\u0426 \u2116 2\",\"MVZ\":680},{\"ORGANIZATIONID\":50067,\"ORGANIZATIONNAME\":\"\u041e31:681 \u041a\u042d\u0420\u0426\",\"MVZ\":681},{\"ORGANIZATIONID\":50068,\"ORGANIZATIONNAME\":\"\u041e32:682 \u0426\u0420\u041a\u041f\",\"MVZ\":682},{\"ORGANIZATIONID\":50069,\"ORGANIZATIONNAME\":\"\u041e33:684 \u0421\u043b\u0443\u0436\u0431\u0430 \u0422\u041e\u0418\u0420 \u043e\u0431\u043e\u0440\u0443\u0434\u043e\u0432\u0430\u043d\u0438\u044f \u041e\u0410\u041e \u041c\u041c\u041a-\u041c\u0435\u0442\u0438\u0437\",\"MVZ\":684},{\"ORGANIZATIONID\":50070,\"ORGANIZATIONNAME\":\"\u041e34:6873001 \u0410\u0432\u0442\u0440\u043e\u0442\u0440\u0430\u043d\u0441\u043f\u043e\u0440\u0442\u043d\u044b\u0439 \u0446\u0435\u0445\",\"MVZ\":687},{\"ORGANIZATIONID\":50071,\"ORGANIZATIONNAME\":\"\u041e35:6880000 \u0423\u041a\u0438\u0418\",\"MVZ\":688},{\"ORGANIZATIONID\":50927,\"ORGANIZATIONNAME\":\"\u041e38:2286100 \u041d\u0422\u041e\",\"MVZ\":228},{\"ORGANIZATIONID\":50928,\"ORGANIZATIONNAME\":\"\u041e39:686 \u0426\u0422\u041e\u0438\u0420\",\"MVZ\":686},{\"ORGANIZATIONID\":9142,\"ORGANIZATIONNAME\":\"\u041f\u04122:\u041f\u0412\u042d\u0421\",\"MVZ\":203},{\"ORGANIZATIONID\":9380,\"ORGANIZATIONNAME\":\"\u041f\u041f1:\u041f\u041f1 \u0421\u041a\u041b\u0410\u0414 \u0423\u041f\u041f\",\"MVZ\":406},{\"ORGANIZATIONID\":9139,\"ORGANIZATIONNAME\":\"\u041f\u04212:\u041f\u0421\u0426\",\"MVZ\":210},{\"ORGANIZATIONID\":9124,\"ORGANIZATIONNAME\":\"\u0420\u04142:\u0420\u0423\u0414\u041d\u0418\u041a\",\"MVZ\":2},{\"ORGANIZATIONID\":14709,\"ORGANIZATIONNAME\":\"\u0420\u041c\u0422:\u0420\u0415\u041c\u041e\u041d\u0422\u042b\",\"MVZ\":0},{\"ORGANIZATIONID\":9121,\"ORGANIZATIONNAME\":\"\u0420\u04242:\u0420\u041e\u0424\",\"MVZ\":3},{\"ORGANIZATIONID\":9164,\"ORGANIZATIONNAME\":\"\u0421\u041f2:\u0421\u041e\u0420\u0422\u041e\u0412\u041e\u0419 \u0426\u0415\u0425\",\"MVZ\":130},{\"ORGANIZATIONID\":9125,\"ORGANIZATIONNAME\":\"\u0422\u042d2:\u0422\u042d\u0426\",\"MVZ\":202},{\"ORGANIZATIONID\":15007,\"ORGANIZATIONNAME\":\"\u0423\u0412\u041f:\u0423\u0427\u0410\u0421\u0422\u041e\u041a \u0412\u041d\u0415\u0428\u041d\u0415\u0419 \u041f\u0420\u0418\u0415\u041c\u041a\u0418\",\"MVZ\":467},{\"ORGANIZATIONID\":9396,\"ORGANIZATIONNAME\":\"\u0423\u0413\u041f:\u0423\u041f\u0420\u0410\u0412\u041b\u0415\u041d\u0418\u0415 \u0413\u041e\u041f\",\"MVZ\":1},{\"ORGANIZATIONID\":9412,\"ORGANIZATIONNAME\":\"\u0423\u0413\u042d:\u0423\u041f\u0420\u0410\u0412\u041b\u0415\u041d\u0418\u0415 \u0413\u041b\u0410\u0412\u041d\u041e\u0413\u041e \u042d\u041d\u0415\u0420\u0413\u0415\u0422\u0418\u041a\u0410\",\"MVZ\":200},{\"ORGANIZATIONID\":9400,\"ORGANIZATIONNAME\":\"\u0423\u0416\u0422:\u0423\u041f\u0420\u0410\u0412\u041b\u0415\u041d\u0418\u0415 \u0416\u0414\u0422\",\"MVZ\":507},{\"ORGANIZATIONID\":9433,\"ORGANIZATIONNAME\":\"\u0423\u04212:\u0423\u041f\u0420.\u0421\u041e\u0411\u0421\u0422\u0412\u0415\u041d\u041d\u041e\u0421\u0422\u0418 \u041e\u0410\u041e \u041c\u041c\u041a \u041d\u0415\u0414\u0412\u0418\u0416\u0418\u041c\u041e\u0421\u0422\u042c\",\"MVZ\":425},{\"ORGANIZATIONID\":10491,\"ORGANIZATIONNAME\":\"\u0423\u0422\u042d:\u0426\u0415\u041d\u0422\u0420 \u0422\u0415\u0425\u041d\u0418\u0427\u0415\u0421\u041a\u041e\u0413\u041e \u041e\u0411\u0421\u041b\u0423\u0416\u0418\u0412\u0410\u041d\u0418\u042f \u0418 \u0420\u0415\u041c\u041e\u041d\u0422\u041e\u0412\",\"MVZ\":425},{\"ORGANIZATIONID\":10830,\"ORGANIZATIONNAME\":\"\u0423\u04262:\u0426\u0415\u0425\u041e\u0412\u041e\u0419 \u0421\u041a\u041b\u0410\u0414 \u0423\u0413\u041b\u0415\u041f\u041e\u0414\u0413\u041e\u0422\u041e\u0412\u0418\u0422\u0415\u041b\u042c\u041d\u041e\u0413\u041e \u0426\u0415\u0425\u0410\",\"MVZ\":32},{\"ORGANIZATIONID\":9147,\"ORGANIZATIONNAME\":\"\u0426\u04102:\u0426\u041f\u0410\u0428 \u0413\u041e\u041f\",\"MVZ\":10},{\"ORGANIZATIONID\":9138,\"ORGANIZATIONNAME\":\"\u0426\u04122:\u0426\u0412\u0421\",\"MVZ\":207},{\"ORGANIZATIONID\":9019,\"ORGANIZATIONNAME\":\"\u0426\u0416\u0422:\u0426\u0416\u0422 \u0423\u041f\u0420\u0410\u0412\u041b\u0415\u041d\u0418\u0415 \u0416\u0414\u0422\",\"MVZ\":511},{\"ORGANIZATIONID\":9168,\"ORGANIZATIONNAME\":\"\u0426\u041b2:\u0426\u041b\u041a\",\"MVZ\":458},{\"ORGANIZATIONID\":9165,\"ORGANIZATIONNAME\":\"\u0426\u04222:\u0426\u042d\u0421\u0422\",\"MVZ\":215},{\"ORGANIZATIONID\":9399,\"ORGANIZATIONNAME\":\"\u0426\u042d\u0416:\u0426\u0415\u0425 \u042d\u041a\u0421\u041f\u041b\u0423\u0410\u0422\u0410\u0426\u0418\u0418\",\"MVZ\":510},{\"ORGANIZATIONID\":9128,\"ORGANIZATIONNAME\":\"\u0426\u042d2:\u0426\u042d\u0421\",\"MVZ\":201},{\"ORGANIZATIONID\":10829,\"ORGANIZATIONNAME\":\"\u042622:\u0426\u0415\u0425\u041e\u0412\u041e\u0419 \u0421\u041a\u041b\u0410\u0414 \u0426\u0415\u0425\u0410 \u0423\u041b\u0410\u0412\u041b\u0418\u0412\u0410\u041d\u0418\u042f 2\",\"MVZ\":37},{\"ORGANIZATIONID\":14048,\"ORGANIZATIONNAME\":\"\u0428\u041a2:\u0421\u041a\u041b\u0410\u0414 \u0428\u041b\u0410\u041a\u0421\u0415\u0420\u0412\u0418\u0421\",\"MVZ\":137},{\"ORGANIZATIONID\":52395,\"ORGANIZATIONNAME\":\"\u042950: \u0416\u0435\u043b\u0435\u0437\u043d\u043e\u0434\u043e\u0440\u043e\u0436\u043d\u044b\u0439 \u0446\u0435\u0445 \u041b\u041c\u0417 - disc\",\"MVZ\":605},{\"ORGANIZATIONID\":52401,\"ORGANIZATIONNAME\":\"\u042982: \u0420\u0435\u043c\u043e\u043d\u0442\u043d\u043e-\u043c\u0435\u0445\u0430\u043d\u0438\u0447\u0435\u0441\u043a\u0438\u0439 \u0446\u0435\u0445 (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435) \u041b\u041c\u0417 - disc\",\"MVZ\":605},{\"ORGANIZATIONID\":52403,\"ORGANIZATIONNAME\":\"\u042992: \u0426\u0435\u0445 \u043f\u043e\u043a\u0440\u044b\u0442\u0438\u0439 (\u0432\u0441\u043f\u043e\u043c\u043e\u0433\u0430\u0442\u0435\u043b\u044c\u043d\u044b\u0435) \u041b\u041c\u0417 - disc\",\"MVZ\":605},{\"ORGANIZATIONID\":9144,\"ORGANIZATIONNAME\":\"\u042d\u04212:\u0426\u042d\u0421 \u0418 \u041f\",\"MVZ\":204},{\"ORGANIZATIONID\":9424,\"ORGANIZATIONNAME\":\"\u042d\u0422\u041b:\u0426\u0415\u041d\u0422\u0420\u0410\u041b\u042c\u041d\u0410\u042f \u042d\u041b\u0415\u041a\u0422\u0420\u041e\u0422\u0415\u0425\u041d\u0418\u0427\u0415\u0421\u041a\u0410\u042f \u041b\u0410\u0411\u041e\u0420\u0410\u0422\u041e\u0420\u0418\u042f\",\"MVZ\":205},{\"ORGANIZATIONID\":9021,\"ORGANIZATIONNAME\":\"\u042d\u04261:\u042d\u041d\u0415\u0420\u0413\u041e\u0426\u0415\u0425 N1\",\"MVZ\":183},{\"ORGANIZATIONID\":9644,\"ORGANIZATIONNAME\":\"\u042f\u04123:\u0423\u0427\u0420\u0415\u0416\u0414\u0415\u041d\u0418\u0415 \u042f\u0412-48/18\",\"MVZ\":132}]");
        try
        {
            dateTime= DateTime.Parse(Request.QueryString["month"]);
        } catch (System.FormatException e) { return; }
        DateTime lastdateTime = dateTime.AddMonths(1);//.AddSeconds(-1);
        Dictionary<string, dynamic> requestData = new Dictionary<string, dynamic>();
        requestData.Add("dateRangeFrom", dateTime.ToString("yyyy-MM-dd"));
        requestData.Add("dateRangeTo", lastdateTime.ToString("yyyy-MM-dd"));
        try
        {if(int.TryParse(Request.QueryString["shop"],out shop))
            requestData.Add("ORGANIZATIONID", id_shops.Where(g => g["MVZ"] == shop).First()["ORGANIZATIONID"]);
        }
        catch {
            //Response.Write("[]");
          //  return;
        }

        string requestDataJson = Newtonsoft.Json.JsonConvert.SerializeObject(requestData);

        
        try
        {
		    /*
			List<Dictionary<string, dynamic>> resDict = new List<Dictionary<string, dynamic>>();
			Dictionary<string, dynamic> tmp = new Dictionary<string, dynamic>();
			tmp["errorTime"] = "errorTime";
			resDict.Add(tmp);
			Response.Write(Newtonsoft.Json.JsonConvert.SerializeObject(resDict));
			return;
			*/
			
			// System.Net.WebRequest req = System.Net.WebRequest.Create("http://diagserv.usc-service.ru:5600/order/GetListWoScaffolding");
        	// System.Net.WebRequest req = System.Net.WebRequest.Create("http://toir-remput2.hq.corp.mmk.chel.su:5600/order/GetListWoScaffolding");
        	// System.Net.WebRequest req = System.Net.WebRequest.Create("http://10.9.32.13:5600/order/GetListWoScaffolding");
			System.Net.WebRequest req = System.Net.WebRequest.Create("http://toir-ewa-prod.hq.corp.mmk.chel.su:5600/order/GetListWoScaffolding");

			req.Method = "POST";
			req.Timeout = 600000;
			req.ContentType = "application/json";
			byte[] sentData = Encoding.GetEncoding("UTF-8").GetBytes(requestDataJson);
			req.ContentLength = sentData.Length;
			System.IO.Stream sendStream = req.GetRequestStream();
			sendStream.Write(sentData, 0, sentData.Length);
			sendStream.Close();
            System.Net.WebResponse res = req.GetResponse();
            System.IO.Stream ReceiveStream = res.GetResponseStream();
            System.IO.StreamReader sr = new System.IO.StreamReader(ReceiveStream, Encoding.UTF8);

            Char[] read = new char[256];
            int count = sr.Read(read, 0, 256);
            string Out = String.Empty;
            while (count > 0)
            {
                String str = new String(read, 0, count);
                Out += str;
                count = sr.Read(read, 0, 256);
            }
            Dictionary<string,List<Dictionary<string,dynamic>> > dictValue = Newtonsoft.Json.JsonConvert.DeserializeObject<Dictionary<string,List<Dictionary<string,dynamic>> > >(Out);
            List<Dictionary<string, dynamic>> resDict = new List<Dictionary<string, dynamic>>();
            foreach(Dictionary<string,dynamic> keyValues in dictValue["orders_list"])
            {

                Dictionary<string, dynamic> tmp = new Dictionary<string, dynamic>();
                tmp["orderID"] = keyValues["orderID"];
                tmp["orderName"]=keyValues["orderName"];
                tmp["orderDescription"] = keyValues["orderDescription"];
                tmp["orderURL"] = keyValues["orderURL"];
                resDict.Add(tmp);
            }
            //resDict.Add(requestData);
            Response.Write(Newtonsoft.Json.JsonConvert.SerializeObject(resDict));
            //Response.Write(Out);
            return;
        }
        catch (System.Net.WebException e)
        {
            System.IO.File.WriteAllText("E:\\ScafErrors\\Error" + ".txt", e.Message);
			 if(e.Status==System.Net.WebExceptionStatus.Timeout) {
                List<Dictionary<string, dynamic>> resDict = new List<Dictionary<string, dynamic>>();
                Dictionary<string, dynamic> tmp = new Dictionary<string, dynamic>();
                tmp["errorTime"] = "errorTime";
                resDict.Add(tmp);
                Response.Write(Newtonsoft.Json.JsonConvert.SerializeObject(resDict));
                return;
             }else
             {
                List<Dictionary<string, dynamic>> resDict = new List<Dictionary<string, dynamic>>();
                Dictionary<string, dynamic> tmp = new Dictionary<string, dynamic>();
                tmp["error"] = "error";
                resDict.Add(tmp);
                Response.Write(Newtonsoft.Json.JsonConvert.SerializeObject(resDict));
                return;
            }
        }

    }
    else {
        List<Dictionary<string, dynamic>> resDict = new List<Dictionary<string, dynamic>>();
            Dictionary<string, dynamic> tmp = new Dictionary<string, dynamic>();
            tmp["error500"] = "error500";
            resDict.Add(tmp);
            Response.Write(Newtonsoft.Json.JsonConvert.SerializeObject(resDict));
            return;
    }
}
catch(System.Net.WebException e) {
            System.IO.File.WriteAllText("E:\\ScafErrors\\Error" + ".txt", e.Message);
			List<Dictionary<string, dynamic>> resDict = new List<Dictionary<string, dynamic>>();
            Dictionary<string, dynamic> tmp = new Dictionary<string, dynamic>();
            tmp["error500"] = "error500";
            resDict.Add(tmp);
            Response.Write(Newtonsoft.Json.JsonConvert.SerializeObject(resDict));
            return;
}
    /*System.Net.WebRequest req = System.Net.WebRequest.Create("http://10.11.62.37:5100/order/GetListWoScaffolding");
    
    req.Method = "POST";
    string data = Newtonsoft.Json.JsonConvert.SerializeObject(new Dictionary<string,string>(){ {"dateRangeFrom","2020-07-01" },{"dateRangeTo","2022-07-02" } });
    req.Timeout = 600000;
    req.ContentType = "application/json";
    byte[] sentData = Encoding.GetEncoding("UTF-8").GetBytes(data);
    req.ContentLength = sentData.Length;
    System.IO.Stream sendStream = req.GetRequestStream();
    sendStream.Write(sentData, 0, sentData.Length);
    sendStream.Close();
    System.Net.WebResponse res = req.GetResponse();
    System.IO.Stream ReceiveStream = res.GetResponseStream();
    System.IO.StreamReader sr = new System.IO.StreamReader(ReceiveStream, Encoding.UTF8);

    Char[] read = new char[256];
    int count = sr.Read(read, 0, 256);
    string Out = String.Empty;
    while (count > 0)
    {
        String str = new String(read, 0, count);
        Out += str;
        count = sr.Read(read, 0, 256);
    }
    Dictionary<string,List<Dictionary<string,dynamic>> > dictValue = Newtonsoft.Json.JsonConvert.DeserializeObject<Dictionary<string,List<Dictionary<string,dynamic>> > >(Out);
    List<Dictionary<string, dynamic>> resDict = new List<Dictionary<string, dynamic>>();
    foreach(Dictionary<string,dynamic> keyValues in dictValue["orders_list"])
    {   
        
        Dictionary<string, dynamic> tmp = new Dictionary<string, dynamic>();
        tmp["orderID"] = keyValues["orderID"];
        tmp["orderName"]=keyValues["orderName"];
        tmp["orderDescription"] = keyValues["orderDescription"];
        resDict.Add(tmp);
    }

    Response.Write(Newtonsoft.Json.JsonConvert.SerializeObject(resDict));*/
    //return;
%>