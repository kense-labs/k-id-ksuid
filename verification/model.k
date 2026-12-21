import std;
import id_ksuid from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let stamps = [1400000000, 1400000001, 1500000000, 2147483648, 4294967296, 5694967295];
    let answers = ["00000002ImabEZbojBPxMaO7Mk7", "000000wlHpu5scyOvMKkKVPyKkc", "000001tUGtDaWgKz7XFXIQRpIl7", "000002qDFwX5AjhZJiAKGLTgGlc", "000003mwEzqZon49Vt57EGVXEm7", "000004jfE3A4SqQji3zuCBXOCmc", "000005gOD6TZ6tnJuEuhA6ZEtfx", "000006d7C9n3kx9tkLnsmhHmKqC", "000007n6KzqxK3HaTLD69TVN4MF", "000008jpK3ARy6eAfW7t7OXE2Mk", "000009gYJ6TwcA0krh2g5JZ50NF", "00000AdHI9nRGDNL3rxT3EavyNk", "00000Ba0HD6vuGjvG2sG19cmwOF", "00000CWjGGQQYK6VSDn2z4eduOk", "00000DTSFJjvCNT5eOhpwzgUbI5", "00000EQBEN3PqQpfUVb1ZaP22SK", "0qjBBlHR3rTC8VyRbdLYqztUNrv", "0qjBBmEA2umgmZL1noGLouvLLsQ", "0qjBBnAt1y6BQchbzzB8mpxCJsv", "0qjBBo7c11Pg4g4CCA5vkkz3HtQ", "0qjBBp4L04jAijQmOL0iig0uFtv", "0qjBBq13z82fMmnMaVvVgb2lDuQ", "0qjBBqxmyBMA0q9wmgqIeW4bunl", "0qjBBruVxEfeetWWcnjUH6n9Ly0", "6M8aY3wxcZaZRKiX3ZwnTnePAz5", "6M8aY4tgbcu45O57FkraRigG8za", "6M8aY5qPagDYjRRhRvmNPdi7705", "6M8aY6n8ZjX3NUoHe6hANYjy50a", "6M8aY7jrYmqY1YArqHbxLTlp315", "6M8aY8gaXqA2fbXS2SWkJOng11a", "6M8aY9dJWtTXJeu2EdRXHJpWhuv", "6M8aYAa2Vwn1xiGc4kKituY495A", "OcThknpTZSusHGw1gHU6SlztEzL", "OcThkomCYWEMvKIbsSOtQh1kCzq", "OcThkpivXZXrZNfC4dJgOc3bB0L", "OcThkqfeWcrMDR1mGoETMX5S90q", "OcThkrcNVgAqrUOMSz9GKS7J71L", "OcThksZ6UjULVXkwfA43IN9A51q", "OcThktVpTmnq9b7WrKyqGIB0lvB", "OcThkuSYSq7KneU6hRs1sstYD5Q", "aWgEPLy0ALyqoyN2EQhQXdxpn8V", "aWgEPMuj9PILT1jcQbcDVYzgl90", "aWgEPNrS8Sbq756CcmX0TU1Xj9V", "aWgEPOoB7VvKl8SmoxRnRP3OhA0", "aWgEPPku6ZEpPBpN18MaPK5FfAV", "aWgEPQhd5cYK3FBxDJHNNF76dB0", "aWgEPReM4frohIYXPUCALA8xK4L", "aWgEPSb53jBJLLv7Fb5LxkrUlEa"];
    var k = 0; var j = 0;
    for s_i in 6 {
        let stamp = stamps[s_i];
        for seed in 8 {
            var payload: u8[16] = [0; 16]; for i in 16 { payload[i] = ((seed * 31 + i * 5) % 256) as u8; }
            for mode in 3 {
                var s = str(answers[j]); if mode == 1 { s[seed + 1] = 45; } if mode == 2 { s[0] = 122; }
                var id = id_ksuid::Id { seconds: 9, .. }; let rc = id_ksuid::parse_ksuid(s, id);
                var ok = id.seconds == 9 && id.payload[0] == 0 && rc == mode;
                if mode == 0 { var out = str(""); ok = id.seconds == stamp && id.payload[..] == payload[..] && id_ksuid::encode(stamp, payload[..], out) == 0 && out[..] == answers[j]; }
                law(k, mode == 0, rc == 0, ok); k += 1;
            } j += 1;
        }
    }
    var k1 = id_ksuid::Id { .. };
    let ok_p = id_ksuid::parse_ksuid("0ujsswThIGTUYm2K8FjOOfXtY1K", k1) == 0;
    var raw: u8[20] = [0; 20];
    let ok_tb = id_ksuid::to_bytes(k1, raw);
    var k2 = id_ksuid::Id { .. };
    let ok_fb = id_ksuid::from_bytes(raw, k2);
    let nil_k = id_ksuid::Id { .. };
    law(144, true, ok_p && ok_tb && ok_fb, id_ksuid::compare(k1, k2) == 0 && id_ksuid::is_nil(nil_k) && !id_ksuid::is_nil(k1) && id_ksuid::is_valid("0ujsswThIGTUYm2K8FjOOfXtY1K"));
}
