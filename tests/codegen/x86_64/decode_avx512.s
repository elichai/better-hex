.intel_syntax noprefix
decode_avx512:
    vpxor           xmm0, xmm0, xmm0
    cmp             rdx, 64
    jb              .LBB3
    vpternlogd      zmm1, zmm1, zmm1, 255
    vmovdqa64       zmm2, zmmword ptr [rip + .LC0]
    vmovdqa64       zmm3, zmmword ptr [rip + .LC1]
    vmovdqa64       zmm4, zmmword ptr [rip + .LC2]
    vpbroadcastw    zmm5, word ptr [rip + .LC3]
    .p2align        4
.LBB2:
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
    ja              .LBB2
.LBB3:
    test            rdx, rdx
    je              .LBB26
    cmp             rdx, 32
    jae             .LBB5
    vpmovb2m        k0, zmm0
    kmovq           rax, k0
    xor             ecx, ecx
    cmp             rdx, 16
    jb              .LBB8
    vpcmpeqd        ymm0, ymm0, ymm0
    vpaddb          ymm0, ymm0, ymmword ptr [rdi]
    vpsrlw          ymm1, ymm0, 4
    vpand           ymm1, ymm1, ymmword ptr [rip + .LC4]
    vmovdqa         ymm2, ymmword ptr [rip + .LC5]
    vpshufb         ymm2, ymm2, ymm1
    vpaddb          ymm2, ymm2, ymm0
    vmovdqa         ymm3, ymmword ptr [rip + .LC6]
    vpshufb         ymm1, ymm3, ymm1
    vpaddb          ymm0, ymm1, ymm0
    vpmaddubsw      ymm0, ymm0, ymmword ptr [rip + .LC7]
    vpmovmskb       r8d, ymm2
    vextracti128    xmm1, ymm0, 1
    vpackuswb       xmm0, xmm0, xmm1
    vmovdqu         xmmword ptr [rsi], xmm0
    add             rdx, -16
    je              .LBB23
    add             rdi, 32
    add             rsi, 16
    cmp             rdx, 8
    jae             .LBB12
.LBB14:
    cmp             rdx, 3
    jbe             .LBB15
.LBB28:
    vmovsd          xmm0, qword ptr [rdi + 2*rdx - 8]
    vmovsd          xmm1, qword ptr [rdi]
    vmovlhps        xmm0, xmm1, xmm0
    jmp             .LBB18
.LBB5:
    vpternlogd      zmm1, zmm1, zmm1, 255
    jne             .LBB24
    vpaddb          zmm2, zmm1, zmmword ptr [rdi]
    vpsrlw          zmm1, zmm2, 4
    vpandd          zmm3, zmm1, dword ptr [rip + .LC8]{1to16}
    vmovdqa64       zmm1, zmmword ptr [rip + .LC1]
    vpshufb         zmm1, zmm1, zmm3
    vpaddb          zmm1, zmm1, zmm2
    vmovdqa64       zmm4, zmmword ptr [rip + .LC2]
    vpshufb         zmm3, zmm4, zmm3
    vpaddb          zmm2, zmm3, zmm2
    vpmaddubsw      zmm2, zmm2, zmmword ptr [rip + .LC9]
    vpmovwb         ymmword ptr [rsi], zmm2
    jmp             .LBB25
.LBB8:
    xor             r8d, r8d
    cmp             rdx, 8
    jb              .LBB14
.LBB12:
    vpcmpeqd        xmm0, xmm0, xmm0
    vpaddb          xmm0, xmm0, xmmword ptr [rdi]
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC10]
    vmovq           xmm2, qword ptr [rip + .LC11]
    vpshufb         xmm2, xmm2, xmm1
    vpaddb          xmm2, xmm2, xmm0
    vmovq           xmm3, qword ptr [rip + .LC12]
    vpshufb         xmm1, xmm3, xmm1
    vpaddb          xmm0, xmm1, xmm0
    vpmaddubsw      xmm0, xmm0, xmmword ptr [rip + .LC13]
    vpmovmskb       ecx, xmm2
    vpackuswb       xmm0, xmm0, xmm0
    vmovq           qword ptr [rsi], xmm0
    add             rdx, -8
    je              .LBB22
    add             rdi, 16
    add             rsi, 8
    cmp             rdx, 3
    ja              .LBB28
