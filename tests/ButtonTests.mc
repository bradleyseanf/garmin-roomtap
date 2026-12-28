import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;

// Exercise the hardware controls even when tests run on a touch-only profile.
(:test)
class ButtonLight extends CheckLight {
    function initialize(color as Number) { CheckLight.initialize(color); }
    function usesKeyEditor() as Boolean { return true; }
}

(:test)
function buttonFavorites(logger as Logger) as Boolean {
    var view = new ButtonLight(NO_COLOR);
    view.stepKey(true); // Wrap from the lamp to the fan.
    view.stepKey(false);
    view.stepKey(false);
    Test.assertEqual(0,view.calls);
    view.primary();
    Test.assertEqual("power",view.lastOp);
    Test.assertEqual(1,view.index);
    Test.assertEqual(1,view.lastLevel);
    return true;
}

(:test)
function stageBrightness(logger as Logger) as Boolean {
    var view = new ButtonLight(NO_COLOR);
    Test.assert(view.openSettings());
    for (var i = 0; i < 24; i++) { view.stepKey(true); }
    Test.assertEqual(0,view.calls);
    view.primary();
    Test.assertEqual(1,view.calls);
    Test.assertEqual("level",view.lastOp);
    Test.assertEqual(100,view.lastLevel);
    Test.assertEqual(0,view.index);

    var off = new ButtonLight(NO_COLOR);
    off.received({"op"=>"home","state"=>"ok","rows"=>[["Desk",1,0,0,"Off"]]});
    off.openSettings();
    off.stepKey(false);
    Test.assertEqual(0,off.calls);
    off.primary();
    Test.assertEqual("level",off.lastOp);
    Test.assertEqual(1,off.lastLevel);
    return true;
}

(:test)
function stageHueAndSaturation(logger as Logger) as Boolean {
    var view = new ButtonLight(UNSET_COLOR);
    view.openSettings();
    view.stepKey(false); // Color
    view.primary();
    view.stepKey(false); // Wrap from white to hue 345.
    view.primary();
    view.stepKey(false); // 95% saturation
    view.tap(245,338);
    view.swipe(WatchUi.SWIPE_UP);
    Test.assertEqual(0,view.calls);
    view.primary();
    Test.assertEqual(1,view.calls);
    Test.assertEqual("color",view.lastOp);
    Test.assertEqual(345*101+95,view.lastLevel);
    Test.assertEqual(0,view.index);
    return true;
}

(:test)
function cancelLightDraft(logger as Logger) as Boolean {
    var view = new ButtonLight(100);
    view.openSettings();
    view.primary();
    view.stepKey(true);
    Test.assert(view.back());
    view.openSettings();
    view.stepKey(true);
    view.primary();
    view.stepKey(true);
    view.primary();
    Test.assert(view.back());
    Test.assert(!view.back());
    Test.assertEqual(0,view.calls);
    view.primary();
    Test.assertEqual("power",view.lastOp);
    Test.assertEqual(0,view.lastLevel);
    return true;
}

(:test)
function dropReplacedDraft(logger as Logger) as Boolean {
    var view = new ButtonLight(100);
    view.openSettings();
    view.primary();
    view.stepKey(false);
    view.received({"op"=>"home","state"=>"ok","rows"=>[["Other",1,1,50,"On"]]});
    Test.assert(!view.back());
    Test.assertEqual(0,view.calls);
    return true;
}

(:test)
function extraRowsAreInactive(logger as Logger) as Boolean {
    var view = new ButtonLight(100);
    var widths = [218,240,260,280,320,360,390,416,448,454,466];
    for (var i = 0; i < widths.size(); i++) {
        var width = widths[i];
        view.scale = width / 390.0f;
        Test.assertEqual(195,view.fromPixel(width/2));
        Test.assertEqual(390,view.fromPixel(width));
        Test.assert(view.fromPixel(width-1) < 390);
    }
    view.scale = 448 / 390.0f;
    view.tap(245,229);
    view.tap(231,view.fromPixel(448));
    view.tap(135,423);
    Test.assertEqual(0,view.calls);
    Test.assert(view.back());
    return true;
}

(:test)
function compactControlContrast(logger as Logger) as Boolean {
    Test.assert(panelColor(BLACK) != panelColor(WELL));
    Test.assert(panelColor(INK) != panelColor(WELL));
    Test.assert(panelColor(ACCENT) != panelColor(RAIL));
    Test.assert(panelColor(RAIL) != panelColor(BLACK));
    Test.assertEqual(0xFF0000,panelColor(wheelInk(100)));
    return true;
}
