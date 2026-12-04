.intel_syntax noprefix
.text

# Evaluate ordered modifiers using the base value separately from the original game's current result.
# Arguments are base value, current value, type, owner and stat; return probabilities in ten-thousandths.
.globl mc_eval
mc_eval:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    sub esp, 40
    call mc_is_active
    test eax, eax
    jz .Mbase
    cmp dword ptr [ebp+16], 79
    jae .Mbase
    cmp dword ptr [ebp+24], 19
    jae .Mbase
    mov eax, [ebp+20]
    xor esi, esi
    cmp eax, [0x46e8d0]
    je .Mrole
    call mc_hostile_controller
    je .Menemy_role
    mov esi, 158
    cmp dword ptr [ebp+20], 0
    jne .Mrole
    mov esi, 237
    jmp .Mrole
.Menemy_role:
    mov esi, 79
.Mrole:
    add esi, [ebp+16]
    imul esi, esi, 19
    add esi, [ebp+24]
    shl esi, 5
    lea edi, [mc_plan+esi]
    mov eax, [edi]
    mov edx, [edi+4]
    mov [ebp-20], eax
    mov [ebp-16], edx
    mov eax, [edi+8]
    mov edx, [edi+12]
    mov [ebp-28], eax
    mov [ebp-24], edx
    # Only modules surviving a set override may submit dynamic modifiers; this does not depend on a particular growth mod.
    mov eax, [edi+20]
    mov [ebp-32], eax
.Mdynamic:
    mov ecx, [ebp-32]
    test ecx, ecx
    jz .Mcalculate
    bsf ecx, ecx
    btr [ebp-32], ecx
    push ecx
    mov eax, [ebp+24]
    cmp eax, 14
    jb .Mcallback_stat
    cmp eax, 16
    ja .Mcallback_stat
    mov eax, 1
.Mcallback_stat:
    push eax
    push ecx
    call mc_entity_delta
    add esp, 8
    add [ebp-28], eax
    adc [ebp-24], edx
    pop ecx
    mov ecx, [mc_stat_callbacks+ecx*4]
    test ecx, ecx
    jz .Mdynamic
    mov [ebp-36], ecx
    mov eax, [ebp+20]
    mov ecx, [ebp+16]
    mov edx, [ebp+24]
    cmp edx, 14
    jb .Mcallback_legacy
    cmp edx, 16
    ja .Mcallback_legacy
    mov edx, 1
.Mcallback_legacy:
    call dword ptr [ebp-36]
    mov [ebp-40], edx
    cdq
    add [ebp-20], eax
    adc [ebp-16], edx
    mov eax, [ebp-40]
    cdq
    add [ebp-28], eax
    adc [ebp-24], edx
    jmp .Mdynamic
.Mcalculate:
    mov eax, [ebp-20]
    mul dword ptr [ebp+8]
    mov ecx, [ebp-16]
    imul ecx, [ebp+8]
    add edx, ecx
    add eax, [ebp-28]
    adc edx, [ebp-24]
    mov esi, eax
    mov ebx, edx
    test dword ptr [edi+16], 1
    jz .Mclamp
    mov eax, [ebp+12]
    mov ecx, 1000000
    mul ecx
    add esi, eax
    adc ebx, edx
.Mclamp:
    test ebx, ebx
    js .Mminimum
    mov ecx, [ebp+24]
    mov eax, [mc_caps+ecx*4]
    mov edx, 1000000
    mul edx
    cmp ebx, edx
    ja .Mmaximum
    jb .Mround
    cmp esi, eax
    jbe .Mround
.Mmaximum:
    mov esi, eax
    mov ebx, edx
.Mround:
    mov ecx, 1000000
    mov eax, 500000
    cmp dword ptr [ebp+24], 3
    jb .Mdivide
    cmp dword ptr [ebp+24], 5
    ja .Mdivide
    mov ecx, 10000
    mov eax, 5000
.Mdivide:
    add esi, eax
    adc ebx, 0
    mov eax, esi
    mov edx, ebx
    div ecx
    test eax, eax
    jnz .Mdone
.Mminimum:
    mov ecx, [ebp+24]
    mov eax, [mc_minimums+ecx*4]
    jmp .Mdone
.Mbase:
    mov eax, [ebp+12]
.Mdone:
    add esp, 40
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret

