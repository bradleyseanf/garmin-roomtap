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
        view.tap((p[0]/view.scale).toNumber(),(p[1]/view.scale).toNumber());
        return true;
    }

    function onSwipe(evt as SwipeEvent) as Boolean {
        var d = evt.getDirection();
        if (d == WatchUi.SWIPE_LEFT || d == WatchUi.SWIPE_UP) { view.move(1); }
        else { view.move(-1); }
        return true;
    }

    function onKey(evt as KeyEvent) as Boolean {
        if (evt.getKey() != WatchUi.KEY_ENTER) { return false; }
        view.primary();
        return true;
    }

    function onBack() as Boolean { return view.back(); }
}
