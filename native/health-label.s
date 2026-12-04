.intel_syntax noprefix
.text

# Show small numbers to the left of the original health bar only when that bar is actually visible.
.globl mc_draw_health_number
mc_draw_health_number:
    push ebp
    mov ebp, esp
    pushad
    mov dword ptr [esp+28], 0
    cmp dword ptr [mc_drawing], 0
    je .Hanchor_done
    cmp dword ptr [ebp+12], 999
    ja .Hanchor_done
    mov esi, [ebp+8]
    test esi, esi
    jz .Hanchor_done
    cmp dword ptr [esi+0x8c], 0
    jne .Hanchor_done
    cmp dword ptr [esi+0x90], 0
    jle .Hanchor_done
    mov edi, [esi+0x290]
    test edi, edi
    jz .Hanchor_done
    cmp [edi+0xc], esi
    jne .Hanchor_done
    test dword ptr [edi+0x14], 0xc0000000
    jnz .Hanchor_done
    lea eax, [esi+0x284]
    cmp [edi+0x18], eax
    jne .Hanchor_done
    mov eax, [esi+0x28c]
    test eax, eax
    jz .Hanchor_done
    mov edx, [eax]
    dec edx
    cmp edx, 127
    ja .Hanchor_done
    inc edx
    mov ecx, [eax+4]
    dec ecx
    cmp ecx, 63
    ja .Hanchor_done
    inc ecx
    mov esi, [edi+0x20]
    test esi, esi
    jz .Hanchor_done
    mov ebx, [edi+0x24]
    cmp ebx, [esi+0x18]
    jg .Hanchor_done
    add edx, ebx
    cmp edx, [esi+0x10]
    jle .Hanchor_done
    mov eax, [edi+0x28]
    cmp eax, [esi+0x1c]
    jg .Hanchor_done
    lea edx, [eax+ecx]
    cmp edx, [esi+0x14]
    jle .Hanchor_done
    sub ecx, 5
    sar ecx, 1
    add ecx, eax
    mov edx, [esi+0x14]
    inc edx
    cmp ecx, edx
    jge .Hanchor_top
    mov ecx, edx
.Hanchor_top:
    mov eax, [esi+0x1c]
    sub eax, 5
    cmp ecx, eax
    jle .Hanchor_bottom
    mov ecx, eax
.Hanchor_bottom:
    cmp ecx, edx
    jl .Hanchor_done
    mov eax, 4
    cmp dword ptr [ebp+12], 10
    jb .Hanchor_width
    add eax, 4
    cmp dword ptr [ebp+12], 100
    jb .Hanchor_width
    add eax, 4
.Hanchor_width:
    sub ebx, eax
    sub ebx, 2
    mov edx, [esi+0x10]
    inc edx
    cmp ebx, edx
    jl .Hanchor_done
    add eax, ebx
    dec eax
    cmp eax, [esi+0x18]
    jg .Hanchor_done
    push ecx
    push ebx
    push dword ptr [ebp+12]
    call mc_health_digits
    add esp, 12
    mov [esp+28], eax
.Hanchor_done:
    popad
    pop ebp
    ret

# Draw digits with a 3-by-5 pixel font and a one-pixel black outline, checking row stride.
mc_health_digits:
    push ebp
    mov ebp, esp
    pushad
    mov dword ptr [esp+28], 0
    lea eax, mc_health_buffer
    push eax
    push dword ptr [ebp+8]
    call mc_u32_text
    add esp, 8
    sub eax, offset mc_health_buffer
    shl eax, 2
    mov ebx, [ebp+12]
    mov ecx, [ebp+16]
    test ebx, ebx
    jle .Hdigits_done
    test ecx, ecx
    jle .Hdigits_done
    add eax, ebx
    cmp eax, [0x479878]
    ja .Hdigits_done
    lea eax, [ecx+6]
    cmp eax, [0x479868]
    ja .Hdigits_done
    mov [mc_health_x], ebx
    mov [mc_health_y], ecx
    mov eax, [0x4797bc]
    cmp eax, 8
    je .Hdigits_depth
    cmp eax, 16
    jne .Hdigits_done
