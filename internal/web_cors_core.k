namespace web_cors_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn list_contains(csv: const u8[:], item: const u8[:]) -> bool {
    if item.len == 0 { return false; }
    var start: i64 = 0;
    for i in 0..csv.len + 1 {
        if i == csv.len || csv[i] == 44 {
            if _k_sub(csv[..], start, i) == item { return true; }
            start = i + 1;
        }
    }
    return false;
}

inline fn valid_origin(origin: const u8[:]) -> bool {
    if origin.len < 8 { return false; }
    return (origin.len >= 8 && origin[..7] == "http://") || (origin.len >= 9 && origin[..8] == "https://");
}
