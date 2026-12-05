.intel_syntax noprefix
.text

# Adjust only original comparison values verified for both game families; preserve other registers and flags.
ab_minimum_hook:
    mov eax, [esi+0x2b4]
    jmp ab_threshold_hook
ab_power_hook:
    mov eax, [esi+0x2c0]
    pushfd
    pushad
    push eax
    push esi
    call ab_threshold
    add esp, 8
    mov [esp+28], eax
    popad
    popfd
    jmp game_40a5fe
ab_threshold_hook:
    pushfd
    pushad
    push eax
    push esi
    call ab_threshold
    add esp, 8
    mov [esp+28], eax
    popad
    popfd
    jmp game_40a5dc

# Handle only research started by these map settings; forward human and mod research through the original call.
ab_research_event:
    pushfd
    pushad
    mov ebp, esp
    push dword ptr [ebp+40]
    push dword ptr [ebp+24]
    call ab_research_complete
    add esp, 8
    test eax, eax
    jnz .Abresearch_done
    popad
    popfd
    push dword ptr [esp+8]
    push dword ptr [esp+8]
    call game_423750
    ret 8
.Abresearch_done:
    popad
    popfd
    xor eax, eax
    ret 8
ab_host_controller:
    mov ecx, [esp+4]
    mov eax, [0x4778a0+ecx*4]
    ret
ab_host_oil:
    mov eax, 0x477420
    ret
# Do not start map research if a later mod owns the research-completion hook.
ab_host_research_ready:
    xor eax, eax
    mov edx, 0x43838c
    cmp byte ptr [edx], 0xe8
    jne .Abresearch_notours
    mov ecx, [edx+1]
    lea edx, [edx+ecx+5]
    cmp edx, offset ab_research_event
    sete al
.Abresearch_notours:
    ret
ab_host_lab_handler:
    mov eax, 0x438230
    ret
ab_host_cap:
    mov ecx, [esp+4]
    jmp game_441650
ab_host_fit:
    mov ecx, [esp+4]
    jmp game_40aab0
ab_host_event:
    mov ecx, [esp+4]
    mov edx, [esp+8]
    push dword ptr [esp+16]
    push dword ptr [esp+16]
    call game_423750
    ret

# Read facility definitions from current shared product lists without cloning the game stat table.
ab_host_product:
    push esi
    mov edx, [esp+8]
    mov esi, offset mc_survivor_products
    call .Abproduct_scan
    test eax, eax
    jnz .Abproduct_done
    mov esi, offset mc_evolved_products
    call .Abproduct_scan
.Abproduct_done:
    pop esi
    ret
.Abproduct_scan:
    mov ecx, 40
.Abproduct_next:
    movzx eax, byte ptr [esi]
    cmp eax, 255
    je .Abproduct_none
    cmp eax, edx
    je .Abproduct_found
    add esi, 4
    loop .Abproduct_next
.Abproduct_none:
    xor eax, eax
    ret
.Abproduct_found:
    mov eax, [esi]
    ret

# Quotes follow current edition multipliers and existing mod rules; original code performs payment.
ab_host_quote:
    push ebx
    push esi
    mov ebx, [esp+12]
    cmp ebx, 78
    ja .Abquote_invalid
    imul eax, ebx, 100
    mov eax, [eax+0x46f2b4]
    cmp eax, 1
    jl .Abquote_invalid
    cmp eax, 8388607
    jg .Abquote_invalid
    cmp dword ptr [0x47c688], 0
    je .Abquote_mission
    mov ecx, [0x46e3b0]
    cmp ecx, 2
    ja .Abquote_invalid
    mov ecx, [0x466050+ecx*4]
    jmp .Abquote_scale
.Abquote_mission:
    mov esi, [ab_cost_table]
    cmp dword ptr [mc_legacy_game], 0
    je .Abquote_current
    cmp dword ptr [ab_cost_current], 0
    jne .Abquote_current
    mov ecx, [0x47a280]
    cmp ecx, 68
    jae .Abquote_invalid
    imul ecx, ecx, 48
    add esi, ecx
.Abquote_current:
    movsx ecx, word ptr [esi]
.Abquote_scale:
    cmp ecx, 1
    jl .Abquote_invalid
    cmp ecx, 4096
    jg .Abquote_invalid
    mul ecx
    shrd eax, edx, 8
    cmp eax, 8388607
    ja .Abquote_invalid
    cmp eax, 10
    jge .Abquote_adjust
    mov eax, 10
.Abquote_adjust:
    mov ecx, eax
    mov edx, ebx
    mov eax, [esp+16]
    call mc_discount_quote
    pop esi
    pop ebx
    ret
.Abquote_invalid:
    mov eax, 8388607
    pop esi
    pop ebx
    ret

# Explicit SDK AI leases take precedence over default map plans.
ab_host_override:
    push dword ptr [esp+8]
    push dword ptr [esp+8]
    call mc_ai_holder
    add esp, 8
    not eax
    shr eax, 31
    ret
ab_host_required:
    mov eax, [esp+12]
    push 18
    push dword ptr [esp+8]
    push dword ptr [esp+16]
    push eax
    push eax
    call mc_eval
    add esp, 20
    ret
ab_host_gate:
    jmp mc_ai_private_order_gate
ab_host_banned:
    mov ecx, [esp+4]
    mov edx, [mc_product_ban_address]
    xor eax, eax
    test edx, edx
    jz .Abban_done
    bt [edx], ecx
    setc al
.Abban_done:
    ret
.balign 4
ab_cost_table: .long 0x49370a
ab_cost_current: .long 0
