decode:
    .functype       decode (i32, i32, i32) -> (i32)
    .local          v128, v128, v128, v128, v128, v128, v128, v128, v128, i32
    v128.const      0, 0
    local.set       3
    block
    local.get       2
    i32.const       16
    i32.lt_u
    br_if           0
.LBB2:
    loop
    local.get       1
    local.get       0
    v128.load       0:p2align=0
    local.tee       4
    v128.const      -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58
    local.tee       5
    i8x16.add
    v128.const      6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
    local.tee       6
    i8x16.sub_sat_u
    v128.const      16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16
    local.tee       7
    i8x16.add
    local.get       4
    v128.const      -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33
    local.tee       8
    v128.and
    v128.const      -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65
    local.tee       9
    i8x16.add
    v128.const      10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10
    local.tee       10
    i8x16.add_sat_u
    i8x16.min_u
    local.tee       4
    local.get       0
    i32.const       16
    i32.add
    v128.load       0:p2align=0
    local.tee       11
    local.get       5
    i8x16.add
    local.get       6
    i8x16.sub_sat_u
    local.get       7
    i8x16.add
    local.get       11
    local.get       8
    v128.and
    local.get       9
    i8x16.add
    local.get       10
    i8x16.add_sat_u
    i8x16.min_u
    local.tee       5
    i8x16.shuffle   0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30
    i32.const       4
    i8x16.shl
    local.get       4
    local.get       5
    i8x16.shuffle   1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31
    v128.or
    v128.store      0:p2align=0
    local.get       3
    local.get       5
    local.get       4
    v128.or
    v128.or
    local.set       3
    local.get       1
    i32.const       16
    i32.add
    local.set       1
    local.get       0
    i32.const       32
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
    block
    block
    block
    local.get       2
    i32.const       8
    i32.gt_u
    br_if           0
    local.get       2
    i32.eqz
    br_if           3
    local.get       2
    i32.const       8
    i32.ne
    br_if           1
    local.get       0
    v128.load       0:p2align=0
    local.set       4
    br              2
.LBB7:
    end_block
    local.get       1
    local.get       0
    v128.load       0:p2align=0
    local.tee       4
    v128.const      -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58
    local.tee       5
    i8x16.add
    v128.const      6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
    local.tee       6
    i8x16.sub_sat_u
    v128.const      16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16
    local.tee       7
    i8x16.add
    local.get       4
    v128.const      -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33
    local.tee       8
    v128.and
    v128.const      -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65
    local.tee       9
    i8x16.add
    v128.const      10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10
    local.tee       10
    i8x16.add_sat_u
    i8x16.min_u
    local.tee       4
    local.get       0
    local.get       2
    i32.const       1
    i32.shl
    i32.add
    i32.const       -16
    i32.add
    v128.load       0:p2align=0
    local.tee       11
    local.get       5
    i8x16.add
    local.get       6
    i8x16.sub_sat_u
    local.get       7
    i8x16.add
    local.get       11
    local.get       8
    v128.and
    local.get       9
    i8x16.add
    local.get       10
    i8x16.add_sat_u
    i8x16.min_u
    local.tee       5
    i8x16.shuffle   0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30
    i32.const       4
    i8x16.shl
    local.get       4
    local.get       5
    i8x16.shuffle   1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31
    v128.or
    local.tee       6
    v128.store64_lane 0:p2align=0, 0
    local.get       1
    local.get       2
    i32.add
    i32.const       -8
    i32.add
    local.get       6
    v128.store64_lane 0:p2align=0, 1
    local.get       3
    local.get       5
    local.get       4
    v128.or
    v128.or
    local.set       3
    br              2
.LBB8:
    end_block
    local.get       2
    i32.const       1
    i32.shl
    local.set       12
    block
    block
    local.get       2
    i32.const       3
    i32.gt_u
    br_if           0
    block
    local.get       2
    i32.const       1
    i32.eq
    br_if           0
    local.get       0
    local.get       12
    i32.add
    i32.const       -4
    i32.add
    v128.load32_splat 0:p2align=0
    local.set       4
    local.get       0
    v128.load32_splat 0:p2align=0
    local.set       5
    br              2
.LBB11:
    end_block
    local.get       0
    local.get       12
    i32.add
    i32.const       -2
    i32.add
    v128.load16_splat 0:p2align=0
    local.set       4
    local.get       0
    v128.load16_splat 0:p2align=0
    local.set       5
    br              1
.LBB12:
    end_block
    local.get       0
    local.get       12
    i32.add
    i32.const       -8
    i32.add
    v128.load64_splat 0:p2align=0
    local.set       4
    local.get       0
    v128.load64_splat 0:p2align=0
    local.set       5
.LBB13:
    end_block
    local.get       5
    local.get       4
    i8x16.shuffle   0, 1, 2, 3, 4, 5, 6, 7, 16, 17, 18, 19, 20, 21, 22, 23
    local.set       4
.LBB14:
    end_block
    local.get       4
    v128.const      -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58, -58
    i8x16.add
    v128.const      6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
    i8x16.sub_sat_u
    v128.const      16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16
    i8x16.add
    local.get       4
    v128.const      -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -33
    v128.and
    v128.const      -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65, -65
    i8x16.add
    v128.const      10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10
    i8x16.add_sat_u
    i8x16.min_u
    local.tee       4
    i32.const       4
    i16x8.shl
    v128.const      240, 240, 240, 240, 240, 240, 240, 240
    v128.and
    local.get       4
    i32.const       8
    i16x8.shr_u
    v128.or
    local.tee       5
    local.get       5
    i8x16.narrow_i16x8_u
    local.set       5
    local.get       3
    local.get       4
    v128.or
    local.set       3
    block
    local.get       2
    i32.const       8
    i32.ne
    br_if           0
    local.get       1
    local.get       5
    v128.store64_lane 0:p2align=0, 0
    br              1
.LBB16:
    end_block
    local.get       1
    local.get       2
    i32.add
    local.set       0
    block
    local.get       2
    i32.const       3
    i32.gt_u
    br_if           0
    block
    local.get       2
    i32.const       1
    i32.ne
    br_if           0
    local.get       1
    local.get       5
    v128.store8_lane 0, 0
    br              2
.LBB19:
    end_block
    local.get       1
    local.get       5
    v128.store16_lane 0:p2align=0, 0
    local.get       0
    i32.const       -2
    i32.add
    local.get       5
    v128.store16_lane 0:p2align=0, 2
    br              1
.LBB20:
    end_block
    local.get       1
    local.get       5
    v128.store32_lane 0:p2align=0, 0
    local.get       0
    i32.const       -4
    i32.add
    local.get       5
    v128.store32_lane 0:p2align=0, 1
.LBB21:
    end_block
    local.get       3
    v128.const      -16, -16, -16, -16, -16, -16, -16, -16, -16, -16, -16, -16, -16, -16, -16, -16
    v128.and
    v128.any_true
    end_function
