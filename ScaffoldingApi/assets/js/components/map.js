lastX = -123123;
lastY = -12355;
class Map {
    constructor(mapContainerSelector, onCellClick) {
        this.pinsLayer = new PinsLayer(1080);

        this.grid = new Grid(24, 1920, 1080, 0, onCellClick)
        this.grid2 = new Grid(24, 1920, 1080, 1, onCellClick)
        this.grid3 = new Grid(24, 1920, 1080, 2, onCellClick)
        this.points = [];
        this.mapContainer = document.getElementById(mapContainerSelector);
        this.mapScale = 1;
        this.mapOffsetX = 0;
        this.mapOffsetY = 0;
        this.startMapOffsetX = 0;
        this.startMapOffsetY = 0;
        this.moveStartOffsetX = 0;
        this.moveStartOffsetY = 0;
        this.moving = false;
        this.sheet = document.head.appendChild(document.createElement('style'))


        document.getElementsByTagName("html")[0].addEventListener("mousewheel", this.MouseWheelHandler.bind(this), false);
        document.getElementsByTagName("html")[0].addEventListener("DOMMouseScroll", this.MouseWheelHandler.bind(this), false);
        // document.getElementsByTagName("html")[0].addEventListener("mouseup", this.MouseWheelHandler.bind(this), false);
        document.getElementsByTagName("html")[0].addEventListener("mousemove", this.mouseMoveHandler.bind(this), false);
        // this.mapContainer.addEventListener("click", e => {
        //     //console.log(e)
        //     //this.pinsLayer.click(e) 
        // }, false);
        document.getElementsByClassName("app-wrapper")[0].addEventListener("mousedown", e => {
            e.preventDefault();
            this.moving = true;
            this.moveStartOffsetX = e.clientX;
            this.moveStartOffsetY = e.clientY;
            this.startMapOffsetX = this.mapOffsetX;
            this.startMapOffsetY = this.mapOffsetY;
        }, false);
        document.getElementsByClassName("app-wrapper")[0].addEventListener("mouseup", e => {
            e.preventDefault();
            this.moving = false;
        }, false);

        Api.getSessid()
            .then(res => {
                account = JSON.parse(res);
                initWebsocket();
                return Api.getChatlist(account.user_id);
            })
            .then(res => {
                JSON.parse(res).forEach(chat => {
                    //console.log(chat);

                    let coords = chat.chat_name.split(";")

                    this.pinsLayer.placePin(coords[0], coords[1], chat.chat_id, "", "", chat.scaffolding_name)
                })
            })
            .catch(err => console.error(err));
    }

    mouseMoveHandler(e) {
        if (e.clientX == lastX || e.clientY == lastY) return;
        lastX = e.clientX
        lastY = e.clientY
        e.preventDefault();
        if (this.moving) {
            this.grid.blockClick();
            this.grid2.blockClick();
            this.grid3.blockClick();
            this.pinsLayer.blockClick();
            this.mapOffsetX = this.startMapOffsetX + 1 / this.mapScale * (e.clientX - this.moveStartOffsetX);
            this.mapOffsetY = this.startMapOffsetY + 1 / this.mapScale * (e.clientY - this.moveStartOffsetY);
            this.transform();
            this.grid.move(this.mapScale, this.mapOffsetX, this.mapOffsetY)
            this.grid2.move(this.mapScale, this.mapOffsetX, this.mapOffsetY)
            this.grid3.move(this.mapScale, this.mapOffsetX, this.mapOffsetY)
            this.pinsLayer.move(this.mapScale, this.mapOffsetX, this.mapOffsetY)
        }
    }

    scaleMap(scale) {
        this.mapScale *= 1 + scale;
        // this.mapOffsetX = clientX // 0.05 * (window.outerWidth / 2 - clientX);
        // this.mapOffsetY = clientY // 0.05 * (window.outerHeight / 2 - clientY);
        this.transform();
        this.grid.scale(this.mapScale, this.mapOffsetX, this.mapOffsetY)
        this.grid2.scale(this.mapScale, this.mapOffsetX, this.mapOffsetY)
        this.grid3.scale(this.mapScale, this.mapOffsetX, this.mapOffsetY)
        this.pinsLayer.scale(this.mapScale, this.mapOffsetX, this.mapOffsetY)
        document.getElementById("gridOverlay").style.opacity = (this.mapScale - 0.7) / 8
        this.sheet.innerHTML = `#gridOverlay svg line { stroke-width: ${1/this.mapScale}px; }`
    }

