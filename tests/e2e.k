import std;
import io_varint from "..";
fn main() {
    let max: u64 = 0xffffffffffffffff;
    let data = "\xff\xff\xff\xff\xff\xff\xff\xff\xff\x01";
    var bytes: u8[10] = [0; 10]; assert(io_varint::encode_uint(max, bytes[0..9]) == 0 && bytes[0] == 0);
    assert(io_varint::encode_uint(max, bytes[..]) == 10 && bytes[..] == data);
    for mask in 512 {
        var d = io_varint::Decoder { .. }; var start = 0; var value: u64 = 7;
        for i in 10 { if i != 9 && (mask & (1 << i)) == 0 { continue; }
            var n = 0; assert(io_varint::decode_uint(d, "", n, false, value) == 0);
            let rc = io_varint::decode_uint(d, data[start..i + 1], n, i == 9, value);
            assert(n == i + 1 - start && rc == (if i == 9 { 1 } else { 0 })); start = i + 1;
        }
        assert(value == max && d.count == 0);
    }
    var d = io_varint::Decoder { .. }; var pos = 0; var out: u64 = 99;
    assert(io_varint::decode_uint(d, data[0..9], pos, false, out) == 0); pos = 0;
    assert(io_varint::varint_diagnostic(io_varint::decode_uint(d, "\x02", pos, true, out)) == "overflow" && d.count == 9 && pos == 0 && out == 99);
    assert(io_varint::decode_uint(d, "\x01\0", pos, true, out) == 1 && out == max && pos == 1);
    assert(io_varint::decode_uint(d, "\x01\0", pos, true, out) == 1 && out == 0 && pos == 2);
    assert(io_varint::encoded_len(0) == 1 && io_varint::encoded_len(127) == 1 && io_varint::encoded_len(128) == 2 && io_varint::encoded_len(max) == 10);
    assert(io_varint::zigzag_encode(0) == 0 && io_varint::zigzag_encode(-1) == 1 && io_varint::zigzag_encode(1) == 2 && io_varint::zigzag_encode(-2) == 3);
    assert(io_varint::zigzag_decode(0) == 0 && io_varint::zigzag_decode(1) == -1 && io_varint::zigzag_decode(2) == 1 && io_varint::zigzag_decode(3) == -2);
    var sbuf: u8[10] = [0; 10];
    let slen = io_varint::encode_int(-150, sbuf[..]);
    assert(slen == 2);
    io_varint::reset(d);
    var spos = 0; var sout: i64 = 0;
    assert(io_varint::decode_int(d, sbuf[0..slen], spos, true, sout) == 1 && sout == -150 && spos == slen);
    print("E2E OK");
}
