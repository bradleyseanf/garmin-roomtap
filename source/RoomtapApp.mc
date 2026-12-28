import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class RoomtapApp extends Application.AppBase {
    function initialize() { AppBase.initialize(); }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new RoomtapView();
        return [view,new RoomtapInput(view)];
    }
}

class RoomtapInput extends WatchUi.BehaviorDelegate {
    private var view as RoomtapView;
    function initialize(screen as RoomtapView) {
        BehaviorDelegate.initialize();
        view = screen;
    }

    function onTap(evt as ClickEvent) as Boolean {
        var p = evt.getCoordinates();
        view.tap(view.fromPixel(p[0]),view.fromPixel(p[1]));
        return true;
    }

    (:dragAPI)
    function onDrag(evt as DragEvent) as Boolean {
        var p = evt.getCoordinates();
        var phase = evt.getType();
        var touch = phase == WatchUi.DRAG_TYPE_START ? TOUCH_BEGIN :
            (phase == WatchUi.DRAG_TYPE_STOP ? TOUCH_END : TOUCH_MOVE);
        return view.drag(touch,view.fromPixel(p[0]),view.fromPixel(p[1]));
    }

    (:dragAPI)
    function onFlick(evt as FlickEvent) as Boolean {
        var p = evt.getCoordinates();
        return view.flick(view.fromPixel(p[0]),view.fromPixel(p[1]),evt.getDirection());
    }

    function onHold(evt as ClickEvent) as Boolean {
        var p = evt.getCoordinates();
        return view.hold(view.fromPixel(p[0]),view.fromPixel(p[1]));
    }

    function onRelease(evt as ClickEvent) as Boolean {
        var p = evt.getCoordinates();
        return view.releaseTouch(view.fromPixel(p[0]),view.fromPixel(p[1]));
    }

    function onBack() as Boolean { return view.back(); }

    function onMenu() as Boolean { return view.openSettings(); }

    function onSwipe(evt as SwipeEvent) as Boolean {
        view.swipe(evt.getDirection());
        return true;
    }

    function onKey(evt as KeyEvent) as Boolean {
        var key = evt.getKey();
        if (key == WatchUi.KEY_ESC) { return view.back(); }
        if (key == WatchUi.KEY_MENU) { return view.openSettings(); }
        if (key == WatchUi.KEY_UP || key == WatchUi.KEY_DOWN) {
            view.stepKey(key == WatchUi.KEY_UP);
            return true;
        }
        if (key != WatchUi.KEY_ENTER) { return false; }
        view.primary();
        return true;
    }

}
