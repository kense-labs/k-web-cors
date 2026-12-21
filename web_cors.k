namespace web_cors;
import std;
import .internal.web_cors_core;

struct CorsDecision {
    ok:          bool = false,
    rc:          i64  = 0,
    allowed:     bool = false,
    vary_origin: bool = false,
    max_age:     i64  = 0,
}

inline fn cors_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_request_origin"; }
    if rc == 2 { return "wildcard_forbidden_with_credentials"; }
    if rc == 3 { return "origin_not_allowed"; }
    if rc == 4 { return "method_not_allowed"; }
    return "unknown_cors_error";
}

inline fn check_origin(
    origin:            const u8[:],
    method:            const u8[:],
    allow_origin:      const u8[:],
    allow_methods:     const u8[:],
    allow_credentials: bool,
    preflight:         bool,
) -> CorsDecision {
    if !web_cors_core::valid_origin(origin) {
        return CorsDecision { ok: false, rc: 1, .. };
    }
    if allow_credentials && allow_origin == "*" {
        return CorsDecision { ok: false, rc: 2, .. };
    }
    let wildcard = allow_origin == "*";
    if !wildcard && !web_cors_core::list_contains(allow_origin, origin) {
        return CorsDecision { ok: false, rc: 3, .. };
    }
    if !web_cors_core::list_contains(allow_methods, method) {
        return CorsDecision { ok: false, rc: 4, .. };
    }
    return CorsDecision {
        ok:          true,
        rc:          0,
        allowed:     true,
        vary_origin: !wildcard,
        max_age:     if preflight { 600 } else { 0 },
    };
}
