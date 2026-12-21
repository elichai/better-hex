decode:
    .functype       decode (i32, i32, i32) -> (i32)
    .local          v128, v128, v128, v128, v128, v128, v128, v128, v128, i32, i32, i32, i32
    block
    block
    block
    block
    local.get       2
    i32.const       16
    i32.lt_u
    br_if           0
    v128.const      0, 0, 0, 0
    local.set       3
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
    v128.const      112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112, 112
    local.tee       6
    i8x16.add_sat_u
    local.get       4
    local.get       6
    i8x16.add_sat_u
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
    end_loop
    local.get       3
    i8x16.bitmask
    local.set       12
    local.get       2
    br_if           1
    br              2
.LBB4:
    end_block
    i32.const       0
    local.set       12
    local.get       2
    i32.eqz
    br_if           2
.LBB5:
    end_block
    i32.const       0
    local.set       13
.LBB6:
    loop
    local.get       1
    v128.const      47, 47, 47, 47, 47, 47, 47, 47
    local.get       0
    i32.load16_u    0:p2align=0
    i16x8.splat
    i16x8.extend_low_i8x16_u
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
    local.tee       4
    i16x8.extract_lane_u 0
    local.tee       14
    i32.const       4
    i32.shl
    local.get       4
    i16x8.extract_lane_u 1
    local.tee       15
    i32.or
    i32.store8      0
    local.get       13
    local.get       15
    local.get       14
    i32.or
    i32.const       65280
    i32.and
    i32.const       8
    i32.shr_u
    i32.or
    local.set       13
    local.get       1
    i32.const       1
    i32.add
    local.set       1
    local.get       0
    i32.const       2
    i32.add
    local.set       0
    local.get       2
    i32.const       -1
    i32.add
    local.tee       2
    br_if           0
    end_loop
    local.get       12
    local.get       13
    i32.const       255
    i32.and
    i32.or
    local.set       12
.LBB8:
    end_block
    local.get       12
    i32.const       0
    i32.ne
    local.set       12
.LBB9:
    end_block
    local.get       12
    end_function
