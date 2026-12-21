namespace mem_buddy_core;

import std;

inline fn required_order(bytes: i64, min_block: i64, max_order: i64) -> i64 {
    if bytes <= 0 { return -1; }
    var ord: i64 = 0;
    var blk = min_block;
    while blk < bytes && ord <= max_order {
        blk = blk * 2;
        ord += 1;
    }
    if ord > max_order { return -1; }
    return ord;
}

inline fn block_units(order: i64) -> i64 {
    var u: i64 = 1;
    for _ in 0..order { u = u * 2; }
    return u;
}
