using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using Microsoft.Exchange.WebServices.Data;
using System.Net;
using Org.BouncyCastle.Crypto;


    internal class classEWSmailEvent
    {
    }


public class ExchangeEventArgs : EventArgs
{
    public EventType Type { get; private set; }
    public ItemId ItemId { get; private set; }
    public FolderId FolderId { get; private set; }

    public ExchangeEventArgs(EventType type, ItemId itemId, FolderId folderId)
    {
        Type = type;
        ItemId = itemId;
        FolderId = folderId;
    }
}

public class ExchangeClient : IDisposable
{
    private ExchangeService _exchange;
    private SubscriptionBase _subscription;
    private StreamingSubscriptionConnection _connection;
    public EventHandler<string> MessageRecieved;

    private Mailbox mb;
    string userName;
    string password;
    string domain;
    string url;
    string mail;
    string nameFolderJCL;
    FolderId idFolderJCL;
    string nameFolderError;
    FolderId idFolderError;
    string[] email = { };
    string[] keyemail = { };
    string[] keyTrue = {  };
    string[] keyTFalse = { };

    private bool _disposed;
    private bool _disposing;

    public event EventHandler<ExchangeEventArgs> ExchangeEvent;
    //  public event EventHandler<DisconnectEventArgs> Disconnected;

    public ExchangeClient(configExchange clientConfig)
    {
        email= clientConfig.email;
        keyemail = clientConfig.keyemail;
        keyTrue = clientConfig.keyTrue;
        keyTFalse = clientConfig.keyTFalse;
        userName = clientConfig.userName;
        password = clientConfig.password;
        domain = clientConfig.domain;
        url = clientConfig.url;
        mail = clientConfig.mail;
        nameFolderJCL = clientConfig.nameFolderJCL;
        nameFolderError = clientConfig.nameFolderError;
        ServicePointManager.ServerCertificateValidationCallback += (sender, cert, chain, sslPolicyErrors) => true;
        _exchange = new ExchangeService();
        _exchange.Credentials = new NetworkCredential(userName, password, domain);
        _exchange.Url = new Uri(url);
        mb = new Mailbox(clientConfig.mail);
        _connection = new StreamingSubscriptionConnection(_exchange, 1);


    }

    public void SartupExchangeClient()
    {
        try
        {
            CreateSubscription();
            OnFindFoldersResults();
            checkMailOnStartup();

            _connection.OnNotificationEvent += OnNotificationEvent;
            _connection.OnSubscriptionError += OnSubscriptionError;
            _connection.OnDisconnect += OnDisconnect;
            _connection.Open();
        }
        catch (Exception) { }
    }

    public void checkMailOnStartup()
    {
        ItemView view = new ItemView(20);
        view.PropertySet = new PropertySet(BasePropertySet.IdOnly, ItemSchema.Subject);
        SearchFilter searchFilter = new SearchFilter.ContainsSubstring(ItemSchema.Subject, "Re:");
        Folder inbox = Folder.Bind(_exchange, WellKnownFolderName.Inbox);
        if (inbox != null)
        {
            FindItemsResults<Item> items = inbox.FindItems(searchFilter, view);
            foreach (EmailMessage item in items)
            {
                MessageRecieved.Invoke(this, parserOldMailMessage(item));

            }
        }
    }

    public void SendMessage(string subject, string body)
    {
    // Create an email message and identify the Exchange service.
        EmailMessage message = new EmailMessage(_exchange);
        
        // Add properties to the email message. 
        message.Subject = subject;
        message.Body =  body;
        message.Body.BodyType = Microsoft.Exchange.WebServices.Data.BodyType.Text;

       // message.Body = rTB_Parse.Text.Replace("\n", "\r\n");
        if (email.Length > -1 || subject != ""){
                foreach (string item in email)
                {
                    message.ToRecipients.Add(item);
                }
            // Send the email message and save a copy.
                message.SendAndSaveCopy();
        }

    }

