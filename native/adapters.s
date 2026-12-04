.intel_syntax noprefix
.text

# Production orders, tooltips and AI estimates share the same base-cost snapshot and calculation.
mc_discount_quote:
    push ebx
    push esi
    push edi
    mov edi, ecx
    cmp edx, 78
    ja .Mquote_base
    test ecx, ecx
    jle .Mquote_base
    mov ebx, 2
    cmp edx, 40
    jb .Mquote_stat
    mov ebx, 17
.Mquote_stat:
    push ebx
    push eax
    push edx
    push ecx
    push ecx
    call mc_eval
    add esp, 20
    jmp .Mquote_done
.Mquote_base:
    mov eax, edi
.Mquote_done:
    pop edi
    pop esi
    pop ebx
    ret

# Start with the projectile's original veterancy result, then apply damage from the base weapon data.
mc_finish_projectile:
    mov esi, ecx
    call mc_is_active
    test eax, eax
    jz .Mshot_done
    mov ebx, [esi+0x80]
    test ebx, ebx
    jz .Mshot_done
    mov word ptr [esi+0x92], 0x524e
    mov eax, [ebx+0x14]
    cmp eax, [0x46e8d0]
    jne .Mshot_hostile
    mov word ptr [esi+0x92], 0x524c
    jmp .Mshot_ready
.Mshot_hostile:
    call mc_hostile_controller
    je .Mshot_ready
.Mshot_ready:
    # Apply static editor rules to neutral and allied owners without changing damage-credit eligibility.
    mov ebp, [ebx+0x10]
    cmp ebp, 78
    ja .Mshot_done
    mov ebx, [ebx+0x14]
    mov edi, [esi+0x7c]
    test edi, edi
    jz .Mshot_done
    push dword ptr [esi+0x80]
    push edi
    call mc_weapon_identity
    add esp, 4
    shl eax, 2
    push eax
    add edi, 0x14
    add esi, 0x8c
    push 3
.Mshot_channel:
    mov eax, [edi]
    movsx ecx, word ptr [esi]
    test ecx, ecx
    jns .Mshot_value
    mov ecx, 32767
.Mshot_value:
    push -1
    push dword ptr [esp+8]
    mov edx, [esp+12]
    and edx, 3
    add edx, 14
    push edx
    push ecx
    push eax
    push dword ptr [esp+28]
    call mc_entity_value
    add esp, 24
    mov [esi], ax
.Mshot_next:
    add edi, 4
    add esi, 2
    inc dword ptr [esp+4]
    dec dword ptr [esp]
    jnz .Mshot_channel
    add esp, 4
    add esp, 8
.Mshot_done:
    ret

# Replace only per-owner copies, never the game's shared original table.
mc_update_templates:
    pushad
    sub esp, 24
    mov [esp+12], eax
    call mc_is_active
    test eax, eax
    jz .Mtemplates_done
    mov eax, [mc_bank]
    xor eax, 1
    mov [mc_bank], eax
    imul eax, eax, 55300
    lea eax, [eax+mc_stat_copies]
    mov [esp], eax
    mov dword ptr [esp+4], 0
    mov dword ptr [mc_has_hp_bonuses], 1
.Mtemplate_owner:
    mov dword ptr [esp+8], 0
.Mtemplate_type:
    mov edx, [esp+4]
    imul ebx, edx, 79
    mov ecx, [esp+8]
    add ebx, ecx
    mov dword ptr [mc_stat_by_type+ebx*4], 0
    imul esi, ecx, 100
    add esi, 0x46f2a8
    cmp dword ptr [esi+16], 0
    jle .Mtemplate_next
    imul edi, ebx, 100
    add edi, [esp]
    mov [mc_stat_by_type+ebx*4], edi
    mov [esp+16], edi
    mov ecx, 25
    rep movsd
    xor ebp, ebp
.Mtemplate_field:
    mov ecx, [esp+8]
    imul esi, ecx, 100
    add esi, 0x46f2a8
    movzx edi, byte ptr [mc_editor_field_offsets+ebp]
    movzx eax, byte ptr [mc_editor_field_stats+ebp]
    cmp dword ptr [esi+edi], 0
    jne .Mtemplate_apply
    cmp eax, 6
    je .Mtemplate_field_next
    cmp eax, 10
    je .Mtemplate_field_next
.Mtemplate_apply:
    push eax
    push dword ptr [esp+8]
    push ecx
    push dword ptr [esi+edi]
    push dword ptr [esi+edi]
    call mc_eval
    add esp, 20
    mov edx, [esp+16]
    mov [edx+edi], eax
.Mtemplate_field_next:
    inc ebp
    cmp ebp, 6
    jb .Mtemplate_field
    # Separate turret timers by owner and type even when types share a weapon.
    mov edx, [esp+16]
    mov esi, [edx+68]
    test esi, esi
    jz .Mtemplate_next
    cmp dword ptr [edx+36], 0
    jle .Mtemplate_next
    mov eax, [mc_bank]
    imul eax, eax, 553
    add eax, ebx
    imul eax, eax, 40
    lea edi, [eax+mc_editor_turrets]
    mov [edx+68], edi
    mov [esp+20], edi
    mov ecx, 10
    rep movsd
    xor ebp, ebp
.Mtemplate_turret:
    mov edi, [esp+20]
    mov eax, [edi+ebp*4+12]
    lea ecx, [ebp+11]
    push ecx
    push dword ptr [esp+8]
    push dword ptr [esp+16]
    push eax
    push eax
    call mc_eval
    add esp, 20
    mov [edi+ebp*4+12], eax
    inc ebp
    cmp ebp, 2
    jb .Mtemplate_turret
