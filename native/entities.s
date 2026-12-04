.intel_syntax noprefix
.text

# Keep the new entity contract separate from type-level aggregation and restore context across calls.
.globl mc_entity_value
mc_entity_value:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    push dword ptr [mc_eval_entity]
    push dword ptr [mc_eval_channel]
    push dword ptr [mc_eval_skip]
    mov esi, [ebp+8]
    mov [mc_eval_entity], esi
    mov eax, [ebp+24]
    mov [mc_eval_channel], eax
    mov eax, [ebp+28]
    mov [mc_eval_skip], eax
    push dword ptr [mc_eval_basis]
    push dword ptr [mc_eval_original]
    mov eax, [ebp+12]
    mov [mc_eval_basis], eax
    mov eax, [ebp+16]
    mov [mc_eval_original], eax
    # Use weapon-target-specific editor values even during nested evaluation through the shared damage contract.
    mov eax, [ebp+20]
    cmp eax, 1
    jne .Evalue_stat
    mov eax, [ebp+24]
    and eax, 3
    add eax, 14
.Evalue_stat:
    push eax
    push dword ptr [esi+0x14]
    push dword ptr [esi+0x10]
    push dword ptr [ebp+16]
    push dword ptr [ebp+12]
    call mc_eval
    add esp, 20
    pop dword ptr [mc_eval_original]
    pop dword ptr [mc_eval_basis]
    pop dword ptr [mc_eval_skip]
    pop dword ptr [mc_eval_channel]
    pop dword ptr [mc_eval_entity]
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret

mc_entity_delta:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    xor eax, eax
    xor edx, edx
    mov ecx, [ebp+8]
    cmp ecx, [mc_eval_skip]
    je .Edelta_done
    cmp dword ptr [mc_eval_entity], 0
    je .Edelta_done
    mov edi, [mc_entity_stats+ecx*4]
    test edi, edi
    jz .Edelta_done
    push dword ptr [mc_eval_channel]
    push dword ptr [mc_eval_original]
    push dword ptr [mc_eval_basis]
    push dword ptr [ebp+12]
    push dword ptr [mc_eval_entity]
    call edi
    add esp, 20
.Edelta_done:
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret

.globl mc_entity_slot
mc_entity_slot:
    mov eax, [esp+4]
    sub eax, [0x47dc10]
    cmp eax, 0x65c88
    jae .Eslot_fail
    xor edx, edx
    mov ecx, 0x2b8
    div ecx
    test edx, edx
    jnz .Eslot_fail
    ret
.Eslot_fail:
    mov eax, -1
    ret

.globl mc_entity_id
mc_entity_id:
    mov eax, [esp+4]
    mov eax, [eax+0x130]
    ret
.globl mc_entity_rank
mc_entity_rank:
    mov eax, [esp+4]
    mov eax, [eax+0x98]
    ret
.globl mc_entity_type
mc_entity_type:
    mov eax, [esp+4]
    mov eax, [eax+0x10]
    ret

# Build stable weapon IDs from the original unit type and weapon slot, not memory addresses.
.globl mc_weapon_identity
mc_weapon_identity:
    push ebx
    push esi
    push edi
    mov edi, [esp+16]
    mov esi, 0x46f2a8
    xor ebx, ebx
.Eweapon_scan:
    cmp [esi+0x48], edi
    je .Eweapon_main
    mov eax, [esi+0x44]
    test eax, eax
    jz .Eweapon_next
    cmp [eax+0x20], edi
    je .Eweapon_turret
.Eweapon_next:
    inc ebx
    add esi, 100
    cmp ebx, 79
    jb .Eweapon_scan
    # Identify separate shrapnel weapons by their three original damage values.
    mov eax, [edi+0x14]
    imul eax, eax, 65599
    xor eax, [edi+0x18]
    imul eax, eax, 65599
    xor eax, [edi+0x1c]
    and eax, 0x1fffff00
    or eax, 0x100
    jmp .Eweapon_done
.Eweapon_main:
    lea eax, [ebx*2+1]
    jmp .Eweapon_done
.Eweapon_turret:
    lea eax, [ebx*2+2]
.Eweapon_done:
    pop edi
    pop esi
    pop ebx
    ret
.globl mc_entity_alive
mc_entity_alive:
    mov eax, [esp+4]
    cmp dword ptr [eax+0x8c], 0
    jne .Ealive_no
    cmp dword ptr [eax+0x90], 0
    setg al
    movzx eax, al
    ret
.Ealive_no:
    xor eax, eax
    ret