    private void CreateSubscription()
    {
        var ids = new FolderId[2] { new FolderId(WellKnownFolderName.Root), new FolderId(WellKnownFolderName.Inbox) };
        var events = new List<EventType>();
        events.Add(EventType.NewMail);
        if (_subscription != null)
        {
            ((StreamingSubscription)_subscription).Unsubscribe();
            _connection.RemoveSubscription((StreamingSubscription)_subscription);
        }
        try
        {
            _subscription = _exchange.SubscribeToStreamingNotifications(ids, events.ToArray());
            _connection.AddSubscription((StreamingSubscription)_subscription);
        }
        catch (Exception) { _subscription = null;  }
    }

    private void OnFindFoldersResults()
    {
        try
        {
            FindFoldersResults folders = _exchange.FindFolders(WellKnownFolderName.MsgFolderRoot, new FolderView(50));
            foreach (Folder folder in folders)
            {
                if (nameFolderJCL == folder.DisplayName)
                {
                    idFolderJCL = folder.Id;
                }
                if (nameFolderError == folder.DisplayName)
                {
                    idFolderError = folder.Id;
                }
            }
        }
        catch (Exception) { }
    }

    private void OnDisconnect(object sender, SubscriptionErrorEventArgs args)
    {
        if (args.Exception == null)
        {
            if (!_disposing && _connection != null)
            {
                _connection.Open();
            }
        }
        else
        {
            // if (Disconnected != null)
            //  Disconnected(this, new DisconnectEventArgs("Exchange exception", args.Exception));
        }
    }

    public bool Reconnect()
    {
        try
        {
            if (!_disposing && _connection != null)
            {
                CreateSubscription();
                _connection.Open();
                return true;
            }
            else return false;
        }
        catch (Exception)
        { return false; }
    }

    private void OnSubscriptionError(object sender, SubscriptionErrorEventArgs args)
    {
        OnDisconnect(sender, args);
    }

    private void OnNotificationEvent(object sender, NotificationEventArgs args)
    {
        if (_subscription != null)
        {
            if (args.Subscription.Id == _subscription.Id)
            {
                foreach (var notificationEvent in args.Events)
                {
                    switch (notificationEvent.EventType)
                    {
                        case EventType.Status:
                            break;

                        case EventType.NewMail:
                            NotificationReceived(new ExchangeEventArgs(notificationEvent.EventType, ((ItemEvent)notificationEvent).ItemId, ((ItemEvent)notificationEvent).ParentFolderId));
                            //parserNewMailMessage(((ItemEvent)notificationEvent).ItemId, ((ItemEvent)notificationEvent).ParentFolderId);
                            //string a = "";
                             MessageRecieved.Invoke(this, parserNewMailMessage(((ItemEvent)notificationEvent).ItemId, ((ItemEvent)notificationEvent).ParentFolderId));
                            break;

                        default:
                            break;
                    }
                }
            }
        }
    }

