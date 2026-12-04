.intel_syntax noprefix
.text

# Apply replacement unit costs and production times equally to AI orders using original IDs.
mc_eval:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    mov esi, [ebp+8]
    mov ebx, [ebp+12]
    mov eax, [ebp+24]
    cmp eax, 2
    je .Cneval_lookup
    cmp eax, 13
    jne .Cneval_call
.Cneval_lookup:
    cmp dword ptr [ebp+16], 79
    jae .Cneval_call
    cmp dword ptr [0x468b10], 1
    jne .Cneval_call
    push dword ptr [ebp+20]
    call mc_content_faction
    add esp, 4
    imul eax, eax, 79
    add eax, [ebp+16]
    mov eax, [cn_replacements+eax*4]
    test eax, eax
    jz .Cneval_call
    imul eax, eax, 100
    cmp dword ptr [ebp+24], 2
    jne .Cneval_time
    mov esi, [cn_stats+eax+12]
    jmp .Cneval_value
.Cneval_time:
    mov esi, [cn_stats+eax+96]
.Cneval_value:
    mov ebx, esi
.Cneval_call:
    push dword ptr [ebp+24]
    push dword ptr [ebp+20]
    push dword ptr [ebp+16]
    push ebx
    push esi
    call mc_eval_content_base
    add esp, 20
    pop esi
    pop ebx
    pop ebp
    ret

# Separate logical unit IDs from original behavior IDs to inherit existing movement and combat code.
.globl mc_content_unit
mc_content_unit:
    push esi
    mov esi, [esp+8]
    push esi
    call mc_entity_slot
    add esp, 4
    cmp eax, 599
    jae .Cnunit_base
    mov edx, [esi+0x130]
    cmp [cn_instances+eax*8], edx
    jne .Cnunit_base
    mov eax, [cn_instances+eax*8+4]
    cmp eax, 79
    jb .Cnunit_base
    cmp eax, [cn_unit_end]
    jb .Cnunit_return
.Cnunit_base:
    mov eax, [esi+0x10]
.Cnunit_return:
    pop esi
    ret

# Apply registered factions only to players whose original faction shares that behavior family.
.globl mc_content_faction
mc_content_faction:
    mov ecx, [esp+4]
    xor eax, eax
    cmp ecx, 1
    jb .Cnfaction_done
    cmp ecx, 6
    ja .Cnfaction_done
    imul eax, ecx, 28
    movzx edx, byte ptr [0x47a716+eax]
    and edx, 1
    inc edx
    mov eax, [cn_owner_factions+ecx*4]
    cmp ecx, [0x46e8d0]
    jne .Cnfaction_check
    cmp dword ptr [cn_player_faction], 0
    je .Cnfaction_check
    mov eax, [cn_player_faction]
.Cnfaction_check:
    test eax, eax
    jz .Cnfaction_base
    cmp [cn_faction_bases+eax*4], edx
    je .Cnfaction_done
.Cnfaction_base:
    mov eax, edx
.Cnfaction_done:
    ret

.globl mc_content_find_unit
mc_content_find_unit:
    mov edx, offset cn_unit_names
    mov ecx, [cn_unit_end]
    jmp cn_find
.globl mc_content_find_faction
mc_content_find_faction:
    mov edx, offset cn_faction_names
    mov ecx, [cn_faction_end]
cn_find:
    push ebx
    push esi
    push edi
    xor ebx, ebx
.Cnfind_next:
    cmp ebx, ecx
    jae .Cnfind_missing
    mov edi, [edx+ebx*4]
    test edi, edi
    jz .Cnfind_advance
    mov esi, [esp+16]
.Cnfind_char:
    mov al, [esi]
    cmp al, [edi]
    jne .Cnfind_advance
    inc esi
    inc edi
    test al, al
    jne .Cnfind_char
    mov eax, ebx
    jmp .Cnfind_done
.Cnfind_advance:
    inc ebx
    jmp .Cnfind_next
.Cnfind_missing:
    mov eax, -1
.Cnfind_done:
    pop edi
    pop esi
    pop ebx
    ret

# Bind declared replacement units through the same path for initial map entities and AI production.
mc_new_entity:
    pushfd
    pushad
    cmp dword ptr [0x468b10], 1
    jne .Cnspawn_original
    mov ebx, [esi+0x10]
    cmp ebx, 79
    jae .Cnspawn_custom
    push dword ptr [esi+0x14]
    call mc_content_faction
    add esp, 4
    imul eax, eax, 79
    add eax, ebx
    mov ebx, [cn_replacements+eax*4]
    test ebx, ebx
    jz .Cnspawn_original
