<!DOCTYPE html>
<html lang="ru">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="ie=edge">
    <link rel="stylesheet" href="assets/css/styles.css">
    <link rel="stylesheet" href="assets/css/fontawesome.min.css">
    <title>Схема Лесов</title>
</head>
<script>
// Opera 8.0+
var isOpera = (!!window.opr && !!opr.addons) || !!window.opera || navigator.userAgent.indexOf(' OPR/') >= 0;

// Firefox 1.0+
var isFirefox = typeof InstallTrigger !== 'undefined';

// Safari 3.0+ "[object HTMLElementConstructor]" 
var isSafari = /constructor/i.test(window.HTMLElement) || (function (p) { return p.toString() === "[object SafariRemoteNotification]"; })(!window['safari'] || (typeof safari !== 'undefined' && safari.pushNotification));

// Internet Explorer 6-11
var isIE = /*@cc_on!@*/false || !!document.documentMode;

// Edge 20+
var isEdge = !isIE && !!window.StyleMedia;

// Chrome 1+
var isChrome = !!window.chrome && !!window.chrome.webstore;

// Blink engine detection
var isBlink = (isChrome || isOpera) && !!window.CSS;

</script>
<body>
    <div class="app-wrapper">
        <div class="app-container">
            <div id="map">
                <div class="main">
                    <div class="content">
                        <div class="schema">
                            <img src="/assets/img/schema.png" alt="" class="schema-back">
                            <img src="/assets/img/schemaScale.jpg" alt="" class="schema-back-scale">
                            <img src="/assets/img/schemaScale2.jpg" alt="" class="schema-back-scale2">
                            
                            <img src="/assets/img/map1.png" alt="" class=" map1">
                            <img src="/assets/img/map2.png" alt="" class="map2">
                            <img src="/assets/img/map3.png" alt="" class="map3">
                            <img src="/assets/img/map4.png" alt="" class="map4">
                            <img src="/assets/img/1.jpg" alt="" class="map5">
                            <img src="/assets/img/map__.png" alt="" class="map__">
                            <img src="/assets/img/map___.png" alt="" class="map___">
                        </div>
                    </div>
                </div>
                <div id="gridOverlay">
                    <img src="/assets/img/grid.svg" class="img-to-svg-replace">
                </div>
            </div>

            <div id="grid">
            </div>

            <%-- <div id="workspace"></div> --%>
            
            <div id="pins-wrapper">
                <div id="pins"></div>
            </div>

        </div>

    </div>

        <div class="controls" id="a_controls">
            <span class="btn-group display_none" id="admin_controls">
                <a href="#" id="editing-btn" class="" onclick="editing()">Добавление</a>
                <a href="#" id="watching-btn" class="active" onclick="watching()">Просмотр</a>
            </span>
            <a href="#" id="logout-btn" onclick="doLogout()">Выход</a>
        </div>
        <div class="filter" id="filter">
            <label for="date_filter">Созданные начиная с...</label><br>
            <input type="date" id="date_filter">
            <button onclick="Api.filter()">Показать</button>
            <button onclick="Api.resetFilter()">Сбросить</button>
        </div>


        
<div id="modal-wrapper" class="modal-wrapper hidden">
    <%--<div class="backdrop" onclick="closeModal()"></div>--%>
    <div class="modal">
        <div class="modal-header">  
            <div id="scaffolding_name_header"></div>
            <a href="#" class="close-modal" onclick="closeModal()">X</a>
        </div>
        <div class="modal-content">
            <div class="chat_author display_none">Разместил: <span id="chat_author"></span></div>
            <div id="messages"></div>
        </div>
    </div>
</div>
    <div id="login-page" class="display_none">    
        <div class="login-form">
            <h1>Вход</h1>
            <input type="text" id="login" name="login" placeholder="Логин">
            <input type="password" id="password" name="password" placeholder="Пароль">
            <button onclick="doLogin(document.getElementById('login').value, document.getElementById('password').value)">Войти</button>
        </div>
    </div>

    <script src="assets/js/components/map.js"></script>
    <script src="assets/js/helpers.js"></script>
    <script src="assets/js/views.js"></script>
    <script src="assets/js/api.js"></script>
    <script src="assets/js/websocket.js"></script>
    <script src="assets/js/handlers.js"></script>
    <script src="assets/js/state.js"></script>
    <script src="assets/js/main.js"></script>

    <div id="svgResult"></div>

    <script>
        if (!isChrome) {
            document.getElementsByTagName("body")[0].innerHTML = 'Пожалуйста, для работы воспользуйтесь браузером Google Chrome на компьютере'
        }
        if (!Authorization) {
            console.log("НЕелогин");
            document.getElementById("login-page").classList.remove("display_none");
        }

        
        if (["7", "2"].indexOf(account.role) !=- 1) {
            document.getElementById("admin_controls").classList.remove("display_none");
        } else {
            State.editing = false;
        }



        var scaffoldingMap = new Map("map", onCellClick)
        SVGreplacer()
        function onCellClick(el, row, col, i) {
            console.log(el, row, col, i);

            if (el.classList.contains('clicked')) {
                //el.classList.remove('clicked');
            } else {
                // el.classList.add('clicked');
            }
        }
    </script>

</body>

</html>