.globl mc_entity_infantry
mc_entity_infantry:
    mov eax, [esp+4]
    mov eax, [eax+0x18]
    mov eax, [eax+0x30]
    ret
.globl mc_entity_canonical
mc_entity_canonical:
    mov eax, [esp+4]
    imul eax, [eax+0x10], 100
    add eax, 0x46f2a8
    ret
.globl mc_read
mc_read:
    jmp game_44da10
.globl mc_write
mc_write:
    jmp game_44db90
.globl mc_hash_bytes
mc_hash_bytes:
    push esi
    mov esi, [esp+8]
    mov ecx, [esp+12]
    call mc_checksum
    pop esi
    ret

# Dispatch once to entity modules after shared table binding; do not reapply the health ratio on load.
mc_bind_entity_extensions:
    pushad
    mov dword ptr [esp+28], 0
    xor ebx, ebx
.Ebind_module:
    cmp ebx, [mc_module_count]
    jae .Ebind_done
    mov eax, [mc_entity_binders+ebx*4]
    test eax, eax
    jz .Ebind_next
    push ebp
    push esi
    call eax
    add esp, 8
    or [esp+28], eax
.Ebind_next:
    inc ebx
    jmp .Ebind_module
.Ebind_done:
    popad
    ret

# Send damage events recognized by original veterancy exactly once, before original promotion handling.
mc_damage_extensions:
    pushad
    call mc_is_active
    test eax, eax
    jz .Edamage_done
    mov ebx, [edx+0x80]
    test ebx, ebx
    jz .Edamage_done
    mov eax, [edx+0x84]
    cmp eax, [ebx+0x130]
    jne .Edamage_done
    cmp dword ptr [ebx+0x8c], 0
    jne .Edamage_done
    cmp dword ptr [ebx+0x90], 0
    jle .Edamage_done
    mov eax, [ebx+0x14]
    test eax, eax
    jz .Edamage_done
    mov ecx, [esi+0x14]
    test ecx, ecx
    jz .Edamage_done
    cmp eax, ecx
    je .Edamage_done
    imul eax, eax, 7
    add eax, ecx
    cmp dword ptr [0x47d878+eax*4], 0
    jne .Edamage_done
    test edi, edi
    jle .Edamage_done
    xor ebp, ebp
.Edamage_module:
    cmp ebp, [mc_module_count]
    jae .Edamage_done
    mov eax, [mc_entity_damage+ebp*4]
    test eax, eax
    jz .Edamage_next
    push dword ptr [ebx+0x98]
    push edi
    push esi
    push ebx
    call eax
    add esp, 16
.Edamage_next:
    inc ebp
    jmp .Edamage_module
.Edamage_done:
    popad
    ret

# Check all five infantry slots before crushing, preserving tile occupancy state.
mc_crush_tile:
    pushad
    call mc_is_active
    test eax, eax
    jz .Ecrush_allow
    xor ebp, ebp
.Ecrush_slot:
    mov edi, [esi+ebp*4]
    test edi, edi
    jz .Ecrush_next
    xor ebx, ebx
.Ecrush_module:
    cmp ebx, [mc_module_count]
    jae .Ecrush_next
    mov eax, [mc_crush_policies+ebx*4]
    test eax, eax
    jz .Ecrush_mod_next
    push edi
    call eax
    add esp, 4
    test eax, eax
    jnz .Ecrush_block
.Ecrush_mod_next:
    inc ebx
    jmp .Ecrush_module
.Ecrush_next:
    inc ebp
    cmp ebp, 5
    jb .Ecrush_slot
.Ecrush_allow:
    popad
    mov eax, 1
    ret
.Ecrush_block:
    popad
    xor eax, eax
    ret

mc_crush_commit_hook:
    mov esi, [esp+0x18]
    call mc_crush_tile
    test eax, eax
    jz .Ecrush_denied
    mov edi, 5
    jmp game_40ef80
.Ecrush_denied:
    jmp game_40efdd
mc_crush_predict_hook:
    push eax
    push esi
    lea esi, [ebx+4]
    call mc_crush_tile
    test eax, eax
    pop esi
    pop eax
    jz .Ecrush_predict_block
    mov al, [ebx]
    test al, 0x60
    jmp game_40ea6f
.Ecrush_predict_block:
    jmp game_40ec38

# Combine the turret's original shot interval and burst-end delay, then apply rank policy once.
mc_turret_adjust:
    pushad
    call mc_is_active
    test eax, eax
    jz .Eturret_done
    call mc_extended_turret_reload
    xor ebx, ebx
