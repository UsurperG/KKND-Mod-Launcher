.intel_syntax noprefix
.text

# Check production tiers against the actual facility level and mission limits. ESI is the product row; EAX returns eligibility.
mc_editor_tier_allowed:
    push ebx
    push edi
    movzx ebx, byte ptr [esi]
    movzx eax, byte ptr [esi+2]
    push 18
    push dword ptr [0x46e8d0]
    push ebx
    push eax
    push eax
    call mc_eval
    add esp, 20
    mov edi, eax
    mov eax, [mc_product_ban_address]
    test eax, eax
    jz .Ptier_cap
    movzx ecx, byte ptr [esi+3]
    bt [eax], ecx
    jc .Ptier_no
.Ptier_cap:
    cmp edi, 1
    jle .Ptier_scan
    movzx ecx, byte ptr [esi+1]
    call game_441650
    cmp eax, edi
    jl .Ptier_no
.Ptier_scan:
    mov ebx, [0x47d958]
.Ptier_entity:
    test ebx, ebx
    jz .Ptier_no
    cmp ebx, 0x47d958
    je .Ptier_no
    mov eax, [0x46e8d0]
    cmp [ebx+0x14], eax
    jne .Ptier_next_entity
    movzx eax, byte ptr [esi+1]
    cmp [ebx+0x10], eax
    jne .Ptier_next_entity
    cmp dword ptr [ebx+0x8c], 0
    jne .Ptier_next_entity
    cmp dword ptr [ebx+0x90], 0
    jle .Ptier_next_entity
    mov eax, [ebx+0x20]
    test eax, eax
    jz .Ptier_next_entity
    cmp [eax+4], edi
    jge .Ptier_yes
.Ptier_next_entity:
    mov ebx, [ebx]
    jmp .Ptier_entity
.Ptier_yes:
    mov eax, 1
    jmp .Ptier_result
.Ptier_no:
    xor eax, eax
.Ptier_result:
    pop edi
    pop ebx
    ret

# Use original registration and removal functions to add lowered tiers and remove raised tiers from menus and queues.
mc_editor_tier_sync:
    cmp dword ptr [mc_tier_enabled], 0
    je .Ptier_sync_done
    pushfd
    pushad
    sub esp, 16
    call mc_is_active
    test eax, eax
    jz .Ptier_sync_end
    lea esi, mc_survivor_products
    mov dword ptr [esp+12], 0
.Ptier_product:
    movzx ebx, byte ptr [esi]
    cmp ebx, 255
    je .Ptier_second_faction
    test dword ptr [mc_tier_overrides+ebx*4], 1
    jz .Ptier_product_next
    cmp ebx, 46
    je .Ptier_product_next
    cmp ebx, 47
    je .Ptier_product_next
    call mc_editor_tier_allowed
    mov [esp], eax
    # Categories: 0 infantry, 1 vehicles, 2 buildings, 3 defenses and 5 beasts.
    xor eax, eax
    cmp ebx, 20
    jb .Ptier_category
    mov eax, 1
    cmp byte ptr [esi+1], 62
    jne .Ptier_not_beast
    mov eax, 5
    jmp .Ptier_category
.Ptier_not_beast:
    cmp ebx, 40
    jb .Ptier_category
    mov eax, 2
    cmp ebx, 52
    jb .Ptier_category
    cmp ebx, 57
    ja .Ptier_category
    mov eax, 3
.Ptier_category:
    imul eax, eax, 76
    add eax, 0x47c748
    mov [esp+4], eax
    mov edi, [eax]
.Ptier_group:
    test edi, edi
    jz .Ptier_product_next
    cmp edi, [esp+4]
    je .Ptier_product_next
    mov edx, [edi+0xc]
    test edx, edx
    jz .Ptier_next_group
    movzx eax, byte ptr [esi+1]
    cmp [edx+0x10], eax
    jne .Ptier_next_group
    mov eax, [0x46e8d0]
    cmp [edx+0x14], eax
    jne .Ptier_next_group
    push edx
    push ebx
    push eax
    call mc_editor_tier_order_allowed
    add esp, 12
    mov [esp+8], eax
    lea edx, [edi+0x14]
    mov eax, [edx]
