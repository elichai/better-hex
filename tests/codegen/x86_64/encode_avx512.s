.intel_syntax noprefix
encode_avx512:
    cmp             rdx, 64
    jb              .LBB1
    test            cl, cl
    jne             .LBB3
    vmovdqa         xmm0, xmmword ptr [rip + .LC0]
    vshufi64x2      zmm0, zmm0, zmm0, 0
    lea             rax, [rdx - 64]
    test            al, 64
    je              .LBB6
    jmp             .LBB7
.LBB1:
    mov             rax, rdx
    jmp             .LBB10
.LBB3:
    vmovdqa         xmm0, xmmword ptr [rip + .LC1]
    vshufi64x2      zmm0, zmm0, zmm0, 0
    lea             rax, [rdx - 64]
    test            al, 64
    jne             .LBB7
.LBB6:
    vmovdqu64       zmm1, zmmword ptr [rdi]
    vpsrlw          zmm2, zmm1, 4
    vmovdqa64       zmm3, zmmword ptr [rip + .LC2]
    vpandq          zmm1, zmm1, zmm3
    vpshufb         zmm1, zmm0, zmm1
    vpandq          zmm2, zmm2, zmm3
    vpshufb         zmm2, zmm0, zmm2
    vmovdqa64       zmm3, zmmword ptr [rip + .LC3]
    vpermi2b        zmm3, zmm2, zmm1
    vmovdqa64       zmm4, zmmword ptr [rip + .LC4]
    vpermi2b        zmm4, zmm2, zmm1
    vmovdqu64       zmmword ptr [rsi], zmm3
    vmovdqu64       zmmword ptr [rsi + 64], zmm4
    add             rdi, 64
    sub             rsi, -128
    mov             rdx, rax
.LBB7:
    cmp             rax, 64
    jb              .LBB10
    vmovdqa64       zmm1, zmmword ptr [rip + .LC2]
    vmovdqa64       zmm2, zmmword ptr [rip + .LC3]
    vmovdqa64       zmm3, zmmword ptr [rip + .LC4]
    mov             rax, rdx
    .p2align        4
.LBB9:
    vmovdqu64       zmm4, zmmword ptr [rdi]
    vpsrlw          zmm5, zmm4, 4
    vpandq          zmm4, zmm4, zmm1
    vpshufb         zmm4, zmm0, zmm4
    vpandq          zmm5, zmm5, zmm1
    vpshufb         zmm5, zmm0, zmm5
    vmovdqa64       zmm6, zmm5
    vpermt2b        zmm6, zmm2, zmm4
    vpermt2b        zmm5, zmm3, zmm4
    vmovdqu64       zmmword ptr [rsi], zmm6
    vmovdqu64       zmmword ptr [rsi + 64], zmm5
    vmovdqu64       zmm4, zmmword ptr [rdi + 64]
    vpsrlw          zmm5, zmm4, 4
    vpandq          zmm4, zmm4, zmm1
    vpshufb         zmm4, zmm0, zmm4
    vpandq          zmm5, zmm5, zmm1
    vpshufb         zmm5, zmm0, zmm5
    vmovdqa64       zmm6, zmm5
    vpermt2b        zmm6, zmm2, zmm4
    vpermt2b        zmm5, zmm3, zmm4
    vmovdqu64       zmmword ptr [rsi + 128], zmm6
    vmovdqu64       zmmword ptr [rsi + 192], zmm5
    sub             rdi, -128
    add             rsi, 256
    add             rax, -128
    cmp             rax, 63
    ja              .LBB9
.LBB10:
    test            rax, rax
    je              .LBB33
    cmp             rax, 32
    jb              .LBB17
    test            cl, cl
    jne             .LBB13
    vmovdqa         ymm0, ymmword ptr [rip + .LC5]
    jmp             .LBB15
.LBB13:
    vmovdqa         ymm0, ymmword ptr [rip + .LC6]
.LBB15:
    vmovdqu         ymm1, ymmword ptr [rdi]
    vpsrlw          ymm2, ymm1, 4
    vinserti128     ymm3, ymm0, xmm0, 1
    vinserti128     ymm4, ymm2, xmmword ptr [rdi], 1
    vmovdqa64       zmm5, zmmword ptr [rip + .LC2]
    vpand           ymm4, ymm4, ymm5
    vpshufb         ymm3, ymm3, ymm4
    vmovdqa         ymm4, ymmword ptr [rip + .LC7]
    vpermb          zmm3, zmm4, zmm3
    vinserti64x4    zmm0, zmm0, ymm0, 1
    vinserti64x4    zmm1, zmm2, ymm1, 1
    vpandq          zmm1, zmm1, zmm5
    vpshufb         zmm0, zmm0, zmm1
    vmovdqa         ymm1, ymmword ptr [rip + .LC8]
    vpermb          zmm0, zmm1, zmm0
    vmovdqu         ymmword ptr [rsi], ymm3
    vmovdqu         ymmword ptr [rsi + 32], ymm0
    add             rax, -32
    je              .LBB33
    add             rsi, 64
    add             rdi, 32
