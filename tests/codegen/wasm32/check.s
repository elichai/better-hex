check:
    .functype       check (i32, i32) -> (i32)
    .local          v128, i32, v128, v128, v128, v128, v128
    block
    block
    local.get       1
    i32.const       16
    i32.ge_u
    br_if           0
    v128.const      -1, -1
    local.set       2
    br              1
.LBB2:
    end_block
    block
    block
    local.get       1
    i32.const       -16
    i32.add
    local.tee       3
    i32.const       16
    i32.and
    i32.eqz
    br_if           0
    v128.const      -1, -1
    local.set       2
    br              1
.LBB4:
    end_block
    local.get       0
    v128.load       0:p2align=0
    local.tee       2
    v128.const      -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48
    i8x16.add
    v128.const      10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10
    i8x16.lt_u
    local.get       2
    v128.const      32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32
    v128.or
    v128.const      -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97
    i8x16.add
    v128.const      6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
    i8x16.lt_u
    v128.or
    local.set       2
    local.get       0
    i32.const       16
    i32.add
    local.set       0
    local.get       3
    local.set       1
.LBB5:
    end_block
    local.get       3
    i32.const       16
    i32.lt_u
    br_if           0
.LBB7:
    loop
    local.get       2
    local.get       0
    v128.load       0:p2align=0
    local.tee       4
    v128.const      -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48
    local.tee       5
    i8x16.add
    v128.const      10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10
    local.tee       6
    i8x16.lt_u
    local.get       4
    v128.const      32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32
    local.tee       7
    v128.or
    v128.const      -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97
    local.tee       4
    i8x16.add
    v128.const      6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
    local.tee       8
    i8x16.lt_u
    v128.or
    v128.and
    local.get       0
    i32.const       16
    i32.add
    v128.load       0:p2align=0
    local.tee       2
    local.get       5
    i8x16.add
    local.get       6
    i8x16.lt_u
    local.get       2
    local.get       7
    v128.or
    local.get       4
    i8x16.add
    local.get       8
    i8x16.lt_u
    v128.or
    v128.and
    local.set       2
    local.get       0
    i32.const       32
    i32.add
    local.set       0
    local.get       1
    i32.const       -32
    i32.add
    local.tee       1
    i32.const       15
    i32.gt_u
    br_if           0
.LBB8:
    end_loop
    end_block
    block
    local.get       1
    i32.eqz
    br_if           0
    block
    block
    block
    local.get       1
    i32.const       7
    i32.gt_u
    br_if           0
    local.get       1
    i32.const       3
    i32.gt_u
    br_if           1
    block
    local.get       1
    i32.const       1
    i32.ne
    br_if           0
    local.get       0
    v128.load8_splat 0
    local.tee       4
    local.set       5
    br              3
.LBB13:
    end_block
    local.get       0
    local.get       1
    i32.add
    i32.const       -2
    i32.add
    v128.load16_splat 0:p2align=0
    local.set       5
    local.get       0
    v128.load16_splat 0:p2align=0
    local.set       4
    br              2
.LBB14:
    end_block
    local.get       0
    local.get       1
    i32.add
    i32.const       -8
    i32.add
    v128.load64_splat 0:p2align=0
    local.set       5
    local.get       0
    v128.load64_splat 0:p2align=0
    local.set       4
    br              1
.LBB15:
    end_block
    local.get       0
    local.get       1
    i32.add
    i32.const       -4
    i32.add
    v128.load32_splat 0:p2align=0
    local.set       5
    local.get       0
    v128.load32_splat 0:p2align=0
    local.set       4
.LBB16:
    end_block
    local.get       2
    local.get       4
    local.get       5
    i8x16.shuffle   0, 1, 2, 3, 4, 5, 6, 7, 16, 17, 18, 19, 20, 21, 22, 23
    local.tee       4
    v128.const      -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48
    i8x16.add
    v128.const      10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10
    i8x16.lt_u
    local.get       4
    v128.const      32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32
    v128.or
    v128.const      -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97
    i8x16.add
    v128.const      6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
    i8x16.lt_u
    v128.or
    v128.and
    local.set       2
.LBB17:
    end_block
    local.get       2
    i8x16.all_true
    end_function
