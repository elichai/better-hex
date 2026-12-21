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
    b.lo            .LBB9
    movi            v1.16b, #15
    mov             x8, x2
.LBB2:
    ldp             q2, q3, [x0], #32
    sub             x8, x8, #32
    cmp             x8, #31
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
    cmp             x8, #15
    b.ls            .LBB5
.LBB4:
    movi            v1.16b, #15
    ldr             q2, [x0], #16
    sub             x8, x8, #16
    ushr            v3.16b, v2.16b, #4
    and             v1.16b, v2.16b, v1.16b
    tbl             v2.16b, { v0.16b }, v3.16b
    tbl             v1.16b, { v0.16b }, v1.16b
    zip1            v3.16b, v2.16b, v1.16b
    zip2            v1.16b, v2.16b, v1.16b
    stp             q3, q1, [x1], #32
.LBB5:
    cbz             x8, .LBB16
    cmp             x2, #16
    b.lo            .LBB10
    cmp             x8, #3
    b.ls            .LBB10
    movi            v1.16b, #15
    add             x9, x0, x8
    add             x8, x1, x8, lsl #1
    ldur            q2, [x9, #-16]
    ushr            v3.16b, v2.16b, #4
    and             v1.16b, v2.16b, v1.16b
    tbl             v2.16b, { v0.16b }, v3.16b
    tbl             v0.16b, { v0.16b }, v1.16b
    zip1            v1.16b, v2.16b, v0.16b
    zip2            v0.16b, v2.16b, v0.16b
    stp             q1, q0, [x8, #-32]
    ret
.LBB9:
    mov             x8, x2
    cmp             x2, #15
    b.hi            .LBB4
    b               .LBB5
.LBB10:
    cmp             w3, #0
    mov             w9, #39
    mov             w10, #7
    csel            w9, w10, w9, ne
    cmp             x8, #8
    b.lo            .LBB13
    add             x10, x0, x8
    cmp             x1, x10
    b.hs            .LBB17
    add             x10, x1, x8, lsl #1
    cmp             x0, x10
    b.hs            .LBB17
.LBB13:
    mov             x10, x0
    mov             x11, x1
    mov             x12, x8
.LBB14:
    mov             w8, #57
.LBB15:
    ldrb            w13, [x10], #1
    mov             w15, #48
    subs            x12, x12, #1
    lsr             w14, w13, #4
    bfxil           w15, w13, #0, #4
    orr             w13, w14, #0x30
    sub             w16, w8, w15
    sub             w14, w8, w13
    and             w16, w9, w16, lsr #8
    and             w14, w9, w14, lsr #8
    add             w13, w14, w13
    add             w14, w16, w15
    strb            w13, [x11]
    strb            w14, [x11, #1]
    add             x11, x11, #2
    b.ne            .LBB15
.LBB16:
    ret
.LBB17:
    cmp             x8, #16
    b.hs            .LBB22
    mov             x13, xzr
.LBB19:
    dup             v0.8b, w9
    movi            v1.8b, #48
    and             x14, x8, #0xfffffffffffffff8
    movi            v2.8h, #57
    movi            v3.8b, #15
    add             x11, x1, x14, lsl #1
    add             x15, x1, x13, lsl #1
    add             x10, x0, x14
    and             x12, x8, #0x7
    sub             x16, x13, x14
    add             x13, x0, x13
.LBB20:
    ldr             d4, [x13], #8
    movi            v5.8b, #48
    adds            x16, x16, #8
    and             v6.8b, v4.8b, v3.8b
    usra            v5.8b, v4.8b, #4
    orr             v4.8b, v6.8b, v1.8b
    ushll           v6.8h, v5.8b, #0
    ushll           v7.8h, v4.8b, #0
    subhn           v6.8b, v2.8h, v6.8h
    subhn           v7.8b, v2.8h, v7.8h
    and             v6.8b, v0.8b, v6.8b
    and             v7.8b, v0.8b, v7.8b
    add             v5.8b, v6.8b, v5.8b
    add             v6.8b, v7.8b, v4.8b
    st2             { v5.8b, v6.8b }, [x15], #16
    b.ne            .LBB20
    cmp             x8, x14
    b.ne            .LBB14
    b               .LBB16
.LBB22:
    movi            v0.16b, #48
    movi            v1.8h, #57
    and             x13, x8, #0xfffffffffffffff0
    movi            v2.16b, #15
    dup             v3.16b, w9
    add             x11, x1, x13, lsl #1
    add             x10, x0, x13
    and             x12, x8, #0xf
    mov             x14, x0
    mov             x15, x1
    and             x16, x8, #0xfffffffffffffff0
.LBB23:
    ldr             q4, [x14], #16
    movi            v5.16b, #48
    subs            x16, x16, #16
    and             v6.16b, v4.16b, v2.16b
    usra            v5.16b, v4.16b, #4
    orr             v4.16b, v6.16b, v0.16b
    ushll           v6.8h, v5.8b, #0
    ushll2          v16.8h, v5.16b, #0
    ushll           v7.8h, v4.8b, #0
    ushll2          v17.8h, v4.16b, #0
    subhn           v6.8b, v1.8h, v6.8h
    subhn           v7.8b, v1.8h, v7.8h
    subhn2          v6.16b, v1.8h, v16.8h
    subhn2          v7.16b, v1.8h, v17.8h
    and             v6.16b, v3.16b, v6.16b
    and             v7.16b, v3.16b, v7.16b
    add             v5.16b, v6.16b, v5.16b
    add             v6.16b, v7.16b, v4.16b
    st2             { v5.16b, v6.16b }, [x15], #32
    b.ne            .LBB23
    cmp             x8, x13
    b.eq            .LBB16
    tbz             w8, #3, .LBB14
    b               .LBB19

.LC0:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102

.LC1:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70
