function SVGreplacer() {
    [].forEach.call(document.getElementsByClassName("img-to-svg-replace"), imgEl => {        
        get(imgEl.getAttribute("src")).then(res => {
            imgEl.outerHTML = `<div class="replaced-svg">${res}</div>`;
        });
    })

}


function get(url, headersList) {
    return new Promise((resolved, rejected) => {
        var newXHR = new XMLHttpRequest();
        newXHR.open('GET', url);
        newXHR.setRequestHeader('Authorization', Authorization);
        if (headersList) Object.keys(headersList).forEach(key => {
            newXHR.setRequestHeader(key, headersList[key]);
        })
        newXHR.addEventListener('load', response => {
            if (String(response.target.status)[0] == "2")
                resolved(response.target.response);
            else
                rejected(response.target.response);
        });
        newXHR.send();
    })
}

function post(url, body, headersList) {
    var formData = new FormData();
    if (body) Object.keys(body).forEach(key => {
        formData.append(key, body[key]);
    })

    return new Promise((resolved, rejected) => {
        var newXHR = new XMLHttpRequest();
        newXHR.addEventListener('load', response => {
            if (String(response.target.status)[0] == "2")
                resolved(response.target.response);
            else
                rejected(response.target.response);
        });

        newXHR.open('POST', url);

        newXHR.setRequestHeader('Authorization', Authorization);
        if (headersList) Object.keys(headersList).forEach(key => {
            newXHR.setRequestHeader(key, headersList[key]);
        })

        newXHR.send(formData);
    })
}

function utob(str) {
    return btoa(encodeURIComponent(str).replace(/%([0-9A-F]{2})/g,
        function toSolidBytes(match, p1) {
            return String.fromCharCode('0x' + p1);
        }));
}

function btou(str) {
    return decodeURIComponent(atob(str).split('').map(function (c) {
        return '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2);
    }).join(''));
}


// Замыкание
(function () {
    /**
     * Корректировка округления десятичных дробей.
     *
     * @param {String}  type  Тип корректировки.
     * @param {Number}  value Число.
     * @param {Integer} exp   Показатель степени (десятичный логарифм основания корректировки).
     * @returns {Number} Скорректированное значение.
     */
    function decimalAdjust(type, value, exp) {
        // Если степень не определена, либо равна нулю...
        if (typeof exp === 'undefined' || +exp === 0) {
            return Math[type](value);
        }
        value = +value;
        exp = +exp;
        // Если значение не является числом, либо степень не является целым числом...
        if (isNaN(value) || !(typeof exp === 'number' && exp % 1 === 0)) {
            return NaN;
        }
        // Сдвиг разрядов
        value = value.toString().split('e');
        value = Math[type](+(value[0] + 'e' + (value[1] ? (+value[1] - exp) : -exp)));
        // Обратный сдвиг
        value = value.toString().split('e');
        return +(value[0] + 'e' + (value[1] ? (+value[1] + exp) : exp));
    }

    // Десятичное округление к ближайшему
    if (!Math.round10) {
        Math.round10 = function (value, exp) {
            return decimalAdjust('round', value, exp);
        };
    }
    // Десятичное округление вниз
    if (!Math.floor10) {
        Math.floor10 = function (value, exp) {
            return decimalAdjust('floor', value, exp);
        };
    }
    // Десятичное округление вверх
    if (!Math.ceil10) {
        Math.ceil10 = function (value, exp) {
            return decimalAdjust('ceil', value, exp);
        };
    }
})();