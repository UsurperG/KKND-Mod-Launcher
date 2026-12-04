.intel_syntax noprefix
.text
# Preserve original arguments and flags; intercept only reserved packets.
nx_command_hook:
    pushfd
    pushad
    push dword ptr [esp+40]
    call nx_receive
    add esp, 4
    test eax, eax
    jz .Ncommand_original
    popad
    popfd
    ret
.Ncommand_original:
    popad
    popfd
    mov ecx, [host_singleplayer]
    jmp host_command_continue

.macro nx_prefix name, before, original
\name:
    pushfd
    pushad
    call \before
    popad
    popfd
    jmp \original
.endm
nx_prefix nx_reset_hook, nx_reset, nx_reset_original
nx_prefix nx_tick_hook, nx_step, nx_tick_original
nx_prefix nx_draw_hook, nx_draw, nx_draw_original

# Update only the payment amount in the original saved register, preserving the caller's stack and other arguments.
nx_oil_adapter:
    push ebp
    push ebx
    push esi
    call nx_oil_amount
    add esp, 12
    mov [esp+24], eax
    ret

# Preserve refund base cost and owner; return the shared random draw in the original comparison register.
nx_refund_adapter:
    push ecx
    push edi
    call nx_refund_roll
    add esp, 4
    pop ecx
    mov edx, eax
    ret

# Preserve original candidate collection and dying-faction arguments in single-player started through the multiplayer launch path.
nx_collect_refund_hook:
    cmp dword ptr [host_singleplayer], 0
    jne mc_collect_with_casualty
    jmp nx_collect_refund

# Repeated local display calls must not change multiplayer production menus or payment lists.
nx_tier_sync_hook:
    cmp dword ptr [host_singleplayer], 0
    jne nx_tier_sync_original
    ret
nx_tier_order_hook:
    cmp dword ptr [host_singleplayer], 0
    jne nx_tier_order_original
    jmp nx_tier_allowed
nx_tier_menu_hook:
    cmp dword ptr [host_singleplayer], 0
    jne nx_tier_menu_original
    movzx eax, byte ptr [esi]
    push 0
    push eax
    push dword ptr [host_human]
    call nx_tier_allowed
    add esp, 12
    ret
nx_research_cap:
    mov ecx, [esp+4]
    jmp host_research_cap

# Check owner and facility level before allocating the original payment node when accepting an order.
nx_payment_add_hook:
    cmp dword ptr [host_singleplayer], 0
    jne nx_payment_add_original
    pushfd
    pushad
    push dword ptr [esp+52]
    push dword ptr [esp+28]
    call nx_tier_payment
    add esp, 8
    test eax, eax
    jz .Ntier_payment_no
    popad
    popfd
    jmp nx_payment_add_original
.Ntier_payment_no:
    popad
    popfd
    xor eax, eax
    ret 20

# Recheck queued products before each deduction, preventing progress while facility levels are insufficient.
nx_payment_step_hook:
    cmp dword ptr [host_singleplayer], 0
    jne .Ntier_payment_original
    pushfd
    pushad
    push dword ptr [esi+0x24]
    push dword ptr [esi+0x18]
    call nx_tier_payment
    add esp, 8
    test eax, eax
    jz .Ntier_payment_wait
    popad
    popfd
.Ntier_payment_original:
    cmp dword ptr [eax], 0
    je host_payment_skip
    jmp host_payment_accept
.Ntier_payment_wait:
    popad
    popfd
    jmp host_payment_skip

# Do not let local modals stop the shared clock during multiplayer execution.
nx_modal_hook:
    cmp dword ptr [host_singleplayer], 0
    jne nx_modal_original
    xor eax, eax
    ret
