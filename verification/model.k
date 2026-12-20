import std;
import web_cors from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let origins = ["https://a.io", "https://b.io", "ftp://bad"];
    let allows = ["https://a.io", "*"];
    let methods = ["GET", "DELETE"];
    for oi in 3 {
        for ai in 2 {
            for mi in 2 {
                for cred_i in 2 {
                    let cred = cred_i == 1;
                    let r = web_cors::check_origin(origins[oi], methods[mi], allows[ai], "GET,POST", cred, true);
                    let valid_o = oi < 2;
                    let cred_ok = !(cred && ai == 1);
                    let match_o = (ai == 1) || (oi == 0);
                    let match_m = mi == 0;
                    let exp = valid_o && cred_ok && match_o && match_m;
                    let post = if exp {
                        r.rc == 0 && r.allowed && r.vary_origin == (ai != 1) && r.max_age == 600
                    } else {
                        r.rc != 0 && !r.allowed
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
