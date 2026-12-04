.intel_syntax noprefix
.text

# Use the single-player flag to allow campaign and offline Kaos, excluding network play and non-mission states.
# Kaos is also flagged offline; do not use that flag to detect network play.
.globl mc_is_active
mc_is_active:
    xor eax, eax
    cmp dword ptr [0x468b10], 1
    jne .Lactive_done
    cmp dword ptr [0x47dc98], 0
    je .Lactive_done
    mov ecx, dword ptr [0x46e8d0]
    dec ecx
    cmp ecx, 5
    seta al
    xor eax, 1
.Lactive_done:
    ret

# Build mission-wide candidates from faction production registration levels and individual prohibition bits.
# Each row holds product type, production facility type, required facility level and prohibition bit position.
# Level one is the initial building state and remains available with a mission research cap of zero.
mc_survivor_products:
    .byte 58,58,1,0, 60,58,1,1, 48,58,1,5, 63,58,1,2, 65,58,1,4
    .byte 0,58,1,18, 4,58,1,20, 12,58,1,19
    .byte 2,58,2,21, 52,58,2,11
    .byte 10,58,3,22, 6,58,3,23, 56,58,3,8
    .byte 14,58,4,24, 54,58,4,9, 16,58,5,25
    .byte 26,60,1,14, 28,60,1,15, 30,60,1,16, 21,60,1,17
    .byte 46,60,1,17
    .byte 32,60,2,26, 34,60,3,27, 23,60,3,30
    .byte 36,60,4,28, 38,60,5,29
    .byte 255
mc_evolved_products:
    .byte 59,59,1,0, 62,59,1,6, 49,59,1,5, 61,59,1,1, 66,59,1,4, 64,59,1,2
    .byte 1,59,1,18, 5,59,1,20, 13,59,1,19
    .byte 3,59,2,21, 53,59,2,11
    .byte 11,59,3,22, 7,59,3,23, 55,59,3,9
    .byte 15,59,4,24, 57,59,4,12, 17,59,5,25
    .byte 29,61,1,14, 22,61,1,17, 47,61,1,17
    .byte 31,61,2,26, 24,61,3,30
    .byte 27,62,1,15, 33,62,1,16, 35,62,2,27, 37,62,3,28, 39,62,4,29
    .byte 255

# Original production registration levels; unproducible types have level zero.
.globl mc_unit_tiers
mc_unit_tiers:
    .byte 1,1,2,2,1,1,3,3,0,0,3,3,1,1,4,4,5,5,0,0
    .byte 0,1,1,3,3,0,1,1,1,1,1,2,2,1,3,2,4,3,5,4
    .byte 0,0,0,0,0,0,1,1,1,1,0,0,2,2,4,3,3,4,1,1
    .byte 1,1,1,1,1,1,1
    .zero 189

.globl mc_collect_candidates
mc_collect_candidates:
    mov eax, [0x46e8d0]
    push eax
    push dword ptr [esp+12]
    push dword ptr [esp+12]
    call mc_collect_owner_candidates
    add esp, 12
    ret

.globl mc_collect_owner_candidates
mc_collect_owner_candidates:
    xor edx, edx
mc_collect_with_casualty:
    push ebp
    mov ebp, esp
    push ebx
    push edi
    push esi
    push edx
    push 0
    mov edi, [ebp+8]
    mov ecx, [ebp+12]
    test edi, edi
    jz .Lcandidates_done
    test ecx, ecx
    jle .Lcandidates_done
    xor eax, eax
    rep stosb
    call mc_is_active
    test eax, eax
    jz .Lcandidates_done
    mov eax, [ebp+16]
    cmp eax, [0x46e8d0]
    jne .Lai_products
    call game_446fd0
    jmp .Lfaction_found
.Lai_products:
    call mc_hostile_controller
    jnz .Lcandidates_done
    mov eax, [ebp+16]
    mov edx, [esp+4]
    call mc_ai_faction
    test eax, eax
    js .Lcandidates_done
