import std;
import web_cors from "..";

fn main() {
    // 01: explicit origin with credentials and wildcard without credentials
    let r1 = web_cors::check_origin("https://app.k.io", "POST", "https://app.k.io,https://admin.k.io", "GET,POST", true, true);
    assert(r1.ok && r1.allowed && r1.vary_origin && r1.max_age == 600);
    let r2 = web_cors::check_origin("https://any.test", "GET", "*", "GET,HEAD", false, false);
    assert(r2.ok && r2.allowed && !r2.vary_origin && r2.max_age == 0);

    // 02: diagnostics for credentials+wildcard, disallowed origin, disallowed method
    let e1 = web_cors::check_origin("https://any.test", "GET", "*", "GET", true, false);
    assert(!e1.ok && e1.rc == 2 && web_cors::cors_diagnostic(e1.rc) == "wildcard_forbidden_with_credentials");
    let e2 = web_cors::check_origin("https://evil.test", "GET", "https://app.k.io", "GET", false, false);
    assert(!e2.ok && e2.rc == 3 && web_cors::cors_diagnostic(e2.rc) == "origin_not_allowed");
    let e3 = web_cors::check_origin("https://app.k.io", "DELETE", "https://app.k.io", "GET,POST", false, false);
    assert(!e3.ok && e3.rc == 4 && web_cors::cors_diagnostic(e3.rc) == "method_not_allowed");

    // 03: isolated replay
    let r3 = web_cors::check_origin("http://localhost:3000", "GET", "http://localhost:3000", "GET", true, false);
    assert(r3.ok && r3.vary_origin);
    // diagnostic coverage
    assert(web_cors::cors_diagnostic(0) == "ok");
    assert(web_cors::cors_diagnostic(1) == "invalid_request_origin");
    assert(web_cors::cors_diagnostic(2) == "wildcard_forbidden_with_credentials");
    assert(web_cors::cors_diagnostic(3) == "origin_not_allowed");
    assert(web_cors::cors_diagnostic(4) == "method_not_allowed");
    assert(web_cors::cors_diagnostic(99) == "unknown_cors_error");
    assert(web_cors::cors_diagnostic(-1) == "unknown_cors_error");
    // edge coverage
    let e4 = web_cors::check_origin("bad-origin", "GET", "*", "GET", false, false);
    assert(!e4.ok && e4.rc == 1 && web_cors::cors_diagnostic(e4.rc) == "invalid_request_origin");
    print("E2E OK");
}
