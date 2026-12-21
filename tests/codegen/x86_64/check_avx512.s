.intel_syntax noprefix
check_avx512:
    xor             eax, eax
    cmp             rsi, 64
    jb              .LBB1
    lea             rdx, [rsi - 64]
    mov             r8, rdx
    shr             r8, 6
    je              .LBB3
    inc             r8
    and             r8, -2
    xor             ecx, ecx
    vpternlogd      zmm0, zmm0, zmm0, 255
    vmovdqa64       zmm1, zmmword ptr [rip + .LC0]
    vmovdqa64       zmm2, zmmword ptr [rip + .LC1]
    .p2align        4
.LBB19:
    vpaddb          zmm3, zmm0, zmmword ptr [rdi]
    vpsrlw          zmm4, zmm3, 4
    vpandq          zmm4, zmm4, zmm1
    vpshufb         zmm4, zmm2, zmm4
    vpaddb          zmm3, zmm4, zmm3
    vpmovb2m        k0, zmm3
    kmovq           r9, k0
    mov             r10, rcx
    or              r10, r9
    vpaddb          zmm3, zmm0, zmmword ptr [rdi + 64]
    vpsrlw          zmm4, zmm3, 4
    vpandq          zmm4, zmm4, zmm1
    vpshufb         zmm4, zmm2, zmm4
    vpaddb          zmm3, zmm4, zmm3
    vpmovb2m        k0, zmm3
    kmovq           rcx, k0
    or              rcx, r10
    add             rsi, -128
    sub             rdi, -128
    add             r8, -2
    jne             .LBB19
    test            dl, 64
    je              .LBB5
    cmp             rsi, 32
    jae             .LBB7
.LBB8:
    xor             edx, edx
    cmp             rsi, 16
    jae             .LBB9
.LBB10:
    test            rsi, rsi
    jne             .LBB11
.LBB17:
    or              edx, eax
    or              rcx, rdx
    sete            al
    vzeroupper
    ret
.LBB1:
    xor             ecx, ecx
    cmp             rsi, 32
    jb              .LBB8
    jmp             .LBB7
.LBB3:
    xor             ecx, ecx
.LBB5:
    vpternlogd      zmm0, zmm0, zmm0, 255
    vpaddb          zmm0, zmm0, zmmword ptr [rdi]
    mov             rdx, rcx
    vpsrlw          zmm1, zmm0, 4
    vpandd          zmm1, zmm1, dword ptr [rip + .LC2]{1to16}
    vmovdqa64       zmm2, zmmword ptr [rip + .LC1]
    vpshufb         zmm1, zmm2, zmm1
    vpaddb          zmm0, zmm1, zmm0
    vpmovb2m        k0, zmm0
    kmovq           rcx, k0
    or              rcx, rdx
    add             rsi, -64
    add             rdi, 64
    cmp             rsi, 32
    jb              .LBB8
.LBB7:
    add             rsi, -32
    vpcmpeqd        ymm0, ymm0, ymm0
    vpaddb          ymm0, ymm0, ymmword ptr [rdi]
    add             rdi, 32
    vpsrlw          ymm1, ymm0, 4
    vpand           ymm1, ymm1, ymmword ptr [rip + .LC3]
    vmovdqa         ymm2, ymmword ptr [rip + .LC4]
    vpshufb         ymm1, ymm2, ymm1
    vpaddb          ymm0, ymm1, ymm0
    vpmovmskb       eax, ymm0
    xor             edx, edx
    cmp             rsi, 16
    jb              .LBB10
.LBB9:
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
    je              .LBB17
.LBB11:
    cmp             rsi, 7
    jbe             .LBB12
    vmovq           xmm0, qword ptr [rdi + rsi - 8]
    vmovq           xmm1, qword ptr [rdi]
    vpunpcklqdq     xmm0, xmm1, xmm0
    jmp             .LBB16
.LBB12:
    cmp             rsi, 3
    jbe             .LBB13
    vmovss          xmm0, dword ptr [rdi]
    vmovss          xmm1, dword ptr [rdi + rsi - 4]
    vshufps         xmm0, xmm0, xmm1, 0
    jmp             .LBB16
.LBB13:
    cmp             rsi, 1
    jne             .LBB15
    vpbroadcastb    xmm0, byte ptr [rdi]
    jmp             .LBB16
.LBB15:
    vpbroadcastw    xmm0, word ptr [rdi]
    vpbroadcastw    xmm1, word ptr [rdi + rsi - 2]
    vpblendd        xmm0, xmm0, xmm1, 12
.LBB16:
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
