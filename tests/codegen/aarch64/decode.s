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
    cbz             x2, .LBB13
    add             x8, x0, x2, lsl #1
    cmp             x2, #7
    b.ls            .LBB6
    ldr             q2, [x0]
    ldur            q1, [x8, #-16]
    b               .LBB11
.LBB6:
    cmp             x2, #3
    b.ls            .LBB8
    ldr             d2, [x0]
    ldur            d1, [x8, #-8]
    mov             v2.d[1], v2.d[0]
    mov             v1.d[1], v1.d[0]
    b               .LBB11
.LBB8:
    cmp             x2, #1
    b.ne            .LBB10
    sub             x8, x8, #2
    ld1r            { v2.8h }, [x0]
    ld1r            { v1.8h }, [x8]
    b               .LBB11
.LBB10:
    sub             x8, x8, #4
    ld1r            { v2.4s }, [x0]
    ld1r            { v1.4s }, [x8]
.LBB11:
    movi            v3.16b, #198
    movi            v4.16b, #223
    cmp             x2, #7
    movi            v5.16b, #6
    movi            v6.16b, #191
    add             x8, x1, x2
    movi            v16.16b, #10
    add             v7.16b, v2.16b, v3.16b
    and             v2.16b, v2.16b, v4.16b
    add             v3.16b, v1.16b, v3.16b
    and             v1.16b, v1.16b, v4.16b
    movi            v4.16b, #16
    uqsub           v7.16b, v7.16b, v5.16b
    add             v2.16b, v2.16b, v6.16b
    uqsub           v3.16b, v3.16b, v5.16b
    add             v1.16b, v1.16b, v6.16b
    uqadd           v2.16b, v2.16b, v16.16b
    uqadd           v1.16b, v1.16b, v16.16b
    add             v5.16b, v7.16b, v4.16b
    add             v3.16b, v3.16b, v4.16b
    movi            v4.16b, #112
    umin            v2.16b, v5.16b, v2.16b
    umin            v1.16b, v3.16b, v1.16b
    uqadd           v3.16b, v2.16b, v4.16b
    uqadd           v4.16b, v1.16b, v4.16b
    uzp1            v5.16b, v2.16b, v1.16b
    uzp2            v1.16b, v2.16b, v1.16b
    shl             v2.16b, v5.16b, #4
    orr             v3.16b, v3.16b, v4.16b
    orr             v1.16b, v2.16b, v1.16b
    orr             v0.16b, v3.16b, v0.16b
    b.ls            .LBB14
    sub             x8, x8, #8
    str             d1, [x1]
    st1             { v1.d }[1], [x8]
.LBB13:
    umaxv           b0, v0.16b
    fmov            w8, s0
    ubfx            w0, w8, #7, #1
    ret
.LBB14:
    cmp             x2, #3
    b.ls            .LBB16
    mov             s2, v1.s[2]
    str             s1, [x1]
    stur            s2, [x8, #-4]
    umaxv           b0, v0.16b
    fmov            w8, s0
    ubfx            w0, w8, #7, #1
    ret
.LBB16:
    cmp             x2, #1
    b.ne            .LBB18
    str             b1, [x1]
    umaxv           b0, v0.16b
    fmov            w8, s0
    ubfx            w0, w8, #7, #1
    ret
.LBB18:
    mov             h2, v1.h[4]
    str             h1, [x1]
    stur            h2, [x8, #-2]
    umaxv           b0, v0.16b
    fmov            w8, s0
    ubfx            w0, w8, #7, #1
    ret
