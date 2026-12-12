import std;
import id_ksuid from "..";
fn main() {
    let text = "0ujsswThIGTUYm2K8FjOOfXtY1K"; var id = id_ksuid::Id { .. };
    assert(id_ksuid::parse_ksuid(text, id) == 0); var out = str(""); assert(id_ksuid::encode(id.seconds, id.payload[..], out) == 0 && out[..] == text);
    let t = id.seconds; assert(id_ksuid::ksuid_diagnostic(id_ksuid::parse_ksuid("zzzzzzzzzzzzzzzzzzzzzzzzzzz", id)) == "timestamp or number out of range" && id.seconds == t);
    assert(id_ksuid::parse_ksuid("!", id) == 1 && id_ksuid::encode(t, "short", out) == 3 && out[..] == text);
    var b = str(""); assert(id_ksuid::generate(1500000000, b) == 0 && id_ksuid::parse_ksuid(b, id) == 0 && id.seconds == 1500000000);
    assert(id_ksuid::encode(1399999999, id.payload[..], b) == 2 && id_ksuid::encode(5694967296, id.payload[..], b) == 2 && b.len == 27);
    print("E2E OK");
}
