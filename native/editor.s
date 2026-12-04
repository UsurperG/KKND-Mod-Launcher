.intel_syntax noprefix
.text

# Register production using the edition's base costs and times, preserving payments on existing orders.
mc_editor_register_cost:
    mov edx, [eax+0x46f2b4]
    pushfd
    pushad
    call mc_is_active
    test eax, eax
    jz .Pcost_done
    mov eax, [0x46e8d0]
    mov edx, ebx
    imul ecx, edx, 100
    mov ecx, [ecx+0x46f2b4]
    call mc_discount_quote
    mov [esp+20], eax
.Pcost_done:
    popad
    popfd
    mov [esi+0x24], edx
    jmp game_44670c
mc_editor_register_time:
    mov eax, [eax+0x46f308]
    pushfd
    pushad
    mov ecx, eax
    push 13
    push dword ptr [0x46e8d0]
    push ebx
    push ecx
    push ecx
    call mc_eval
    add esp, 20
    mov [esp+28], eax
    popad
    popfd
    mov [esi+4], edi
    jmp game_446715

# Enemy AI construction uses the same result in seconds, followed by the original difficulty calculation.
mc_editor_ai_time:
    mov ebx, [edx*4+0x46f308]
    pushfd
    pushad
    push 13
    push dword ptr [esi+0x2a0]
    push dword ptr [edi+0xc]
    push ebx
    push ebx
    call mc_eval
    add esp, 20
    mov [esp+16], eax
    popad
    popfd
    jmp game_409f28

# Use the same original time when adjusting AI initial production, queues and plan changes.
.macro mc_editor_time_read label, input, result, continuation
\label:
    pushfd
    pushad
    mov ebx, \input
    mov ecx, [ebx+0x46f308]
    mov eax, ebx
    xor edx, edx
    mov edi, 100
    div edi
    push 13
    push dword ptr [esi+0x2a0]
    push eax
    push ecx
    push ecx
    call mc_eval
    add esp, 20
    mov [esp+\result], eax
    popad
    popfd
    jmp \continuation
.endm
mc_editor_time_read mc_editor_ai_order_time, eax, 24, game_409950
mc_editor_time_read mc_editor_ai_queue_time, edx, 24, game_409a66
mc_editor_time_read mc_editor_ai_plan_time, eax, 28, game_409b85

# Rebind type-specific editor fields in tables cloned by the entity module, preserving its health result.
mc_editor_merge:
    pushad
    mov esi, [esp+36]
    mov edi, [esp+40]
    mov eax, [esi+0x14]
    mov ebx, [esi+0x10]
    call mc_owner_template
    test ecx, ecx
    jz .Pmerge_done
    mov eax, [ecx+20]
    mov [edi+20], eax
    mov eax, [ecx+24]
    mov [edi+24], eax
    mov eax, [ecx+32]
    mov [edi+32], eax
    mov eax, [ecx+36]
    mov [edi+36], eax
    mov eax, [ecx+40]
    mov [edi+40], eax
    mov eax, [ecx+68]
    mov [edi+68], eax
.Pmerge_done:
    popad
    ret

# Existing and loaded turrets use the new cloned definition without reading stale definition pointers.
mc_editor_turret_bind:
    pushad
    mov eax, [esi+0x18]
    cmp dword ptr [eax+36], 0
    jle .Pturret_bind_done
    mov edx, [eax+68]
    test edx, edx
    jz .Pturret_bind_done
    mov eax, [esi+0x1c]
    test eax, eax
    jz .Pturret_bind_done
    cmp [eax+8], esi
    jne .Pturret_bind_done
    mov [eax+0x28], edx
.Pturret_bind_done:
    popad
    ret
