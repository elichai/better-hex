.intel_syntax noprefix
encode_avx2:
    cmp             rdx, 32
    jb              .LBB6
    test            cl, cl
    jne             .LBB2
    vmovdqa         ymm0, ymmword ptr [rip + .LC0]
    jmp             .LBB4
.LBB2:
    vmovdqa         ymm0, ymmword ptr [rip + .LC1]
.LBB4:
    vpbroadcastb    ymm1, byte ptr [rip + .LC2]
    .p2align        4
.LBB5:
    vmovdqu         ymm2, ymmword ptr [rdi]
    vpsrlw          ymm3, ymm2, 4
    vpand           ymm2, ymm2, ymm1
    vpshufb         ymm2, ymm0, ymm2
    vpand           ymm3, ymm3, ymm1
    vpshufb         ymm3, ymm0, ymm3
    vpunpcklbw      ymm4, ymm3, ymm2
    vpunpckhbw      ymm2, ymm3, ymm2
    vinserti128     ymm3, ymm4, xmm2, 1
    vperm2i128      ymm2, ymm4, ymm2, 49
    vmovdqu         ymmword ptr [rsi], ymm3
    vmovdqu         ymmword ptr [rsi + 32], ymm2
    add             rdi, 32
    add             rsi, 64
    add             rdx, -32
    cmp             rdx, 31
    ja              .LBB5
.LBB6:
    test            rdx, rdx
    je              .LBB24
    test            cl, cl
    jne             .LBB8
    vmovdqa         xmm0, xmmword ptr [rip + .LC3]
    cmp             rdx, 16
    jae             .LBB11
.LBB13:
    cmp             rdx, 7
    jbe             .LBB14
.LBB25:
    vmovq           xmm1, qword ptr [rdi + rdx - 8]
    vmovq           xmm2, qword ptr [rdi]
    vpunpcklqdq     xmm1, xmm2, xmm1
    jmp             .LBB19
.LBB8:
    vmovdqa         xmm0, xmmword ptr [rip + .LC4]
    cmp             rdx, 16
    jb              .LBB13
.LBB11:
    vmovdqu         xmm1, xmmword ptr [rdi]
    vmovdqa         xmm2, xmmword ptr [rip + .LC5]
    vpand           xmm3, xmm1, xmm2
    vpshufb         xmm3, xmm0, xmm3
    vpsrlw          xmm1, xmm1, 4
    vpand           xmm1, xmm1, xmm2
    vpshufb         xmm1, xmm0, xmm1
    vpunpcklbw      xmm2, xmm1, xmm3
    vpunpckhbw      xmm1, xmm1, xmm3
    vmovdqu         xmmword ptr [rsi], xmm2
    vmovdqu         xmmword ptr [rsi + 16], xmm1
    add             rdx, -16
    je              .LBB24
    add             rsi, 32
    add             rdi, 16
    cmp             rdx, 7
    ja              .LBB25
.LBB14:
    cmp             rdx, 3
    jbe             .LBB15
    vpbroadcastd    xmm1, dword ptr [rdi]
    vpbroadcastd    xmm2, dword ptr [rdi + rdx - 4]
    jmp             .LBB18
.LBB15:
    cmp             rdx, 1
    jne             .LBB17
    vpbroadcastb    xmm1, byte ptr [rdi]
    jmp             .LBB19
.LBB17:
    vpbroadcastw    xmm1, word ptr [rdi]
    vpbroadcastw    xmm2, word ptr [rdi + rdx - 2]
.LBB18:
    vpblendd        xmm1, xmm1, xmm2, 12
.LBB19:
    vmovdqa         xmm2, xmmword ptr [rip + .LC5]
    vpand           xmm3, xmm1, xmm2
    vpshufb         xmm3, xmm0, xmm3
    vpsrlw          xmm1, xmm1, 4
    vpand           xmm1, xmm1, xmm2
    vpshufb         xmm1, xmm0, xmm1
    vpunpcklbw      xmm0, xmm1, xmm3
    vpunpckhbw      xmm1, xmm1, xmm3
    cmp             rdx, 7
    jbe             .LBB20
    vmovdqu         xmmword ptr [rsi], xmm0
    vmovdqu         xmmword ptr [rsi + 2*rdx - 16], xmm1
    vzeroupper
    ret
.LBB20:
    cmp             rdx, 3
    jbe             .LBB21
    vmovq           qword ptr [rsi], xmm0
    vmovq           qword ptr [rsi + 2*rdx - 8], xmm1
    vzeroupper
    ret
.LBB21:
    cmp             rdx, 1
    jne             .LBB23
    vpextrw         word ptr [rsi], xmm0, 0
    vzeroupper
    ret
.LBB23:
    vmovd           dword ptr [rsi], xmm0
    vmovd           dword ptr [rsi + 2*rdx - 4], xmm1
.LBB24:
    vzeroupper
    ret

.LC0:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102

.LC1:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70

.LC2:
    .byte 15

.LC3:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102

.LC4:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70

.LC5:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