.Hdigits_depth:
    shr eax, 3
    mov [mc_health_bpp], eax
    imul eax, [0x479878]
    cmp [0x4797d8], eax
    jl .Hdigits_done
    cmp dword ptr [0x479790], 0
    je .Hdigits_done
    mov dword ptr [mc_health_light], 0xffff
    mov dword ptr [mc_health_dark], 0
    cmp dword ptr [mc_health_bpp], 1
    jne .Hdigits_draw
    xor ecx, ecx
    mov edi, -1
    mov esi, 766
.Hdigits_palette:
    movzx eax, byte ptr [ecx*4+0x47b7b8]
    movzx edx, byte ptr [ecx*4+0x47b7b9]
    add eax, edx
    movzx edx, byte ptr [ecx*4+0x47b7ba]
    add eax, edx
    cmp eax, edi
    jle .Hdigits_dark
    mov edi, eax
    mov [mc_health_light], ecx
.Hdigits_dark:
    cmp eax, esi
    jge .Hdigits_palette_next
    mov esi, eax
    mov [mc_health_dark], ecx
.Hdigits_palette_next:
    inc ecx
    cmp ecx, 256
    jb .Hdigits_palette
.Hdigits_draw:
    xor ebp, ebp
.Hdigits_pass:
    lea esi, mc_health_buffer
    mov ebx, [mc_health_x]
.Hdigits_letter:
    movzx eax, byte ptr [esi]
    test eax, eax
    jz .Hdigits_next_pass
    push esi
    sub eax, 48
    imul eax, eax, 5
    lea esi, [mc_health_font+eax]
    mov edi, [mc_health_y]
    push 5
.Hdigits_row:
    movzx edx, byte ptr [esi]
    inc esi
    mov ecx, 3
.Hdigits_pixel:
    test edx, 4
    jz .Hdigits_pixel_next
    call mc_health_dot
.Hdigits_pixel_next:
    inc ebx
    shl edx, 1
    loop .Hdigits_pixel
    sub ebx, 3
    inc edi
    dec dword ptr [esp]
    jnz .Hdigits_row
    add esp, 4
    pop esi
    inc esi
    add ebx, 4
    jmp .Hdigits_letter
.Hdigits_next_pass:
    inc ebp
    cmp ebp, 2
    jb .Hdigits_pass
    mov dword ptr [esp+28], 1
.Hdigits_done:
    popad
    pop ebp
    ret

# Finish outlines before drawing digits so adjacent strokes stay white.
mc_health_dot:
    pushad
    test ebp, ebp
    jnz .Hdot_light
    lea ebp, [edi-1]
.Hdot_row:
    lea esi, [ebx-1]
.Hdot_column:
    mov eax, esi
    mov edx, ebp
    mov ecx, [mc_health_dark]
    call mc_health_store
    inc esi
    lea eax, [ebx+1]
    cmp esi, eax
    jle .Hdot_column
    inc ebp
    lea eax, [edi+1]
    cmp ebp, eax
    jle .Hdot_row
    jmp .Hdot_done
.Hdot_light:
    mov eax, ebx
    mov edx, edi
    mov ecx, [mc_health_light]
    call mc_health_store
.Hdot_done:
    popad
    ret
mc_health_store:
    imul edx, [0x4797d8]
    add edx, [0x479790]
    imul eax, [mc_health_bpp]
    add eax, edx
    cmp dword ptr [mc_health_bpp], 1
    jne .Hstore_word
    mov [eax], cl
    ret
.Hstore_word:
    mov [eax], cx
    ret

mc_health_font:
    .byte 7,5,5,5,7, 2,6,2,2,7, 7,1,7,4,7, 7,1,7,1,7, 5,5,7,1,1
    .byte 7,4,7,1,7, 7,4,7,5,7, 7,1,1,1,1, 7,5,7,5,7, 7,5,7,1,7
mc_health_buffer: .zero 12
mc_health_x: .long 0
mc_health_y: .long 0
mc_health_bpp: .long 0
mc_health_light: .long 0
mc_health_dark: .long 0
