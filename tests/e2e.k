import std;
import cache_disk from "..";
import os;
fn main() {
    var dir = str(""); assert(temp_dir(dir)); let file = str(dir, "/disk-", random_seed()); var c = cache_disk::Cache { .. }; var buf = str("prior");
    assert(cache_disk::open(file, 2, 6, c) == 0 && cache_disk::read_entry(c, "a", 1, buf) == 2 && buf == "prior");
    assert(cache_disk::store_file(c, "a", 2, "a\0a") == 0 && cache_disk::store_file(c, "b", 3, "bbb") == 0); defer delete_file(file);
    assert(cache_disk::read_entry(c, "a", 4, buf) == 0 && buf == "a\0a" && cache_disk::store_file(c, "c", 5, "cc") == 0);
    assert(cache_disk::read_entry(c, "b", 6, buf) == 2 && c.peak == 6 && c.used == 5 && c.evicted == 1 && c.hits == 1 && c.misses == 2);
    var d = cache_disk::Cache { .. }; assert(cache_disk::open(file, 2, 6, d) == 0 && d.n == 2 && d.used == 5);
    assert(cache_disk::store_file(d, "c", 7, "1234567") == 3 && cache_disk::read_entry(d, "c", 8, buf) == 0 && buf == "cc");
    assert(cache_disk::store_file(d, "../x", 9, "123456") == 0 && d.evicted == 2 && d.used == 6);
    assert(cache_disk::store_file(d, "../x", 8, "") == 1 && cache_disk::read_entry(d, "../x", 9, buf) == 0 && buf == "123456");
    var image = str(""); assert(read_file(file, image)); image[9] ^= 1; assert(write_file_atomic(file, image));
    assert(cache_disk::read_entry(d, "../x", 10, buf) == 4 && buf == "123456" && d.hits == 2 && cache_disk::disk_diagnostic(4) == "invalid cache image"); print("E2E OK");
}
