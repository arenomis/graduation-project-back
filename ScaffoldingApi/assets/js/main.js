BaseURL = "http://10.11.13.49:10080/"

//BaseURL = "http://192.168.130.49:10080/"

apiURL = BaseURL + "api/"
Authorization = localStorage.getItem('Authorization'); //"Basic " + utob("ScaffoldingG:adminPass");
account = JSON.parse(localStorage.getItem('account'));

function doLogin(login, pass) {
    Authorization = "Basic " + utob(login + ":" + pass);
    Api.getSessid()
        .then((accountInfo) => {
            localStorage.setItem("account", accountInfo);
            localStorage.setItem("Authorization", Authorization);
            window.location.reload();
               
        }) 
        .catch(err => console.warn(error))
}

function doLogout() {
    localStorage.clear();
    window.location.reload();
}


function editing() {
    if (!State.editing) {
        document.getElementsByTagName("body")[0].classList.add('editing')
        document.getElementById("watching-btn").classList.remove('active')
        document.getElementById("editing-btn").classList.add('active')
        State.editing = true;
    }
}

function watching() {
    if (State.editing) {
        document.getElementsByTagName("body")[0].classList.remove('editing')
        document.getElementById("watching-btn").classList.add('active')
        document.getElementById("editing-btn").classList.remove('active')
        State.editing = false;
    }
}



function showBuilding(building_id) {
    let modal_HTML = document.getElementById('modal-wrapper');
    modal_HTML.classList.remove('hidden');
}

function closeModal() {
    let modal_HTML = document.getElementById('modal-wrapper');
    modal_HTML.classList.add('hidden');
}


function openChat(chat_id) {
    loadChat(chat_id);

    document.getElementById("chat-container").classList.remove("hidden")
}

function closeChat() {
    document.getElementById("chat-container").classList.add("hidden")
}


