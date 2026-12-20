.intel_syntax noprefix
check_avx2:
    xor             eax, eax
    cmp             rsi, 32
    jb              .LBB1
    lea             rdx, [rsi - 32]
    mov             r8, rdx
    shr             r8, 5
    je              .LBB3
    inc             r8
    and             r8, -2
    xor             ecx, ecx
    vpcmpeqd        ymm0, ymm0, ymm0
    vpbroadcastb    ymm1, byte ptr [rip + .LC0]
    vmovdqa         ymm2, ymmword ptr [rip + .LC1]
    .p2align        4
.LBB14:
    vpaddb          ymm3, ymm0, ymmword ptr [rdi]
    vpsrlw          ymm4, ymm3, 4
    vpand           ymm4, ymm4, ymm1
    vpshufb         ymm4, ymm2, ymm4
    vpaddb          ymm3, ymm4, ymm3
    vpmovmskb       r9d, ymm3
    mov             r10d, ecx
    or              r10d, r9d
    vpaddb          ymm3, ymm0, ymmword ptr [rdi + 32]
    vpsrlw          ymm4, ymm3, 4
    vpand           ymm4, ymm4, ymm1
    vpshufb         ymm4, ymm2, ymm4
    vpaddb          ymm3, ymm4, ymm3
    vpmovmskb       ecx, ymm3
    or              ecx, r10d
    add             rsi, -64
    add             rdi, 64
    add             r8, -2
    jne             .LBB14
    test            dl, 32
    je              .LBB5
    cmp             rsi, 15
    ja              .LBB7
.LBB8:
    test            rsi, rsi
    jne             .LBB9
.LBB20:
    or              eax, ecx
    sete            al
    vzeroupper
    ret
.LBB1:
    xor             ecx, ecx
    cmp             rsi, 15
    jbe             .LBB8
    jmp             .LBB7
.LBB3:
    xor             ecx, ecx
.LBB5:
    vpcmpeqd        ymm0, ymm0, ymm0
    vpaddb          ymm0, ymm0, ymmword ptr [rdi]
    vpsrlw          ymm1, ymm0, 4
    vpand           ymm1, ymm1, ymmword ptr [rip + .LC2]
    mov             edx, ecx
    vmovdqa         ymm2, ymmword ptr [rip + .LC1]
    vpshufb         ymm1, ymm2, ymm1
    vpaddb          ymm0, ymm1, ymm0
    vpmovmskb       ecx, ymm0
    or              ecx, edx
    add             rsi, -32
    add             rdi, 32
    cmp             rsi, 15
    jbe             .LBB8
.LBB7:
    add             rsi, -16
    vpcmpeqd        xmm0, xmm0, xmm0
    vpaddb          xmm0, xmm0, xmmword ptr [rdi]
    add             rdi, 16
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC3]
    vmovq           xmm2, qword ptr [rip + .LC4]
    vpshufb         xmm1, xmm2, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpmovmskb       eax, xmm0
    test            rsi, rsi
    je              .LBB20
.LBB9:
    cmp             rsi, 7
    jbe             .LBB10
    vmovq           xmm0, qword ptr [rdi + rsi - 8]
    vmovq           xmm1, qword ptr [rdi]
    vpunpcklqdq     xmm0, xmm1, xmm0
    jmp             .LBB19
.LBB10:
    cmp             rsi, 3
    jbe             .LBB11
    vpbroadcastd    xmm0, dword ptr [rdi]
    vpbroadcastd    xmm1, dword ptr [rdi + rsi - 4]
    jmp             .LBB18
.LBB11:
    cmp             rsi, 1
    jne             .LBB17
    vpbroadcastb    xmm0, byte ptr [rdi]
    jmp             .LBB19
.LBB17:
    vpbroadcastw    xmm0, word ptr [rdi]
    vpbroadcastw    xmm1, word ptr [rdi + rsi - 2]
.LBB18:
    vpblendd        xmm0, xmm0, xmm1, 12
.LBB19:
    vpcmpeqd        xmm1, xmm1, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC3]
    vmovq           xmm2, qword ptr [rip + .LC4]
    vpshufb         xmm1, xmm2, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpmovmskb       edx, xmm0
    or              eax, edx
    or              eax, ecx
    sete            al
    vzeroupper
    ret

.LC0:
    .byte 15

.LC1:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC2:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC3:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC4:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
