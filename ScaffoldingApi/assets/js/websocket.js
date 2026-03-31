socket = undefined;
socket_id = -1;

function initWebsocket() {
    socket = new WebSocket("ws://10.11.13.49:10081")

    socket.onmessage = function (event) {
        data = JSON.parse(event.data);
        switch (data.header) {
            case "login":
                socket.send(JSON.stringify({
                    header: "login",
                    body: JSON.stringify({
                        socket_ind: data.body,
                        mobile: true
                    }),
                    sessid: account.SESSID
                }))
                break;
            case "new_scaff":
                handlers.onNewScaff(JSON.parse(data.body));
                break;
            case "loaded_mess":
                handlers.onLoadedMessages(JSON.parse(data.body));
                break;
            case "new_mess":
                handlers.onNewMess(JSON.parse(data.body));
                break;
        }
    };
}





function SocketSend(data) {
    data.body = JSON.stringify(data.body);
    data.sessid = account.SESSID
    socket.send(JSON.stringify(data));
}