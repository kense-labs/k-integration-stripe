import std;
import integration_stripe from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ids = ["evt_1", "bad_1"];
    let nows = [1000, 1300, 1301];
    let sig = integration_stripe::sign_payload("sec", 1000, "p");
    for ii in 2 {
        for ni in 3 {
            for sok in 2 {
                let s = if sok == 1 { sig } else { sig ^ 1 };
                let r = integration_stripe::decode_event(ids[ii], "sec", 1000, nows[ni], "p", s, 500, false);
                let exp = ii == 0 && nows[ni] <= 1300 && sok == 1;
                let post = if exp { r.rc == 0 && r.amount_cents == 500 } else { r.rc != 0 && r.amount_cents == 0 };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
