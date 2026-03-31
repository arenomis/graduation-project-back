handlers = {
    onLoadedMessages: (body) => {
        HTML = "";
        body.messages.reverse();
        body.messages.forEach(message => {
            if (message.attachment) {
                HTML += getMessageHTML(message.message_id, message.message_text, message.message_created, apiURL + "file/get?file_id=" + message.attachment.file_id, message.attachment.file_type, message.attachment.file_name)
            } else {
                HTML += getMessageHTML(message.message_id, message.message_text, message.message_created)
            }
        });
        if (["7", "2"].indexOf(account.role) != -1) {
            HTML += `
                <div class="modal-controls">
                    <label>Добавить файлы</label>
                    <input type="file" multiple="true" id="addFilesInput">
                    <button onclick="onAddFiles(${body.chat_id}, 'addFilesInput')">Добавить</button>
                    <div class="delete-sc-btn" onclick="Api.deleteScaffolding(${body.chat_id})">Удалить леса<div>
                </div>
            `
        }
        document.getElementById("messages").innerHTML = HTML;
    },

    onNewScaff: (body) => {
        let coords = body.chat_name.split(";")
        scaffoldingMap.pinsLayer.placePin(coords[0], coords[1], body.chat_id, "", "", body.scaffolding_name);
    },

    onNewMess: (body) => {
        Api.loadChat(body.chat_id);
    }
}

function onAddFiles(chat_id, selector) {
    Api.SendAttachment(chat_id, selector)
}

function getMessageHTML(id, text, time, link, type, name) {
    if (type) {
        fileHTML = "";

        switch (type.split("/")[0]) {
            case "image":
                fileHTML = `
                    <img class="${type.split("/")[0]}" src="${link}">
                `
                break;
            default:
                fileHTML = `
                    <a target="_blank" class="${type.split("/")[0]}" href="${link}">
                        ${name}
                    </a>
                `
                break;
        }
        attachmentTemplate = `
            <i class="fileatt">
                ${fileHTML}
            `
        if (["7", "2"].indexOf(account.role) != -1) attachmentTemplate += `<div class="file-delete-btn" onclick="Api.deleteMessage(${id})">x</div>`
        attachmentTemplate += "</i>"
        
    } else {
        attachmentTemplate = '';
    }

    messageTemplate = `        
        <div class="message clearfix" id="message-${id}">
            <div class="text">
                ${text}
                ${attachmentTemplate}
            </div>
            <div class="time">${time}</div>
        </div>
    `
    return messageTemplate;
}