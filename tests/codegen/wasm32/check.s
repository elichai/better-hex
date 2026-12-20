check:
    .functype       check (i32, i32) -> (i32)
    .local          i32, i32, v128, v128, v128, v128, v128, v128, i32, i32, i32
    i32.const       0
    local.set       2
    block
    block
    local.get       1
    i32.const       16
    i32.ge_u
    br_if           0
    local.get       1
    local.set       3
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
    v128.const      -1, -1, -1, -1
    local.set       4
    br              1
.LBB4:
    end_block
    local.get       0
    v128.load       0:p2align=0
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
    local.set       4
    local.get       0
    i32.const       16
    i32.add
    local.set       0
    local.get       3
    local.set       1
.LBB5:
    end_block
    block
    local.get       3
    i32.const       16
    i32.lt_u
    br_if           0
    local.get       1
    local.set       3
.LBB7:
    loop
    local.get       4
    local.get       0
    v128.load       0:p2align=0
    local.tee       5
    v128.const      -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48, -48
    local.tee       6
    i8x16.add
    v128.const      10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10
    local.tee       7
    i8x16.lt_u
    local.get       5
    v128.const      32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32
    local.tee       8
    v128.or
    v128.const      -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97, -97
    local.tee       5
    i8x16.add
    v128.const      6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
    local.tee       9
    i8x16.lt_u
    v128.or
    v128.and
    local.get       0
    i32.const       16
    i32.add
    v128.load       0:p2align=0
    local.tee       4
    local.get       6
    i8x16.add
    local.get       7
    i8x16.lt_u
    local.get       4
    local.get       8
    v128.or
    local.get       5
    i8x16.add
    local.get       9
    i8x16.lt_u
    v128.or
    v128.and
    local.set       4
    local.get       0
    i32.const       32
    i32.add
    local.set       0
    local.get       3
    i32.const       -32
    i32.add
    local.tee       3
    i32.const       15
    i32.gt_u
    br_if           0
.LBB8:
    end_loop
    end_block
    local.get       4
    i8x16.all_true
    i32.eqz
    local.set       2
.LBB9:
    end_block
    block
    local.get       3
    i32.eqz
    br_if           0
    i32.const       0
    local.set       10
    block
    block
    block
    local.get       3
    i32.const       8
    i32.ge_u
    br_if           0
    local.get       0
    local.set       1
    local.get       3
    local.set       11
    br              1
.LBB12:
    end_block
    local.get       3
    i32.const       7
    i32.and
    local.set       11
    local.get       0
    local.get       3
    i32.const       8
    i32.and
    local.tee       12
    i32.add
    local.set       1
    v128.const      0, 0, 0, 0, 0, 0, 0, 0
    local.set       5
    local.get       12
    local.set       10
.LBB13:
    loop
    v128.const      47, 47, 47, 47, 47, 47, 47, 47
    local.get       0
    i16x8.load8x8_u 0:p2align=0
    local.tee       4
    i16x8.sub
    local.get       4
    v128.const      -58, -58, -58, -58, -58, -58, -58, -58
    i16x8.add
    v128.and
    i32.const       8
    i16x8.shr_s
    local.get       4
    v128.const      -47, -47, -47, -47, -47, -47, -47, -47
    i16x8.add
    v128.and
    v128.const      64, 64, 64, 64, 64, 64, 64, 64
    local.get       4
    v128.const      223, 223, 223, 223, 223, 223, 223, 223
    v128.and
    local.tee       4
    i16x8.sub
    local.get       4
    v128.const      -71, -71, -71, -71, -71, -71, -71, -71
    i16x8.add
    v128.and
    i32.const       8
    i16x8.shr_s
    local.get       4
    v128.const      -54, -54, -54, -54, -54, -54, -54, -54
    i16x8.add
    v128.and
    i16x8.add
    v128.const      -1, -1, -1, -1, -1, -1, -1, -1
    i16x8.add
    i32.const       8
    i16x8.shr_u
    local.get       5
    v128.or
    local.set       5
    local.get       0
    i32.const       8
    i32.add
    local.set       0
    local.get       10
    i32.const       -8
    i32.add
    local.tee       10
    br_if           0
    end_loop
    local.get       5
    local.get       5
    local.get       4
    i8x16.shuffle   8, 9, 10, 11, 12, 13, 14, 15, 0, 1, 0, 1, 0, 1, 0, 1
    v128.or
    local.tee       4
    local.get       4
    local.get       4
    i8x16.shuffle   4, 5, 6, 7, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1
    v128.or
    local.tee       4
    local.get       4
    local.get       4
    i8x16.shuffle   2, 3, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1
    v128.or
    i16x8.extract_lane_u 0
    local.set       10
    local.get       3
    local.get       12
    i32.eq
    br_if           1
.LBB15:
    end_block
.LBB16:
    loop
    i32.const       47
    local.get       1
    i32.load8_u     0
    local.tee       0
    i32.sub
    local.get       0
    i32.const       -58
    i32.add
    i32.and
    i32.const       8
    i32.shr_u
    local.get       0
    i32.const       -47
    i32.add
    i32.and
    i32.const       64
    local.get       0
    i32.const       223
    i32.and
    local.tee       0
    i32.sub
    local.get       0
    i32.const       -71
    i32.add
    i32.and
    i32.const       8
    i32.shr_u
    local.get       0
    i32.const       -54
    i32.add
    i32.and
    i32.add
    i32.const       -1
    i32.add
    i32.const       65280
    i32.and
    i32.const       8
    i32.shr_u
    local.get       10
    i32.or
    local.set       10
    local.get       1
    i32.const       1
    i32.add
    local.set       1
    local.get       11
    i32.const       -1
    i32.add
    local.tee       11
    br_if           0
.LBB17:
    end_loop
    end_block
    local.get       2
    local.get       10
    i32.or
    local.set       2
.LBB18:
    end_block
    local.get       2
    i32.const       255
    i32.and
    i32.eqz
    end_function
