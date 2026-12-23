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
    je              .LBB20
    cmp             rdx, 16
    jb              .LBB7
    vpcmpeqd        ymm0, ymm0, ymm0
    vpaddb          ymm0, ymm0, ymmword ptr [rdi]
    vpsrlw          ymm1, ymm0, 4
    vpand           ymm1, ymm1, ymmword ptr [rip + .LC4]
    vmovdqa         ymm2, ymmword ptr [rip + .LC1]
    vpshufb         ymm2, ymm2, ymm1
    vpaddb          ymm2, ymm2, ymm0
    vmovdqa         ymm3, ymmword ptr [rip + .LC2]
    vpshufb         ymm1, ymm3, ymm1
    vpaddb          ymm0, ymm1, ymm0
    vpmaddubsw      ymm0, ymm0, ymmword ptr [rip + .LC5]
    vpmovmskb       ecx, ymm2
    or              eax, ecx
    vextracti128    xmm1, ymm0, 1
    vpackuswb       xmm0, xmm0, xmm1
    vmovdqu         xmmword ptr [rsi], xmm0
    add             rdx, -16
    je              .LBB20
    add             rdi, 32
    add             rsi, 16
.LBB7:
    xor             ecx, ecx
    cmp             rdx, 8
    jb              .LBB10
    vpcmpeqd        xmm0, xmm0, xmm0
    vpaddb          xmm0, xmm0, xmmword ptr [rdi]
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC6]
    vmovq           xmm2, qword ptr [rip + .LC7]
    vpshufb         xmm2, xmm2, xmm1
    vpaddb          xmm2, xmm2, xmm0
    vmovq           xmm3, qword ptr [rip + .LC8]
    vpshufb         xmm1, xmm3, xmm1
    vpaddb          xmm0, xmm1, xmm0
    vpmaddubsw      xmm0, xmm0, xmmword ptr [rip + .LC9]
    vpmovmskb       ecx, xmm2
    vpackuswb       xmm0, xmm0, xmm0
    vmovq           qword ptr [rsi], xmm0
    add             rdx, -8
    je              .LBB19
    add             rdi, 16
    add             rsi, 8
.LBB10:
    cmp             rdx, 3
    jbe             .LBB11
    vmovq           xmm0, qword ptr [rdi + 2*rdx - 8]
    vmovq           xmm1, qword ptr [rdi]
    vpunpcklqdq     xmm0, xmm1, xmm0
    jmp             .LBB15
.LBB11:
    cmp             rdx, 1
    jne             .LBB12
    vpbroadcastw    xmm0, word ptr [rdi]
    vpbroadcastw    xmm1, word ptr [rdi + 2*rdx - 2]
    jmp             .LBB14
.LBB12:
    vpbroadcastd    xmm0, dword ptr [rdi]
    vpbroadcastd    xmm1, dword ptr [rdi + 2*rdx - 4]
.LBB14:
    vpblendd        xmm0, xmm0, xmm1, 12
.LBB15:
    vpcmpeqd        xmm1, xmm1, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC6]
    vmovq           xmm2, qword ptr [rip + .LC7]
    vpshufb         xmm2, xmm2, xmm1
    vpaddb          xmm2, xmm0, xmm2
    vpmovmskb       edi, xmm2
    vmovq           xmm2, qword ptr [rip + .LC8]
    vpshufb         xmm1, xmm2, xmm1
    vpaddb          xmm0, xmm1, xmm0
    vpmaddubsw      xmm0, xmm0, xmmword ptr [rip + .LC9]
    or              ecx, edi
    vpackuswb       xmm0, xmm0, xmm0
    vpsrldq         xmm1, xmm0, 4
    cmp             rdx, 3
    jbe             .LBB16
    vmovd           dword ptr [rsi], xmm0
    vmovd           dword ptr [rsi + rdx - 4], xmm1
    jmp             .LBB19
.LBB16:
    cmp             rdx, 1
    jne             .LBB18
    vpextrb         byte ptr [rsi], xmm0, 0
    jmp             .LBB19
.LBB18:
    vpextrw         word ptr [rsi], xmm0, 0
    vpextrw         word ptr [rsi + rdx - 2], xmm1, 0
.LBB19:
    or              eax, ecx
.LBB20:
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
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC5:
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1

.LC6:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC7:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC8:
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0

.LC9:
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1