.Lfaction_found:
    lea esi, mc_survivor_products
    test eax, eax
    jz .Lproduct
    lea esi, mc_evolved_products
.Lproduct:
    movzx ebx, byte ptr [esi]
    cmp ebx, 255
    je .Lcandidates_done
    cmp ebx, [ebp+12]
    jae .Lnext_product
    movzx ecx, byte ptr [esi+3]
    # Legacy editions lack modern production prohibition bits; do not read those addresses.
    mov eax, [mc_product_ban_address]
    test eax, eax
    jz .Lproduct_tier
    bt dword ptr [eax], ecx
    jc .Lnext_product
.Lproduct_tier:
    movzx edi, byte ptr [esi+2]
    # Apply the same mission research-cap check to edited production tiers.
    push 18
    push dword ptr [ebp+16]
    push ebx
    push edi
    push edi
    call mc_eval
    add esp, 20
    mov edi, eax
    cmp edi, 1
    je .Leligible
    # Read facility limits from original research buttons, including products not yet built or researched.
    movzx ecx, byte ptr [esi+1]
    call game_441650
    cmp eax, edi
    jl .Lnext_product
.Leligible:
    imul ecx, ebx, 100
    add ecx, 0x46f2a8
    cmp dword ptr [ecx+0x10], 0
    jle .Lnext_product
    mov edi, [ebp+8]
    mov byte ptr [edi+ebx], 1
    # Only infantry and vehicles actually purchased from the catalog can receive price traits.
    cmp ebx, 40
    jae .Lcheck_oil
    or byte ptr [edi+ebx], 4
    # Class refunds create one infantry and one armored candidate, regardless of the number of eligible types.
    mov edx, 16
    cmp ebx, 20
    jb .Lmark_class
    mov edx, 32
.Lmark_class:
    test [esp], edx
    jnz .Lcheck_oil
    or [esp], edx
    or [edi+ebx], dl
.Lcheck_oil:
    test dword ptr [esp], 8
    jne .Lcheck_attack
    cmp ebx, 21
    jb .Lcheck_attack
    cmp ebx, 24
    jbe .Loil_available
    cmp ebx, 48
    je .Loil_available
    cmp ebx, 49
    jne .Lcheck_attack
.Loil_available:
    or dword ptr [esp], 8
    or byte ptr [edi+ebx], 8
.Lcheck_attack:
    cmp dword ptr [ecx+0x24], 0
    jle .Lnext_product
    mov edx, [ecx+0x44]
    test edx, edx
    jz .Ldirect_weapon
    mov edx, [edx+0x20]
    test edx, edx
    jnz .Lcheck_payload
.Ldirect_weapon:
    mov edx, [ecx+0x48]
    test edx, edx
    jz .Lnext_product
.Lcheck_payload:
    cmp dword ptr [edx+0x14], 0
    jg .Lhas_damage
    cmp dword ptr [edx+0x18], 0
    jg .Lhas_damage
    cmp dword ptr [edx+0x1c], 0
    jle .Lnext_product
.Lhas_damage:
    or byte ptr [edi+ebx], 2
.Lnext_product:
    add esi, 4
    jmp .Lproduct
.Lcandidates_done:
    add esp, 8
    pop esi
    pop edi
    pop ebx
    pop ebp
    ret

# Edition-specific addresses set by the launcher after executable-profile verification and before linking.
mc_product_ban_address: .long 0x493710
mc_legacy_game: .long 0

# Check original AI initialization slots, actual controller ownership and diplomacy.
# Input and preserve EAX as owner; set the zero flag for a valid enemy AI.
mc_hostile_controller:
    lea ecx, [eax-1]
    cmp ecx, 5
    ja .Lnot_enemy
    cmp dword ptr [0x46e8d8+eax*4], 1
    jne .Lnot_enemy
    cmp dword ptr [0x464d84], 0
    je .Lnot_enemy
    mov ecx, [0x4778a0+eax*4]
    test ecx, ecx
    jz .Lnot_enemy
    cmp eax, [ecx+0x2a0]
    jne .Lnot_enemy
    mov ecx, [0x46e8d0]
    cmp eax, ecx
    je .Lnot_enemy
    imul ecx, ecx, 7
    add ecx, eax
    cmp dword ptr [0x47d878+ecx*4], 0
    ret
