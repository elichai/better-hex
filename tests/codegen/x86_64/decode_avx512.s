.intel_syntax noprefix
decode_avx512:
    cmp             rdx, 64
    jb              .LBB1
    vpxor           xmm0, xmm0, xmm0
    vpternlogd      zmm1, zmm1, zmm1, 255
    vmovdqa64       zmm2, zmmword ptr [rip + .LC0]
    vmovdqa64       zmm3, zmmword ptr [rip + .LC1]
    vmovdqa64       zmm4, zmmword ptr [rip + .LC2]
    vpbroadcastw    zmm5, word ptr [rip + .LC3]
    .p2align        4
.LBB6:
    vpaddb          zmm6, zmm1, zmmword ptr [rdi]
    vpsrlw          zmm7, zmm6, 4
    vpandq          zmm7, zmm7, zmm2
    vpshufb         zmm8, zmm3, zmm7
    vpaddb          zmm8, zmm8, zmm6
    vpshufb         zmm7, zmm4, zmm7
    vpaddb          zmm6, zmm7, zmm6
    vpmaddubsw      zmm6, zmm6, zmm5
    vpaddb          zmm7, zmm1, zmmword ptr [rdi + 64]
    vpsrlw          zmm9, zmm7, 4
    vpandq          zmm9, zmm9, zmm2
    vpshufb         zmm10, zmm3, zmm9
    vpaddb          zmm10, zmm10, zmm7
    vpternlogq      zmm0, zmm10, zmm8, 254
    vpshufb         zmm8, zmm4, zmm9
    vpaddb          zmm7, zmm8, zmm7
    vpmaddubsw      zmm7, zmm7, zmm5
    vpmovwb         ymmword ptr [rsi], zmm6
    vpmovwb         ymmword ptr [rsi + 32], zmm7
    sub             rdi, -128
    add             rsi, 64
    add             rdx, -64
    cmp             rdx, 63
    ja              .LBB6
    vpmovb2m        k0, zmm0
    kmovq           rax, k0
    test            rdx, rdx
    jne             .LBB3
.LBB25:
    test            rax, rax
    setne           al
    vzeroupper
    ret
.LBB1:
    xor             eax, eax
    test            rdx, rdx
    je              .LBB25
.LBB3:
    xor             r8d, r8d
    cmp             rdx, 32
    jb              .LBB4
    vpcmpeqd        ymm0, ymm0, ymm0
    vpaddb          ymm1, ymm0, ymmword ptr [rdi]
    vpsrlw          ymm2, ymm1, 4
    vpbroadcastb    ymm3, byte ptr [rip + .LC4]
    vpand           ymm2, ymm2, ymm3
    vmovdqa         ymm4, ymmword ptr [rip + .LC5]
    vpshufb         ymm5, ymm4, ymm2
    vpbroadcastw    ymm6, word ptr [rip + .LC3]
    vpaddb          ymm5, ymm5, ymm1
    vpmaddubsw      ymm5, ymm5, ymm6
    vpaddb          ymm0, ymm0, ymmword ptr [rdi + 32]
    vpsrlw          ymm7, ymm0, 4
    vpand           ymm3, ymm7, ymm3
    vpshufb         ymm4, ymm4, ymm3
    vpaddb          ymm4, ymm4, ymm0
    vpmaddubsw      ymm4, ymm4, ymm6
    vpackuswb       ymm4, ymm5, ymm4
    vpermq          ymm4, ymm4, 216
    vmovdqu         ymmword ptr [rsi], ymm4
    vmovdqa         ymm4, ymmword ptr [rip + .LC6]
    vpshufb         ymm3, ymm4, ymm3
    vpaddb          ymm0, ymm3, ymm0
    vpshufb         ymm2, ymm4, ymm2
    vpaddb          ymm1, ymm2, ymm1
    vpor            ymm0, ymm0, ymm1
    vpmovmskb       ecx, ymm0
    add             rdx, -32
    je              .LBB24
    add             rsi, 32
    add             rdi, 64
    cmp             rdx, 16
    jae             .LBB11
    jmp             .LBB12
.LBB4:
    xor             ecx, ecx
    cmp             rdx, 16
    jb              .LBB12
