.intel_syntax noprefix
.text
# Check the original finder's slot and directory bounds, then return the maximum body size.
xp_host_asset:
    push ebx
    sub esp, 8
    mov eax, [esp+16]
    mov [esp], eax
    mov byte ptr [esp+4], 0
    call mt_host_toc
    test eax, eax
    jz .Xasset_none
    mov ebx, eax
    mov ecx, esp
    call host_asset_find
    test eax, eax
    jz .Xasset_none
    cmp eax, ebx
    jae .Xasset_none
    mov ecx, [eax]
    test ecx, ecx
    jz .Xasset_none
    cmp ecx, eax
    jae .Xasset_none
    sub eax, ecx
    mov edx, [esp+20]
    mov [edx], eax
    mov eax, ecx
    jmp .Xasset_done
.Xasset_none:
    xor eax, eax
.Xasset_done:
    add esp, 8
    pop ebx
    ret
