import std;
import id_ksuid from "..";
fn main() {
    let text = "0ujsswThIGTUYm2K8FjOOfXtY1K"; var id = id_ksuid::Id { .. };
    assert(id_ksuid::parse_ksuid(text, id) == 0); var out = str(""); assert(id_ksuid::encode(id.seconds, id.payload[..], out) == 0 && out[..] == text);
    assert(id_ksuid::is_valid(text) && !id_ksuid::is_valid("zzzzzzzzzzzzzzzzzzzzzzzzzzz"));
    let t = id.seconds; assert(id_ksuid::ksuid_diagnostic(id_ksuid::parse_ksuid("zzzzzzzzzzzzzzzzzzzzzzzzzzz", id)) == "timestamp or number out of range" && id.seconds == t);
    assert(id_ksuid::parse_ksuid("!", id) == 1 && id_ksuid::encode(t, "short", out) == 3 && out[..] == text);

    var raw: u8[20] = [0; 20];
    assert(id_ksuid::to_bytes(id, raw));
    var id2 = id_ksuid::Id { .. };
    assert(id_ksuid::from_bytes(raw, id2) && id_ksuid::compare(id, id2) == 0);
    assert(!id_ksuid::is_nil(id));
    let nil_id = id_ksuid::Id { .. };
    assert(id_ksuid::is_nil(nil_id) && id_ksuid::compare(nil_id, id) == -1);

    var b = str(""); assert(id_ksuid::generate(1500000000, b) == 0 && id_ksuid::parse_ksuid(b, id) == 0 && id.seconds == 1500000000);
    assert(id_ksuid::encode(1399999999, id.payload[..], b) == 2 && id_ksuid::encode(5694967296, id.payload[..], b) == 2 && b.len == 27);
    print("E2E OK");
}
