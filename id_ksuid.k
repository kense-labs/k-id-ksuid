namespace id_ksuid;
import std;
import os;
let alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz";
struct Id { seconds: i64 = 1400000000, payload: u8[16] = [0; 16] }
fn ksuid_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid encoding"; } if rc == 2 { return "timestamp or number out of range"; } return "need 16 random bytes"; }
fn parse_ksuid(text: const u8[:], out: Id&) -> i64 {
    if text.len != 27 { return 1; }
    var bytes: u8[20] = [0; 20];
    for c in text {
        var digit = -1; for j in 62 { if alphabet[j] == c { digit = j; break; } }
        if digit < 0 { return 1; }
        var carry = digit; for j in 20 { let i = 19 - j; let n = carry + 62 * (bytes[i] as i64); bytes[i] = (n % 256) as u8; carry = n / 256; }
        if carry != 0 { return 2; }
    }
    var t = 0; for i in 4 { t = t * 256 + bytes[i]; }
    out.seconds = t + 1400000000; for i in 16 { out.payload[i] = bytes[i + 4]; } return 0;
}
fn encode(seconds: i64, payload: const u8[:], out: u8[>..]&) -> i64 {
    if seconds < 1400000000 || seconds > 5694967295 { return 2; } if payload.len != 16 { return 3; }
    var bytes: u8[20] = [0; 20]; var t = seconds - 1400000000;
    for j in 4 { bytes[3 - j] = (t % 256) as u8; t /= 256; } for i in 16 { bytes[4 + i] = payload[i]; }
    var text: u8[27] = [0; 27]; for j in 27 {
        var r = 0; for i in 20 { let n = 256 * r + bytes[i]; bytes[i] = (n / 62) as u8; r = n % 62; }
        text[26 - j] = alphabet[r];
    }
    out.append(text[..]); return 0;
}
fn generate(seconds: i64, out: u8[>..]&) -> i64 {
    var bytes: u8[16] = [0; 16]; if !random_bytes(bytes[..]) { return 3; } return encode(seconds, bytes[..], out);
}
