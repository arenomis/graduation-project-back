class Api {
    static addScaff(pos, name, date) {

        let data = {
            newChatStruct: {
                chat_name: pos,
                chat_building_date: date,
            }
        }

        if (name) data.newChatStruct.scaffolding_name = name;
        data.newChatStruct = JSON.stringify(data.newChatStruct);

        return post(apiURL + 'chats?type=newpublic', data)
            .then(chat_id => {
                console.log(chat_id)
                if (document.getElementById("attachment").files.length)
                    Api.SendAttachment(chat_id, "attachment")
            })
            .catch(err => console.error(err));

    }


    static deleteMessage(message_id) {
        let data = {
            message_id: message_id
        }
        return post(apiURL + 'deletemessage', data)
            .then((res)=>{                
                document.getElementById(`message-${message_id}`).outerHTML = ""
            })
            .catch(err=>{
                console.log(err);                
            })
    }
    static deleteScaffolding(sc_id) {
        let data = {
            sc_id: sc_id
        }
        return post(apiURL + 'deletesc', data)
            .then((res)=>{                
                document.getElementById("modal-wrapper").classList.add("hidden")
                document.getElementById(`messages`).innerHTML = ""
                document.getElementById(`pin-${sc_id}`).outerHTML = ""
            })
            .catch(err=>{
                console.log(err);                
            })
    }

    static SendAttachment(chat_id, fileInputSelector) {
        var formData = new FormData();
        var files = document.getElementById(fileInputSelector).files;
        let i = 0;
        console.log(files);

        for (let i = 0; i < files.length; i++) {
            formData.append("attachment" + i, files[i]);
        };
        var request = new XMLHttpRequest();
        request.open("POST", apiURL + "file/send?chatId=" + chat_id);
        var res = request.send(formData);
    }

    static loadChat(chat_id) {
        let data = {
            header: "load_mess",
            body: {
                chat_id: chat_id,
                count: 30
            }
        }
        SocketSend(data);
    }
    static filter() {
        let date_f = document.getElementById("date_filter").value
        let f = '';
        if (date_f) f = '&filter=' + date_f
        get(apiURL + 'get?chatlist=' + account.user_id + f)
            .then((res)=>{        
                scaffoldingMap.pinsLayer.clearPins();       
                JSON.parse(res).forEach(chat => {
                    //console.log(chat);

                    let coords = chat.chat_name.split(";")
                    scaffoldingMap.pinsLayer.placePin(coords[0], coords[1], chat.chat_id, "", "", chat.scaffolding_name)
                })
            })
    }
    static resetFilter() {
        document.getElementById("date_filter").value = ""
        get(apiURL + 'get?chatlist=' + account.user_id)
            .then((res)=>{        
                scaffoldingMap.pinsLayer.clearPins();       
                JSON.parse(res).forEach(chat => {
                    let coords = chat.chat_name.split(";")
                    scaffoldingMap.pinsLayer.placePin(coords[0], coords[1], chat.chat_id, "", "", chat.scaffolding_name)
                })
            })
    }
    static getChatlist(user_id) {
        return get(apiURL + 'get?chatlist=' + user_id);
    }
    static getSessid() {
        return post(apiURL + 'login');
    }
}