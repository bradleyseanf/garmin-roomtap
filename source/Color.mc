import Toybox.Lang;
import Toybox.Math;

// A single bounded integer carries hue (0...359) and saturation (0...100).
// The phone keeps the entity id, capability checks and service selection.
const NO_COLOR = -1;
const UNSET_COLOR = -2;
const WHEEL_X = 195;
const WHEEL_Y = 183;
const WHEEL_RADIUS = 116;

function near(x as Number, y as Number, cx as Number, cy as Number, radius as Number) as Boolean {
    var dx = x-cx;
    var dy = y-cy;
    return dx*dx+dy*dy <= radius*radius;
}

function wheelPoint(x as Number, y as Number) as Number {
    var dx = x-WHEEL_X;
    var dy = WHEEL_Y-y;
    var distance = Math.sqrt(dx*dx+dy*dy);
    if (distance < 5) { return 0; }
    var angle = Math.round(Math.atan2(dy,dx)*180.0f/Math.PI).toNumber();
    var saturation = Math.round(distance*100.0f/WHEEL_RADIUS).toNumber();
    return ((angle+360)%360)*101+(saturation > 100 ? 100 : saturation);
}

function colorX(packed as Number) as Number {
    return WHEEL_X + Math.round(Math.cos((packed/101)*Math.PI/180.0f)*(packed%101)*WHEEL_RADIUS/100).toNumber();
}

function colorY(packed as Number) as Number {
    return WHEEL_Y - Math.round(Math.sin((packed/101)*Math.PI/180.0f)*(packed%101)*WHEEL_RADIUS/100).toNumber();
}

function channel(hue as Number, saturation as Number) as Number {
    var k = (hue+300)%360;
    if (k > 120) { k = 240-k; }
    if (k < 0) { return 255; }
    if (k > 60) { k = 60; }
    return 255-(saturation*k*255+3000)/6000;
}

function wheelInk(packed as Number) as Number {
    var hue = packed/101;
    var saturation = packed%101;
    return (channel(hue,saturation)<<16)|(channel(hue+240,saturation)<<8)|channel(hue+120,saturation);
}

function applyColors(items as Array<Appliance>, data as Object?) as Void {
    if (!(data instanceof Array) || data.size() != items.size()) { return; }
    for (var i = 0; i < items.size(); i++) {
        var value = integer(data[i] as Object?);
        if (value != null && value >= UNSET_COLOR && value < 36360 && items[i].adjustable()) {
            items[i].color = value;
        }
    }
}
