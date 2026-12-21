encode:
    cmp             w3, #0
    adrp            x9, .LC0
    adrp            x10, .LC1
    csetm           w8, ne
    ldr             q1, [x9, :lo12:.LC0]
    ldr             q2, [x10, :lo12:.LC1]
    dup             v0.16b, w8
    cmp             x2, #32
    bsl             v0.16b, v2.16b, v1.16b
    b.lo            .LBB3
    movi            v1.16b, #15
.LBB2:
    ldp             q2, q3, [x0], #32
    sub             x2, x2, #32
    cmp             x2, #31
    ushr            v4.16b, v2.16b, #4
    and             v2.16b, v2.16b, v1.16b
    ushr            v5.16b, v3.16b, #4
    and             v3.16b, v3.16b, v1.16b
    tbl             v4.16b, { v0.16b }, v4.16b
    tbl             v2.16b, { v0.16b }, v2.16b
    tbl             v5.16b, { v0.16b }, v5.16b
    tbl             v3.16b, { v0.16b }, v3.16b
    zip1            v6.16b, v4.16b, v2.16b
    zip2            v2.16b, v4.16b, v2.16b
    zip1            v4.16b, v5.16b, v3.16b
    zip2            v3.16b, v5.16b, v3.16b
    stp             q6, q2, [x1]
    stp             q4, q3, [x1, #32]
    add             x1, x1, #64
    b.hi            .LBB2
.LBB3:
    cmp             x2, #15
    b.ls            .LBB5
    movi            v1.16b, #15
    ldr             q2, [x0], #16
    sub             x2, x2, #16
    ushr            v3.16b, v2.16b, #4
    and             v1.16b, v2.16b, v1.16b
    tbl             v2.16b, { v0.16b }, v3.16b
    tbl             v1.16b, { v0.16b }, v1.16b
    zip1            v3.16b, v2.16b, v1.16b
    zip2            v1.16b, v2.16b, v1.16b
    stp             q3, q1, [x1], #32
.LBB5:
    cbz             x2, .LBB20
    cmp             x2, #7
    b.ls            .LBB8
    add             x8, x0, x2
    ldr             d1, [x0]
    ldur            d2, [x8, #-8]
    mov             v1.d[1], v1.d[0]
    mov             v2.d[1], v2.d[0]
    b               .LBB13
.LBB8:
    cmp             x2, #3
    b.ls            .LBB10
    ld1r            { v1.4s }, [x0], x2
    sub             x8, x0, #4
    ld1r            { v2.4s }, [x8]
    b               .LBB13
.LBB10:
    cmp             x2, #1
    b.ne            .LBB12
    ld1r            { v2.16b }, [x0]
    mov             v1.16b, v2.16b
    b               .LBB13
.LBB12:
    ld1r            { v1.8h }, [x0], x2
    sub             x8, x0, #2
    ld1r            { v2.8h }, [x8]
.LBB13:
    mov             v1.d[1], v2.d[0]
    movi            v2.16b, #15
    add             x8, x1, x2, lsl #1
    cmp             x2, #7
    ushr            v3.16b, v1.16b, #4
    and             v1.16b, v1.16b, v2.16b
    tbl             v2.16b, { v0.16b }, v3.16b
    tbl             v0.16b, { v0.16b }, v1.16b
    zip1            v1.16b, v2.16b, v0.16b
    zip2            v0.16b, v2.16b, v0.16b
    b.ls            .LBB15
    str             q1, [x1]
    stur            q0, [x8, #-16]
    ret
.LBB15:
    cmp             x2, #3
    b.ls            .LBB17
    str             d1, [x1]
    stur            d0, [x8, #-8]
    ret
.LBB17:
    cmp             x2, #1
    b.ne            .LBB19
    str             h1, [x1]
    ret
.LBB19:
    str             s1, [x1]
    stur            s0, [x8, #-4]
.LBB20:
    ret

.LC0:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102

.LC1:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70