.Lnot_enemy:
    or ecx, -1
    ret

# Identify custom campaign owners' factions from headquarters and production facilities too.
# Use the original slot faction only when combat assets do not identify a single faction.
mc_ai_faction:
    push ebx
    push esi
    push edi
    mov ebx, eax
    # Accept initial faction bits so ownership remains identifiable immediately after the last unit dies.
    mov edi, edx
    mov esi, [0x47d958]
.Lfaction_entity:
    test esi, esi
    jz .Lfaction_scan_done
    cmp esi, 0x47d958
    je .Lfaction_scan_done
    cmp ebx, [esi+0x14]
    jne .Lfaction_next
    cmp dword ptr [esi+0x8c], 0
    jne .Lfaction_next
    cmp dword ptr [esi+0x90], 0
    jle .Lfaction_next
    mov ecx, [esi+0x10]
    cmp ecx, 78
    ja .Lfaction_next
    movzx ecx, byte ptr [mc_faction_by_type+ecx]
    or edi, ecx
.Lfaction_next:
    mov esi, [esi]
    jmp .Lfaction_entity
.Lfaction_scan_done:
    xor eax, eax
    test edi, edi
    jz .Lfaction_unknown
    cmp dword ptr [0x468b10], 0
    jne .Lfaction_campaign
    imul ecx, ebx, 28
    cmp byte ptr [0x47a716+ecx], 0
    setne al
    jmp .Lfaction_return
.Lfaction_campaign:
    mov ecx, 4
.Lfaction_priority:
    mov edx, edi
    shr edx, cl
    and edx, 3
    cmp edx, 1
    je .Lfaction_return
    cmp edx, 2
    je .Lfaction_evolved
    sub ecx, 2
    jns .Lfaction_priority
    cmp ebx, 1
    je .Lfaction_return
    cmp ebx, 2
    jne .Lfaction_unknown
.Lfaction_evolved:
    inc eax
    jmp .Lfaction_return
.Lfaction_unknown:
    or eax, -1
.Lfaction_return:
    pop edi
    pop esi
    pop ebx
    ret

# Record factions in two-bit groups for troops and ordinary facilities, production facilities, and headquarters.
mc_faction_by_type:
    .byte 1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,2
    .byte 1,1,2,1,2,0,1,2,1,2,1,2,1,2,1,2,1,2,1,2
    .byte 4,8,0,2,1,0,1,2,1,2,1,2,1,2,1,2,1,2,16,32
    .byte 4,8,8,1,2,1,2
    # Tech robots are combat assets but, like neutral objects, do not identify a faction.
    .byte 0,0,0,0,0,0,0,64,0,64,64,64

# Fix each new order's quote from base cost so later discounts do not change prior payments.
mc_price_order:
    pushfd
    pushad
    call mc_is_active
    test eax, eax
    jz .Lorder_done
    mov edi, [ebx+0x20]
    mov edx, [edi+0xc]
    cmp edx, 78
    ja .Lorder_done
    imul ecx, edx, 100
    mov ecx, [0x46f2b4+ecx]
    mov eax, [0x46e8d0]
    call mc_discount_quote
    mov [ebx+0x18], eax
    mov [edi+0x24], eax
.Lorder_done:
    popad
    popfd
    mov eax, [ebx+0x18]
    mov [esi], eax
    jmp game_40fcab

