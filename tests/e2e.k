import std;
import mem_buddy from "..";

fn main() {
    var b = mem_buddy::BuddyAlloc { .. };
    let a1 = mem_buddy::split_block(b, 8);
    let a2 = mem_buddy::split_block(b, 16);
    assert(a1.ok && a1.offset == 0 && a1.size == 8);
    assert(a2.ok && a2.offset == 16 && a2.size == 16 && b.allocated_units == 3);

    let big = mem_buddy::split_block(b, 65);
    assert(!big.ok && big.rc == 1);
    assert(mem_buddy::buddy_diagnostic(big.rc) == "invalid buddy request size");

    assert(mem_buddy::coalesce_block(b, a1) == 0);
    assert(mem_buddy::coalesce_block(b, a1) == 3);
    assert(mem_buddy::coalesce_block(b, a2) == 0 && b.allocated_units == 0);
    assert(mem_buddy::buddy_diagnostic(2) == "no contiguous buddy block available");
    assert(mem_buddy::buddy_diagnostic(99) == "double free or misaligned buddy release");
    let f1 = mem_buddy::split_block(b, 64);
    assert(f1.ok);
    let full = mem_buddy::split_block(b, 8);
    assert(!full.ok && full.rc == 2);
    print("E2E OK");
}
