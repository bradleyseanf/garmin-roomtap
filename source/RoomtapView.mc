import Toybox.System;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.Time;
import Toybox.WatchUi;

// Early touch devices use tap and hold events without a native drag API.
enum TouchPhase { TOUCH_BEGIN, TOUCH_MOVE, TOUCH_END }

enum LightPanel { FAVORITES, CHOOSE_LEVEL, CHOOSE_COLOR, LEVEL, HUE, SATURATION }

class RoomtapView extends PhoneView {
    private var items as Array<Appliance> = [];
    private var page as Number = 0;
    private var changing as Boolean = false;
    private var status as String = "";
    private var refreshAt as Number = 0;
    private var timer as Timer.Timer;

    private var choice as Number = NO_COLOR;
    private var wheel as WatchUi.BitmapResource?;
    private var swatch as WatchUi.BitmapResource?;
    private var dimming as Boolean = false;
    private var picking as Boolean = false;
    private var held as Boolean = false;
    private var pendingLevel as Number = 0;
    private var ignoreUntil as Number = 0;
    private var panel as LightPanel = FAVORITES;
    private var buttonsOnly as Boolean;

    private function resetTouch() as Void {
        panel = FAVORITES;
        dimming = false;
        pendingLevel = 0;
        picking = false;
        held = false;
        choice = NO_COLOR;
        wheel = null;
    }

    private function recent() as Boolean {
        return ignoreUntil != 0 && System.getTimer()-ignoreUntil < 0;
    }

    private function suppressFollowup() as Void {
        ignoreUntil = System.getTimer()+260;
    }

    function initialize() {
        PhoneView.initialize();
        timer = new Timer.Timer();
        var settings = System.getDeviceSettings();
        buttonsOnly = (settings.inputButtons & System.BUTTON_INPUT_UP) != 0 && !settings.isTouchScreen;
    }

    function onShow() as Void {
        listen();
        timer.start(method(:tick),1000,true);
        if (System.getDeviceSettings().phoneConnected) { refresh(); }
    }

    function onHide() as Void {
        timer.stop();
        unplug();
        resetTouch();
        changing = false;
        items = [];
    }

    function tick() as Void {
        expire(16);
        if (panel == FAVORITES && !dimming && !picking && !held &&
            waiting == 0 && items.size() > 0 && Time.now().value() >= refreshAt) { refresh(); }
    }

    function refresh() as Void {
        if (waiting != 0) { return; }
        changing = false;
        status = "";
        ask("sync",{});
        WatchUi.requestUpdate();
    }

    function failed() as Void {
        resetTouch();
        items = [];
        status = changing ? "Check the device" : "Open Fieldpin on iPhone";
        changing = false;
        WatchUi.requestUpdate();
    }

