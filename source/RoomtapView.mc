import Toybox.Application.Storage;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.Time;
import Toybox.WatchUi;

class RoomtapView extends PhoneView {
    private var items as Array<Appliance> = [];
    private var page as Number = 0;
    private var preview as Boolean = false;
    private var changing as Boolean = false;
    private var status as String = "";
    private var refreshAt as Number = 0;
    private var timer as Timer.Timer;

    function initialize() {
        PhoneView.initialize();
        timer = new Timer.Timer();
    }

    function onShow() as Void {
        listen();
        timer.start(method(:tick),1000,true);
        if (!preview && Storage.getValue("paired") != null) { refresh(); }
    }

    function onHide() as Void {
        timer.stop();
        unplug();
        changing = false;
        if (!preview) { items = []; }
    }

    function tick() as Void {
        if (preview) { return; }
        expire(16);
        if (waiting == 0 && items.size() > 0 && Time.now().value() >= refreshAt) { refresh(); }
    }

    function refresh() as Void {
        if (preview || waiting != 0) { return; }
        changing = false;
        status = "";
        ask("sync",{});
        WatchUi.requestUpdate();
    }

    function failed() as Void {
        items = [];
        status = changing ? "Check the device" : "Open Fieldpin on iPhone";
        changing = false;
        WatchUi.requestUpdate();
    }

    function received(packet as Reply) as Void {
        if (preview || !("home".equals(packet["op"]))) { failed(); return; }
        var rows = parseFavorites(packet["rows"]);
        var response = packet["state"];
        if (rows == null || session == 0 || rows.size() == 0) {
            items = [];
            status = "setup".equals(response) ? "Choose favorites in Fieldpin" :
                ("busy".equals(response) ? "Home is busy" : "Check Home in Fieldpin");
        } else {
            if (Storage.getValue("paired") == null) { Storage.setValue("paired",true); }
            items = rows;
            if (page >= rows.size()) { page = 0; }
            if (changing && "ok".equals(response)) { pulse(); }
            status = "ok".equals(response) ? "" : "Check device";
            refreshAt = Time.now().value() + 30;
        }
        changing = false;
        WatchUi.requestUpdate();
    }

    private function homeSymbol(dc as Dc, x as Number, y as Number, color as Number, bg as Number) as Void {
        paint(dc,color);
        dc.fillPolygon([[px(x-27),px(y-4)],[px(x),px(y-28)],[px(x+27),px(y-4)],
                        [px(x+27),px(y+23)],[px(x-27),px(y+23)]]);
        capsule(dc,x,y+3,38,20,bg);
        disc(dc,x+9,y+3,7,color);
    }

    private function empty(dc as Dc) as Void {
        disc(dc,195,66,43,ACCENT);
        homeSymbol(dc,195,66,BLACK,ACCENT);
        label(dc,195,147,title,"Roomtap",INK);
        if (waiting != 0) {
            label(dc,195,203,small,"Checking favorites",SUBTLE);
            button(dc,270,"Cancel",ACCENT);
            return;
        }
        fit(dc,195,196,349,small,status.length() == 0 ? "Open Fieldpin on iPhone" : status,SUBTLE);
        button(dc,257,status.length() == 0 ? "Connect" : "Retry",ACCENT);
        label(dc,195,327,small,"Try preview",INK);
    }

    private function device(dc as Dc, kind as Number, on as Boolean, active as Boolean) as Void {
        var fg = on ? BLACK : (active ? INK : SUBTLE);
        var bg = on ? ACCENT : WELL;
        var x = 195;
        var y = 185;
        if (on) { disc(dc,x,y,75,0x3C3017); }
        disc(dc,x,y,66,bg);
        if (kind == 1) {
            disc(dc,x,y-6,25,fg);
            disc(dc,x,y-6,19,bg);
            capsule(dc,x,y+16,25,9,fg);
            capsule(dc,x,y+28,19,6,fg);
            if (on) {
                line(dc,x,y-46,x,y-38,5,fg);
                line(dc,x-32,y-34,x-26,y-28,5,fg);
                line(dc,x+32,y-34,x+26,y-28,5,fg);
                line(dc,x-43,y-6,x-35,y-6,5,fg);
                line(dc,x+43,y-6,x+35,y-6,5,fg);
            }
        } else if (kind == 2) {
            disc(dc,x,y,10,fg);
            disc(dc,x+6,y-23,14,fg);
            disc(dc,x-23,y-6,14,fg);
            disc(dc,x-6,y+23,14,fg);
            disc(dc,x+23,y+6,14,fg);
            disc(dc,x,y,5,bg);
        } else {
            paint(dc,fg);
            dc.setPenWidth(px(7));
            dc.drawArc(px(x),px(y+4),px(29),Graphics.ARC_COUNTER_CLOCKWISE,125,55);
            capsule(dc,x,y-16,7,36,fg);
        }
    }