.Ptier_find_product:
    cmp eax, edx
    je .Ptier_not_registered
    cmp [eax+0xc], ebx
    je .Ptier_registered
    mov eax, [eax]
    jmp .Ptier_find_product
.Ptier_not_registered:
    cmp dword ptr [esp+8], 0
    je .Ptier_next_group
    movzx eax, word ptr [mc_editor_button_offsets+ebx*2]
    test eax, eax
    jz .Ptier_next_group
    push eax
    mov edx, ebx
    mov ecx, edi
    call game_446650
    jmp .Ptier_next_group
.Ptier_registered:
    cmp dword ptr [esp+8], 0
    jne .Ptier_next_group
    # Refund only payments already made through the original cancellation function, then remove the product.
    lea ecx, [eax+0x14]
    mov edx, 1
    call game_427f80
    mov ecx, edi
    mov edx, ebx
    call game_446750
.Ptier_next_group:
    mov edi, [edi]
    jmp .Ptier_group
.Ptier_product_next:
    add esi, 4
    jmp .Ptier_product
.Ptier_second_faction:
    cmp dword ptr [esp+12], 0
    jne .Ptier_sync_end
    mov dword ptr [esp+12], 1
    lea esi, mc_evolved_products
    jmp .Ptier_product
.Ptier_sync_end:
    add esp, 16
    popad
    popfd
.Ptier_sync_done:
    ret
# Check the order owner's rules and the actual production facility level. Arguments are owner, unit type and facility pointer.
mc_editor_tier_order_allowed:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    sub esp, 4
    cmp dword ptr [mc_tier_enabled], 0
    je .Ptier_order_yes
    mov ebx, [ebp+12]
    cmp ebx, 78
    ja .Ptier_order_yes
    mov edi, [ebp+8]
    cmp edi, 6
    ja .Ptier_order_yes
    call mc_is_active
    test eax, eax
    jz .Ptier_order_yes
    xor edx, edx
    cmp edi, [0x46e8d0]
    je .Ptier_order_role
    mov eax, edi
    call mc_hostile_controller
    mov edx, 1
    je .Ptier_order_role
    mov edx, 2
    test edi, edi
    jnz .Ptier_order_role
    mov edx, 3
.Ptier_order_role:
    bt [mc_tier_overrides+ebx*4], edx
    jnc .Ptier_order_yes
    lea esi, mc_survivor_products
.Ptier_order_survivor:
    movzx eax, byte ptr [esi]
    cmp eax, ebx
    je .Ptier_order_found
    cmp eax, 255
    je .Ptier_order_evolved_begin
    add esi, 4
    jmp .Ptier_order_survivor
.Ptier_order_evolved_begin:
    lea esi, mc_evolved_products
.Ptier_order_evolved:
    movzx eax, byte ptr [esi]
    cmp eax, ebx
    je .Ptier_order_found
    cmp eax, 255
    je .Ptier_order_yes
    add esi, 4
    jmp .Ptier_order_evolved
.Ptier_order_found:
    cmp edi, [0x46e8d0]
    jne .Ptier_order_evaluate
    call mc_editor_tier_allowed
    test eax, eax
    jz .Ptier_order_result
    # Check the selected facility's level even if the same owner has another higher-level facility.
.Ptier_order_evaluate:
    movzx eax, byte ptr [esi+2]
    push 18
    push edi
    push ebx
    push eax
    push eax
    call mc_eval
    add esp, 20
    mov [ebp-16], eax
    mov ebx, [ebp+16]
    test ebx, ebx
    jnz .Ptier_order_single
    mov ebx, [0x47d958]
.Ptier_order_scan:
    test ebx, ebx
    jz .Ptier_order_no
    cmp ebx, 0x47d958
    je .Ptier_order_no
    call .Ptier_order_facility
    test eax, eax
    jnz .Ptier_order_yes
    mov ebx, [ebx]
    jmp .Ptier_order_scan
