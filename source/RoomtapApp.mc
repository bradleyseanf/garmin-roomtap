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

    function onDrag(evt as DragEvent) as Boolean {
        var p = evt.getCoordinates();
        return view.drag(evt.getType(),(p[0]/view.scale).toNumber(),(p[1]/view.scale).toNumber());
    }

    function onFlick(evt as FlickEvent) as Boolean {
        var p = evt.getCoordinates();
        return view.flick((p[0]/view.scale).toNumber(),(p[1]/view.scale).toNumber(),evt.getDirection());
    }

    function onHold(evt as ClickEvent) as Boolean {
        var p = evt.getCoordinates();
        return view.hold((p[0]/view.scale).toNumber(),(p[1]/view.scale).toNumber());
    }

    function onRelease(evt as ClickEvent) as Boolean {
        var p = evt.getCoordinates();
        return view.releaseTouch((p[0]/view.scale).toNumber(),(p[1]/view.scale).toNumber());
    }

    function onBack() as Boolean { return view.back(); }

    function onSwipe(evt as SwipeEvent) as Boolean {
        view.swipe(evt.getDirection());
        return true;
    }

    function onKey(evt as KeyEvent) as Boolean {
        if (evt.getKey() == WatchUi.KEY_ESC) { return view.back(); }
        if (evt.getKey() != WatchUi.KEY_ENTER) { return false; }
        view.primary();
        return true;
    }

}
