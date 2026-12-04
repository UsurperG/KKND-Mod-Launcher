.intel_syntax noprefix
.text

# Return the end pointer of numeric strings so modules need not depend on game string functions.
.globl mc_u32_text
mc_u32_text:
    push ebx
    push esi
    mov eax, [esp+12]
    mov esi, [esp+16]
    xor ecx, ecx
    mov ebx, 10
.Tnumber_push:
    xor edx, edx
    div ebx
    add edx, 48
    push edx
    inc ecx
    test eax, eax
    jnz .Tnumber_push
.Tnumber_pop:
    pop eax
    mov [esi], al
    inc esi
    loop .Tnumber_pop
    mov byte ptr [esi], 0
    mov eax, esi
    pop esi
    pop ebx
    ret

# Check locked-surface depth, stride and bounds before drawing small English status text.
.globl mc_draw_text
mc_draw_text:
    push ebp
    mov ebp, esp
    pushad
    cmp dword ptr [mc_drawing], 0
    je .Tdone
    mov esi, [ebp+8]
    mov ebx, [ebp+12]
    mov ecx, [ebp+16]
    test ebx, ebx
    js .Tdone
    test ecx, ecx
    js .Tdone
    lea eax, [ecx+12]
    cmp eax, [0x479868]
    ja .Tdone
    mov eax, [0x4797bc]
    cmp eax, 8
    je .Tdepth
    cmp eax, 16
    jne .Tdone
.Tdepth:
    shr eax, 3
    mov [mc_text_bpp], eax
    imul eax, [0x479878]
    cmp [0x4797d8], eax
    jl .Tdone
    cmp dword ptr [0x479790], 0
    je .Tdone
    mov dword ptr [mc_text_light], 0xffff
    mov dword ptr [mc_text_dark], 0
    cmp dword ptr [mc_text_bpp], 1
    jne .Tposition
    push ecx
    push esi
    xor ecx, ecx
    mov edi, -1
    mov esi, 766
.Tpalette:
    movzx eax, byte ptr [ecx*4+0x47b7b8]
    movzx edx, byte ptr [ecx*4+0x47b7b9]
    add eax, edx
    movzx edx, byte ptr [ecx*4+0x47b7ba]
    add eax, edx
    cmp eax, edi
    jle .Tdark
    mov edi, eax
    mov [mc_text_light], ecx
.Tdark:
    cmp eax, esi
    jge .Tpalette_next
    mov esi, eax
    mov [mc_text_dark], ecx
.Tpalette_next:
    inc ecx
    cmp ecx, 256
    jb .Tpalette
    pop esi
    pop ecx
.Tposition:
    imul ecx, [0x4797d8]
    add ecx, [0x479790]
    mov [mc_text_row], ecx
.Tletter:
    movzx eax, byte ptr [esi]
    test eax, eax
    jz .Tdone
    inc esi
    cmp eax, 32
    jb .Tdone
    cmp eax, 126
    ja .Tdone
    lea ecx, [ebx+8]
    cmp ecx, [0x479878]
    ja .Tdone
    sub eax, 32
    imul eax, eax, 12
    lea edx, [mc_font_bits+eax]
    push esi
    mov edi, [mc_text_row]
    mov eax, ebx
    imul eax, [mc_text_bpp]
    add edi, eax
    mov esi, 12
.Trow:
    push edi
    movzx ecx, byte ptr [edx]
    inc edx
    push edx
    mov edx, 8
.Tpixel:
    mov eax, [mc_text_dark]
    test ecx, 128
    jz .Tpixel_store
    mov eax, [mc_text_light]
.Tpixel_store:
    cmp dword ptr [mc_text_bpp], 1
    jne .Tword
    stosb
    jmp .Tpixel_next
.Tword:
    stosw
.Tpixel_next:
    shl ecx, 1
    dec edx
    jnz .Tpixel
    pop edx
    pop edi
    add edi, [0x4797d8]
    dec esi
    jnz .Trow
    pop esi
    add ebx, 8
    jmp .Tletter
.Tdone:
    popad
    pop ebp
    ret

mc_text_bpp: .long 0
mc_text_light: .long 0
mc_text_dark: .long 0
mc_text_row: .long 0