# For continuous production, update the next product's total and payment rate as soon as the previous payment completes.
mc_price_repeat:
    pushfd
    pushad
    call mc_is_active
    test eax, eax
    jz .Lrepeat_done
    mov ebx, [esi+0x24]
    test ebx, ebx
    jz .Lrepeat_done
    lea eax, [ebx+0x14]
    cmp [esi+0x14], eax
    jne .Lrepeat_done
    mov eax, [0x46e8d0]
    lea ecx, [0x47c958+eax*4]
    cmp [esi+0x18], ecx
    jne .Lrepeat_done
    mov edx, [ebx+0xc]
    cmp edx, 78
    ja .Lrepeat_done
    imul ecx, edx, 100
    mov ecx, [0x46f2b4+ecx]
    call mc_discount_quote
    cmp eax, [esi+0x10]
    je .Lrepeat_done
    cmp dword ptr [ebx+0x28], 0
    jle .Lrepeat_done
    mov [esi+0x10], eax
    mov [ebx+0x24], eax
    shl eax, 8
    cdq
    idiv dword ptr [ebx+0x28]
    mov [esi+8], eax
    mov ecx, [edi+0x40]
    cmp ecx, 1
    jle .Lrepeat_rate
    cdq
    idiv ecx
    cmp eax, 10
    jge .Lrepeat_rate
    mov eax, 10
.Lrepeat_rate:
    mov [esi+0xc], eax
.Lrepeat_done:
    popad
    popfd
    mov eax, [esi+0x14]
    mov ecx, [esi+0x10]
    jmp game_42815c

# On advancing to the next order, calculate button progress using the same total.
mc_price_progress:
    push eax
    push ecx
    mov ecx, [esp+0x28]
    mov eax, [esi+0x10]
    cmp eax, [ecx+0x18]
    je .Lprogress_ready
    cmp dword ptr [0x468b10], 1
    jne .Lprogress_ready
    mov [ecx+0x18], eax
    sar eax, 4
    mov [esp+0x30], eax
.Lprogress_ready:
    pop ecx
    pop eax
    mov edx, [esi]
    xor edi, edi
    mov [esp+0x10], edx
    jmp game_40fefb

# Tooltips and enemy AI cost queries share the same quote; original difficulty multipliers apply afterward.
.macro mc_price_read label, offset_reg, scale, result, owner_ai, continuation
\label:
    pushfd
    pushad
    lea ebx, [\offset_reg*\scale]
    mov ecx, [ebx+0x46f2b4]
    mov eax, ebx
    xor edx, edx
    mov edi, 100
    div edi
    mov edx, eax
    mov eax, [0x46e8d0]
    .if \owner_ai
    mov eax, [esi+0x2a0]
    .endif
    call mc_discount_quote
    mov [esp+\result], eax
    popad
    popfd
    jmp \continuation
.endm
mc_price_read mc_price_tooltip, eax, 1, 20, 0, game_42d0e3
mc_price_read mc_price_ai_request, eax, 1, 28, 1, game_40998f
mc_price_read mc_price_ai_queue, edx, 1, 28, 1, game_409a5d
mc_price_read mc_price_ai_plan, eax, 1, 16, 1, game_409b7c
mc_price_read mc_price_ai_build, edx, 4, 28, 1, game_409f9c
mc_price_read mc_price_ai_tower, ecx, 4, 28, 1, game_409f57

# Add five percent of base weapon damage per step to original veterancy bonuses, then round to integer damage.
# Process all six firing paths immediately after the three original damage values are complete.
.macro mc_shot_hook label, sprite, value, continuation
.globl \label
\label:
    mov word ptr [\sprite+0x90], \value
    pushfd
    pushad
    mov ecx, \sprite
    call mc_finish_projectile
    popad
    popfd
    jmp \continuation
.endm
mc_shot_hook mc_shot_air, ebx, cx, game_4017b0
mc_shot_hook mc_shot_infantry, ebx, dx, game_418663
mc_shot_hook mc_shot_fragment, eax, dx, game_4363b4
mc_shot_hook mc_shot_spray, esi, cx, game_43682f
mc_shot_hook mc_shot_turret, ebx, dx, game_448091
mc_shot_hook mc_shot_tracking, ebx, cx, game_448dfe

