.intel_syntax noprefix
check_avx2:
    xor             eax, eax
    cmp             rsi, 64
    jb              .LBB3
    xor             eax, eax
    vpcmpeqd        ymm0, ymm0, ymm0
    vpbroadcastb    ymm1, byte ptr [rip + .LC0]
    vmovdqa         ymm2, ymmword ptr [rip + .LC1]
    .p2align        4
.LBB2:
    vpaddb          ymm3, ymm0, ymmword ptr [rdi]
    vpsrlw          ymm4, ymm3, 4
    vpand           ymm4, ymm4, ymm1
    vpshufb         ymm4, ymm2, ymm4
    vpaddb          ymm3, ymm4, ymm3
    vpaddb          ymm4, ymm0, ymmword ptr [rdi + 32]
    vpsrlw          ymm5, ymm4, 4
    vpand           ymm5, ymm5, ymm1
    vpshufb         ymm5, ymm2, ymm5
    vpaddb          ymm4, ymm5, ymm4
    vpor            ymm3, ymm4, ymm3
    vpmovmskb       ecx, ymm3
    or              eax, ecx
    add             rsi, -64
    add             rdi, 64
    cmp             rsi, 63
    ja              .LBB2
.LBB3:
    cmp             rsi, 31
    ja              .LBB4
    xor             ecx, ecx
    cmp             rsi, 16
    jae             .LBB6
.LBB7:
    test            rsi, rsi
    jne             .LBB8
.LBB15:
    or              ecx, eax
    sete            al
    vzeroupper
    ret
.LBB4:
    vpcmpeqd        ymm0, ymm0, ymm0
    vpaddb          ymm0, ymm0, ymmword ptr [rdi]
    vpsrlw          ymm1, ymm0, 4
    vpand           ymm1, ymm1, ymmword ptr [rip + .LC2]
    vmovdqa         ymm2, ymmword ptr [rip + .LC1]
    vpshufb         ymm1, ymm2, ymm1
    vpaddb          ymm0, ymm1, ymm0
    vpmovmskb       ecx, ymm0
    or              eax, ecx
    add             rsi, -32
    add             rdi, 32
    xor             ecx, ecx
    cmp             rsi, 16
    jb              .LBB7
.LBB6:
    add             rsi, -16
    vpcmpeqd        xmm0, xmm0, xmm0
    vpaddb          xmm0, xmm0, xmmword ptr [rdi]
    add             rdi, 16
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC3]
    vmovq           xmm2, qword ptr [rip + .LC4]
    vpshufb         xmm1, xmm2, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpmovmskb       ecx, xmm0
    test            rsi, rsi
    je              .LBB15
.LBB8:
    cmp             rsi, 7
    jbe             .LBB9
    vmovq           xmm0, qword ptr [rdi + rsi - 8]
    vmovq           xmm1, qword ptr [rdi]
    vpunpcklqdq     xmm0, xmm1, xmm0
    jmp             .LBB14
.LBB9:
    cmp             rsi, 3
    jbe             .LBB10
    vpbroadcastd    xmm0, dword ptr [rdi]
    vpbroadcastd    xmm1, dword ptr [rdi + rsi - 4]
    jmp             .LBB13
.LBB10:
    cmp             rsi, 1
    jne             .LBB12
    vpbroadcastb    xmm0, byte ptr [rdi]
    jmp             .LBB14
.LBB12:
    vpbroadcastw    xmm0, word ptr [rdi]
    vpbroadcastw    xmm1, word ptr [rdi + rsi - 2]
.LBB13:
    vpblendd        xmm0, xmm0, xmm1, 12
.LBB14:
    vpcmpeqd        xmm1, xmm1, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC3]
    vmovq           xmm2, qword ptr [rip + .LC4]
    vpshufb         xmm1, xmm2, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpmovmskb       edx, xmm0
    or              ecx, edx
    or              ecx, eax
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
