import std;
import mem_buddy from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let reqs = [0, 4, 8, 12, 16, 32, 64, 65];
    for pre_used in 0..4 {
        for ri in 0..8 {
            var b = mem_buddy::BuddyAlloc { .. };
            for _ in 0..pre_used {
                let _ = mem_buddy::split_block(b, 8);
            }
            let sz = reqs[ri];
            var span: i64 = 0;
            if sz > 0 && sz <= 8 { span = 1; }
            else if sz > 8 && sz <= 16 { span = 2; }
            else if sz > 16 && sz <= 32 { span = 4; }
            else if sz > 32 && sz <= 64 { span = 8; }
            var exp = false;
            if span > 0 {
                var pos: i64 = 0;
                while pos + span <= 8 {
                    if pos >= pre_used { exp = true; break; }
                    pos += span;
                }
            }
            let r = mem_buddy::split_block(b, sz);
            let post = if exp {
                r.rc == 0 && r.size == span * 8 && r.offset % r.size == 0 && b.allocated_units == pre_used + span && mem_buddy::coalesce_block(b, r) == 0 && mem_buddy::coalesce_block(b, r) == 3
            } else {
                r.rc > 0 && b.allocated_units == pre_used
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