# Send the original veterancy message and restore the projectile pointer required for damage calculation.
.macro mc_veteran_hook label, continuation
.globl \label
\label:
    call mc_damage_extensions
    push edx
    push eax
    push edi
    mov edx, 0x5e1
    call game_423750
    pop edx
    jmp \continuation
.endm
mc_veteran_hook mc_veteran_building, game_402ef8
mc_veteran_hook mc_veteran_unit, game_41a4c5
mc_veteran_hook mc_veteran_vehicle, game_41a5c1

# Credit the final hit just before original health subtraction; exclude repeated hits on targets with no health left.
.macro mc_hit_hook label, continuation
.globl \label
\label:
    pushfd
    pushad
    call mc_credit_lethal
    popad
    popfd
    mov ecx, [esi+0x90]
    jmp \continuation
.endm
mc_hit_hook mc_hit_building, game_402efe
mc_hit_hook mc_hit_unit, game_41a4cb
mc_hit_hook mc_hit_vehicle, game_41a5c7

.globl mc_hit_air
mc_hit_air:
    pushfd
    pushad
    mov edx, ecx
    movsx edi, word ptr [ecx+0x8e]
    call mc_credit_lethal
    popad
    popfd
    movsx edx, word ptr [ecx+0x8e]
    jmp game_40125d

mc_credit_lethal:
    mov eax, [esi+0x90]
    test eax, eax
    jle .Lcredit_done
    cmp edi, eax
    jl .Lcredit_done
    mov ebx, edx
    call mc_is_active
    test eax, eax
    jz .Lcredit_done
    cmp word ptr [ebx+0x92], 0x524c
    je .Lcredit_player
    cmp word ptr [ebx+0x92], 0x524e
    je .Lcredit_done
    # Projectiles from original or other behavior receive credit only when the entity generation ID also matches.
    mov eax, [ebx+0x80]
    mov edi, eax
    sub eax, [0x47dc10]
    cmp eax, 0x65c88
    jae .Lcredit_done
    xor edx, edx
    mov ecx, 0x2b8
    div ecx
    test edx, edx
    jnz .Lcredit_done
    mov ecx, [ebx+0x84]
    test ecx, ecx
    jz .Lcredit_done
    cmp ecx, [edi+0x130]
    jne .Lcredit_done
    mov eax, [edi+0x14]
    cmp eax, dword ptr [0x46e8d0]
    jne .Lcredit_done
.Lcredit_player:
    mov ecx, [esi+0x14]
    lea eax, [ecx-1]
    cmp eax, 5
    ja .Lcredit_done
    mov eax, [0x46e8d0]
    cmp ecx, eax
    je .Lcredit_done
    imul eax, eax, 7
    add eax, ecx
    cmp dword ptr [0x47d878+eax*4], 0
    jne .Lcredit_done
    mov eax, [esi+0x10]
    cmp eax, 78
    ja .Lcredit_done
    imul eax, eax, 100
    mov eax, [eax+0x46f2b4]
    test eax, eax
    jle .Lcredit_done
    mov ebx, eax
    mov eax, 9
    mov edx, [esi+0x14]
    mov ecx, [esi+0x10]
    call mc_emit
.Lcredit_done:
    ret

# Preserve original tables while allowing different maximum health for each owner's units of the same type.
.globl mc_refresh_entities
mc_refresh_entities:
    xor eax, eax
    jmp mc_update_templates
.globl mc_rebind_loaded_entities
mc_rebind_loaded_entities:
    mov eax, 1
    jmp mc_update_templates
.globl mc_sync_owners
mc_sync_owners:
    cmp dword ptr [mc_has_hp_bonuses], 0
    jne .Lsync_active
    cmp dword ptr [mc_entity_enabled], 0
    je .Lsync_done
