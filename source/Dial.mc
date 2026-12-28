import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Attention;

typedef Coord as Number or Float;

const BLACK = 0x030709;
const INK = 0xF5F7F4;
const SUBTLE = 0xB9C3C8;
const WELL = 0x1B2429;
const WARN = 0xFFA27B;
const RAIL = 0x39434A;

// The 64-color displays have four values per channel. The old control
// background and black otherwise map to the same shade on those panels.
function panelColor(color as Number) as Number {
    if (color == BLACK) { return 0x000000; }
    if (color == INK) { return 0xFFFFFF; }
    if (color == WELL || color == RAIL) { return 0x555555; }
    if (color == SUBTLE) { return 0xAAAAAA; }
    if (color == ACCENT) { return 0xFFFF55; }
    return color;
}

// All dimensions use a 390px design grid. Type is rasterized per device.
class Dial extends WatchUi.View {
    var small as Graphics.FontType;
    var body as Graphics.FontType;
    var title as Graphics.FontType;
    var scale as Float = 1.0f;
    private var compact as Boolean = false;

    function initialize() {
        View.initialize();
        small = WatchUi.loadResource(Rez.Fonts.Small) as Graphics.FontType;
        body = WatchUi.loadResource(Rez.Fonts.Body) as Graphics.FontType;
        title = WatchUi.loadResource(Rez.Fonts.Title) as Graphics.FontType;
    }

    function px(value as Coord) as Number {
        return (value * scale + 0.5).toNumber();
    }

    // Divide as integers so the first row outside the square maps to
    // 390 exactly. At 448px, dividing by the float scale yields 389.99997.
    function fromPixel(value as Number) as Number {
        return value * 390 / px(390);
    }

    function begin(dc as Dc) as Void {
        // Keep the square aligned to the top on Venu Sq 2 and X1. Their
        // extra rows are cleared here and excluded from touch targets.
        scale = dc.getWidth() / 390.0f;
        compact = dc.getWidth() <= 280;
        dc.setColor(INK, compact ? panelColor(BLACK) : BLACK);
        dc.clear();
        if (dc has :setAntiAlias) { dc.setAntiAlias(true); }
    }

    function paint(dc as Dc, color as Number) as Void {
        dc.setColor(compact ? panelColor(color) : color, Graphics.COLOR_TRANSPARENT);
    }

    function label(dc as Dc, x as Coord, y as Coord, font as Graphics.FontType, text as String, color as Number) as Void {
        paint(dc, color);
        dc.drawText(px(x), px(y), font, text,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function fit(dc as Dc, x as Coord, y as Coord, width as Coord, font as Graphics.FontType, text as String, color as Number) as Void {
        if (dc.getTextWidthInPixels(text, font) > px(width)) {
            font = small;
            var i = text.length();
            while (i > 0 && dc.getTextWidthInPixels(text, font) > px(width)) {
                i--;
                text = text.substring(0, i) + "…";
            }
        }
        label(dc, x, y, font, text, color);
    }

    function disc(dc as Dc, x as Coord, y as Coord, radius as Coord, color as Number) as Void {
        paint(dc, color);
        dc.fillCircle(px(x), px(y), px(radius));
    }

    function line(dc as Dc, x as Coord, y as Coord, x2 as Coord, y2 as Coord, width as Coord, color as Number) as Void {
        paint(dc, color);
        dc.setPenWidth(px(width));
        dc.drawLine(px(x), px(y), px(x2), px(y2));
    }

    function capsule(dc as Dc, x as Coord, y as Coord, w as Coord, h as Coord, color as Number) as Void {
        paint(dc, color);
        dc.fillRoundedRectangle(px(x-w/2), px(y-h/2), px(w), px(h), px(h/2));
    }

    function button(dc as Dc, y as Coord, text as String, color as Number) as Void {
        var w = dc.getTextWidthInPixels(text, body) / scale + 54;
        if (w < 152) { w = 152; }
        if (w > 254) { w = 254; }
        capsule(dc, 195, y, w, 69, color);
        fit(dc, 195, y-1, w-24, body, text, BLACK);
    }

    function pulse() as Void {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(45, 45)]);
        }
    }
}
