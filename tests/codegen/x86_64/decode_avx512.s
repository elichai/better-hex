.intel_syntax noprefix
decode_avx512:
    xor             eax, eax
    cmp             rdx, 64
    jb              .LBB1
    vpternlogd      zmm0, zmm0, zmm0, 255
    vmovdqa64       zmm1, zmmword ptr [rip + .LC0]
    vmovdqa64       zmm2, zmmword ptr [rip + .LC1]
    vmovdqa64       zmm3, zmmword ptr [rip + .LC2]
    vpbroadcastw    zmm4, word ptr [rip + .LC3]
    .p2align        4
.LBB5:
    vpaddb          zmm5, zmm0, zmmword ptr [rdi]
    vpsrlw          zmm6, zmm5, 4
    vpandq          zmm6, zmm6, zmm1
    vpshufb         zmm7, zmm2, zmm6
    vpaddb          zmm7, zmm7, zmm5
    vpshufb         zmm6, zmm3, zmm6
    vpaddb          zmm5, zmm6, zmm5
    vpaddb          zmm6, zmm0, zmmword ptr [rdi + 64]
    vpmaddubsw      zmm5, zmm5, zmm4
    vpsrlw          zmm8, zmm6, 4
    vpandq          zmm8, zmm8, zmm1
    vpshufb         zmm9, zmm2, zmm8
    vpaddb          zmm9, zmm9, zmm6
    vporq           zmm7, zmm9, zmm7
    vpshufb         zmm8, zmm3, zmm8
    vpaddb          zmm6, zmm8, zmm6
    vpmaddubsw      zmm6, zmm6, zmm4
    vpmovb2m        k0, zmm7
    kmovq           rcx, k0
    or              rax, rcx
    vpmovwb         ymmword ptr [rsi], zmm5
    vpmovwb         ymmword ptr [rsi + 32], zmm6
    sub             rdi, -128
    add             rsi, 64
    add             rdx, -64
    cmp             rdx, 63
    ja              .LBB5
.LBB1:
    test            rdx, rdx
    je              .LBB23
    xor             r8d, r8d
    cmp             rdx, 32
    jb              .LBB3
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
    je              .LBB22
    add             rsi, 32
    add             rdi, 64
    cmp             rdx, 16
    jae             .LBB9
    jmp             .LBB10
.LBB3:
    xor             ecx, ecx
    cmp             rdx, 16
    jb              .LBB10
.LBB9:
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
.LBB10:
    cmp             rdx, 8
    jae             .LBB11
    test            rdx, rdx
    jne             .LBB13
    jmp             .LBB21
.LBB11:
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
    je              .LBB21
.LBB13:
    cmp             rdx, 3
    jbe             .LBB14
    vmovsd          xmm0, qword ptr [rdi + 2*rdx - 8]
    vmovsd          xmm1, qword ptr [rdi]
    vmovlhps        xmm0, xmm1, xmm0
    jmp             .LBB17
.LBB14:
    cmp             rdx, 1
    jne             .LBB15
    vpbroadcastw    xmm0, word ptr [rdi]
    vpbroadcastw    xmm1, word ptr [rdi + 2*rdx - 2]
    vpblendd        xmm0, xmm0, xmm1, 12
    jmp             .LBB17
.LBB15:
    vmovss          xmm0, dword ptr [rdi]
    vmovss          xmm1, dword ptr [rdi + 2*rdx - 4]
    vshufps         xmm0, xmm0, xmm1, 0
.LBB17:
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
    jbe             .LBB18
    vmovd           dword ptr [rsi], xmm0
    vmovd           dword ptr [rsi + rdx - 4], xmm1
    jmp             .LBB21
.LBB18:
    cmp             rdx, 1
    jne             .LBB20
    vpextrb         byte ptr [rsi], xmm0, 0
    jmp             .LBB21
.LBB20:
    vpextrw         word ptr [rsi], xmm0, 0
    vpextrw         word ptr [rsi + rdx - 2], xmm1, 0
.LBB21:
    or              ecx, r8d
.LBB22:
    mov             ecx, ecx
    or              rax, rcx
.LBB23:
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