.Lsync_active:
    call mc_is_active
    test eax, eax
    jz .Lsync_done
    push ebp
    push ebx
    push esi
    push edi
    xor ebp, ebp
    call mc_bind_list
    pop edi
    pop esi
    pop ebx
    pop ebp
.Lsync_done:
    ret

# After alliance or ownership changes, apply only the new owner's bonuses from the next combat update.
mc_owner_template:
    cmp eax, 6
    ja .Lowner_no_template
    imul eax, eax, 79
    add eax, ebx
    mov ecx, [mc_stat_by_type+eax*4]
    ret
.Lowner_no_template:
    xor ecx, ecx
    ret

mc_bind_list:
    cmp dword ptr [mc_loading], 0
    jne .Lbound
    mov esi, [0x47d958]
.Lentity:
    cmp esi, 0x47d958
    je .Lbound
    test esi, esi
    jz .Lbound
    mov ebx, [esi+0x10]
    cmp ebx, 78
    ja .Lnext_entity
    cmp dword ptr [mc_entity_enabled], 0
    je .Ldefault_binding
    call mc_bind_entity_extensions
    test eax, eax
    jnz .Ladvance_entity
.Ldefault_binding:
    mov eax, [esi+0x14]
    call mc_owner_template
    test ecx, ecx
    jnz .Ldesired
.Lcanonical:
    imul ecx, ebx, 100
    add ecx, 0x46f2a8
.Ldesired:
    mov edx, [esi+0x18]
    cmp ecx, edx
    je .Lnext_entity
    test edx, edx
    jz .Lnext_entity
    mov [esi+0x18], ecx
    mov edi, [ecx+0x10]
    test edi, edi
    jle .Lnext_entity
    mov eax, [esi+0x90]
    test eax, eax
    jle .Lnext_entity
    test ebp, ebp
    jnz .Lclamp_hp
    mov ecx, [edx+0x10]
    test ecx, ecx
    jle .Lclamp_hp
    cmp eax, ecx
    jae .Lfull_hp
    mul edi
    div ecx
    test eax, eax
    jnz .Lclamp_hp
    inc eax
    jmp .Lset_hp
.Lclamp_hp:
    cmp eax, edi
    jbe .Lset_hp
.Lfull_hp:
    mov eax, edi
.Lset_hp:
    mov [esi+0x90], eax
    mov ecx, [esi+0x18]
    cmp dword ptr [ecx+0x30], 0
    je .Lbar
    mov eax, [esi+0x98]
    dec eax
    cmp eax, 2
    ja .Lbar
    mov ecx, [eax*4+0x4655ec]
    test ecx, ecx
    jle .Lbar
    mov eax, edi
    shl eax, 8
    xor edx, edx
    div ecx
    mov [esi+0xa0], eax
.Lbar:
    mov ecx, esi
    call game_410660
.Lnext_entity:
.Ladvance_entity:
    call mc_editor_turret_bind
    mov esi, [esi]
    jmp .Lentity
.Lbound:
    ret

# Use cloned-table health immediately after creation so production and repairs share the same maximum.
.globl mc_new_entity
mc_new_entity:
    pushfd
    cmp dword ptr [mc_has_hp_bonuses], 0
    je .Lspawn_ready
    cmp dword ptr [0x468b10], 1
    jne .Lspawn_ready
    push ecx
    push ebx
    push eax
    mov ebx, [esi+0x10]
    cmp ebx, 78
    ja .Lspawn_pop
    mov eax, [esi+0x14]
    call mc_owner_template
    test ecx, ecx
    jz .Lspawn_pop
    mov [esp], ecx
.Lspawn_pop:
    pop eax
    pop ebx
    pop ecx
.Lspawn_ready:
    popfd
    mov [esi+0x18], eax
    mov eax, [eax+0x10]
    jmp game_44c827


mc_bank: .long 0
mc_has_hp_bonuses: .long 0
mc_stat_by_type: .zero 2212
mc_stat_copies: .zero 110600
