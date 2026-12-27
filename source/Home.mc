import Toybox.Lang;

// Each row is [display label, device type, power flag, brightness, state].
// Entity addresses, service names and credentials belong only on the phone.
class Appliance {
    var name as String;
    var kind as Number;
    var power as Number;
    var level as Number;
    var reading as String;
    var color as Number = NO_COLOR;

    function supportsColor() as Boolean { return adjustable() && color != NO_COLOR; }

    function initialize(label as String, type as Number, state as Number, percent as Number, text as String) {
        name = label;
        kind = type;
        power = state;
        level = percent;
        reading = text;
    }

    function adjustable() as Boolean { return kind == 1 && level >= 0 && power >= 0; }
}

function parseFavorites(data as Object?) as Array<Appliance>? {
    if (!(data instanceof Array) || data.size() > 8) { return null; }
    var output = [] as Array<Appliance>;
    for (var n = 0; n < data.size(); n++) {
        var entry = data[n];
        if (!(entry instanceof Array)) { return null; }
        var row = entry as Array<Object?>;
        if (row.size() != 5) { return null; }
        var name = row[0];
        var type = integer(row[1]);
        var power = integer(row[2]);
        var value = integer(row[3]);
        var text = row[4];
        if (!(name instanceof String) || name.length() == 0 || name.length() > 20 ||
            type == null || type < 1 || type > 6 ||
            power == null || power < -1 || power > 1 || (type >= 5 && power != -1) ||
            value == null || value < -1 || value > 100 || (type != 1 && value >= 0) ||
            !(text instanceof String) || text.length() > 14) { return null; }
        output.add(new Appliance(name,type,power,value,text));
    }
    return output;
}

function brightnessAt(x as Number) as Number {
    if (x <= 99) { return 1; }
    if (x >= 291) { return 100; }
    return 1 + ((x - 99) * 99 + 96) / 192;
}