.Cnspawn_custom:
    cmp ebx, [cn_unit_end]
    jae .Cnspawn_original
    push esi
    call mc_entity_slot
    add esp, 4
    cmp eax, 599
    jae .Cnspawn_original
    mov edx, [esi+0x130]
    mov [cn_instances+eax*8], edx
    mov [cn_instances+eax*8+4], ebx
    imul eax, ebx, 32
    mov eax, [cn_units+eax]
    mov [esi+0x10], eax
    imul eax, ebx, 100
    lea eax, [eax+cn_stats]
    mov [esp+28], eax
    popad
    popfd
    mov [esi+0x18], eax
    mov eax, [eax+0x10]
    jmp game_44c827
.Cnspawn_original:
    popad
    popfd
    jmp mc_new_entity_original

# Other entity mods receive the new unit's normal stat table and can reuse existing growth callbacks.
mc_entity_canonical:
    push dword ptr [esp+4]
    call mc_content_unit
    add esp, 4
    imul eax, eax, 100
    cmp eax, 7900
    jb .Cncanonical_original
    lea eax, [eax+cn_stats]
    ret
.Cncanonical_original:
    # Existing entities continue reading the live original table, including translations and runtime changes.
    lea eax, [eax+0x46f2a8]
    ret

mc_editor_merge:
    pushad
    push dword ptr [esp+36]
    call mc_content_unit
    add esp, 4
    cmp eax, 79
    popad
    jb mc_editor_merge_original
    ret

# Preserve external entity-binder results; replace only the default binder's table.
mc_bind_entity_extensions:
    call mc_bind_entity_extensions_original
    test eax, eax
    jnz .Cnbind_return
    pushad
    push esi
    call mc_content_unit
    add esp, 4
    cmp eax, 79
    jb .Cnbind_original
    imul edi, eax, 100
    lea edi, [edi+cn_stats]
    mov edx, [esi+0x18]
    cmp edx, edi
    je .Cnbind_ready
    mov [esi+0x18], edi
    mov ecx, [edi+16]
    mov eax, [esi+0x90]
    test eax, eax
    jle .Cnbind_ready
    test ebp, ebp
    jnz .Cnbind_clamp
    test edx, edx
    jz .Cnbind_clamp
    mov ebx, [edx+16]
    test ebx, ebx
    jle .Cnbind_clamp
    mul ecx
    div ebx
.Cnbind_clamp:
    cmp eax, ecx
    jbe .Cnbind_health
    mov eax, ecx
.Cnbind_health:
    test eax, eax
    jnz .Cnbind_store
    inc eax
.Cnbind_store:
    mov [esi+0x90], eax
.Cnbind_ready:
    mov dword ptr [esp+28], 1
    popad
.Cnbind_return:
    ret
.Cnbind_original:
    popad
    xor eax, eax
    ret

# Save entity IDs and logical unit IDs instead of pointers.
cn_reset:
    pushad
    mov edi, offset cn_instances
    xor eax, eax
    mov ecx, 1198
    rep stosd
    popad
    ret
cn_save:
    push esi
    mov dword ptr [cn_save_header], 0x31434e4b
    mov eax, [cn_unit_end]
    mov [cn_save_header+4], eax
    mov esi, offset cn_instances
    mov ecx, 4792
    call mc_checksum
    mov [cn_save_header+8], eax
    push dword ptr [esp+8]
    push 4804
    push 1
    mov eax, offset cn_save_header
    push eax
    call game_44db90
    add esp, 16
    cmp eax, 4804
    sete al
    movzx eax, al
    pop esi
    ret
cn_load:
    push esi
    push dword ptr [esp+8]
    push 4804
    push 1
    mov eax, offset cn_save_header
    push eax
    call game_44da10
    add esp, 16
    cmp eax, 4804
    jne .Cnload_fail
    cmp dword ptr [cn_save_header], 0x31434e4b
    jne .Cnload_fail
    mov eax, [cn_unit_end]
    cmp [cn_save_header+4], eax
    jne .Cnload_fail
    mov esi, offset cn_instances
    mov ecx, 4792
    call mc_checksum
    cmp eax, [cn_save_header+8]
    jne .Cnload_fail
    mov esi, offset cn_instances
    mov ecx, 599
.Cnload_validate:
    mov eax, [esi+4]
    test eax, eax
    jz .Cnload_next
    cmp eax, 79
    jb .Cnload_fail
    cmp eax, [cn_unit_end]
    jae .Cnload_fail
.Cnload_next:
    add esi, 8
    loop .Cnload_validate
    mov eax, 1
    pop esi
    ret
