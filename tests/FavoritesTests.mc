import Toybox.Test;
import Toybox.Lang;

(:test)
function safeControls(logger as Logger) as Boolean {
    var items = parseFavorites([["Desk",1,1,72,"On"],["Room",5,-1,-1,"22°C"]]);
    if (items == null) { return false; }
    Test.assert(items[0].adjustable());
    Test.assert(!items[1].adjustable());
    Test.assertEqual(-1,items[1].power);
    Test.assert(parseFavorites([["invalid",1,1,103,"On"]]) == null);
    Test.assert(parseFavorites([["Door",6,1,-1,"On"]]) == null);
    Test.assert(parseFavorites([["bad",1,0,-2,"Off"]]) == null);
    Test.assert(parseFavorites([null]) == null);
    Test.assert(parseFavorites([["bad"]]) == null);
    return true;
}

(:test)
function boundedBrightness(logger as Logger) as Boolean {
    Test.assertEqual(1,brightnessAt(-250));
    Test.assertEqual(50,brightnessAt(194));
    Test.assertEqual(100,brightnessAt(300));
    return true;
}
