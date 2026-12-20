.intel_syntax noprefix
encode_ssse3:
    test            ecx, ecx
    jne             .LBB1
    movdqa          xmm0, xmmword ptr [rip + .LC0]
    cmp             rdx, 16
    jae             .LBB4
    jmp             .LBB6
.LBB1:
    movdqa          xmm0, xmmword ptr [rip + .LC1]
    cmp             rdx, 16
    jb              .LBB6
.LBB4:
    movdqa          xmm1, xmmword ptr [rip + .LC2]
    .p2align        4
.LBB5:
    movdqu          xmm2, xmmword ptr [rdi]
    movdqa          xmm3, xmm2
    pand            xmm3, xmm1
    movdqa          xmm4, xmm0
    pshufb          xmm4, xmm3
    psrlw           xmm2, 4
    pand            xmm2, xmm1
    movdqa          xmm3, xmm0
    pshufb          xmm3, xmm2
    movdqa          xmm2, xmm3
    punpcklbw       xmm2, xmm4
    punpckhbw       xmm3, xmm4
    movdqu          xmmword ptr [rsi], xmm2
    movdqu          xmmword ptr [rsi + 16], xmm3
    add             rdi, 16
    add             rsi, 32
    add             rdx, -16
    cmp             rdx, 15
    ja              .LBB5
.LBB6:
    test            rdx, rdx
    je              .LBB18
    cmp             rdx, 7
    jbe             .LBB8
    movq            xmm2, qword ptr [rdi + rdx - 8]
    movq            xmm1, qword ptr [rdi]
    jmp             .LBB12
.LBB8:
    cmp             rdx, 3
    jbe             .LBB9
    movd            xmm1, dword ptr [rdi]
    pshufd          xmm1, xmm1, 0
    movd            xmm2, dword ptr [rdi + rdx - 4]
    pshufd          xmm2, xmm2, 0
    jmp             .LBB12
.LBB9:
    cmp             rdx, 1
    jne             .LBB11
    movzx           eax, byte ptr [rdi]
    movd            xmm1, eax
    pxor            xmm2, xmm2
    pshufb          xmm1, xmm2
    jmp             .LBB13
.LBB11:
    movzx           eax, word ptr [rdi]
    movd            xmm1, eax
    pshuflw         xmm1, xmm1, 0
    movzx           eax, word ptr [rdi + rdx - 2]
    movd            xmm2, eax
    pshuflw         xmm2, xmm2, 0
.LBB12:
    punpcklqdq      xmm1, xmm2
.LBB13:
    movdqa          xmm2, xmmword ptr [rip + .LC2]
    movdqa          xmm3, xmm1
    pand            xmm3, xmm2
    movdqa          xmm4, xmm0
    pshufb          xmm4, xmm3
    psrlw           xmm1, 4
    pand            xmm1, xmm2
    pshufb          xmm0, xmm1
    movdqa          xmm1, xmm0
    punpcklbw       xmm1, xmm4
    punpckhbw       xmm0, xmm4
    cmp             rdx, 7
    jbe             .LBB14
    movdqu          xmmword ptr [rsi], xmm1
    movdqu          xmmword ptr [rsi + 2*rdx - 16], xmm0
    ret
.LBB14:
    cmp             rdx, 3
    jbe             .LBB15
    movq            qword ptr [rsi], xmm1
    movq            qword ptr [rsi + 2*rdx - 8], xmm0
    ret
.LBB15:
    cmp             rdx, 1
    jne             .LBB17
    movd            eax, xmm1
    mov             word ptr [rsi], ax
    ret
.LBB17:
    movd            dword ptr [rsi], xmm1
    movd            dword ptr [rsi + 2*rdx - 4], xmm0
.LBB18:
    ret

.LC0:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102

.LC1:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70

.LC2:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
