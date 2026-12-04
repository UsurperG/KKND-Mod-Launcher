.intel_syntax noprefix
.text

# Replace only specified files opened read-only by the game; writes and saves retain their original paths.
.globl ov_open
ov_open:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    sub esp, 260
    mov ebx, [ebp+8]
    test ebx, ebx
    jz .Ooriginal
    cmp dword ptr [ebp+24], 3
    jne .Ooriginal
    test dword ptr [ebp+12], 0x50010116
    jnz .Ooriginal
    test dword ptr [ebp+28], 0x04000000
    jnz .Ooriginal
    mov esi, esp
    push 0
    push esi
    push 260
    push ebx
    mov eax, [ov_fullpath_iat]
    call [eax]
    test eax, eax
    jz .Ooriginal
    cmp eax, 260
    jae .Ooriginal
    mov edi, [ov_table]
    mov edx, [ov_count]
.Onext:
    test edx, edx
    jz .Ooriginal
    mov eax, [edi]
    mov ecx, esi
    call ov_equal
    test eax, eax
    jnz .Ofound
    add edi, 8
    dec edx
    jmp .Onext
.Ofound:
    mov ebx, [edi+4]
.Ooriginal:
    push dword ptr [ebp+32]
    push dword ptr [ebp+28]
    push dword ptr [ebp+24]
    push dword ptr [ebp+20]
    push dword ptr [ebp+16]
    push dword ptr [ebp+12]
    push ebx
    mov eax, [ov_create_iat]
    call [eax]
    lea esp, [ebp-12]
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret 28

# Normalize paths on each call's stack, treating ASCII case and path separators equivalently.
ov_equal:
    push ebx
    push edx
.Ocompare:
    movzx ebx, byte ptr [eax]
    movzx edx, byte ptr [ecx]
    cmp ebx, 47
    jne .Oleft_case
    mov ebx, 92
.Oleft_case:
    cmp ebx, 65
    jb .Oright
    cmp ebx, 90
    ja .Oright
    add ebx, 32
.Oright:
    cmp edx, 47
    jne .Oright_case
    mov edx, 92
.Oright_case:
    cmp edx, 65
    jb .Otest
    cmp edx, 90
    ja .Otest
    add edx, 32
.Otest:
    cmp ebx, edx
    jne .Ounequal
    test ebx, ebx
    jz .Oequal
    inc eax
    inc ecx
    jmp .Ocompare
.Oequal:
    mov eax, 1
    jmp .Oreturn
.Ounequal:
    xor eax, eax
.Oreturn:
    pop edx
    pop ebx
    ret
.balign 4
.globl ov_create_iat
ov_create_iat: .long 0
.globl ov_fullpath_iat
ov_fullpath_iat: .long 0
.globl ov_table
ov_table: .long 0
.globl ov_count
ov_count: .long 0
