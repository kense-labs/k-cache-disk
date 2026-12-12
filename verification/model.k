import std;
import cache_disk from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import os;
fn main() {
    var dir = str(""); assert(temp_dir(dir)); let file = str(dir, "/dc-", random_seed()); var k = 0;
    let keys = ["a", "b", "c"]; let data = ["", "x", "xx", "xxx", "xxxx"];
    for cap in 1..4 { for budget in 1..4 { for size in 5 { for pick in 3 {
        var c = cache_disk::Cache { .. }; assert(cache_disk::open(file, cap, budget, c) == 0);
        assert(cache_disk::store_file(c, "a", 0, "1") == 0 && cache_disk::store_file(c, "b", 1, "2") == 0);
        let rc = cache_disk::store_file(c, "c", 2, data[size]); let inserted = size <= budget;
        let remaining = min(cap - (if inserted { 1 } else { 0 }), budget - (if inserted { size } else { 0 }));
        let want = if pick == 2 { inserted } else { remaining >= 2 - pick };
        var out = str("before"); let ok = cache_disk::read_entry(c, keys[pick], 3, out) == 0;
        law(k, want, ok, (rc == 0) == inserted && c.used <= budget && c.n <= cap && c.peak <= budget && out == (if !want { "before" } else if pick == 0 { "1" } else if pick == 1 { "2" } else { data[size] })); k += 1; assert(delete_file(file));
    } } } }
}
