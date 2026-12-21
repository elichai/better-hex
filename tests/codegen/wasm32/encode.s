encode:
    .functype       encode (i32, i32, i32, i32) -> ()
    .local          v128, v128, v128, i32, i32
    block
    local.get       2
    i32.const       16
    i32.lt_u
    br_if           0
    v128.const      858927408, 926299444, 1111570744, 1178944579
    v128.const      858927408, 926299444, 1650538808, 1717920867
    local.get       3
    v128.select
    local.set       4
.LBB2:
    loop
    local.get       1
    i32.const       16
    i32.add
    local.get       4
    local.get       0
    v128.load       0:p2align=0
    local.tee       5
    i32.const       4
    i8x16.shr_u
    i8x16.swizzle
    local.tee       6
    local.get       4
    local.get       5
    v128.const      15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    v128.and
    i8x16.swizzle
    local.tee       5
    i8x16.shuffle   8, 24, 9, 25, 10, 26, 11, 27, 12, 28, 13, 29, 14, 30, 15, 31
    v128.store      0:p2align=0
    local.get       1
    local.get       6
    local.get       5
    i8x16.shuffle   0, 16, 1, 17, 2, 18, 3, 19, 4, 20, 5, 21, 6, 22, 7, 23
    v128.store      0:p2align=0
    local.get       1
    i32.const       32
    i32.add
    local.set       1
    local.get       0
    i32.const       16
    i32.add
    local.set       0
    local.get       2
    i32.const       -16
    i32.add
    local.tee       2
    i32.const       15
    i32.gt_u
    br_if           0
.LBB3:
    end_loop
    end_block
    block
    local.get       2
    i32.eqz
    br_if           0
    i32.const       7
    i32.const       39
    local.get       3
    i32.select
    local.set       3
.LBB5:
    loop
    local.get       1
    i32.const       1
    i32.add
    local.get       3
    i32.const       57
    local.get       0
    i32.load8_u     0
    local.tee       7
    i32.const       15
    i32.and
    i32.const       48
    i32.or
    local.tee       8
    i32.sub
    i32.const       8
    i32.shr_u
    i32.and
    local.get       8
    i32.add
    i32.store8      0
    local.get       1
    local.get       3
    i32.const       57
    local.get       7
    i32.const       4
    i32.shr_u
    i32.const       48
    i32.or
    local.tee       7
    i32.sub
    i32.const       8
    i32.shr_u
    i32.and
    local.get       7
    i32.add
    i32.store8      0
    local.get       1
    i32.const       2
    i32.add
    local.set       1
    local.get       0
    i32.const       1
    i32.add
    local.set       0
    local.get       2
    i32.const       -1
    i32.add
    local.tee       2
    br_if           0
.LBB6:
    end_loop
    end_block
    end_function
