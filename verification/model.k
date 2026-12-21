import std;
import archive_gzip from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    let samples = ["\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x03\x00\x00\x00\x00\x00\x00\x00\x00\x00", "\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x4b\x04\x00\x43\xbe\xb7\xe8\x01\x00\x00\x00", "\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x4b\x4c\x02\x00\x6d\x48\x83\x9e\x02\x00\x00\x00", "\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x4b\x4c\x4a\x06\x00\xc2\x41\x24\x35\x03\x00\x00\x00", "\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x4b\x4c\x4a\x4e\x01\x00\x11\xcd\x82\xed\x04\x00\x00\x00", "\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x4b\x4c\x4a\x4e\x49\x05\x00\x65\xd8\x87\x85\x05\x00\x00\x00", "\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x4b\x4c\x4a\x4e\x49\x4d\x03\x00\xef\x39\x8e\x4b\x06\x00\x00\x00", "\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x4b\x4c\x4a\x4e\x49\x4d\x4b\x07\x00\xa6\x6a\x2a\x31\x07\x00\x00\x00"];
    for s, i in samples { for limit in 8 { for mode in 4 {
        var src = str(s); if mode == 1 { src[src.len - 8] ^= 1; } if mode == 2 { src[src.len - 4] ^= 1; } if mode == 3 { src[3] = 32; }
        var out = str("!"); var m: archive_gzip::Member[>..] = []; var p = 0; let rc = archive_gzip::inflate_bytes(src, limit, 1, out, m, p);
        let valid = mode == 0 && limit >= i;
        let ok = if valid { out[1..] == "abcdefg"[0..i] && m.len == 1 && m[0].after == 1 + i && p == s.len } else { out.len == 1 && m.len == 0 && rc == (if mode == 3 { 3 } else if i > limit { 2 } else if mode == 1 { 5 } else { 6 }) };
        law(k, valid, rc == 0, ok); k += 1;
    } } }
    // Distinct literals have no length/distance pairs. Fixed Huffman codes
    // take 8 bits for symbols 0..143 and 9 for the rest, plus 10 block bits.
    for n in 33 { for high in 2 { for delta in 3 { for stamp in 4 {
        var source = str("");
        for i in n { source.push((i + 160 * high) as u8); }
        let exact = 18 + (10 + n * (8 + high) + 7) / 8;
        let times = [-1, 0, 4294967295, 4294967296];
        let valid = stamp == 1 || stamp == 2;
        let want = valid && delta > 0;
        var frame = str("old");
        let rc = archive_gzip::encode_member(source, times[stamp], exact + delta - 1, frame);
        var post = frame[..] == "old" && rc == (if valid { 2 } else { 3 });
        if want {
            var data = str(""); var pos = 0; var list: archive_gzip::Member[>..] = [];
            post = frame.len == exact && archive_gzip::inflate_bytes(frame, n, 1, data, list, pos) == 0 && data[..] == source[..] && list.len == 1 && list[0].mtime == times[stamp];
        }
        law(k, want, rc == 0, post); k += 1;
    } } } }
    var gz = str("");
    let c_rc = archive_gzip::compress("hello gzip!", 128, gz);
    var dec = str("");
    let d_rc = archive_gzip::decompress(gz, 64, dec);
    let ok_new = c_rc == 0 && d_rc == 0 && archive_gzip::is_gzip(gz) && !archive_gzip::is_gzip("x") && archive_gzip::uncompressed_size_hint(gz) == 11;
    law(k, true, ok_new, dec[..] == "hello gzip!");
}
