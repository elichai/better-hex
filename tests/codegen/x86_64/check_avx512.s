.intel_syntax noprefix
check_avx512:
    xor             eax, eax
    cmp             rsi, 64
    jb              .LBB1
    vpxor           xmm0, xmm0, xmm0
    cmp             rsi, 128
    jb              .LBB15
    vpternlogd      zmm1, zmm1, zmm1, 255
    vmovdqa64       zmm2, zmmword ptr [rip + .LC0]
    vmovdqa64       zmm3, zmmword ptr [rip + .LC1]
    .p2align        4
.LBB13:
    vpaddb          zmm4, zmm1, zmmword ptr [rdi]
    vpsrlw          zmm5, zmm4, 4
    vpandq          zmm5, zmm5, zmm2
    vpshufb         zmm5, zmm3, zmm5
    vpaddb          zmm4, zmm5, zmm4
    vpaddb          zmm5, zmm1, zmmword ptr [rdi + 64]
    vpsrlw          zmm6, zmm5, 4
    vpandq          zmm6, zmm6, zmm2
    vpshufb         zmm6, zmm3, zmm6
    vpaddb          zmm5, zmm6, zmm5
    vpternlogq      zmm0, zmm5, zmm4, 254
    add             rsi, -128
    sub             rdi, -128
    cmp             rsi, 127
    ja              .LBB13
    lea             rcx, [rsi + 128]
    cmp             rcx, 191
    jle             .LBB16
.LBB15:
    vpternlogd      zmm1, zmm1, zmm1, 255
    vpaddb          zmm1, zmm1, zmmword ptr [rdi]
    vpsrlw          zmm2, zmm1, 4
    vpandd          zmm2, zmm2, dword ptr [rip + .LC2]{1to16}
    vmovdqa64       zmm3, zmmword ptr [rip + .LC1]
    vpshufb         zmm2, zmm3, zmm2
    vpaddb          zmm1, zmm2, zmm1
    vporq           zmm0, zmm0, zmm1
    add             rsi, -64
    add             rdi, 64
.LBB16:
    vpmovb2m        k0, zmm0
    kmovq           rcx, k0
    cmp             rsi, 32
    jae             .LBB3
    jmp             .LBB4
.LBB1:
    xor             ecx, ecx
    cmp             rsi, 32
    jb              .LBB4
.LBB3:
    vpcmpeqd        ymm0, ymm0, ymm0
    vpaddb          ymm0, ymm0, ymmword ptr [rdi]
    vpsrlw          ymm1, ymm0, 4
    vpand           ymm1, ymm1, ymmword ptr [rip + .LC3]
    vmovdqa         ymm2, ymmword ptr [rip + .LC4]
    vpshufb         ymm1, ymm2, ymm1
    vpaddb          ymm0, ymm1, ymm0
    vpmovmskb       eax, ymm0
    add             rsi, -32
    add             rdi, 32
.LBB4:
    xor             edx, edx
    cmp             rsi, 16
    jae             .LBB5
    test            rsi, rsi
    jne             .LBB7
.LBB21:
    or              edx, eax
    or              rcx, rdx
    sete            al
    vzeroupper
    ret
.LBB5:
    add             rsi, -16
    vpcmpeqd        xmm0, xmm0, xmm0
    vpaddb          xmm0, xmm0, xmmword ptr [rdi]
    add             rdi, 16
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC5]
    vmovq           xmm2, qword ptr [rip + .LC6]
    vpshufb         xmm1, xmm2, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpmovmskb       edx, xmm0
    test            rsi, rsi
    je              .LBB21
.LBB7:
    cmp             rsi, 7
    jbe             .LBB8
    vmovq           xmm0, qword ptr [rdi + rsi - 8]
    vmovq           xmm1, qword ptr [rdi]
    vpunpcklqdq     xmm0, xmm1, xmm0
    jmp             .LBB20
.LBB8:
    cmp             rsi, 3
    jbe             .LBB9
    vmovss          xmm0, dword ptr [rdi]
    vmovss          xmm1, dword ptr [rdi + rsi - 4]
    vshufps         xmm0, xmm0, xmm1, 0
    jmp             .LBB20
.LBB9:
    cmp             rsi, 1
    jne             .LBB19
    vpbroadcastb    xmm0, byte ptr [rdi]
    jmp             .LBB20
.LBB19:
    vpbroadcastw    xmm0, word ptr [rdi]
    vpbroadcastw    xmm1, word ptr [rdi + rsi - 2]
    vpblendd        xmm0, xmm0, xmm1, 12
.LBB20:
    vpcmpeqd        xmm1, xmm1, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC5]
    vmovq           xmm2, qword ptr [rip + .LC6]
    vpshufb         xmm1, xmm2, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpmovmskb       esi, xmm0
    or              edx, esi
    or              edx, eax
    or              rcx, rdx
    sete            al
    vzeroupper
    ret

.LC0:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC1:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC2:
    .byte 15, 15, 15, 15

.LC3:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC4:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC5:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC6:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
