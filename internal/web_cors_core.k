namespace web_cors_core;
import std;

fn list_contains(csv: const u8[:], item: const u8[:]) -> bool {
    if item.len == 0 { return false; }
    var start: i64 = 0;
    for i in 0..csv.len + 1 {
        if i == csv.len || csv[i] == 44 {
            if csv[start..i] == item { return true; }
            start = i + 1;
        }
    }
    return false;
}

fn valid_origin(origin: const u8[:]) -> bool {
    if origin.len < 8 { return false; }
    return (origin.len >= 8 && origin[..7] == "http://") || (origin.len >= 9 && origin[..8] == "https://");
}
