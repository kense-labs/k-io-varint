import std;
import io_varint from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for low in 8 { for high in 5 { for cut in 3 { for mode in 2 {
        var b: u8[2] = [(128 + low) as u8, high as u8];
        let len = if mode == 0 { 1 } else { 2 }; let split = min(cut, len);
        var d = io_varint::Decoder { .. }; var value: u64 = 7000; var pos = 0;
        var rc = io_varint::decode_uint(d, b[0..split], pos, false, value);
        if rc == 0 { pos = 0; rc = io_varint::decode_uint(d, b[split..len], pos, true, value); }
        let want = len == 2 && high > 0;
        let ok = if want { value == (low + high * 128) as u64 && d.count == 0 } else { value == 7000 && rc == (if len == 1 { -4 } else { -3 }) };
        law(k, want, rc == 1, ok); k += 1;
    } } } }
}