    MouseWheelHandler(e) {
        e.preventDefault();
        // cross-browser wheel delta
        var e = window.event || e; // old IE support
        var delta = Math.max(-1, Math.min(1, (e.wheelDelta || -e.detail)));
        if (delta > 0) {
            this.scaleMap(0.1, e.clientX, e.clientY)
        } else {
            this.scaleMap(-0.1, e.clientX, e.clientY)
        }
        //this.grid.draw(this.mapScale, this.mapOffsetX, this.mapOffsetY);
    }

    transform() {
        this.mapContainer.setAttribute("style", `
            transform:scale(${this.mapScale}) translate(${this.mapOffsetX}px,${this.mapOffsetY}px);
        `);
    }
}

class Grid {
    constructor(metersPerCell, container_width, container_height, grid_levels, callback) {
        this.svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        this.svg.setAttribute('width', 1192000);
        this.svg.setAttribute('height', 1108000);

        // this.svg.addEventListener("click", e => {
        //     this.click(e)
        // }, false);

        this.sheet = document.head.appendChild(
            document.createElement('style')
        ).sheet

        this.firstPoint = {
            x: 59.008598,
            y: 53.453816
        }
        this.cell_GEO_size = {
            x: 0.0003605286343612321,
            y: 0.00021501562499998128
        };

        this.mapScale = 1;
        this.metersPerCell = metersPerCell;
        this.container_width = container_width;
        this.container_height = container_height;
        this.grid_levels = grid_levels;
        this.callback = callback;
        this.gridContainer = document.getElementById('grid');
        this.pixelsPerMeter = 0.353;
        this.offsetX = 0;
        this.offsetY = 0;
        this.cell_size = this.pixelsPerMeter * this.metersPerCell
        this.clickBlocked = false;


        this.drawGrid(1);
    }
    blockClick() {
        this.clickBlocked = true;
    }
    // click(e) {
    //     if (!this.clickBlocked) {
    //         console.log(`${e.offsetX / this.mapScale / this.cell_size * this.cell_GEO_size.x + this.firstPoint.x}; ${this.firstPoint.y - (e.offsetY / this.mapScale / this.cell_size * this.cell_GEO_size.y)}`);
    //     } else {
    //         this.clickBlocked = false;
    //     }
    // }
    move(mapScale, offsetX, offsetY) {
        this.offsetX = mapScale * offsetX + ((1 - mapScale) * window.innerWidth / 2);
        this.offsetY = mapScale * offsetY + ((1 - mapScale) * this.container_height / 2);
        this.gridContainer.style.transform = `translate(${this.offsetX}px,${this.offsetY}px)`
    }

    scale(mapScale, offsetX, offsetY) {
        //this.sheet.insertRule(`svg line { stroke-width: 1px; }`, this.sheet.cssRules.length)
        // console.log(`svg line { stroke-width: ${mapScale}px; }`)

        this.mapScale = mapScale;
        this.drawGrid(mapScale);
        this.move(mapScale, offsetX, offsetY)
        this.gridContainer.style.opacity = (mapScale - 1) / 8
        document.getElementsByClassName("schema-back-scale")[0].style.opacity = (mapScale - 1) / 8
        document.getElementsByClassName("schema-back-scale2")[0].style.opacity = (mapScale - 1) / 8

    }

    drawLine(x1, y1, x2, y2) {
        var line = document.createElementNS('http://www.w3.org/2000/svg', 'line');
        line.setAttribute('x1', x1);
        line.setAttribute('y1', y1);
        line.setAttribute('x2', x2);
        line.setAttribute('y2', y2);
        line.setAttribute('stroke', 'rgba(0,0,0,0.33334)');
        line.setAttribute('stroke-width', 1);
        return line;
    }

    drawGrid(mapScale) {
        this.svg.innerHTML = '';
        //this.container.innerHTML = '';
        this.min_cell_size = this.pixelsPerMeter * this.metersPerCell * mapScale;
        let i = this.grid_levels;
        var cell_size = this.min_cell_size * (4 ** i);
        let c = 0;
        for (var x = 0; x <= this.container_width * mapScale; x += cell_size) {
            this.svg.appendChild(this.drawLine(x, 0, x, this.container_height * mapScale));
        }

        for (var y = 0; y <= this.container_height * mapScale; y += cell_size) {
            this.svg.appendChild(this.drawLine(0, y, this.container_width * mapScale, y));
        }

        this.gridContainer.appendChild(this.svg);
    }
}