.Eturret_module:
    cmp ebx, [mc_module_count]
    jae .Eturret_done
    mov eax, [mc_turret_policies+ebx*4]
    test eax, eax
    jz .Eturret_next
    push dword ptr [esi+0x18]
    push dword ptr [esi+8]
    call eax
    add esp, 8
    mov [esi+0x18], eax
.Eturret_next:
    inc ebx
    jmp .Eturret_module
.Eturret_done:
    popad
    ret
mc_turret_regular_hook:
    mov [esi+0x1c], edx
    call mc_turret_adjust
    mov eax, [esi+8]
    jmp game_4480d5
mc_turret_regular_short:
    call mc_turret_adjust
    mov ecx, esi
    mov dword ptr [esi+0x10], 0x447e20
    jmp game_4480fa
mc_turret_tracking_hook:
    # Update ammunition and delay only after a new shot; the original waiting branch bypasses this point.
    mov eax, [esi+0x28]
    mov ecx, [eax+0xc]
    mov [esi+0x18], ecx
    mov ecx, [esi+0x1c]
    dec ecx
    mov [esi+0x1c], ecx
    jnz .Eturret_tracking_ready
    mov edx, [eax+0x10]
    mov ecx, [esi+0x18]
    add ecx, edx
    mov [esi+0x18], ecx
    mov eax, [eax+0x14]
    mov [esi+0x1c], eax
.Eturret_tracking_ready:
    call mc_turret_adjust
    jmp game_448e42

.globl mc_entity_first
mc_entity_first:
    mov eax, [0x47d958]
    cmp eax, 0x47d958
    jne .Efirst_done
    xor eax, eax
.Efirst_done:
    ret
.globl mc_entity_next
mc_entity_next:
    mov eax, [esp+4]
    mov eax, [eax]
    cmp eax, 0x47d958
    jne .Efirst_done
    xor eax, eax
    ret
.globl mc_entity_owner
mc_entity_owner:
    mov eax, [esp+4]
    mov eax, [eax+0x14]
    ret
.globl mc_entity_selected
mc_entity_selected:
    mov eax, [0x47d958]
.Eselected_loop:
    cmp eax, 0x47d958
    je .Eselected_none
    test eax, eax
    jz .Eselected_none
    mov ecx, [eax+0x290]
    test ecx, ecx
    jz .Eselected_next
    test dword ptr [ecx+8], 0x40000000
    jz .Eselected_return
.Eselected_next:
    mov eax, [eax]
    jmp .Eselected_loop
.Eselected_none:
    xor eax, eax
.Eselected_return:
    ret
.globl mc_entity_get_health
mc_entity_get_health:
    mov eax, [esp+4]
    mov eax, [eax+0x90]
    ret
.globl mc_entity_get_max
mc_entity_get_max:
    mov eax, [esp+4]
    mov eax, [eax+0x18]
    mov eax, [eax+0x10]
    ret
.globl mc_entity_bind_stats
mc_entity_bind_stats:
    push esi
    mov eax, [esp+8]
    mov esi, eax
    mov edx, [esp+12]
    mov [eax+0x18], edx
    mov edx, [esp+16]
    mov [eax+0x90], edx
    push dword ptr [eax+0x18]
    push eax
    call mc_editor_merge
    add esp, 8
    # Original stationary infantry healing also uses the new maximum health.
    mov ecx, [eax+0x18]
    cmp dword ptr [ecx+0x30], 0
    je .Ebind_bar
    mov ecx, [eax+0x98]
    dec ecx
    cmp ecx, 1
    ja .Ebind_bar
    mov ecx, [ecx*4+0x4655ec]
    mov eax, [esi+0x18]
    mov eax, [eax+0x10]
    shl eax, 8
    xor edx, edx
    div ecx
    mov [esi+0xa0], eax
.Ebind_bar:
    mov eax, esi
    mov ecx, eax
    call game_410660
    pop esi
    ret

.globl mc_entity_stats
mc_entity_stats: .zero 128
.globl mc_entity_binders
mc_entity_binders: .zero 128
.globl mc_entity_damage
mc_entity_damage: .zero 128
.globl mc_crush_policies
mc_crush_policies: .zero 128
.globl mc_turret_policies
mc_turret_policies: .zero 128
mc_eval_entity: .long 0
mc_eval_channel: .long 0
mc_eval_skip: .long -1
mc_eval_basis: .long 0
mc_eval_original: .long 0
.globl mc_entity_enabled
mc_entity_enabled: .long 0