    function received(packet as Reply) as Void {
        if (!("home".equals(packet["op"]))) { failed(); return; }
        // Never apply a draft to a different favorite after a list update.
        if (panel != FAVORITES) { resetTouch(); }
        var rows = parseFavorites(packet["rows"]);
        var response = packet["state"];
        pendingLevel = 0;
        if (rows == null || session == 0 || rows.size() == 0) {
            resetTouch();
            items = [];
            status = "setup".equals(response) ? "Open Controls in Fieldpin" :
                ("busy".equals(response) ? "Home is busy" : "Check Controls in Fieldpin");
        } else {
            applyColors(rows,packet["colors"]);
            if (choice >= 0 && (page >= rows.size() || page >= items.size() ||
                !rows[page].name.equals(items[page].name) || !rows[page].supportsColor())) {
                resetTouch();
            }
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
        fit(dc,195,196,349,small,status.length() == 0 ? "Open Controls in Fieldpin" : status,SUBTLE);
        button(dc,257,status.length() == 0 ? "Connect" : "Retry",ACCENT);
    }

    private function device(dc as Dc, kind as Number, on as Boolean, active as Boolean, tint as Number) as Void {
        var lightness = (tint>>16)*3+((tint>>8)&255)*6+(tint&255);
        var fg = on ? (lightness < 1000 ? INK : BLACK) : (active ? INK : SUBTLE);
        var bg = on ? tint : WELL;
        var x = 195;
        var y = 181;
        if (on) { disc(dc,x,y,75,(tint>>2)&0x3F3F3F); }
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
        if (choice >= 0) { colors(dc,item); return; }
        if (panel != FAVORITES) { lightSettings(dc,item); return; }
        var countText = (page+1).toString()+"/"+count.toString();
        var heading = waiting != 0 ? (changing ? "Sending" : "Updating") :
            (status.length() > 0 ? status : countText);
        fit(dc,195,40,197,small,heading,status.length() > 0 ? ACCENT : SUBTLE);
        fit(dc,195,83,255,body,item.name,INK);
        if (count > 1) {
            for (var a = -1; a <= 1; a += 2) {
                var x = 195 + a*156;
                if (buttonsOnly) {
                    line(dc,x-9,186-a*4,x,186+a*5,5,SUBTLE);
                    line(dc,x+9,186-a*4,x,186+a*5,5,SUBTLE);
                } else {
                    line(dc,x-a*8,177,x,186,4,SUBTLE);
                    line(dc,x-a*8,195,x,186,4,SUBTLE);
                }
            }
        }
        if (item.kind >= 5) {
            disc(dc,195,147,14,0x40341E);
            disc(dc,195,147,7,ACCENT);
            fit(dc,195,208,340,title,item.reading,INK);
            label(dc,195,266,small,"Sensor",SUBTLE);
            button(dc,320,"Refresh",ACCENT);
            return;
        }
        var lit = item.power == 1 || pendingLevel > 0;
        var tint = item.color >= 0 ? wheelInk(item.color) : ACCENT;
        device(dc,item.kind,lit,item.power >= 0,tint);
        if (item.supportsColor()) { lampBadge(dc); }
        var level = pendingLevel > 0 ? pendingLevel : (lit ? item.level : 0);
        var detail = item.adjustable() && level > 0 ? level.toString()+"%" : item.reading;
        fit(dc,195,item.adjustable() ? 279 : 295,258,body,detail,lit ? ACCENT : INK);
        if (item.adjustable()) {
            if (buttonsOnly) { fit(dc,195,322,243,small,"Hold UP to edit",SUBTLE); }
            else { slider(dc,318,level); }
        }
    }

    private function slider(dc as Dc, y as Number, level as Number) as Void {
        var end = 99+(level > 0 ? ((level-1)*192+49)/99 : 0);
        capsule(dc,195,y,206,14,RAIL);
        if (level > 0) {
            if (end > 99) { line(dc,99,y,end,y,14,ACCENT); }
            disc(dc,99,y,7,ACCENT);
        }
        disc(dc,end,y,dimming ? 20 : 15,INK);
    }

    private function lightSettings(dc as Dc, item as Appliance) as Void {
        fit(dc,195,61,245,small,item.name,SUBTLE);
        if (panel == LEVEL) {
            label(dc,195,114,body,"Brightness",INK);
            label(dc,195,172,title,pendingLevel.toString()+"%",ACCENT);
            slider(dc,229,pendingLevel);
            button(dc,301,item.power == 0 ? "Turn on" : "Apply",ACCENT);
        } else {
            if (panel == CHOOSE_LEVEL) { button(dc,151,"Brightness",ACCENT); }
            else { label(dc,195,150,body,"Brightness",INK); }
            if (panel == CHOOSE_COLOR) { button(dc,237,"Color",ACCENT); }
            else { label(dc,195,236,body,"Color",INK); }
            label(dc,195,316,small,"UP / DOWN",SUBTLE);
        }
    }

    private function lampBadge(dc as Dc) as Void {
        var image = swatch;
        if (image == null) {
            image = WatchUi.loadResource(Rez.Drawables.ColorSwatch) as WatchUi.BitmapResource;
            swatch = image;
        }
        disc(dc,245,229,25,BLACK);
        disc(dc,245,229,20,INK);
        dc.drawBitmap(px(245)-image.getWidth()/2,px(229)-image.getHeight()/2,image);
    }

    private function colors(dc as Dc, item as Appliance) as Void {
        var caption = item.name;
        if (panel == HUE) { caption = "Hue "+(choice/101).toString()+"°"; }
        if (panel == SATURATION) { caption = "Saturation "+(choice%101).toString()+"%"; }
        fit(dc,195,36,196,small,caption,INK);
        var image = wheel;
        if (image == null) {
            image = WatchUi.loadResource(Rez.Drawables.ColorWheel) as WatchUi.BitmapResource;
            wheel = image;
        }
        dc.drawBitmap(px(WHEEL_X)-image.getWidth()/2,px(WHEEL_Y)-image.getHeight()/2,image);
        var x = colorX(choice);
        var y = colorY(choice);
        var size = panel != FAVORITES ? 12 : (picking ? 21 : 15);
        disc(dc,x,y,size+2,BLACK);
        disc(dc,x,y,size,INK);
        disc(dc,x,y,size-5,wheelInk(choice));
        if (panel == HUE || panel == SATURATION) {
            var action = panel == HUE ? "Next" : (item.power == 0 ? "Turn on" : "Apply");
            capsule(dc,195,341,160,48,INK);
            label(dc,195,340,body,action,BLACK);
            return;
        }
        disc(dc,140,335,27,WELL);
        line(dc,132,327,148,343,4,INK);
        line(dc,148,327,132,343,4,INK);
        capsule(dc,229,335,104,54,INK);
        disc(dc,209,335,13,BLACK);
        disc(dc,209,335,11,wheelInk(choice));
        line(dc,232,334,241,343,5,BLACK);
        line(dc,241,343,256,326,5,BLACK);
    }

    private function sliderZone(x as Number,y as Number) as Boolean {
        return items.size() > 0 && items[page].adjustable() && x >= 45 && x <= 345 && y >= 274 && y <= 373;
    }

    private function openWheel() as Void {
        if (items.size() == 0 || waiting != 0 || !items[page].supportsColor()) { return; }
        var color = items[page].color;
        choice = color >= 0 ? color : 0;
        pulse();
        WatchUi.requestUpdate();
    }

    private function confirmColor() as Void {
        if (choice < 0 || waiting != 0 || items.size() == 0 || session <= 0) { return; }
        var value = choice;
        resetTouch();
        if (items[page].supportsColor()) {
            changing = true;
            ask("color",{"i"=>page,"x"=>value});
        }
        WatchUi.requestUpdate();
    }

    function usesKeyEditor() as Boolean { return buttonsOnly; }

    // Hold UP for light controls. All intermediate edits stay local until
    // SELECT on Apply. BACK discards the entire draft, including its hue.
    function openSettings() as Boolean {
        if (!usesKeyEditor()) { return false; }
        if (panel != FAVORITES) { return back(); }
        if (waiting != 0 || changing || dimming || picking || held || choice >= 0) { return true; }
        if (items.size() == 0 || !items[page].adjustable()) {
            refresh();
            return true;
        }
        var item = items[page];
        panel = item.supportsColor() ? CHOOSE_LEVEL : LEVEL;
        pendingLevel = item.level > 0 ? item.level : 1;
        WatchUi.requestUpdate();
        return true;
    }

    function stepKey(up as Boolean) as Void {
        if (waiting != 0 || changing || dimming || picking || held) { return; }
        if (panel == FAVORITES) { move(up ? -1 : 1); return; }
        var step = up ? 1 : -1;
        if (panel == LEVEL) {
            pendingLevel = stepPercent(pendingLevel,step*5,1);
        } else if (panel == HUE) {
            var hue = (choice/101+360+step*15)%360;
            var saturation = choice%101;
            choice = hue*101+(saturation > 0 ? saturation : 100);
        } else if (panel == SATURATION) {
            choice = (choice/101)*101+stepPercent(choice%101,step*5,0);
        } else {
            panel = panel == CHOOSE_LEVEL ? CHOOSE_COLOR : CHOOSE_LEVEL;
        }
        WatchUi.requestUpdate();
    }

    private function stepPercent(value as Number, delta as Number, minimum as Number) as Number {
        value += delta;
        return value < minimum ? minimum : (value > 100 ? 100 : value);
    }

    private function selectSetting() as Void {
        if (panel == CHOOSE_LEVEL) { panel = LEVEL; }
        else if (panel == CHOOSE_COLOR) {
            pendingLevel = 0;
            panel = HUE;
            openWheel();
        } else if (panel == LEVEL) {
            var value = pendingLevel;
            resetTouch();
            setState(value);
        } else if (panel == HUE) { panel = SATURATION; }
        else if (panel == SATURATION) { confirmColor(); }
        WatchUi.requestUpdate();
    }

    function back() as Boolean {
        if (panel == FAVORITES && choice < 0 && !dimming) { return false; }
        var fromKeys = panel != FAVORITES;
        resetTouch();
        if (!fromKeys) { suppressFollowup(); }
        WatchUi.requestUpdate();
        return true;
    }

    function hold(x as Number,y as Number) as Boolean {
        if (panel != FAVORITES || y >= 390) { return true; }
        if (items.size() == 0 || waiting != 0 || choice >= 0 || recent()) { return false; }
        if (items[page].supportsColor() && near(x,y,195,185,84)) {
            held = true;
            openWheel();
            return true;
        }
        if (sliderZone(x,y)) { return drag(TOUCH_BEGIN,x,y); }
        return false;
    }

    function releaseTouch(x as Number,y as Number) as Boolean {
        if (held) {
            held = false;
            suppressFollowup();
            return true;
        }
        if (dimming || picking) { return drag(TOUCH_END,x,y); }
        return false;
    }

    // Only a drag starting on the track owns the slider. The thumb follows
    // every move locally. Lift sends one absolute level, even beyond the rail.
    function drag(kind as TouchPhase, x as Number, y as Number) as Boolean {
        if (panel != FAVORITES || (kind == TOUCH_BEGIN && y >= 390)) { return true; }
        if (items.size() == 0 || waiting != 0) { return false; }
        if (kind == TOUCH_BEGIN) {
            if (recent()) { return true; }
            if (choice >= 0) { picking = near(x,y,WHEEL_X,WHEEL_Y,WHEEL_RADIUS+14); }
            else { dimming = sliderZone(x,y); }
        }
        if (picking) {
            choice = wheelPoint(x,y);
            if (kind == TOUCH_END) {
                picking = false;
                suppressFollowup();
            }
        } else if (dimming) {
            pendingLevel = brightnessAt(x);
            if (kind == TOUCH_END) {
                dimming = false;
                suppressFollowup();
                setState(pendingLevel);
            }
        } else { return choice >= 0 || recent(); }
        WatchUi.requestUpdate();
        return true;
    }

    function flick(x as Number,y as Number,direction as Number) as Boolean {
        if (panel != FAVORITES) { return true; }
        if (dimming || picking) { return drag(TOUCH_END,x,y); }
        if (y >= 390 || choice >= 0 || recent()) { return true; }
        if (sliderZone(x,y) && ((direction >= 50 && direction <= 130) ||
                               (direction >= 230 && direction <= 310))) {
            suppressFollowup();
            setState(brightnessAt(x));
            return true;
        }
        return false;
    }

    // A quick swipe may arrive without coordinates. Keep vertical gestures
    // and the arrows for paging. Never turn on a lamp from a direction alone.
    function swipe(direction as WatchUi.SwipeDirection) as Void {
        if (panel != FAVORITES || recent() || items.size() == 0 || waiting != 0 || dimming || picking) { return; }
        var horizontal = direction == WatchUi.SWIPE_LEFT || direction == WatchUi.SWIPE_RIGHT;
        var reverse = direction == WatchUi.SWIPE_LEFT || direction == WatchUi.SWIPE_UP;
        if (choice >= 0) {
            var delta = reverse ? -25 : 25;
            choice = wheelPoint(colorX(choice)+(horizontal ? delta : 0),
                                colorY(choice)+(horizontal ? 0 : delta));
            WatchUi.requestUpdate();
        } else if (horizontal && items[page].adjustable()) {
            if (items[page].power != 1) { return; }
            var step = stepPercent(items[page].level,reverse ? -10 : 10,1);
            if (step != items[page].level) { setState(step); }
        } else { move(reverse ? 1 : -1); }
    }

    function move(amount as Number) as Void {
        if (panel != FAVORITES || items.size() == 0 || changing || choice >= 0 || dimming || recent()) { return; }
        page = (page+amount+items.size()) % items.size();
        WatchUi.requestUpdate();
    }

    private function setState(brightness as Number) as Void {
        if (waiting != 0 || items.size() == 0 || session <= 0) { return; }
        var current = items[page];
        if (current.power < 0) { refresh(); return; }
        if (brightness > 0 && !current.adjustable()) { return; }
        pendingLevel = brightness;
        changing = true;
        ask(brightness > 0 ? "level" : "power",{"i"=>page,"x"=>brightness > 0 ? brightness : 1-current.power});
        WatchUi.requestUpdate();
    }

    function primary() as Void {
        if (panel != FAVORITES) { selectSetting(); }
        else if (choice >= 0) { confirmColor(); }
        else if (buttonsOnly && items.size() == 0 && waiting > 0) { transportError(waiting); }
        else if (items.size() == 0) { refresh(); }
        else if (!dimming) { setState(0); }
    }

    function tap(x as Number,y as Number) as Void {
        if (panel != FAVORITES || y >= 390 || recent() || dimming || picking || held) { return; }
        if (items.size() == 0) {
            if (waiting > 0) {
                if (y > 224 && y < 314 && x >= 85 && x <= 305) { transportError(waiting); }
            } else if (y > 212 && y < 310 && x >= 76 && x <= 314) { refresh(); }
        } else if (choice >= 0) {
            if (y >= 308 && x >= 96 && x <= 174) { back(); }
            else if (y >= 308 && x >= 175 && x <= 304) { confirmColor(); }
            else if (near(x,y,WHEEL_X,WHEEL_Y,WHEEL_RADIUS+10)) {
                choice = wheelPoint(x,y);
                WatchUi.requestUpdate();
            }
        } else if (y < 103) {
            refresh();
        } else if (x < 92 && y < 270) { move(-1); }
        else if (x > 298 && y < 270) { move(1); }
        else if (sliderZone(x,y)) { setState(brightnessAt(x)); }
        else if (items[page].power < 0) { refresh(); }
        else if (items[page].supportsColor() && near(x,y,245,229,33)) { openWheel(); }
        else if (near(x,y,195,185,78)) { setState(0); }
    }
}
