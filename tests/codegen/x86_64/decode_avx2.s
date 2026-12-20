.intel_syntax noprefix
decode_avx2:
    xor             eax, eax
    cmp             rdx, 32
    jb              .LBB3
    xor             eax, eax
    vpcmpeqd        ymm0, ymm0, ymm0
    vpbroadcastb    ymm1, byte ptr [rip + .LC0]
    vmovdqa         ymm2, ymmword ptr [rip + .LC1]
    vmovdqa         ymm3, ymmword ptr [rip + .LC2]
    vpbroadcastw    ymm4, word ptr [rip + .LC3]
    .p2align        4
.LBB2:
    vpaddb          ymm5, ymm0, ymmword ptr [rdi]
    vpsrlw          ymm6, ymm5, 4
    vpand           ymm6, ymm6, ymm1
    vpshufb         ymm7, ymm2, ymm6
    vpaddb          ymm7, ymm7, ymm5
    vpshufb         ymm6, ymm3, ymm6
    vpaddb          ymm5, ymm6, ymm5
    vpmaddubsw      ymm5, ymm5, ymm4
    vpaddb          ymm6, ymm0, ymmword ptr [rdi + 32]
    vpsrlw          ymm8, ymm6, 4
    vpand           ymm8, ymm8, ymm1
    vpshufb         ymm9, ymm2, ymm8
    vpaddb          ymm9, ymm9, ymm6
    vpor            ymm7, ymm9, ymm7
    vpshufb         ymm8, ymm3, ymm8
    vpaddb          ymm6, ymm8, ymm6
    vpmaddubsw      ymm6, ymm6, ymm4
    vpackuswb       ymm5, ymm5, ymm6
    vpmovmskb       ecx, ymm7
    or              eax, ecx
    vpermq          ymm5, ymm5, 216
    vmovdqu         ymmword ptr [rsi], ymm5
    add             rdi, 64
    add             rsi, 32
    add             rdx, -32
    cmp             rdx, 31
    ja              .LBB2
.LBB3:
    test            rdx, rdx
    je              .LBB19
    xor             ecx, ecx
    cmp             rdx, 15
    ja              .LBB5
    cmp             rdx, 8
    jae             .LBB7
.LBB8:
    test            rdx, rdx
    jne             .LBB9
    jmp             .LBB18
.LBB5:
    vpcmpeqd        xmm0, xmm0, xmm0
    vpaddb          xmm1, xmm0, xmmword ptr [rdi]
    vpsrlw          xmm2, xmm1, 4
    vmovdqa         xmm3, xmmword ptr [rip + .LC4]
    vpand           xmm2, xmm2, xmm3
    vmovq           xmm4, qword ptr [rip + .LC5]
    vpshufb         xmm5, xmm4, xmm2
    vpaddb          xmm5, xmm5, xmm1
    vpbroadcastw    xmm6, word ptr [rip + .LC3]
    vpmaddubsw      xmm5, xmm5, xmm6
    vpaddb          xmm0, xmm0, xmmword ptr [rdi + 16]
    vpsrlw          xmm7, xmm0, 4
    vpand           xmm3, xmm7, xmm3
    vpshufb         xmm4, xmm4, xmm3
    vpaddb          xmm4, xmm4, xmm0
    vpmaddubsw      xmm4, xmm4, xmm6
    vpackuswb       xmm4, xmm5, xmm4
    vmovdqu         xmmword ptr [rsi], xmm4
    add             rdx, -16
    add             rsi, 16
    add             rdi, 32
    vmovq           xmm4, qword ptr [rip + .LC6]
    vpshufb         xmm3, xmm4, xmm3
    vpaddb          xmm0, xmm3, xmm0
    vpshufb         xmm2, xmm4, xmm2
    vpaddb          xmm1, xmm2, xmm1
    vpor            xmm0, xmm0, xmm1
    vpmovmskb       ecx, xmm0
    cmp             rdx, 8
    jb              .LBB8
.LBB7:
    vpcmpeqd        xmm0, xmm0, xmm0
    vpaddb          xmm0, xmm0, xmmword ptr [rdi]
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC4]
    vmovq           xmm2, qword ptr [rip + .LC6]
    vpshufb         xmm2, xmm2, xmm1
    vmovq           xmm3, qword ptr [rip + .LC5]
    vpshufb         xmm1, xmm3, xmm1
    vpaddb          xmm1, xmm1, xmm0
    vpmaddubsw      xmm1, xmm1, xmmword ptr [rip + .LC7]
    vpaddb          xmm0, xmm2, xmm0
    vpmovmskb       r8d, xmm0
    or              ecx, r8d
    vpackuswb       xmm0, xmm1, xmm1
    vmovq           qword ptr [rsi], xmm0
    add             rdi, 16
    add             rsi, 8
    add             rdx, -8
    test            rdx, rdx
    je              .LBB18
.LBB9:
    cmp             rdx, 3
    jbe             .LBB10
    vmovq           xmm0, qword ptr [rdi + 2*rdx - 8]
    vmovq           xmm1, qword ptr [rdi]
    vpunpcklqdq     xmm0, xmm1, xmm0
    jmp             .LBB14
.LBB10:
    cmp             rdx, 1
    jne             .LBB11
    vpbroadcastw    xmm0, word ptr [rdi]
    vpbroadcastw    xmm1, word ptr [rdi + 2*rdx - 2]
    jmp             .LBB13
.LBB11:
    vpbroadcastd    xmm0, dword ptr [rdi]
    vpbroadcastd    xmm1, dword ptr [rdi + 2*rdx - 4]
.LBB13:
    vpblendd        xmm0, xmm0, xmm1, 12
.LBB14:
    vpcmpeqd        xmm1, xmm1, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC4]
    vmovq           xmm2, qword ptr [rip + .LC6]
    vpshufb         xmm2, xmm2, xmm1
    vpaddb          xmm2, xmm0, xmm2
    vpmovmskb       edi, xmm2
    vmovq           xmm2, qword ptr [rip + .LC5]
    vpshufb         xmm1, xmm2, xmm1
    vpaddb          xmm0, xmm1, xmm0
    vpmaddubsw      xmm0, xmm0, xmmword ptr [rip + .LC7]
    or              ecx, edi
    vpackuswb       xmm0, xmm0, xmm0
    vpsrldq         xmm1, xmm0, 4
    cmp             rdx, 3
    jbe             .LBB15
    vmovd           dword ptr [rsi], xmm0
    vmovd           dword ptr [rsi + rdx - 4], xmm1
    jmp             .LBB18
.LBB15:
    cmp             rdx, 1
    jne             .LBB17
    vpextrb         byte ptr [rsi], xmm0, 0
    jmp             .LBB18
.LBB17:
    vpextrw         word ptr [rsi], xmm0, 0
    vpextrw         word ptr [rsi + rdx - 2], xmm1, 0
.LBB18:
    or              eax, ecx
.LBB19:
    test            eax, eax
    setne           al
    vzeroupper
    ret

.LC0:
    .byte 15

.LC1:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC2:
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0

.LC3:
    .byte 16, 1

.LC4:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC5:
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0

.LC6:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC7:
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1
