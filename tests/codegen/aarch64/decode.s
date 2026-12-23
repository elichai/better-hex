decode:
    movi            v0.2d, #0000000000000000
    cmp             x2, #16
    b.lo            .LBB3
    movi            v1.16b, #198
    movi            v2.16b, #6
    movi            v3.16b, #16
    movi            v4.16b, #223
    movi            v5.16b, #191
    movi            v6.16b, #10
    movi            v7.16b, #112
.LBB2:
    ldp             q16, q17, [x0], #32
    sub             x2, x2, #16
    cmp             x2, #15
    add             v18.16b, v16.16b, v1.16b
    and             v16.16b, v16.16b, v4.16b
    add             v19.16b, v17.16b, v1.16b
    and             v17.16b, v17.16b, v4.16b
    uqsub           v18.16b, v18.16b, v2.16b
    add             v16.16b, v16.16b, v5.16b
    uqsub           v19.16b, v19.16b, v2.16b
    add             v17.16b, v17.16b, v5.16b
    uqadd           v16.16b, v16.16b, v6.16b
    uqadd           v17.16b, v17.16b, v6.16b
    add             v18.16b, v18.16b, v3.16b
    add             v19.16b, v19.16b, v3.16b
    umin            v16.16b, v18.16b, v16.16b
    umin            v17.16b, v19.16b, v17.16b
    uqadd           v19.16b, v16.16b, v7.16b
    uzp1            v18.16b, v16.16b, v17.16b
    uzp2            v16.16b, v16.16b, v17.16b
    uqadd           v17.16b, v17.16b, v7.16b
    orr             v0.16b, v19.16b, v0.16b
    shl             v18.16b, v18.16b, #4
    orr             v0.16b, v0.16b, v17.16b
    orr             v16.16b, v18.16b, v16.16b
    str             q16, [x1], #16
    b.hi            .LBB2
.LBB3:
    cbz             x2, .LBB21
    cmp             x2, #8
    b.ls            .LBB6
    movi            v1.16b, #198
    add             x8, x0, x2, lsl #1
    movi            v2.16b, #223
    ldr             q3, [x0]
    movi            v4.16b, #6
    movi            v6.16b, #191
    ldur            q5, [x8, #-16]
    movi            v16.16b, #10
    add             x8, x1, x2
    sub             x8, x8, #8
    add             v7.16b, v3.16b, v1.16b
    and             v3.16b, v3.16b, v2.16b
    add             v1.16b, v5.16b, v1.16b
    and             v2.16b, v5.16b, v2.16b
    movi            v5.16b, #16
    uqsub           v7.16b, v7.16b, v4.16b
    add             v3.16b, v3.16b, v6.16b
    uqsub           v1.16b, v1.16b, v4.16b
    add             v2.16b, v2.16b, v6.16b
    uqadd           v3.16b, v3.16b, v16.16b
    uqadd           v2.16b, v2.16b, v16.16b
    add             v4.16b, v7.16b, v5.16b
    add             v1.16b, v1.16b, v5.16b
    umin            v3.16b, v4.16b, v3.16b
    movi            v4.16b, #112
    umin            v1.16b, v1.16b, v2.16b
    uzp1            v2.16b, v3.16b, v1.16b
    uzp2            v5.16b, v3.16b, v1.16b
    uqadd           v3.16b, v3.16b, v4.16b
    uqadd           v1.16b, v1.16b, v4.16b
    shl             v2.16b, v2.16b, #4
    orr             v1.16b, v1.16b, v3.16b
    orr             v2.16b, v2.16b, v5.16b
    str             d2, [x1]
    st1             { v2.d }[1], [x8]
    b               .LBB20
.LBB6:
    b.ne            .LBB8
    ldr             q1, [x0]
    b               .LBB13
.LBB8:
    cmp             x2, #3
    b.ls            .LBB10
    add             x8, x0, x2, lsl #1
    ldr             d1, [x0]
    ldur            d2, [x8, #-8]
    mov             v1.d[1], v2.d[0]
    b               .LBB13
.LBB10:
    cmp             x2, #1
    b.ne            .LBB12
    ld1r            { v1.8h }, [x0]
    b               .LBB13
.LBB12:
    add             x8, x0, x2, lsl #1
    ldr             s1, [x0]
    ldur            s2, [x8, #-4]
    uzp1            v1.4s, v1.4s, v2.4s
    trn1            v1.4s, v1.4s, v1.4s
.LBB13:
    movi            v2.16b, #198
    movi            v3.16b, #223
    cmp             x2, #8
    movi            v4.16b, #6
    movi            v5.16b, #191
    add             v2.16b, v1.16b, v2.16b
    and             v1.16b, v1.16b, v3.16b
    movi            v3.16b, #10
    uqsub           v2.16b, v2.16b, v4.16b
    add             v1.16b, v1.16b, v5.16b
    movi            v4.16b, #16
    uqadd           v1.16b, v1.16b, v3.16b
    movi            v3.16b, #112
    add             v2.16b, v2.16b, v4.16b
    umin            v1.16b, v2.16b, v1.16b
    shl             v2.16b, v1.16b, #4
    uzp2            v4.16b, v1.16b, v1.16b
    uqadd           v1.16b, v1.16b, v3.16b
    uzp1            v2.16b, v2.16b, v2.16b
    orr             v2.16b, v2.16b, v4.16b
    b.ne            .LBB15
    str             d2, [x1]
    b               .LBB20
.LBB15:
    cmp             x2, #3
    add             x8, x1, x2
    b.ls            .LBB17
    mov             s3, v2.s[1]
    str             s2, [x1]
    stur            s3, [x8, #-4]
    b               .LBB20
.LBB17:
    cmp             x2, #1
    b.ne            .LBB19
    str             b2, [x1]
    b               .LBB20
.LBB19:
    mov             h3, v2.h[2]
    str             h2, [x1]
    stur            h3, [x8, #-2]
.LBB20:
    orr             v0.16b, v1.16b, v0.16b
.LBB21:
    umaxv           b0, v0.16b
    fmov            w8, s0
    ubfx            w0, w8, #7, #1
    ret
