namespace integration_stripe;
import std;
import .internal.integration_stripe_core;

struct StripeEvent {
    ok:           bool = false,
    rc:           i64  = 0,
    duplicate:    bool = false,
    amount_cents: i64  = 0,
}

inline fn stripe_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_stripe_event_id"; }
    if rc == 2 { return "stripe_timestamp_tolerance_exceeded"; }
    if rc == 3 { return "stripe_v1_signature_invalid"; }
    return "unknown_stripe_error";
}

inline fn sign_payload(secret: const u8[:], ts: i64, payload: const u8[:]) -> u64 {
    return integration_stripe_core::stripe_v1_sig(secret, ts, payload);
}

inline fn decode_event(
    event_id:          const u8[:],
    secret:            const u8[:],
    sig_ts:            i64,
    now_sec:           i64,
    payload:           const u8[:],
    v1_sig:            u64,
    amount_cents:      i64,
    already_processed: bool,
) -> StripeEvent {
    if event_id.len < 5 || event_id[..4] != "evt_" {
        return StripeEvent { ok: false, rc: 1, .. };
    }
    if integration_stripe_core::abs_i64(now_sec - sig_ts) > 300 {
        return StripeEvent { ok: false, rc: 2, .. };
    }
    if integration_stripe_core::stripe_v1_sig(secret, sig_ts, payload) != v1_sig {
        return StripeEvent { ok: false, rc: 3, .. };
    }
    return StripeEvent {
        ok:           true,
        rc:           0,
        duplicate:    already_processed,
        amount_cents: if already_processed { 0 } else { amount_cents },
    };
}
