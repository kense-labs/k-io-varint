namespace io_varint;
import std;
struct Decoder { partial: u64 = 0, count: i64 = 0, }
inline fn varint_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid cursor"; } if rc == -2 { return "overflow"; } if rc == -3 { return "overlong"; } if rc == -4 { return "truncated"; } if rc == 0 { return "need input"; } return "ok";
}
inline fn decode_uint(d: Decoder&, src: const u8[:], pos: i64&, eof: bool, out: u64&) -> i64 {
    let p0 = pos;
    if p0 < 0 || p0 > src.len || d.count < 0 || d.count > 9 { return -1; }
    let view = src[p0..];
    var i = 0; var tmp = d;
    while i < view.len {
        let c = view[i]; i += 1;
        if tmp.count == 9 && c > 1 { return -2; }
        tmp.partial |= ((c & 127) as u64) << (7 * tmp.count);
        if c < 128 {
            if tmp.count > 0 && c == 0 { return -3; }
            out = tmp.partial; pos = p0 + i; d = Decoder { .. }; return 1;
        }
        tmp.count += 1;
    }
    if eof { return -4; } d = tmp; pos = p0 + i; return 0;
}
inline fn encode_uint(value: u64, dst: u8[:]) -> i64 {
    var tmp: u8[10] = [0; 10];
    var v = value; var n = 0;
    while v >= 128 && n < 9 { tmp[n] = ((v & 127) | 128) as u8; v >>= 7; n += 1; }
    tmp[n] = v as u8;
    let cnt = n + 1;
    if cnt < 0 || cnt > dst.len || cnt > 10 { return 0; }
    let d = dst[0..cnt]; let s = tmp[0..cnt];
    let m = if d.len < s.len { d.len } else { s.len };
    for i in m { d[i] = s[i]; }
    return cnt;
}
