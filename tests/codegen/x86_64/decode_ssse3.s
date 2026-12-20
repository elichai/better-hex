.intel_syntax noprefix
decode_ssse3:
    xor             eax, eax
    cmp             rdx, 16
    jb              .LBB3
    xor             eax, eax
    pcmpeqd         xmm0, xmm0
    movdqa          xmm1, xmmword ptr [rip + .LC0]
    movq            xmm2, qword ptr [rip + .LC1]
    movq            xmm3, qword ptr [rip + .LC2]
    movdqa          xmm4, xmmword ptr [rip + .LC3]
    .p2align        4
.LBB2:
    movdqu          xmm5, xmmword ptr [rdi]
    movdqu          xmm6, xmmword ptr [rdi + 16]
    paddb           xmm5, xmm0
    movdqa          xmm7, xmm5
    psrlw           xmm7, 4
    pand            xmm7, xmm1
    movdqa          xmm8, xmm2
    pshufb          xmm8, xmm7
    paddb           xmm8, xmm5
    movdqa          xmm9, xmm3
    pshufb          xmm9, xmm7
    paddb           xmm9, xmm5
    pmaddubsw       xmm9, xmm4
    paddb           xmm6, xmm0
    movdqa          xmm5, xmm6
    psrlw           xmm5, 4
    pand            xmm5, xmm1
    movdqa          xmm7, xmm2
    pshufb          xmm7, xmm5
    paddb           xmm7, xmm6
    por             xmm7, xmm8
    movdqa          xmm8, xmm3
    pshufb          xmm8, xmm5
    paddb           xmm8, xmm6
    pmaddubsw       xmm8, xmm4
    packuswb        xmm9, xmm8
    pmovmskb        ecx, xmm7
    or              eax, ecx
    movdqu          xmmword ptr [rsi], xmm9
    add             rdi, 32
    add             rsi, 16
    add             rdx, -16
    cmp             rdx, 15
    ja              .LBB2
.LBB3:
    cmp             rdx, 7
    jbe             .LBB5
    movdqu          xmm0, xmmword ptr [rdi]
    pcmpeqd         xmm1, xmm1
    paddb           xmm1, xmm0
    movdqa          xmm0, xmm1
    psrlw           xmm0, 4
    pand            xmm0, xmmword ptr [rip + .LC0]
    movq            xmm2, qword ptr [rip + .LC1]
    pshufb          xmm2, xmm0
    movq            xmm3, qword ptr [rip + .LC2]
    pshufb          xmm3, xmm0
    paddb           xmm3, xmm1
    pmaddubsw       xmm3, xmmword ptr [rip + .LC3]
    paddb           xmm2, xmm1
    pmovmskb        ecx, xmm2
    or              eax, ecx
    packuswb        xmm3, xmm3
    movq            qword ptr [rsi], xmm3
    add             rdi, 16
    add             rsi, 8
    add             rdx, -8
.LBB5:
    test            rdx, rdx
    je              .LBB14
    cmp             rdx, 3
    jbe             .LBB7
    movq            xmm1, qword ptr [rdi + 2*rdx - 8]
    movq            xmm0, qword ptr [rdi]
    jmp             .LBB10
.LBB7:
    cmp             rdx, 1
    jne             .LBB8
    movzx           ecx, word ptr [rdi]
    movd            xmm0, ecx
    pshuflw         xmm0, xmm0, 0
    movzx           ecx, word ptr [rdi + 2*rdx - 2]
    movd            xmm1, ecx
    pshuflw         xmm1, xmm1, 0
    jmp             .LBB10
.LBB8:
    movd            xmm0, dword ptr [rdi]
    pshufd          xmm0, xmm0, 0
    movd            xmm1, dword ptr [rdi + 2*rdx - 4]
    pshufd          xmm1, xmm1, 0
.LBB10:
    punpcklqdq      xmm0, xmm1
    pcmpeqd         xmm1, xmm1
    paddb           xmm1, xmm0
    movdqa          xmm2, xmm1
    psrlw           xmm2, 4
    pand            xmm2, xmmword ptr [rip + .LC0]
    movq            xmm0, qword ptr [rip + .LC1]
    pshufb          xmm0, xmm2
    paddb           xmm0, xmm1
    pmovmskb        ecx, xmm0
    or              eax, ecx
    movq            xmm0, qword ptr [rip + .LC2]
    pshufb          xmm0, xmm2
    paddb           xmm0, xmm1
    pmaddubsw       xmm0, xmmword ptr [rip + .LC3]
    packuswb        xmm0, xmm0
    movdqa          xmm1, xmm0
    psrldq          xmm1, 4
    cmp             rdx, 3
    jbe             .LBB11
    movd            dword ptr [rsi], xmm0
    movd            dword ptr [rsi + rdx - 4], xmm1
.LBB14:
    test            eax, eax
    setne           al
    ret
.LBB11:
    movd            ecx, xmm0
    cmp             rdx, 1
    jne             .LBB13
    mov             byte ptr [rsi], cl
    test            eax, eax
    setne           al
    ret
.LBB13:
    mov             word ptr [rsi], cx
    movd            ecx, xmm1
    mov             word ptr [rsi + rdx - 2], cx
    test            eax, eax
    setne           al
    ret

.LC0:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC1:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC2:
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0

.LC3:
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1