    public string parserNewMailMessage(ItemId itemId, FolderId folderId)
    {

        Folder inbox = Folder.Bind(_exchange, folderId);
        string answer = "";
        if (inbox != null)
        {
            FindItemsResults<Item> items = inbox.FindItems(new ItemView(10));
            foreach (EmailMessage item in items)
            {
                item.Load(new PropertySet(BasePropertySet.IdOnly, ItemSchema.TextBody, EmailMessageSchema.Body, EmailMessageSchema.Sender, EmailMessageSchema.Subject));
                if (item.Id.Equals(itemId))
                {
                    string sender = item.Sender.ToString().Substring(item.Sender.ToString().IndexOf(":"));
                    sender = sender.Trim(new char[] { ':', '>' });
                
                    if (Array.IndexOf(email, sender) > -1)
                    {
                    string senderId= keyemail[Array.IndexOf(email, sender)];
                    string subject = item.Subject.ToString();
                        subject = subject.Substring(subject.IndexOf(":") + 2);
                        string[] ids = subject.Split(':');
                        int x;
                        bool success = Int32.TryParse(ids[0], out  x);
                        if (success)
                        {
                            answer = string.Concat(answer, ids[0]);
                            answer = string.Concat(answer, ":");
                            answer = string.Concat(answer, senderId);
                            answer = string.Concat(answer, ":");
                        }
                        else
                        {
                            answer = string.Concat(answer, "error:subject");
                            return answer;
                        }
                        item.IsRead = true;
                        char[] separators = new char[] { '\r', '\n' };
                        string[] textBody = item.TextBody.ToString().Split(separators, StringSplitOptions.RemoveEmptyEntries);

                        if (Array.IndexOf(keyTrue, textBody[0]) > -1)
                        {
                            answer = string.Concat(answer, "true");
                            answer = string.Concat(answer, ":"+textBody[1]);
                            item.Move(idFolderJCL);
                            return answer;
                        }
                        else
                        {
                            if (Array.IndexOf(keyTFalse, textBody[0]) > -1)
                            {
                                answer = string.Concat(answer, "false");
                                answer = string.Concat(answer, ":" + textBody[1]);
                                item.Move(idFolderJCL);
                                return answer;
                            }
                            else
                            {
                                answer = string.Concat(answer, "error:text body");
                                item.Move(idFolderError);
                                return answer;
                            }
                        }
                    }
                    else
                    {
                        answer = string.Concat(answer, "error:email");
                        return answer;
                    }
                }
            }
        }
        answer = string.Concat(answer, "error:connect");
        return answer;
    }

    public string parserOldMailMessage(EmailMessage item)
    {
        string answer = "";
        item.Load(new PropertySet(BasePropertySet.IdOnly, ItemSchema.TextBody, EmailMessageSchema.Body, EmailMessageSchema.Sender, EmailMessageSchema.Subject));

        string sender = item.Sender.ToString().Substring(item.Sender.ToString().IndexOf(":"));
        sender = sender.Trim(new char[] { ':', '>' });

        if (Array.IndexOf(email, sender) > -1)
        {
            string subject = item.Subject.ToString();
            subject = subject.Substring(subject.IndexOf(":") + 2);
            string[] ids = subject.Split(':');
            int x;
            bool success = Int32.TryParse(ids[0], out  x);
            if (success)
            {
                answer = string.Concat(answer, ids[0]);
                answer = string.Concat(answer, ":");
            }
            else
            {
                answer = string.Concat(answer, "error:subject");
                return answer;
            }
            item.IsRead = true;
            char[] separators = new char[] { '\r', '\n' };
            string[] textBody = item.TextBody.ToString().Split(separators, StringSplitOptions.RemoveEmptyEntries);
            
            if (Array.IndexOf(keyTrue, textBody[0]) > -1)
            {
                answer = string.Concat(answer, "true");
                item.Move(idFolderJCL);
                return answer;
            }
            else
            {
                if (Array.IndexOf(keyTFalse, textBody[0]) > -1)
                {
                    answer = string.Concat(answer, "false");
                    item.Move(idFolderJCL);
                    return answer;
                }
                else
                {
                    answer = string.Concat(answer, "error:text body");
                    item.Move(idFolderError);
                    return answer;
                }
            }
        }
        else
        {
            answer = string.Concat(answer, "error:email");
            return answer;
        }

    }

    public void Disconnect()
    {
        if (_connection.IsOpen)
            _connection.Close();
    }

    private void NotificationReceived(ExchangeEventArgs e)
    {

        if (ExchangeEvent != null)
        {
            ExchangeEvent(this, e);
        }
    }

    public void Dispose()
    {
        _disposing = true;
        Dispose(_disposing);
        GC.SuppressFinalize(this);
    }

    protected virtual void Dispose(bool disposing)
    {
        if (disposing && !_disposed)
        {
            if (_connection != null)
            {
                if (_connection.IsOpen)
                    _connection.Close();
                _connection = null;
            }
            _exchange = null;
            _disposed = true;
        }
    }
}