namespace archive_gzip;
import std;
import .internal.gzip_writer;
import .internal.archive_deflate;
import .internal.digest_crc;
struct Member { start: i64, stop: i64, name: i64, end_name: i64, mtime: i64, first: i64, after: i64 }
inline fn gzip_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid deflate"; } if rc == 2 { return "output limit"; } if rc == 3 { return "bad header"; } if rc == 4 { return "unsafe name"; } if rc == 5 { return "checksum mismatch"; } if rc == 6 { return "size mismatch"; } return "member limit"; }
inline fn little(s: const u8[:], p: i64, width: i64) -> i64 { var v = 0; for i in width { v |= (s[p + i] as i64) << (8 * i); } return v; }
inline fn safe(name: const u8[:]) -> bool {
    let n = name.len;
    if n == 0 || name[0] == '/' || name[n - 1] == '/' { return false; }
    var slen = 0; var dots = 0;
    for i in n {
        let c = name[i];
        if c == 92 || c == 0 || c == 58 { return false; }
        if c == '/' {
            if slen == 0 || (dots == slen && slen <= 2) { return false; }
            slen = 0; dots = 0;
        } else {
            slen += 1; if c == '.' { dots += 1; }
        }
    }
    return !(dots == slen && slen <= 2);
}
fn inflate_bytes(s: const u8[:], limit: i64, max_members: i64, out: u8[>..]&, members: Member[>..]&, p: i64&) -> i64 {
    p = 0; if s.len == 0 { return 3; } if limit < 0 { return 2; }
    var pending: Member[>..] = []; var buf = str(""); var part = str("");
    while p < s.len {
        if pending.len >= max_members { return 7; }
        let start = p;
        if s.len - p < 10 || s[p] != 31 || s[p + 1] != 139 || s[p + 2] != 8 || s[p + 3] >= 32 { return 3; }
        let flags = s[p + 3]; let mtime = little(s, p + 4, 4); p += 10;
        if (flags & 4) != 0 { if s.len - p < 2 { return 3; } let length = little(s, p, 2); p += 2; if length > s.len - p { return 3; } p += length; }
        let name = p; var end = p;
        if (flags & 8) != 0 {
            while p < s.len && s[p] != 0 { p += 1; } if p == s.len { return 3; } end = p; if !safe(s[name..end]) { return 4; } p += 1;
        }
        if (flags & 16) != 0 { while p < s.len && s[p] != 0 { p += 1; } if p == s.len { return 3; } p += 1; }
        if (flags & 2) != 0 {
            if s.len - p < 2 || little(s, p, 2) != ((digest_crc::checksum(s[start..p]) as i64) & 65535) { return 5; } p += 2;
        }
        let compressed = p; var r = archive_deflate::Bits { .. }; part.clear();
        loop {
            let last = archive_deflate::bits(s[compressed..], r, 1); let kind = archive_deflate::bits(s[compressed..], r, 2); if r.error { return 1; }
            let rc = archive_deflate::expand(s[compressed..], r, kind, 32768, limit - buf.len, part);
            p = compressed + (r.pos + 7) / 8; if rc != 0 { return rc; } if last == 1 { break; }
        }
        if s.len - p < 8 || little(s, p, 4) != digest_crc::checksum(part) { return 5; } p += 4;
        if little(s, p, 4) != (part.len & 4294967295) { return 6; } p += 4;
        let first = out.len + buf.len; buf.append(part);
        pending.push(Member { start: start, stop: p, name: name, end_name: end, mtime: mtime, first: first, after: first + part.len });
    }
    out.append(buf); members.append(pending); return 0;
}

fn encode_member(data: const u8[:], mtime: i64, limit: i64, out: u8[>..]&) -> i64 {
    if mtime < 0 || mtime > 4294967295 { return 3; }
    if !gzip_writer::member(data, mtime, limit, out) { return 2; }
    return 0;
}

inline fn is_gzip(s: const u8[:]) -> bool {
    return s.len >= 18 && s[0] == 31 && s[1] == 139 && s[2] == 8 && s[3] < 32;
}

inline fn uncompressed_size_hint(s: const u8[:]) -> i64 {
    if !is_gzip(s) { return -1; }
    return little(s, s.len - 4, 4);
}

inline fn compress(data: const u8[:], limit: i64, out: u8[>..]&) -> i64 {
    return encode_member(data, 0, limit, out);
}

fn decompress(s: const u8[:], limit: i64, out: u8[>..]&) -> i64 {
    var members: Member[>..] = [];
    var p = 0;
    return inflate_bytes(s, limit, 1024, out, members, p);
}