# Dispatch shared events in user order, giving each receiver an independent context copy and private state.
# EAX is event, EDX owner, ECX type and EBX value; preserve all registers and flags.
.globl mc_emit
mc_emit:
    pushfd
    pushad
    mov ebp, esp
    cmp eax, 10
    jae .Mevent_done
    xor esi, esi
.Mevent_next:
    cmp esi, [mc_module_count]
    jae .Mevent_done
    mov edi, esi
    shl edi, 6
    lea edi, [edi+mc_module_state]
    mov eax, [ebp+28]
    inc dword ptr [edi+eax*4]
    imul eax, eax, 32
    add eax, esi
    mov eax, [mc_callbacks+eax*4]
    test eax, eax
    jz .Mevent_advance
    sub esp, 12
    mov edx, [ebp+20]
    mov [esp], edx
    mov edx, [ebp+24]
    mov [esp+4], edx
    mov edx, [ebp+16]
    mov [esp+8], edx
    mov edx, esp
    push edi
    push edx
    push dword ptr [ebp+28]
    call eax
    add esp, 24
.Mevent_advance:
    inc esi
    jmp .Mevent_next
.Mevent_done:
    popad
    popfd
    ret

# Initialization and frame updates share this path, so health applies even with only static mods enabled.
mc_reset_game:
    pushad
    call mt_reset
    call mc_original_unrestrict
    call mc_ai_private_reset
    lea edi, mc_module_state
    xor eax, eax
    mov ecx, 512
    rep stosd
    mov dword ptr [mc_dirty], 1
    mov dword ptr [mc_modal_owner], -1
    mov dword ptr [mc_bank], 0
    mov dword ptr [mc_has_hp_bonuses], 0
    mov dword ptr [mc_loading], 0
    mov dword ptr [mc_eval_entity], 0
    mov dword ptr [mc_eval_skip], -1
    rdtsc
    xor eax, edx
    or eax, 1
    xor ebx, ebx
.Mseed:
    imul eax, eax, 0x85ebca6b
    rol eax, 11
    or eax, 1
    mov [mc_oil_rng+ebx*4], eax
    xor eax, 0xd1b54a35
    or eax, 1
    mov [mc_refund_rng+ebx*4], eax
    inc ebx
    cmp ebx, 7
    jb .Mseed
    mov eax, 0
    xor edx, edx
    xor ecx, ecx
    xor ebx, ebx
    call mc_emit
    popad
    ret
mc_frame:
    pushad
    call mc_original_unrestrict
    call mc_is_active
    test eax, eax
    jz .Mframe_done
    cmp dword ptr [mc_dirty], 0
    je .Mframe_done
    call mc_refresh_entities
    mov dword ptr [mc_dirty], 0
.Mframe_done:
    popad
    ret
mc_tick:
    pushad
    call mc_is_active
    test eax, eax
    jz .Mtick_done
    cmp word ptr [0x47c714], 0
    jne .Mtick_done
    call mt_tick
    call mc_ai_private_step
    mov eax, 1
    xor edx, edx
    xor ecx, ecx
    mov ebx, [0x47dc18]
    call mc_emit
.Mtick_done:
    popad
    ret

# Manage modal input ownership centrally so multiple screens cannot consume the same input.
.globl mc_acquire_modal
mc_acquire_modal:
    mov eax, [esp+4]
    cmp eax, [mc_module_count]
    jae .Mmodal_fail
    cmp dword ptr [mc_modal_owner], -1
    je .Mmodal_grant
    cmp [mc_modal_owner], eax
    jne .Mmodal_fail
.Mmodal_grant:
    mov [mc_modal_owner], eax
    mov eax, 1
    ret
.Mmodal_fail:
    xor eax, eax
    ret
.globl mc_release_modal
mc_release_modal:
    mov eax, [esp+4]
    cmp [mc_modal_owner], eax
    jne .Mmodal_return
    mov dword ptr [mc_modal_owner], -1
.Mmodal_return:
    ret

