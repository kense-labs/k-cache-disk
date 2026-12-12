namespace cache_disk;
import std;
import os;
import .internal.disk_sha;
struct Cache { file: u8[..3800] = "", capacity: i64 = 0, limit: i64 = 0, n: i64 = 0, used: i64 = 0, peak: i64 = 0, hits: i64 = 0, misses: i64 = 0, evicted: i64 = 0, clock: i64 = 0, }
struct Entry { start: i64 = 0, data: i64 = 0, end: i64 = 0, }
fn disk_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid input"; } if rc == 2 { return "miss"; } if rc == 3 { return "over budget"; } if rc == 4 { return "invalid cache image"; } return "file error"; }
fn open(file: const u8[:], capacity: i64, limit: i64, c: Cache&) -> i64 {
    if file.len == 0 || file.len > 3800 || contains(file, 0) || capacity < 1 || capacity > 64 || limit < 1 || limit > 1048576 { return 1; }
    var tmp = Cache { file: file, capacity: capacity, limit: limit, .. }; var buf = str(""); var entries: Entry[>..] = [];
    let rc = load(tmp, buf, entries); if rc != 0 { return rc; }
    tmp.n = entries.len; for e in entries { tmp.used += e.end - e.data; } tmp.peak = tmp.used; c = tmp; return 0;
}
fn load(c: const Cache&, buf: u8[>..]&, entries: Entry[>..]&) -> i64 {
    let kind = stat_kind(c.file, false); if kind == 0 { return 0; }
    if kind != 1 || stat_size(c.file, false) > 36 + c.limit + 259 * c.capacity || !read_file(c.file, buf) { return 5; }
    if buf.len < 36 || buf[..4] != "KDC1" { return 4; } let end = buf.len - 32; let sum = disk_sha::sha256(buf[..end]); if sum[..] != buf[end..] { return 4; }
    var i = 4; var used = 0;
    while i < end {
        if i + 4 > end || entries.len >= c.capacity || buf[i] == 0 { return 4; }
        let pos = i + 4 + buf[i]; let n = (buf[i + 1] as i64) * 65536 + (buf[i + 2] as i64) * 256 + buf[i + 3]; used += n;
        if pos + n > end || used > c.limit { return 4; }
        for e in entries { if buf[e.start + 4..e.data] == buf[i + 4..pos] { return 4; } }
        entries.push(Entry { i, pos, pos + n }); i = pos + n;
    } return 0;
}
fn access(c: Cache&, key: const u8[:], now: i64, write: bool, value: const u8[:], out: u8[>..]&) -> i64 {
    if c.capacity < 1 || key.len == 0 || key.len > 255 || now < c.clock { return 1; }
    if value.len > c.limit { return 3; }
    var buf = str(""); var entries: Entry[>..] = []; let rc = load(c, buf, entries); if rc != 0 { return rc; }
    var old = -1; var used = 0;
    for i in entries.len { let e = entries[i]; if buf[e.start + 4..e.data] == key { old = i; } else { used += e.end - e.data; } }
    if !write && old < 0 { c.misses += 1; c.clock = now; return 2; }
    var data = str(""); if write { data.append(value); } else { let e = entries[old]; data.append(buf[e.data..e.end]); }
    used += data.len; var count = entries.len + (if old < 0 { 1 } else { 0 }); var dropped = 0; var next = str("KDC1");
    for i in entries.len { if i == old { continue; } let e = entries[i];
        if used > c.limit || count > c.capacity { used -= e.end - e.data; count -= 1; dropped += 1; } else { next.append(buf[e.start..e.end]); } }
    next.push(key.len as u8); next.push((data.len >> 16) as u8); next.push((data.len >> 8) as! u8); next.push(data.len as! u8); next.append(key); next.append(data);
    let digest = disk_sha::sha256(next); next.append(digest);
    if !write_file_atomic(c.file, next) { return 5; }
    c.n = count; c.used = used; c.evicted += dropped; c.peak = max(c.peak, used); c.clock = now;
    if !write { c.hits += 1; out.clear(); out.append(data); } return 0;
}
fn store_file(c: Cache&, key: const u8[:], now: i64, value: const u8[:]) -> i64 { var unused = str(""); return access(c, key, now, true, value, unused); }
fn read_entry(c: Cache&, key: const u8[:], now: i64, out: u8[>..]&) -> i64 { return access(c, key, now, false, "", out); }
