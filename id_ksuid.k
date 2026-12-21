namespace id_ksuid;
import std;
import os;
const ALPH: u8[62] = [
    '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
    'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z',
];
const DEC_B62: i64[128] = [
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, -1, -1, -1, -1, -1, -1,
    -1, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24,
    25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, -1, -1, -1, -1, -1,
    -1, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50,
    51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, -1, -1, -1, -1, -1,
];
struct Id { seconds: i64 = 1400000000, payload: u8[16] = [0; 16] }
inline fn ksuid_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid encoding"; } if rc == 2 { return "timestamp or number out of range"; } return "need 16 random bytes"; }
inline fn parse_ksuid(text: const u8[:], out: Id&) -> i64 {
    if text.len != 27 { return 1; }
    var bytes: u8[20] = [0; 20];
    for c in text {
        let digit = if c < 128 { DEC_B62[(c as i64) & 127] } else { -1 };
        if digit < 0 { return 1; }
        var carry = digit; for j in 20 { let i = 19 - j; let n = carry + 62 * (bytes[i] as i64); bytes[i] = (n & 255) as u8; carry = n >> 8; }
        if carry != 0 { return 2; }
    }
    var t = 0; for i in 4 { t = (t << 8) + bytes[i]; }
    out.seconds = t + 1400000000; for i in 16 { out.payload[i] = bytes[i + 4]; } return 0;
}
inline fn encode(seconds: i64, payload: const u8[:], out: u8[>..]&) -> i64 {
    if seconds < 1400000000 || seconds > 5694967295 { return 2; } if payload.len != 16 { return 3; }
    var bytes: u8[20] = [0; 20]; var t = seconds - 1400000000;
    for j in 4 { bytes[3 - j] = (t & 255) as u8; t >>= 8; } for i in 16 { bytes[4 + i] = payload[i]; }
    var text: u8[27] = [0; 27]; for j in 27 {
        var r = 0; for i in 20 { let n = (r << 8) + bytes[i]; let q = n / 62; bytes[i] = q as u8; r = n - q * 62; }
        text[26 - j] = if r >= 0 && r < 62 { ALPH[r] } else { '0' };
    }
    out.append(text[..]); return 0;
}
inline fn generate(seconds: i64, out: u8[>..]&) -> i64 {
    var bytes: u8[16] = [0; 16]; if !random_bytes(bytes[..]) { return 3; } return encode(seconds, bytes[..], out);
}