# Write shared state and selected external modules' save callbacks in order to the same file.
mc_save_tail:
    push ebx
    push esi
    push edi
    mov ebx, [esp+16]
    mov eax, 5
    xor edx, edx
    xor ecx, ecx
    push ebx
    xor ebx, ebx
    call mc_emit
    pop ebx
    mov dword ptr [mc_save_buffer], 0x434d314b
    mov dword ptr [mc_save_buffer+4], 2
    mov eax, [mc_module_count]
    mov [mc_save_buffer+8], eax
    lea esi, mc_profile_key
    lea edi, mc_save_buffer+12
    mov ecx, 8
    rep movsd
    lea esi, mc_module_state
    mov ecx, 526
    rep movsd
    lea esi, mc_save_buffer
    mov ecx, 2148
    call mc_checksum
    mov [mc_save_buffer+2148], eax
    push ebx
    push 2152
    push 1
    lea eax, mc_save_buffer
    push eax
    call game_44db90
    add esp, 16
    cmp eax, 2152
    jne .Msave_fail
    push ebx
    call mt_save
    add esp, 4
    test eax, eax
    jz .Msave_fail
    xor esi, esi
.Msave_module:
    cmp esi, [mc_module_count]
    jae .Msave_success
    mov eax, [mc_save_callbacks+esi*4]
    test eax, eax
    jz .Msave_next
    push ebx
    call eax
    add esp, 4
    test eax, eax
    jz .Msave_fail
.Msave_next:
    inc esi
    jmp .Msave_module
.Msave_success:
    push ebx
    call game_450460
    add esp, 4
    test eax, eax
    sete al
    movzx eax, al
    jmp .Msave_return
.Msave_fail:
    xor eax, eax
.Msave_return:
    pop edi
    pop esi
    pop ebx
    ret
mc_load_tail:
    push ebx
    push esi
    push edi
    mov ebx, [esp+16]
    call mc_reset_game
    # Rebind health and per-entity tables only after all module states have been restored.
    mov dword ptr [mc_loading], 1
    push ebx
    push 2152
    push 1
    lea eax, mc_save_buffer
    push eax
    call game_44da10
    add esp, 16
    cmp eax, 2152
    jne .Mload_fail
    cmp dword ptr [mc_save_buffer], 0x434d314b
    jne .Mload_fail
    cmp dword ptr [mc_save_buffer+4], 2
    jne .Mload_fail
    mov eax, [mc_module_count]
    cmp [mc_save_buffer+8], eax
    jne .Mload_fail
    lea esi, mc_profile_key
    lea edi, mc_save_buffer+12
    mov ecx, 8
    repe cmpsd
    jne .Mload_fail
    lea esi, mc_save_buffer
    mov ecx, 2148
    call mc_checksum
    cmp [mc_save_buffer+2148], eax
    jne .Mload_fail
    push ebx
    call mt_load
    add esp, 4
    test eax, eax
    jz .Mload_fail
    xor esi, esi
.Mload_module:
    cmp esi, [mc_module_count]
    jae .Mload_success
    mov eax, [mc_load_callbacks+esi*4]
    test eax, eax
    jz .Mload_next
    push ebx
    call eax
    add esp, 4
    test eax, eax
    jz .Mload_fail
.Mload_next:
    inc esi
    jmp .Mload_module
.Mload_success:
    lea esi, mc_save_buffer+44
    lea edi, mc_module_state
    mov ecx, 526
    rep movsd
    mov dword ptr [mc_loading], 0
    call mc_rebind_loaded_entities
    mov dword ptr [mc_dirty], 0
    mov eax, 6
    xor edx, edx
    xor ecx, ecx
    xor ebx, ebx
    call mc_emit
    mov eax, 1
    jmp .Mload_return
.Mload_fail:
    call mc_reset_game
    call mt_load_failed
    mov dword ptr [mc_dirty], 1
    xor eax, eax
.Mload_return:
    pop edi
    pop esi
    pop ebx
    ret

.balign 8
mc_caps: .long 8388607,32767,8388607,100,100,100,1024,2048,2048,99,36000,36000,36000,86400,32767,32767,32767,8388607,5
mc_minimums: .long 1,0,1,0,0,0,1,0,0,0,1,1,0,1,0,0,0,1,1
.globl mc_plan
mc_plan: .zero 192128
.globl mc_module_count
mc_module_count: .long 0
.globl mc_profile_key
mc_profile_key: .zero 32
.globl mc_callbacks
mc_callbacks: .zero 1280
mc_stat_callbacks: .zero 128
mc_save_callbacks: .zero 128
mc_load_callbacks: .zero 128
.globl mc_module_state
mc_module_state: .zero 2048
mc_oil_rng: .zero 28
mc_refund_rng: .zero 28
mc_save_buffer: .zero 2152
mc_dirty: .long 1
mc_loading: .long 0
mc_modal_owner: .long -1