    function onUpdate(dc as Dc) as Void {
        begin(dc);
        var count = items.size();
        if (count == 0) { empty(dc); return; }
        var item = items[page];
        var countText = (page+1).toString()+"/"+count.toString();
        var heading = preview ? "Preview "+countText : (waiting != 0 ? (changing ? "Sending" : "Updating") :
            (status.length() > 0 ? status : countText));
        fit(dc,195,40,197,small,heading,preview || status.length() > 0 ? ACCENT : SUBTLE);
        fit(dc,195,83,255,body,item.name,INK);
        if (count > 1) {
            for (var a = -1; a <= 1; a += 2) {
                var x = 195 + a*156;
                line(dc,x-a*8,177,x,186,4,SUBTLE);
                line(dc,x-a*8,195,x,186,4,SUBTLE);
            }
        }
        if (item.kind >= 5) {
            disc(dc,195,147,14,0x40341E);
            disc(dc,195,147,7,ACCENT);
            fit(dc,195,208,340,title,item.reading,INK);
            label(dc,195,266,small,"Sensor",SUBTLE);
            if (!preview) { button(dc,320,"Refresh",ACCENT); }
            return;
        }
        device(dc,item.kind,item.power == 1,item.power >= 0);
        var detail = (item.adjustable() && item.power == 1 && item.level > 0)
            ? item.level.toString()+"%" : item.reading;
        fit(dc,195,item.adjustable() ? 284 : 295,258,body,detail,item.power == 1 ? ACCENT : INK);
        if (item.adjustable()) {
            var end = 111 + (item.power == 1 ? item.level*168/100 : 0);
            capsule(dc,195,323,180,12,WELL);
            if (end > 111) { line(dc,111,323,end,323,12,ACCENT); }
            disc(dc,end,323,11,INK);
        }
    }

    function move(amount as Number) as Void {
        if (items.size() == 0 || changing) { return; }
        page = (page+amount+items.size()) % items.size();
        WatchUi.requestUpdate();
    }

    private function sample() as Void {
        if (waiting != 0) { return; }
        preview = true;
        page = 0;
        items = [new Appliance("Desk lamp",1,1,72,"On"), new Appliance("Ceiling fan",2,0,-1,"Off"),
                 new Appliance("Studio",5,-1,-1,"21.5°C")];
        WatchUi.requestUpdate();
    }

    private function setState(brightness as Number) as Void {
        if (waiting != 0 || items.size() == 0) { return; }
        var current = items[page];
        if (current.power < 0) { refresh(); return; }
        if (brightness > 0 && !current.adjustable()) { return; }
        var desired = brightness > 0 ? 1 : 1-current.power;
        if (preview) {
            current.power = desired;
            current.reading = desired == 1 ? "On" : "Off";
            if (brightness > 0) { current.level = brightness; }
            pulse();
        } else if (session > 0) {
            changing = true;
            ask(brightness > 0 ? "level" : "power",{"i"=>page,"x"=>brightness > 0 ? brightness : desired});
        }
        WatchUi.requestUpdate();
    }

    function primary() as Void {
        if (items.size() == 0) { refresh(); }
        else { setState(0); }
    }

    function tap(x as Number,y as Number) as Void {
        if (items.size() == 0) {
            if (waiting > 0) {
                if (y > 224 && y < 314 && x >= 85 && x <= 305) { transportError(waiting); }
            } else if (y >= 300) { sample(); }
            else if (y > 212 && x >= 85 && x <= 305) { refresh(); }
        } else if (y < 111) {
            if (preview) { back(); } else { refresh(); }
        } else if (x < 92 && y < 270) { move(-1); }
        else if (x > 298 && y < 270) { move(1); }
        else if (y >= 299 && items[page].adjustable()) { setState(brightnessAt(x)); }
        else if (items[page].power < 0) { refresh(); }
        else if (y <= 259 && (x-195)*(x-195)+(y-185)*(y-185) <= 77*77) { setState(0); }
    }

    function back() as Boolean {
        if (!preview) { return false; }
        items = [];
        preview = false;
        status = "";
        WatchUi.requestUpdate();
        return true;
    }
}