.Mtemplate_next:
    inc dword ptr [esp+8]
    cmp dword ptr [esp+8], 79
    jb .Mtemplate_type
    inc dword ptr [esp+4]
    cmp dword ptr [esp+4], 7
    jb .Mtemplate_owner
    mov ebp, [esp+12]
    call mc_bind_list
.Mtemplates_done:
    add esp, 24
    popad
    ret
mc_editor_field_offsets: .byte 16,20,32,36,40,24
mc_editor_field_stats: .byte 0,6,7,8,9,10
mc_editor_turrets: .zero 44240

mc_oil_deposit:
    push edx
    pushfd
    pushad
    call mc_is_active
    test eax, eax
    jz .Mdeposit_done
    mov edi, [esi+0x14]
    mov ecx, [esi+0x10]
    mov eax, 3
    mov edx, edi
    mov ebx, [esp+20]
    call mc_emit
    push 3
    push edi
    push ecx
    push 0
    push 0
    call mc_eval
    add esp, 20
    mov ebp, eax
    test eax, eax
    jz .Mdeposit_done
    cmp edi, 6
    ja .Mdeposit_done
    mov esi, edi
    mov ebx, [esp+20]
    test ebx, ebx
    jle .Mdeposit_done
    mov edi, [mc_oil_rng+esi*4]
    mov ecx, 10000
.Mdeposit_unit:
    mov eax, edi
    shl eax, 13
    xor edi, eax
    mov eax, edi
    shr eax, 17
    xor edi, eax
    mov eax, edi
    shl eax, 5
    xor edi, eax
    mov eax, edi
    mul ecx
    cmp edx, ebp
    adc dword ptr [esp+20], 0
    dec ebx
    jnz .Mdeposit_unit
    mov [mc_oil_rng+esi*4], edi
.Mdeposit_done:
    popad
    popfd
    call game_428020
    pop edx
    jmp game_444bd6

# Dispatch death only at confirmed deaths; sales and production cancellations do not count.
mc_refund_finalized:
    pushfd
    pushad
    call mc_is_active
    test eax, eax
    jz .Mrefund_done
    mov edi, [esi+0x14]
    mov ecx, [esi+0x10]
    xor ebx, ebx
    cmp ecx, 78
    ja .Mdeath_event
    imul ebx, ecx, 100
    mov ebx, [ebx+0x46f2b4]
.Mdeath_event:
    mov eax, 2
    mov edx, edi
    call mc_emit
    mov ebx, [esi+0x10]
    cmp ebx, 39
    ja .Mrefund_done
    cmp byte ptr [mc_unit_tiers+ebx], 0
    je .Mrefund_done
    mov eax, 4
    cmp ebx, 20
    jb .Mrefund_class
    inc eax
.Mrefund_class:
    push eax
    push edi
    push ebx
    push 0
    push 0
    call mc_eval
    add esp, 20
    mov ebp, eax
    test eax, eax
    jz .Mrefund_done
    sub esp, 40
    mov eax, esp
    movzx edx, byte ptr [mc_faction_by_type+ebx]
    push edi
    push 40
    push eax
    call mc_collect_with_casualty
    add esp, 12
    test byte ptr [esp+ebx], 4
    lea esp, [esp+40]
    jz .Mrefund_done
    imul ecx, ebx, 100
    mov ecx, [ecx+0x46f2b4]
    test ecx, ecx
    jle .Mrefund_done
    shr ecx, 1
    mov eax, [mc_refund_rng+edi*4]
    mov edx, eax
    shl edx, 13
    xor eax, edx
    mov edx, eax
    shr edx, 17
    xor eax, edx
    mov edx, eax
    shl edx, 5
    xor eax, edx
    mov [mc_refund_rng+edi*4], eax
    mov edx, 10000
    mul edx
    cmp edx, ebp
    jae .Mrefund_done
    add ecx, [0x47c958+edi*4]
    jno .Mrefund_cash
    mov ecx, 0x7fffffff
.Mrefund_cash:
    mov [0x47c958+edi*4], ecx
.Mrefund_done:
    popad
    popfd
    jmp game_425590

# Validate module and event indices before registering that module's callback.
.globl mc_register_callback
mc_register_callback:
    mov eax, [esp+4]
    cmp eax, [mc_module_count]
    jae .Mregister_bad
    mov ecx, [esp+8]
    cmp ecx, 10
    jae .Mregister_bad
    imul ecx, ecx, 32
    add eax, ecx
    mov edx, [esp+12]
    mov [mc_callbacks+eax*4], edx
    mov eax, 1
    ret
.Mregister_bad:
    xor eax, eax
    ret

mc_draw_event:
    pushad
    call mc_is_active
    test eax, eax
    jz .Mdraw_done
    cmp dword ptr [mc_drawing], 0
    je .Mdraw_done
    mov eax, 4
    xor edx, edx
    xor ecx, ecx
    xor ebx, ebx
    call mc_emit
.Mdraw_done:
    popad
    ret
.globl mc_draw_hook
mc_draw_hook:
    pushfd
    pushad
    call mc_draw_event
    # Return through the modern display extension, or restore the original surface pointer on retail.
    cmp dword ptr [mc_legacy_game], 0
    jne .Mdraw_legacy
    popad
    popfd
    jmp game_49a63f
.Mdraw_legacy:
    popad
    popfd
    mov eax, [0x479888]
    jmp game_4123a7
mc_drawing: .long 0
