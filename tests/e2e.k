import std;
import integration_stripe from "..";

fn main() {
    // 01: valid Stripe payment event & duplicate suppression
    let sig = integration_stripe::sign_payload("whsec_live", 1000, "paid");
    let r1 = integration_stripe::decode_event("evt_12345", "whsec_live", 1000, 1200, "paid", sig, 1999, false);
    assert(r1.ok && !r1.duplicate && r1.amount_cents == 1999);
    let r2 = integration_stripe::decode_event("evt_12345", "whsec_live", 1000, 1200, "paid", sig, 1999, true);
    assert(r2.ok && r2.duplicate && r2.amount_cents == 0);

    // 02: diagnostics for bad evt_ prefix, stale timestamp, bad v1 signature
    let e1 = integration_stripe::decode_event("ch_12345", "whsec_live", 1000, 1000, "paid", sig, 100, false);
    assert(!e1.ok && e1.rc == 1 && integration_stripe::stripe_diagnostic(e1.rc) == "invalid_stripe_event_id");
    let e2 = integration_stripe::decode_event("evt_12345", "whsec_live", 1000, 1301, "paid", sig, 100, false);
    assert(!e2.ok && e2.rc == 2 && integration_stripe::stripe_diagnostic(e2.rc) == "stripe_timestamp_tolerance_exceeded");
    let e3 = integration_stripe::decode_event("evt_12345", "whsec_live", 1000, 1000, "paid", sig ^ 1, 100, false);
    assert(!e3.ok && e3.rc == 3 && integration_stripe::stripe_diagnostic(e3.rc) == "stripe_v1_signature_invalid");

    // 03: boundary 300s passes
    assert(integration_stripe::decode_event("evt_9", "whsec_live", 1000, 1300, "paid", sig, 500, false).ok);
    // diagnostic coverage
    assert(integration_stripe::stripe_diagnostic(0) == "ok");
    assert(integration_stripe::stripe_diagnostic(1) == "invalid_stripe_event_id");
    assert(integration_stripe::stripe_diagnostic(2) == "stripe_timestamp_tolerance_exceeded");
    assert(integration_stripe::stripe_diagnostic(3) == "stripe_v1_signature_invalid");
    assert(integration_stripe::stripe_diagnostic(99) == "unknown_stripe_error");
    assert(integration_stripe::stripe_diagnostic(-1) == "unknown_stripe_error");
    print("E2E OK");
}
