class Modal {
    constructor(pin, onclick) {
        this.pin = pin;
        this.HTMLelement = document.createElement("div");
        this.HTMLelement.classList.add('modal-wrapper');
        this.modal = document.createElement("div");
        this.modal.classList.add('modal');
        this.backdrop = document.createElement("div");
        this.backdrop.classList.add("backdrop")
        this.onclick = onclick;
        this.modal.innerHTML = `
            <div class="modal-header">
                Добавление строительных лесов
            </div>
            <div class="modal-body">
                <form>
                    <input type="text" id="scaffolding_name" placeholder="Название (не обязательно)">
                    <label for="attachment">Выберите документы по строительным лесам</label><br><br>
                    <input type="file" multiple="true" id="attachment">
                    <label for="date">Дата создания лесов *</label>
                    <input type="date" id="date">
                    <div id="error_msg"></div>
                    <!--input type="checkbox" id="demont">
                    <label for="demont">Это демонтированные леса</label-->
                </form>
                <div id="files"></div>
            </div>
            <div class="modal-controls">
                <button class="confirm">Разместить</button>
            </div>
        `;
        this.HTMLelement.appendChild(this.backdrop)
        this.HTMLelement.appendChild(this.modal)
        document.getElementsByTagName("body")[0].appendChild(this.HTMLelement)

        this.backdrop.addEventListener("click", (e) => {
            this.dismiss();
        })

        document.getElementsByClassName("confirm")[0].addEventListener("click", () => {
            let name = document.getElementById("scaffolding_name").value;
            let date = document.getElementById("date").value;
            if (date)
                onclick({ name: name, date: date })
            else
                document.getElementById("error_msg").innerHTML = "Введите дату";
        })
        document.getElementById("attachment").addEventListener("change", ()=>{
            let files = document.getElementById("attachment").files;
            let HTML = ''
            for (let i = 0; i < files.length; i++) {
                HTML += `
                    <div class="file">
                        <div class="file-name">${files[i].name}</div>
                    </div>
                `
            }
            
            document.getElementById("files").innerHTML = HTML
        }, false);

        
    }
    
    dismiss() {
        this.HTMLelement.outerHTML = '';
        this.backdrop.outerHTML = '';
        this.pin.HTMLelement.outerHTML = '';
    }
}