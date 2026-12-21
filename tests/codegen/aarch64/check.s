check:
    movi            v0.2d, #0xffffffffffffffff
    cmp             x1, #32
    b.lo            .LBB3
    movi            v1.16b, #208
    movi            v2.16b, #10
    movi            v3.16b, #32
    movi            v4.16b, #159
    movi            v5.16b, #6
.LBB2:
    ldp             q6, q7, [x0], #32
    sub             x1, x1, #32
    cmp             x1, #31
    orr             v16.16b, v6.16b, v3.16b
    orr             v17.16b, v7.16b, v3.16b
    add             v6.16b, v6.16b, v1.16b
    add             v7.16b, v7.16b, v1.16b
    add             v16.16b, v16.16b, v4.16b
    add             v17.16b, v17.16b, v4.16b
    cmhi            v6.16b, v2.16b, v6.16b
    cmhi            v7.16b, v2.16b, v7.16b
    cmhi            v16.16b, v5.16b, v16.16b
    cmhi            v17.16b, v5.16b, v17.16b
    orr             v6.16b, v6.16b, v16.16b
    orr             v7.16b, v7.16b, v17.16b
    and             v6.16b, v6.16b, v7.16b
    and             v0.16b, v6.16b, v0.16b
    b.hi            .LBB2
.LBB3:
    cmp             x1, #15
    b.ls            .LBB5
    movi            v1.16b, #32
    ldr             q2, [x0], #16
    movi            v3.16b, #208
    movi            v4.16b, #159
    movi            v5.16b, #10
    movi            v6.16b, #6
    sub             x1, x1, #16
    orr             v1.16b, v2.16b, v1.16b
    add             v2.16b, v2.16b, v3.16b
    add             v1.16b, v1.16b, v4.16b
    cmhi            v2.16b, v5.16b, v2.16b
    cmhi            v1.16b, v6.16b, v1.16b
    orr             v1.16b, v2.16b, v1.16b
    and             v0.16b, v1.16b, v0.16b
.LBB5:
    cbz             x1, .LBB14
    cmp             x1, #7
    b.ls            .LBB8
    add             x8, x0, x1
    ldr             d1, [x0]
    ldur            d2, [x8, #-8]
    mov             v1.d[1], v1.d[0]
    mov             v2.d[1], v2.d[0]
    b               .LBB13
.LBB8:
    cmp             x1, #3
    b.ls            .LBB10
    ld1r            { v1.4s }, [x0], x1
    sub             x8, x0, #4
    ld1r            { v2.4s }, [x8]
    b               .LBB13
.LBB10:
    cmp             x1, #1
    b.ne            .LBB12
    ld1r            { v2.16b }, [x0]
    mov             v1.16b, v2.16b
    b               .LBB13
.LBB12:
    ld1r            { v1.8h }, [x0], x1
    sub             x8, x0, #2
    ld1r            { v2.8h }, [x8]
.LBB13:
    mov             v1.d[1], v2.d[0]
    movi            v2.16b, #32
    movi            v3.16b, #208
    movi            v4.16b, #159
    movi            v5.16b, #10
    movi            v6.16b, #6
    orr             v2.16b, v1.16b, v2.16b
    add             v1.16b, v1.16b, v3.16b
    add             v2.16b, v2.16b, v4.16b
    cmhi            v1.16b, v5.16b, v1.16b
    cmhi            v2.16b, v6.16b, v2.16b
    orr             v1.16b, v1.16b, v2.16b
    and             v0.16b, v1.16b, v0.16b
.LBB14:
    uminv           b0, v0.16b
    mov             w9, #255
    fmov            w8, s0
    bics            wzr, w9, w8
    cset            w0, eq
    ret