.LBB11:
    vpcmpeqd        xmm0, xmm0, xmm0
    vpaddb          xmm1, xmm0, xmmword ptr [rdi]
    vpsrlw          xmm2, xmm1, 4
    vmovdqa         xmm3, xmmword ptr [rip + .LC7]
    vpand           xmm2, xmm2, xmm3
    vmovq           xmm4, qword ptr [rip + .LC8]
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
    vmovq           xmm4, qword ptr [rip + .LC9]
    vpshufb         xmm3, xmm4, xmm3
    vpaddb          xmm0, xmm3, xmm0
    vpshufb         xmm2, xmm4, xmm2
    vpaddb          xmm1, xmm2, xmm1
    vpor            xmm0, xmm0, xmm1
    vpmovmskb       r8d, xmm0
.LBB12:
    cmp             rdx, 8
    jae             .LBB13
    test            rdx, rdx
    jne             .LBB15
    jmp             .LBB23
.LBB13:
    vpcmpeqd        xmm0, xmm0, xmm0
    vpaddb          xmm0, xmm0, xmmword ptr [rdi]
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC7]
    vmovq           xmm2, qword ptr [rip + .LC9]
    vpshufb         xmm2, xmm2, xmm1
    vmovq           xmm3, qword ptr [rip + .LC8]
    vpshufb         xmm1, xmm3, xmm1
    vpaddb          xmm1, xmm1, xmm0
    vpmaddubsw      xmm1, xmm1, xmmword ptr [rip + .LC10]
    vpaddb          xmm0, xmm2, xmm0
    vpmovmskb       r9d, xmm0
    or              r8d, r9d
    vpackuswb       xmm0, xmm1, xmm1
    vmovq           qword ptr [rsi], xmm0
    add             rdi, 16
    add             rsi, 8
    add             rdx, -8
    test            rdx, rdx
    je              .LBB23
.LBB15:
    cmp             rdx, 3
    jbe             .LBB16
    vmovsd          xmm0, qword ptr [rdi + 2*rdx - 8]
    vmovsd          xmm1, qword ptr [rdi]
    vmovlhps        xmm0, xmm1, xmm0
    jmp             .LBB19
.LBB16:
    cmp             rdx, 1
    jne             .LBB17
    vpbroadcastw    xmm0, word ptr [rdi]
    vpbroadcastw    xmm1, word ptr [rdi + 2*rdx - 2]
    vpblendd        xmm0, xmm0, xmm1, 12
    jmp             .LBB19
.LBB17:
    vmovss          xmm0, dword ptr [rdi]
    vmovss          xmm1, dword ptr [rdi + 2*rdx - 4]
    vshufps         xmm0, xmm0, xmm1, 0
.LBB19:
    vpcmpeqd        xmm1, xmm1, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC7]
    vmovq           xmm2, qword ptr [rip + .LC9]
    vpshufb         xmm2, xmm2, xmm1
    vpaddb          xmm2, xmm0, xmm2
    vpmovmskb       edi, xmm2
    vmovq           xmm2, qword ptr [rip + .LC8]
    vpshufb         xmm1, xmm2, xmm1
    vpaddb          xmm0, xmm1, xmm0
    vpmaddubsw      xmm0, xmm0, xmmword ptr [rip + .LC10]
    or              r8d, edi
    vpackuswb       xmm0, xmm0, xmm0
    vpsrldq         xmm1, xmm0, 4
    cmp             rdx, 3
    jbe             .LBB20
    vmovd           dword ptr [rsi], xmm0
    vmovd           dword ptr [rsi + rdx - 4], xmm1
    jmp             .LBB23
.LBB20:
    cmp             rdx, 1
    jne             .LBB22
    vpextrb         byte ptr [rsi], xmm0, 0
    jmp             .LBB23
.LBB22:
    vpextrw         word ptr [rsi], xmm0, 0
    vpextrw         word ptr [rsi + rdx - 2], xmm1, 0
.LBB23:
    or              ecx, r8d
.LBB24:
    mov             ecx, ecx
    or              rax, rcx
    test            rax, rax
    setne           al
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
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0

.LC3:
    .byte 16, 1

.LC4:
    .byte 15

.LC5:
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0

.LC6:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC7:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC8:
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0

.LC9:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC10:
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1
