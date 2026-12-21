namespace mem_buddy;

import std;
import .internal.mem_buddy_core;

struct BuddyAlloc {
    min_block:       i64    = 8,
    max_order:       i64    = 3,
    units:           i64[8] = [0; 8],
    allocated_units: i64    = 0,
    splits:          i64    = 0,
}

struct BuddyBlock {
    ok:     bool = false,
    rc:     i64  = 0,
    offset: i64  = 0,
    order:  i64  = 0,
    size:   i64  = 0,
}

inline fn buddy_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid buddy request size"; }
    if rc == 2 { return "no contiguous buddy block available"; }
    return "double free or misaligned buddy release";
}

inline fn split_block(b: BuddyAlloc&, bytes: i64) -> BuddyBlock {
    let target_order = mem_buddy_core::required_order(bytes, b.min_block, b.max_order);
    if target_order < 0 || target_order > b.max_order {
        return BuddyBlock { ok: false, rc: 1, .. };
    }
    let span = mem_buddy_core::block_units(target_order);
    let total = mem_buddy_core::block_units(b.max_order);
    var pos: i64 = 0;
    while pos + span <= total {
        var free = true;
        for j in 0..span {
            if b.units[(pos + j) & 7] != 0 { free = false; }
        }
        if free {
            for j in 0..span { b.units[(pos + j) & 7] = span; }
            b.allocated_units += span;
            b.splits += (b.max_order - target_order);
            return BuddyBlock { ok: true, rc: 0, offset: pos * b.min_block, order: target_order, size: span * b.min_block };
        }
        pos += span;
    }
    return BuddyBlock { ok: false, rc: 2, .. };
}

inline fn coalesce_block(b: BuddyAlloc&, blk: BuddyBlock) -> i64 {
    if !blk.ok || blk.order < 0 || blk.order > b.max_order { return 3; }
    let span = mem_buddy_core::block_units(blk.order);
    let idx = blk.offset / b.min_block;
    if blk.offset % (span * b.min_block) != 0 || idx < 0 || idx + span > 8 { return 3; }
    for j in 0..span {
        if b.units[(idx + j) & 7] != span { return 3; }
    }
    for j in 0..span { b.units[(idx + j) & 7] = 0; }
    b.allocated_units -= span;
    return 0;
}
