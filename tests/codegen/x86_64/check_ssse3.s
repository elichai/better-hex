.intel_syntax noprefix
check_ssse3:
    xor             eax, eax
    cmp             rsi, 16
    jb              .LBB5
    lea             rcx, [rsi - 16]
    mov             rdx, rcx
    shr             rdx, 4
    je              .LBB2
    inc             rdx
    and             rdx, -2
    xor             eax, eax
    pcmpeqd         xmm0, xmm0
    movdqa          xmm1, xmmword ptr [rip + .LC0]
    movq            xmm2, qword ptr [rip + .LC1]
    .p2align        4
.LBB11:
    movdqu          xmm3, xmmword ptr [rdi]
    movdqu          xmm4, xmmword ptr [rdi + 16]
    paddb           xmm3, xmm0
    movdqa          xmm5, xmm3
    psrlw           xmm5, 4
    pand            xmm5, xmm1
    movdqa          xmm6, xmm2
    pshufb          xmm6, xmm5
    paddb           xmm6, xmm3
    pmovmskb        r8d, xmm6
    mov             r9d, eax
    or              r9d, r8d
    paddb           xmm4, xmm0
    movdqa          xmm3, xmm4
    psrlw           xmm3, 4
    pand            xmm3, xmm1
    movdqa          xmm5, xmm2
    pshufb          xmm5, xmm3
    paddb           xmm5, xmm4
    pmovmskb        eax, xmm5
    or              eax, r9d
    add             rsi, -32
    add             rdi, 32
    add             rdx, -2
    jne             .LBB11
    test            cl, 16
    je              .LBB4
    jmp             .LBB5
.LBB2:
    xor             eax, eax
.LBB4:
    movdqu          xmm0, xmmword ptr [rdi]
    pcmpeqd         xmm1, xmm1
    paddb           xmm1, xmm0
    movdqa          xmm0, xmm1
    psrlw           xmm0, 4
    pand            xmm0, xmmword ptr [rip + .LC0]
    mov             ecx, eax
    movq            xmm2, qword ptr [rip + .LC1]
    pshufb          xmm2, xmm0
    paddb           xmm2, xmm1
    pmovmskb        eax, xmm2
    or              eax, ecx
    add             rsi, -16
    add             rdi, 16
.LBB5:
    test            rsi, rsi
    je              .LBB17
    cmp             rsi, 7
    jbe             .LBB7
    movq            xmm1, qword ptr [rdi + rsi - 8]
    movq            xmm0, qword ptr [rdi]
    jmp             .LBB15
.LBB7:
    cmp             rsi, 3
    jbe             .LBB8
    movd            xmm0, dword ptr [rdi]
    pshufd          xmm0, xmm0, 0
    movd            xmm1, dword ptr [rdi + rsi - 4]
    pshufd          xmm1, xmm1, 0
    jmp             .LBB15
.LBB8:
    cmp             rsi, 1
    jne             .LBB14
    movzx           ecx, byte ptr [rdi]
    movd            xmm0, ecx
    pxor            xmm1, xmm1
    pshufb          xmm0, xmm1
    jmp             .LBB16
.LBB14:
    movzx           ecx, word ptr [rdi]
    movd            xmm0, ecx
    pshuflw         xmm0, xmm0, 0
    movzx           ecx, word ptr [rdi + rsi - 2]
    movd            xmm1, ecx
    pshuflw         xmm1, xmm1, 0
.LBB15:
    punpcklqdq      xmm0, xmm1
.LBB16:
    pcmpeqd         xmm1, xmm1
    paddb           xmm1, xmm0
    movdqa          xmm0, xmm1
    psrlw           xmm0, 4
    pand            xmm0, xmmword ptr [rip + .LC0]
    movq            xmm2, qword ptr [rip + .LC1]
    pshufb          xmm2, xmm0
    paddb           xmm2, xmm1
    pmovmskb        ecx, xmm2
    or              eax, ecx
.LBB17:
    test            eax, eax
    sete            al
    ret

.LC0:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC1:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