.Cnload_fail:
    call cn_reset
    xor eax, eax
    pop esi
    ret

# Add new products to existing production groups under the same research caps and mission restrictions.
cn_products:
    pushad
    sub esp, 16
    call mc_is_active
    test eax, eax
    jz .Cnproducts_done
    push dword ptr [0x46e8d0]
    call mc_content_faction
    add esp, 4
    mov [esp+12], eax
    mov ebx, 79
.Cnproduct:
    cmp ebx, [cn_unit_end]
    jae .Cnproducts_done
    imul esi, ebx, 32
    lea esi, [esi+cn_units]
    mov eax, [esp+12]
    cmp [esi+24], eax
    jne .Cnproduct_next
    mov dword ptr [esp], 1
    mov eax, [mc_product_ban_address]
    test eax, eax
    jz .Cnproduct_cap
    mov ecx, [esi+20]
    bt [eax], ecx
    jc .Cnproduct_denied
.Cnproduct_cap:
    cmp dword ptr [esi+8], 1
    jbe .Cnproduct_groups
    mov ecx, [esi+4]
    call game_441650
    cmp eax, [esi+8]
    jge .Cnproduct_groups
.Cnproduct_denied:
    mov dword ptr [esp], 0
.Cnproduct_groups:
    imul eax, [esi+16], 76
    add eax, 0x47c748
    mov [esp+4], eax
    mov edi, [eax]
.Cngroup:
    test edi, edi
    jz .Cnproduct_next
    cmp edi, [esp+4]
    je .Cnproduct_next
    mov edx, [edi+12]
    test edx, edx
    jz .Cngroup_next
    mov eax, [esi+4]
    cmp [edx+16], eax
    jne .Cngroup_next
    mov eax, [0x46e8d0]
    cmp [edx+20], eax
    jne .Cngroup_next
    cmp dword ptr [edx+0x8c], 0
    jne .Cngroup_next
    cmp dword ptr [edx+0x90], 0
    jle .Cngroup_next
    cmp dword ptr [esi+28], 0
    je .Cngroup_level
    pushad
    call cn_remove_base
    popad
.Cngroup_level:
    mov eax, [edx+32]
    test eax, eax
    jz .Cngroup_next
    mov eax, [eax+4]
    cmp eax, [esi+8]
    setge al
    movzx eax, al
    and eax, [esp]
    mov [esp+8], eax
    lea edx, [edi+20]
    mov eax, [edx]
.Cnproduct_find:
    test eax, eax
    jz .Cngroup_next
    cmp eax, edx
    je .Cnproduct_add
    cmp [eax+12], ebx
    je .Cnproduct_found
    mov eax, [eax]
    jmp .Cnproduct_find
.Cnproduct_add:
    cmp dword ptr [esp+8], 0
    je .Cngroup_next
    push dword ptr [esi+12]
    mov edx, ebx
    mov ecx, edi
    call game_446650
    jmp .Cngroup_next
.Cnproduct_found:
    cmp dword ptr [esp+8], 0
    jne .Cngroup_next
    lea ecx, [eax+20]
    mov edx, 1
    call game_427f80
    mov ecx, edi
    mov edx, ebx
    call game_446750
.Cngroup_next:
    mov edi, [edi]
    jmp .Cngroup
.Cnproduct_next:
    inc ebx
    jmp .Cnproduct
.Cnproducts_done:
    add esp, 16
    popad
    ret

# Remove original replacement-product buttons and unfinished orders to prevent purchases at the old lower price.
cn_remove_base:
    lea edx, [edi+20]
    mov eax, [edx]
.Cnremove_find:
    test eax, eax
    jz .Cnremove_done
    cmp eax, edx
    je .Cnremove_done
    mov ecx, [esi]
    cmp [eax+12], ecx
    je .Cnremove_found
    mov eax, [eax]
    jmp .Cnremove_find
.Cnremove_found:
    lea ecx, [eax+20]
    mov edx, 1
    call game_427f80
    mov ecx, edi
    mov edx, [esi]
    call game_446750
.Cnremove_done:
    ret

.balign 16
cn_unit_end: .long 79
cn_faction_end: .long 3
cn_player_faction: .long 0
cn_owner_factions: .zero 28
cn_faction_bases: .zero 140
cn_faction_names: .zero 140
cn_unit_names: .zero 1024
cn_replacements: .zero 11060
cn_units: .zero 8192
cn_stats: .zero 25600
cn_strings: .zero 65536
cn_turrets: .zero 10240
cn_weapons: .zero 20480
cn_save_header: .zero 12
cn_instances: .zero 4792
