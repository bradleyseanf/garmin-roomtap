import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;

(:test)
function hueAndSaturation(logger as Logger) as Boolean {
    Test.assertEqual(0,wheelPoint(195,183));
    Test.assertEqual(100,wheelPoint(311,183));
    Test.assertEqual(90*101+100,wheelPoint(195,67));
    Test.assertEqual(180*101+100,wheelPoint(40,183));
    Test.assertEqual(270*101+50,wheelPoint(195,241));
    Test.assertEqual(0xFFFFFF,wheelInk(0));
    Test.assertEqual(0xFF0000,wheelInk(100));
    Test.assertEqual(0x00FF00,wheelInk(120*101+100));
    Test.assertEqual(0x0000FF,wheelInk(240*101+100));
    Test.assertEqual(0xFFFF00,wheelInk(60*101+100));
    for (var angle = 0; angle < 360; angle += 15) {
        var v = angle*101+100;
        var actual = wheelPoint(colorX(v),colorY(v));
        Test.assertEqual(angle,actual/101);
        Test.assert(actual%101 >= 99);
    }
    return true;
}

(:test)
function colorCapabilities(logger as Logger) as Boolean {
    var list = parseFavorites([["Desk",1,0,0,"Off"],["Sink",1,1,70,"On"],["Fan",2,0,-1,"Off"]]);
    if (list == null) { return false; }
    applyColors(list,null);
    Test.assert(!list[0].supportsColor());
    applyColors(list,[-2,327,99]);
    Test.assert(list[0].supportsColor());
    Test.assert(list[1].supportsColor());
    Test.assert(!list[2].supportsColor());
    Test.assertEqual(327,list[1].color);
    applyColors(list,[-3,36360,0]);
    Test.assertEqual(-2,list[0].color);
    Test.assertEqual(327,list[1].color);
    return true;
}

(:test)
class CheckLight extends RoomtapView {
    var calls as Number = 0;
    var lastOp as String = "";
    var lastLevel as Number = -1;
    var index as Number = -1;
    function initialize(hue as Number) {
        RoomtapView.initialize();
        session = 42;
        received({"op"=>"home","state"=>"ok","rows"=>[["Desk",1,1,72,"On"],["Fan",2,0,-1,"Off"]],
                  "colors"=>[hue,-1]});
    }
    function ask(op as String,args as Fields) as Void {
        calls++;
        lastOp = op;
        lastLevel = args["x"] as Number;
        index = args["i"] as Number;
    }
}

(:test)
function dragOnce(logger as Logger) as Boolean {
    var view = new CheckLight(NO_COLOR);
    view.drag(WatchUi.DRAG_TYPE_START,232,318);
    view.drag(WatchUi.DRAG_TYPE_CONTINUE,195,333);
    Test.assertEqual(0,view.calls);
    view.drag(WatchUi.DRAG_TYPE_STOP,38,270);
    view.swipe(WatchUi.SWIPE_LEFT);
    view.tap(195,185);
    Test.assertEqual(1,view.calls);
    Test.assertEqual("level",view.lastOp);
    Test.assertEqual(1,view.lastLevel);
    Test.assertEqual(0,view.index);
    var quick = new CheckLight(NO_COLOR);
    quick.tap(291,318);
    Test.assertEqual(100,quick.lastLevel);
    var swipe = new CheckLight(UNSET_COLOR);
    swipe.swipe(WatchUi.SWIPE_LEFT);
    Test.assertEqual(62,swipe.lastLevel);
    Test.assertEqual(0,swipe.index);
    Test.assertEqual(1,swipe.calls);
    return true;
}

(:test)
function holdDoesNotToggle(logger as Logger) as Boolean {
    var lamp = new CheckLight(331);
    Test.assert(lamp.hold(195,185));
    Test.assert(lamp.releaseTouch(195,185));
    lamp.tap(195,185);
    Test.assertEqual(0,lamp.calls);
    Test.assert(lamp.back());
    Test.assertEqual(0,lamp.calls);
    var white = new CheckLight(NO_COLOR);
    Test.assert(!white.hold(195,185));
    Test.assertEqual(0,white.calls);
    return true;
}

(:test)
function chooseAndConfirm(logger as Logger) as Boolean {
    var lamp = new CheckLight(UNSET_COLOR);
    lamp.tap(245,229);
    lamp.drag(WatchUi.DRAG_TYPE_START,242,195);
    lamp.drag(WatchUi.DRAG_TYPE_CONTINUE,220,210);
    lamp.drag(WatchUi.DRAG_TYPE_STOP,195,67);
    Test.assertEqual(0,lamp.calls);
    lamp.primary();
    Test.assertEqual(1,lamp.calls);
    Test.assertEqual("color",lamp.lastOp);
    Test.assertEqual(0,lamp.index);
    Test.assertEqual(90*101+100,lamp.lastLevel);
    return true;
}
