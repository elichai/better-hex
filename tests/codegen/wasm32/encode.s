encode:
    .functype       encode (i32, i32, i32, i32) -> ()
    .local          v128, v128, v128
    v128.const      48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70
    v128.const      48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102
    local.get       3
    v128.select
    local.set       4
    block
    local.get       2
    i32.const       16
    i32.lt_u
    br_if           0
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
    block
    block
    local.get       2
    i32.eqz
    br_if           0
    block
    block
    block
    local.get       2
    i32.const       7
    i32.gt_u
    br_if           0
    local.get       2
    i32.const       3
    i32.gt_u
    br_if           1
    block
    local.get       2
    i32.const       1
    i32.ne
    br_if           0
    local.get       0
    v128.load8_splat 0
    local.tee       5
    local.set       6
    br              3
.LBB8:
    end_block
    local.get       0
    local.get       2
    i32.add
    i32.const       -2
    i32.add
    v128.load16_splat 0:p2align=0
    local.set       5
    local.get       0
    v128.load16_splat 0:p2align=0
    local.set       6
    br              2
.LBB9:
    end_block
    local.get       0
    local.get       2
    i32.add
    i32.const       -8
    i32.add
    v128.load64_splat 0:p2align=0
    local.set       5
    local.get       0
    v128.load64_splat 0:p2align=0
    local.set       6
    br              1
.LBB10:
    end_block
    local.get       0
    local.get       2
    i32.add
    i32.const       -4
    i32.add
    v128.load32_splat 0:p2align=0
    local.set       5
    local.get       0
    v128.load32_splat 0:p2align=0
    local.set       6
.LBB11:
    end_block
    local.get       4
    local.get       6
    local.get       5
    i8x16.shuffle   0, 1, 2, 3, 4, 5, 6, 7, 16, 17, 18, 19, 20, 21, 22, 23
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
    local.tee       4
    i8x16.shuffle   8, 24, 9, 25, 10, 26, 11, 27, 12, 28, 13, 29, 14, 30, 15, 31
    local.set       5
    local.get       6
    local.get       4
    i8x16.shuffle   0, 16, 1, 17, 2, 18, 3, 19, 4, 20, 5, 21, 6, 22, 7, 23
    local.set       4
    local.get       1
    local.get       2
    i32.const       1
    i32.shl
    i32.add
    local.set       0
    local.get       2
    i32.const       7
    i32.gt_u
    br_if           1
    local.get       2
    i32.const       3
    i32.gt_u
    br_if           2
    block
    local.get       2
    i32.const       1
    i32.ne
    br_if           0
    local.get       1
    local.get       4
    v128.store16_lane 0:p2align=0, 0
    return
.LBB15:
    end_block
    local.get       1
    local.get       4
    v128.store32_lane 0:p2align=0, 0
    local.get       0
    i32.const       -4
    i32.add
    local.get       5
    v128.store32_lane 0:p2align=0, 0
.LBB16:
    end_block
    return
.LBB17:
    end_block
    local.get       1
    local.get       4
    v128.store      0:p2align=0
    local.get       0
    i32.const       -16
    i32.add
    local.get       5
    v128.store      0:p2align=0
    return
.LBB18:
    end_block
    local.get       1
    local.get       4
    v128.store64_lane 0:p2align=0, 0
    local.get       0
    i32.const       -8
    i32.add
    local.get       5
    v128.store64_lane 0:p2align=0, 0
    end_function