.LBB15:
    cmp             rdx, 1
    jne             .LBB16
    vpbroadcastw    xmm0, word ptr [rdi]
    vpbroadcastw    xmm1, word ptr [rdi + 2*rdx - 2]
    vpblendd        xmm0, xmm0, xmm1, 12
    jmp             .LBB18
.LBB24:
    vpaddb          zmm2, zmm1, zmmword ptr [rdi]
    vpsrlw          zmm3, zmm2, 4
    vmovdqa64       zmm4, zmmword ptr [rip + .LC0]
    vpandq          zmm3, zmm3, zmm4
    vmovdqa64       zmm5, zmmword ptr [rip + .LC1]
    vpshufb         zmm6, zmm5, zmm3
    vpaddb          zmm6, zmm6, zmm2
    vmovdqa64       zmm7, zmmword ptr [rip + .LC2]
    vpshufb         zmm3, zmm7, zmm3
    vpbroadcastw    zmm8, word ptr [rip + .LC3]
    vpaddb          zmm2, zmm3, zmm2
    vpmaddubsw      zmm2, zmm2, zmm8
    vpaddb          zmm3, zmm1, zmmword ptr [rdi + 2*rdx - 64]
    vpsrlw          zmm1, zmm3, 4
    vpandq          zmm4, zmm1, zmm4
    vpshufb         zmm1, zmm5, zmm4
    vpaddb          zmm1, zmm1, zmm3
    vporq           zmm1, zmm1, zmm6
    vpshufb         zmm4, zmm7, zmm4
    vpaddb          zmm3, zmm4, zmm3
    vpmaddubsw      zmm3, zmm3, zmm8
    vpmovwb         ymmword ptr [rsi], zmm2
    vpmovwb         ymmword ptr [rsi + rdx - 32], zmm3
.LBB25:
    vporq           zmm0, zmm1, zmm0
.LBB26:
    vpmovb2m        k0, zmm0
    kmovq           rcx, k0
    test            rcx, rcx
    setne           al
    vzeroupper
    ret
.LBB16:
    vmovss          xmm0, dword ptr [rdi]
    vmovss          xmm1, dword ptr [rdi + 2*rdx - 4]
    vshufps         xmm0, xmm0, xmm1, 0
.LBB18:
    vpcmpeqd        xmm1, xmm1, xmm1
    vpaddb          xmm0, xmm0, xmm1
    vpsrlw          xmm1, xmm0, 4
    vpand           xmm1, xmm1, xmmword ptr [rip + .LC10]
    vmovq           xmm2, qword ptr [rip + .LC11]
    vpshufb         xmm2, xmm2, xmm1
    vpaddb          xmm2, xmm0, xmm2
    vpmovmskb       edi, xmm2
    vmovq           xmm2, qword ptr [rip + .LC12]
    vpshufb         xmm1, xmm2, xmm1
    vpaddb          xmm0, xmm1, xmm0
    vpmaddubsw      xmm0, xmm0, xmmword ptr [rip + .LC13]
    or              ecx, edi
    vpackuswb       xmm0, xmm0, xmm0
    vpsrldq         xmm1, xmm0, 4
    cmp             rdx, 3
    jbe             .LBB19
    vmovd           dword ptr [rsi], xmm0
    vmovd           dword ptr [rsi + rdx - 4], xmm1
    jmp             .LBB22
.LBB19:
    cmp             rdx, 1
    jne             .LBB21
    vpextrb         byte ptr [rsi], xmm0, 0
    jmp             .LBB22
.LBB21:
    vpextrw         word ptr [rsi], xmm0, 0
    vpextrw         word ptr [rsi + rdx - 2], xmm1, 0
.LBB22:
    or              r8d, ecx
.LBB23:
    mov             ecx, r8d
    or              rcx, rax
    test            rcx, rcx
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
    .byte 16, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

.LC4:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC5:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC6:
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0

.LC7:
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1

.LC8:
    .byte 15, 15, 15, 15

.LC9:
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1

.LC10:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15

.LC11:
    .byte 240, 224, 209, 71, 58, 160, 26, 128, 0, 0, 0, 0, 0, 0, 0, 0

.LC12:
    .byte 0, 0, 209, 209, 202, 0, 170, 0, 0, 0, 0, 0, 0, 0, 0, 0

.LC13:
    .byte 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1, 16, 1
