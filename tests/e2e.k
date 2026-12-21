import std;
import archive_gzip from "..";
fn main() {
    encode_checks();
    // gzip -n -c on 131072 bytes, plus a member with FEXTRA, FNAME, FCOMMENT and FHCRC.
    let large = "\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\xed\xc3\x01\x0d\x00\x00\x08\x03\xa0\xac\xd7\xf7\xcf\xa0\x41\x60\x23\xb3\x8d\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xea\x3f\xe6\x97\xc2\x3c\x00\x00\x02\x00"; let named = "\x1f\x8b\x08\x1e\x00\x00\x00\x00\x00\x03\x02\x00\x61\x62\x64\x69\x72\x2f\x61\x00\x68\x69\x00\x4c\x5e\x7b\xd1\xb3\x0d\x00\xf4\x99\x84\xed\x03\x00\x00\x00";
    var src = str(named); src.append(large); var out = str("!"); var list: archive_gzip::Member[>..] = []; var p = 0;
    assert(archive_gzip::inflate_bytes(src, 131075, 2, out, list, p) == 0 && out.len == 131076 && list.len == 2 && src[list[0].name..list[0].end_name] == "dir/a" && out[1..4] == "茶" && list[1].first == 4);
    for i in 131072 { assert(out[i + 4] == "abcd"[i % 4]); }
    assert(archive_gzip::gzip_diagnostic(archive_gzip::inflate_bytes(src, 131074, 2, out, list, p)) == "output limit");
    assert(archive_gzip::inflate_bytes(src, 131075, 1, out, list, p) == 7);
    var bad = str(named); bad[14] = 46; bad[15] = 46; bad[16] = 47; assert(archive_gzip::inflate_bytes(bad, 32, 1, out, list, p) == 4);
    for i in named.len { assert(archive_gzip::inflate_bytes(named[0..i], 32, 1, out, list, p) != 0 && p <= i); }
    var broken = str(large); broken[10] = 7; assert(archive_gzip::inflate_bytes(broken, 131072, 1, out, list, p) == 1 && list.len == 2 && out.len == 131076);
    var st_out = str(""); var st_m: archive_gzip::Member[>..] = []; var st_p = 0;
    assert(archive_gzip::inflate_bytes("\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x01\x03\x00\xfc\xff\x61\x62\x63\xc2\x41\x24\x35\x03\x00\x00\x00", 16, 1, st_out, st_m, st_p) == 0 && st_out[..] == "abc");
    st_out.clear(); st_m.clear();
    assert(archive_gzip::inflate_bytes("\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x05\xc0\xa1\x00\x00\x00\x00\x00\x20\xb3\x91\xbf\x54\x09\x8b\x9e\xd9\xd3\x01\x00\x00\x00", 16, 1, st_out, st_m, st_p) == 0 && st_out[..] == "A");
    assert(archive_gzip::inflate_bytes("\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03\x0d\xc0\x81\x08\x00\x00\x00\x00\x20\x7f\xeb\x7f\x00\x00\x00\x00\x00\x00\x00\x00", 16, 1, st_out, st_m, st_p) != 0);
    var again = str(""); var m: archive_gzip::Member[>..] = []; assert(archive_gzip::inflate_bytes(src, 131075, 2, again, m, p) == 0 && again[..] == out[1..]); print("E2E OK");
}
fn encode_checks() {
    var frame = str("prior");
    assert(archive_gzip::encode_member("", -1, 20, frame) == 3 && frame[..] == "prior");
    assert(archive_gzip::encode_member("", 0, 19, frame) == 2 && frame[..] == "prior");
    assert(archive_gzip::encode_member("", 0, 20, frame) == 0 && frame[..] == "\x1f\x8b\x08\0\0\0\0\0\0\xff\x03\0\0\0\0\0\0\0\0\0");
    var src = str("123456789");
    assert(archive_gzip::encode_member(src, 4294967295, 64, frame) == 0);
    assert(frame[frame.len - 8..] == "\x26\x39\xf4\xcb\x09\0\0\0");
    var series = str(frame);
    for i in 262144 { src.push((i % 256) as u8); }
    assert(archive_gzip::encode_member(src, 1, 8192, frame) == 0 && frame.len < 8192);
    let n = frame.len;
    assert(archive_gzip::encode_member(src, 1, n - 1, frame) == 2 && frame.len == n);
    series.append(frame);
    var data = str(""); var pos = 0; var list: archive_gzip::Member[>..] = [];
    assert(archive_gzip::inflate_bytes(series, src.len + 9, 2, data, list, pos) == 0 && list.len == 2);
    assert(list[0].mtime == 4294967295 && list[1].mtime == 1 && data[..9] == "123456789" && data[9..] == src[..]);
    // Test is_gzip, uncompressed_size_hint, compress, and decompress
    var gz = str("");
    assert(archive_gzip::compress("hello gzip!", 128, gz) == 0);
    assert(archive_gzip::is_gzip(gz) && !archive_gzip::is_gzip("not gzip"));
    assert(archive_gzip::uncompressed_size_hint(gz) == 11 && archive_gzip::uncompressed_size_hint("bad") == -1);
    var dec = str("");
    assert(archive_gzip::decompress(gz, 64, dec) == 0 && dec[..] == "hello gzip!");
}
