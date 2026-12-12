import std;
import archive_gzip from "..";
fn main() {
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
    var again = str(""); var m: archive_gzip::Member[>..] = []; assert(archive_gzip::inflate_bytes(src, 131075, 2, again, m, p) == 0 && again[..] == out[1..]); print("E2E OK");
}
