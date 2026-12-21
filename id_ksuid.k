namespace id_ksuid;
import std;
import os;

const EPOCH: i64 = 1400000000;
const MAX_SECONDS: i64 = 5694967295;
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

inline fn ksuid_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid encoding"; }
    if rc == 2 { return "timestamp or number out of range"; }
    return "need 16 random bytes";
}

inline fn parse_ksuid(text: const u8[:], out: Id&) -> i64 {
    if text.len != 27 { return 1; }
    var limbs: u64[5] = [0; 5];
    for c in text {
        let digit = if c < 128 { DEC_B62[(c as i64) & 127] } else { -1 };
        if digit < 0 { return 1; }
        var carry: u64 = digit as u64;
        var j = 4;
        while j >= 0 {
            let n = carry + limbs[j] * 62;
            limbs[j] = n & 4294967295;
            carry = n >> 32;
            j -= 1;
        }
        if carry != 0 { return 2; }
    }
    out.seconds = (limbs[0] as i64) + EPOCH;
    for w in 4 {
        let v = limbs[w + 1];
        out.payload[w * 4] = ((v >> 24) & 255) as! u8;
        out.payload[w * 4 + 1] = ((v >> 16) & 255) as! u8;
        out.payload[w * 4 + 2] = ((v >> 8) & 255) as! u8;
        out.payload[w * 4 + 3] = (v & 255) as! u8;
    }
    return 0;
}

inline fn encode(seconds: i64, payload: const u8[:], out: u8[>..]&) -> i64 {
    if seconds < EPOCH || seconds > MAX_SECONDS { return 2; }
    if payload.len != 16 { return 3; }
    var limbs: u64[5] = [0; 5];
    limbs[0] = (seconds - EPOCH) as u64;
    for w in 4 {
        limbs[w + 1] = ((payload[w * 4] as u64) << 24)
            | ((payload[w * 4 + 1] as u64) << 16)
            | ((payload[w * 4 + 2] as u64) << 8)
            | payload[w * 4 + 3];
    }
    var text: u8[27] = [0; 27];
    for j in 27 {
        var r: u64 = 0;
        for i in 5 {
            let n = (r << 32) | limbs[i];
            let q = n / 62;
            limbs[i] = q;
            r = n - q * 62;
        }
        text[26 - j] = ALPH[(r as i64) & 63];
    }
    out.append(text[..]);
    return 0;
}

inline fn generate(seconds: i64, out: u8[>..]&) -> i64 {
    var bytes: u8[16] = [0; 16];
    if !random_bytes(bytes[..]) { return 3; }
    return encode(seconds, bytes[..], out);
}

inline fn is_valid(text: const u8[:]) -> bool {
    var tmp = Id { .. };
    return parse_ksuid(text, tmp) == 0;
}

inline fn to_bytes(id: Id, out: u8[:]) -> bool {
    if out.len != 20 || id.seconds < EPOCH || id.seconds > MAX_SECONDS { return false; }
    let t = (id.seconds - EPOCH) as u64;
    out[0] = ((t >> 24) & 255) as! u8;
    out[1] = ((t >> 16) & 255) as! u8;
    out[2] = ((t >> 8) & 255) as! u8;
    out[3] = (t & 255) as! u8;
    for i in 16 { out[4 + i] = id.payload[i]; }
    return true;
}

inline fn from_bytes(src: const u8[:], out: Id&) -> bool {
    if src.len != 20 { return false; }
    let t: u64 = ((src[0] as u64) << 24) | ((src[1] as u64) << 16) | ((src[2] as u64) << 8) | src[3];
    out.seconds = (t as i64) + EPOCH;
    for i in 16 { out.payload[i] = src[4 + i]; }
    return true;
}

inline fn compare(a: Id, b: Id) -> i64 {
    if a.seconds < b.seconds { return -1; }
    if a.seconds > b.seconds { return 1; }
    for i in 16 {
        if a.payload[i] < b.payload[i] { return -1; }
        if a.payload[i] > b.payload[i] { return 1; }
    }
    return 0;
}

inline fn is_nil(id: Id) -> bool {
    if id.seconds != EPOCH { return false; }
    var acc: u8 = 0;
    for i in 16 { acc = acc | id.payload[i]; }
    return acc == 0;
}