.LBB17:
    test            cl, cl
    jne             .LBB18
    vmovdqa         xmm0, xmmword ptr [rip + .LC0]
    cmp             rax, 16
    jae             .LBB21
.LBB23:
    cmp             rax, 7
    jbe             .LBB24
.LBB34:
    vmovq           xmm1, qword ptr [rdi + rax - 8]
    vmovq           xmm2, qword ptr [rdi]
    vpunpcklqdq     xmm1, xmm2, xmm1
    jmp             .LBB28
.LBB18:
    vmovdqa         xmm0, xmmword ptr [rip + .LC1]
    cmp             rax, 16
    jb              .LBB23
.LBB21:
    vmovdqu         xmm1, xmmword ptr [rdi]
    vmovdqa         xmm2, xmmword ptr [rip + .LC9]
    vpand           xmm3, xmm1, xmm2
    vpshufb         xmm3, xmm0, xmm3
    vpsrlw          xmm1, xmm1, 4
    vpand           xmm1, xmm1, xmm2
    vpshufb         xmm1, xmm0, xmm1
    vpunpcklbw      xmm2, xmm1, xmm3
    vpunpckhbw      xmm1, xmm1, xmm3
    vmovdqu         xmmword ptr [rsi], xmm2
    vmovdqu         xmmword ptr [rsi + 16], xmm1
    add             rax, -16
    je              .LBB33
    add             rsi, 32
    add             rdi, 16
    cmp             rax, 7
    ja              .LBB34
.LBB24:
    cmp             rax, 3
    jbe             .LBB25
    vmovss          xmm1, dword ptr [rdi]
    vmovss          xmm2, dword ptr [rdi + rax - 4]
    vshufps         xmm1, xmm1, xmm2, 0
    jmp             .LBB28
.LBB25:
    cmp             rax, 1
    jne             .LBB27
    vpbroadcastb    xmm1, byte ptr [rdi]
    jmp             .LBB28
.LBB27:
    vpbroadcastw    xmm1, word ptr [rdi]
    vpbroadcastw    xmm2, word ptr [rdi + rax - 2]
    vpblendd        xmm1, xmm1, xmm2, 12
.LBB28:
    vmovdqa         xmm2, xmmword ptr [rip + .LC9]
    vpand           xmm3, xmm1, xmm2
    vpshufb         xmm3, xmm0, xmm3
    vpsrlw          xmm1, xmm1, 4
    vpand           xmm1, xmm1, xmm2
    vpshufb         xmm1, xmm0, xmm1
    vpunpcklbw      xmm0, xmm1, xmm3
    vpunpckhbw      xmm1, xmm1, xmm3
    cmp             rax, 7
    jbe             .LBB29
    vmovdqu         xmmword ptr [rsi], xmm0
    vmovdqu         xmmword ptr [rsi + 2*rax - 16], xmm1
    vzeroupper
    ret
.LBB29:
    cmp             rax, 3
    jbe             .LBB30
    vmovq           qword ptr [rsi], xmm0
    vmovq           qword ptr [rsi + 2*rax - 8], xmm1
    vzeroupper
    ret
.LBB30:
    cmp             rax, 1
    jne             .LBB32
    vpextrw         word ptr [rsi], xmm0, 0
    vzeroupper
    ret
.LBB32:
    vmovd           dword ptr [rsi], xmm0
    vmovd           dword ptr [rsi + 2*rax - 4], xmm1
.LBB33:
    vzeroupper
    ret

.LC0:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102

.LC1:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70

.LC2:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC3:
    .byte 0, 64, 1, 65, 2, 66, 3, 67, 4, 68, 5, 69, 6, 70, 7, 71
    .byte 8, 72, 9, 73, 10, 74, 11, 75, 12, 76, 13, 77, 14, 78, 15, 79
    .byte 16, 80, 17, 81, 18, 82, 19, 83, 20, 84, 21, 85, 22, 86, 23, 87
    .byte 24, 88, 25, 89, 26, 90, 27, 91, 28, 92, 29, 93, 30, 94, 31, 95

.LC4:
    .byte 32, 96, 33, 97, 34, 98, 35, 99, 36, 100, 37, 101, 38, 102, 39, 103
    .byte 40, 104, 41, 105, 42, 106, 43, 107, 44, 108, 45, 109, 46, 110, 47, 111
    .byte 48, 112, 49, 113, 50, 114, 51, 115, 52, 116, 53, 117, 54, 118, 55, 119
    .byte 56, 120, 57, 121, 58, 122, 59, 123, 60, 124, 61, 125, 62, 126, 63, 127

.LC5:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102

.LC6:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70

.LC7:
    .byte 0, 16, 1, 17, 2, 18, 3, 19, 4, 20, 5, 21, 6, 22, 7, 23
    .byte 8, 24, 9, 25, 10, 26, 11, 27, 12, 28, 13, 29, 14, 30, 15, 31

.LC8:
    .byte 16, 48, 17, 49, 18, 50, 19, 51, 20, 52, 21, 53, 22, 54, 23, 55
    .byte 24, 56, 25, 57, 26, 58, 27, 59, 28, 60, 29, 61, 30, 62, 31, 63

.LC9:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