class PinsLayer {
    constructor(container_height) {
        this.container_height = container_height;
        this.pinsContainer = document.getElementById("pins")
        this.pins = [];
        this.offsetY = 0;
        this.offsetX = 0;
        this.mapScale = 1;
        document.getElementsByClassName("app-wrapper")[0].addEventListener("click", e => {
            if (State.editing)
                this.click(e)
        }, false);

        this.clickBlocked = false;
    }
    clearPins(){
        this.pins.forEach(pin => {
            pin.HTMLelement.remove();
        });
        this.pins = [];
    }
    placePin(x, y, id, count, classString, name) {

        let pin = new Pin(x, y, id, count, classString, name);
        this.pins.push(pin);
        this.pinsContainer.appendChild(pin.HTMLelement);

        pin.placePin(pin.initial_x * this.mapScale, pin.initial_y * this.mapScale)
        return pin;
    }

    blockClick() {
        this.clickBlocked = true;
    }

    click(e) {
        //this.placePin(e.offsetX / this.mapScale, e.offsetY / this.mapScale.mapScale, 0, 6)

        if (!this.clickBlocked) {
            //console.log(`${e.offsetX / this.mapScale / this.cell_size * this.cell_GEO_size.x + this.firstPoint.x}; ${this.firstPoint.y - (e.offsetY / this.mapScale / this.cell_size * this.cell_GEO_size.y)}`);
            this.addScaff(e.offsetX / this.mapScale, e.offsetY / this.mapScale)
        } else {
            this.clickBlocked = false;
        }
    }
    addScaff(x, y) {        
        let pin = this.placePin(x, y, 0, "", "blue");
        let modal = new Modal(pin, (data) => {
            Api.addScaff(`${x};${y}`, data.name, data.date)
                .then(() => {
                    modal.dismiss();
                })
                .catch((err) => console.error(err))
        });
    }
    move(mapScale, offsetX, offsetY) {
        this.offsetX = mapScale * offsetX + ((1 - mapScale) * window.innerWidth / 2);
        this.offsetY = mapScale * offsetY + ((1 - mapScale) * this.container_height / 2);
        this.pinsContainer.style.transform = `translate(${this.offsetX}px,${this.offsetY}px)`

        this.pins.forEach(pin => {
            pin.placePin(pin.initial_x * mapScale, pin.initial_y * mapScale)
        });
    }
    scale(mapScale, offsetX, offsetY) {
        //this.sheet.insertRule(`svg line { stroke-width: 1px; }`, this.sheet.cssRules.length)
        // console.log(`svg line { stroke-width: ${mapScale}px; }`)

        this.mapScale = mapScale;
        this.pins.forEach(pin => {
            pin.placePin(pin.initial_x * mapScale, pin.initial_y * mapScale)
        });
        this.move(mapScale, offsetX, offsetY)

    }
}

class Pin {
    constructor(x, y, id, count, classString, name) {
        if (name)
            this.name = name
        else
            this.name = "Строительные леса " + id;

        this.x = x;
        this.y = y;
        this.initial_x = x;
        this.initial_y = y;
        this.id = id;
        this.count = count;

        this.HTMLelement = document.createElement("p")
        this.HTMLelement.classList.add('hidden')
        if (classString) this.HTMLelement.classList.add(classString)
        this.HTMLelement.setAttribute('id', "pin-" + id)
        this.HTMLelement.setAttribute('title', this.name)
        this.HTMLelement.innerText = count;
        this.placePin(x, y)
        setTimeout(() => {
            this.HTMLelement.classList.remove('hidden')
        }, Math.random() * 100)

        this.HTMLelement.addEventListener("click", (e) => {
            if (!State.editing) {

                Api.loadChat(e.target.getAttribute('id').split('pin-')[1]);
                document.getElementById('modal-wrapper').classList.add('hidden')

                setTimeout(() => {
                    document.getElementById("scaffolding_name_header").innerHTML = this.name? this.name : "Строительные леса";
                    document.getElementById('modal-wrapper').classList.remove('hidden')
                }, 200);
            }
        })
    }

    placePin(x, y) {
        this.x = x;
        this.y = y;
        this.HTMLelement.style.top = y + "px"
        this.HTMLelement.style.left = x + "px"
    }

}