.Ptier_order_single:
    call .Ptier_order_facility
    jmp .Ptier_order_result
.Ptier_order_facility:
    xor eax, eax
    cmp [ebx+0x14], edi
    jne .Ptier_order_facility_done
    movzx ecx, byte ptr [esi+1]
    cmp [ebx+0x10], ecx
    jne .Ptier_order_facility_done
    cmp dword ptr [ebx+0x8c], 0
    jne .Ptier_order_facility_done
    cmp dword ptr [ebx+0x90], 0
    jle .Ptier_order_facility_done
    mov ecx, [ebx+0x20]
    test ecx, ecx
    jz .Ptier_order_facility_done
    mov ecx, [ecx+4]
    cmp ecx, [ebp-16]
    setge al
.Ptier_order_facility_done:
    ret
.Ptier_order_yes:
    mov eax, 1
    jmp .Ptier_order_result
.Ptier_order_no:
    xor eax, eax
.Ptier_order_result:
    add esp, 4
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret

# Check AI direct orders, queues and operation lists before payment; advance rejected orders to the next candidate.
mc_editor_tier_ai_request:
    cmp edx, eax
    jne game_4099eb
    pushfd
    pushad
    push 0
    push dword ptr [edi+8]
    push dword ptr [esi+0x2dc]
    push dword ptr [esi+0x2a0]
    call mc_ai_private_order_gate
    add esp, 16
    test eax, eax
    jz .Ptier_request_no
    popad
    popfd
    jmp game_40993b
.Ptier_request_no:
    popad
    popfd
    jmp game_4099eb

mc_editor_tier_ai_queue:
    cmp [edx+0x10], ebp
    jne game_409ab0
    pushfd
    pushad
    push 1
    push edx
    push edi
    push dword ptr [esi+0x2a0]
    call mc_ai_private_order_gate
    add esp, 16
    test eax, eax
    jz .Ptier_queue_no
    popad
    popfd
    jmp game_409aa9
.Ptier_queue_no:
    popad
    popfd
    jmp game_409ab0

mc_editor_tier_ai_plan:
    cmp eax, [edx*4+0x46f304]
    jne game_409c38
    pushfd
    pushad
    push 2
    push dword ptr [edi+8]
    push dword ptr [ebp+4]
    push dword ptr [esi+0x2a0]
    call mc_ai_private_order_gate
    add esp, 16
    test eax, eax
    jz .Ptier_plan_no
    popad
    popfd
    jmp game_409bd2
.Ptier_plan_no:
    popad
    popfd
    jmp game_409c38

mc_editor_tier_ai_build:
    pushfd
    pushad
    push 3
    push 0
    push dword ptr [edi+0xc]
    push dword ptr [esi+0x2a0]
    call mc_ai_private_order_gate
    add esp, 16
    test eax, eax
    jz .Ptier_build_no
    popad
    popfd
    mov eax, [edi+0x14]
    mov ecx, [edi+0x10]
    jmp game_409ed8
.Ptier_build_no:
    popad
    popfd
    jmp game_409f06

# Store player, enemy, ally and neutral applicability in four bits per unit type.
mc_tier_overrides: .zero 316
mc_tier_enabled: .long 0
mc_editor_button_offsets:
    .short 0xb78,0xb28,0xb70,0xb20,0xb68,0xb18,0xb60,0xb10,0,0,0xb58,0xaf8,0xb50,0xb08,0xb48,0xb00,0xb40,0xaf0,0,0
    .short 0,0x8e4,0x8dc,0xa68,0xa60,0,0xa50,0xa28,0xa48,0xa20,0xa40,0xa18,0xa38,0xa10,0xa70,0xa08,0xa30,0xa00,0xa58,0x9f8
    .short 0,0,0,0,0,0,0,0,0xac0,0xaa0,0,0,0x990,0x9b0,0x988,0x9a8,0x980,0x998,0x9e8,0xab0,0xae0,0xab8,0x9f0,0xad8,0xaa8,0xad0,0xa98
