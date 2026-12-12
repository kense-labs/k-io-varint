namespace io_varint;
import std;
struct Decoder { partial: u64 = 0, count: i64 = 0, }
fn varint_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid cursor"; } if rc == -2 { return "overflow"; } if rc == -3 { return "overlong"; } if rc == -4 { return "truncated"; } if rc == 0 { return "need input"; } return "ok";
}
fn decode_uint(d: Decoder&, src: const u8[:], pos: i64&, eof: bool, out: u64&) -> i64 {
    if pos < 0 || pos > src.len || d.count < 0 || d.count > 9 { return -1; }
    var p = pos; var tmp = d;
    while p < src.len {
        let c = src[p]; p += 1;
        if tmp.count == 9 && c > 1 { return -2; }
        tmp.partial |= ((c & 127) as u64) << (7 * tmp.count);
        if c < 128 {
            if tmp.count > 0 && c == 0 { return -3; }
            out = tmp.partial; pos = p; d = Decoder { .. }; return 1;
        }
        tmp.count += 1;
    }
    if eof { return -4; } d = tmp; pos = p; return 0;
}
fn encode_uint(value: u64, dst: u8[:]) -> i64 {
    var v = value; var n = 1; while v >= 128 { v >>= 7; n += 1; }
    if n > dst.len { return 0; } v = value;
    for i in n { let low = (v & 127) as u8; dst[i] = if i + 1 < n { low | 128 } else { low }; v >>= 7; }
    return n;
}
