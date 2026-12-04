.intel_syntax noprefix
.text

# When range or reload providers exist, evaluate inter-burst delays through the same ordered aggregation.
# Apply only on the final shot that restores ammunition, leaving within-burst intervals unchanged.
mc_extended_turret_reload:
    pushad
    cmp dword ptr [mc_extended_reload], 0
    je .Textended_done
    mov edi, [esi+8]
    test edi, edi
    jz .Textended_done
    cmp dword ptr [esi+0x18], 0
    jle .Textended_done
    mov ecx, [esi+0x28]
    test ecx, ecx
    jz .Textended_done
    mov eax, [esi+0x1c]
    cmp eax, [ecx+0x14]
    jne .Textended_done
    push edi
    call mc_entity_canonical
    add esp, 4
    mov eax, [eax+68]
    test eax, eax
    jz .Textended_done
    mov edx, [eax+12]
    add edx, [eax+16]
    jle .Textended_done
    push 10
    push dword ptr [edi+0x14]
    push dword ptr [edi+0x10]
    push dword ptr [esi+0x18]
    push edx
    call mc_eval
    add esp, 20
    mov [esi+0x18], eax
.Textended_done:
    popad
    ret
.balign 4
mc_extended_reload: .long 0

# When attacks stop, reload the original idle animation and reset the frame position for shared turrets.
.globl mc_turret_clear_target
mc_turret_clear_target:
    push ebx
    mov ebx, [esp+8]
    test ebx, ebx
    jz .Tclear_ignored
    mov eax, [ebx+0x10]
    cmp eax, 0x4489c0
    je .Tclear_target
    cmp eax, 0x448b50
    je .Tclear_animation
    cmp eax, 0x448c00
    je .Tclear_animation
    cmp eax, 0x448c50
    jne .Tclear_ignored
.Tclear_animation:
    mov ecx, [ebx+4]
    test ecx, ecx
    jz .Tclear_target
    mov eax, [ebx+0x28]
    test eax, eax
    jz .Tclear_target
    mov edx, [eax+0x18]
    cmp edx, -1
    je .Tclear_target
    mov eax, [ebx+0x14]
    cmp eax, 255
    ja .Tclear_target
    mov eax, [eax*4+0x47d378]
    push eax
    call 0x427200
.Tclear_target:
    mov dword ptr [ebx+12], 0
    mov dword ptr [ebx+0x30], 0
    mov dword ptr [ebx+0x10], 0x4489c0
    mov eax, 1
    pop ebx
    ret
.Tclear_ignored:
    # Do not interpret separate pump, production-facility or aircraft attachment states as combat turret fields.
    xor eax, eax
    pop ebx
    ret
