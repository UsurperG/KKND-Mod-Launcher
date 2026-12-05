.intel_syntax noprefix
.text

# The original asset finder returns a slot address. Keep asset bodies within the slot-table boundary.
mt_host_asset:
    mov ecx, offset mt_asset_tag
    jmp mt_find_asset
mt_host_target_asset:
    mov ecx, offset mt_target_tag
    jmp mt_find_asset
mt_host_goal_asset:
    mov ecx, offset mt_goal_tag
    jmp mt_find_asset
mt_host_marker_asset:
    mov ecx, offset mt_marker_tag
    jmp mt_find_asset
mt_host_hud_asset:
    mov ecx, offset mt_hud_tag
    jmp mt_find_asset
ab_host_asset:
    mov ecx, offset ab_asset_tag
    jmp mt_find_asset
ap_host_asset:
    mov ecx, offset ap_asset_tag
mt_find_asset:
    cmp dword ptr [0x479d78], 0
    je .Tasset_none
    call game_41b360
    test eax, eax
    jz .Tasset_none
    mov ecx, [eax]
    test ecx, ecx
    jz .Tasset_none
    cmp eax, [0x479d78]
    jae .Tasset_none
    cmp ecx, eax
    jae .Tasset_none
    sub eax, ecx
    cmp eax, 16
    jb .Tasset_none
    mov edx, [esp+4]
    mov [edx], eax
    mov eax, ecx
    ret
.Tasset_none:
    xor eax, eax
    ret
mt_host_toc:
    mov eax, [0x479d78]
    ret
mt_host_data:
    mov eax, [0x479fb4]
    ret
mt_host_human:
    mov eax, [0x46e8d0]
    ret
mt_host_width:
    mov eax, [0x478a64]
    sar eax, 8
    ret
mt_host_height:
    mov eax, [0x478fa0]
    sar eax, 8
    ret
mt_host_offline:
    xor eax, eax
    cmp dword ptr [0x468b10], 1
    sete al
    ret
ap_host_chaos:
    mov eax, [0x47c688]
    ret
ap_host_random:
    mov ecx, 0x46501c
    xor edx, edx
    jmp game_40f240

# Hook original candidate reads and both cursor-advance paths, preserving saved registers and flags.
ap_pick_hook:
    pushfd
    pushad
    push esi
    call ab_tick
    add esp, 4
    push esi
    call ap_pick
    add esp, 4
    popad
    popfd
    mov eax, [esi+0x274]
    jmp game_409b08
ap_advance_a:
    pushfd
    pushad
    push esi
    call ap_advance
    add esp, 4
    popad
    popfd
    mov eax, [esi+0x274]
    jmp game_409c5b
ap_advance_b:
    pushfd
    pushad
    push esi
    call ap_advance
    add esp, 4
    popad
    popfd
    mov edx, [esi+0x274]
    jmp game_409c8d
.balign 4
ap_asset_tag: .asciz "K1AP"
ab_asset_tag: .asciz "K1AB"
mt_hud_tag: .asciz "K1HD"

# Determine hostile owners from the current human player's diplomacy matrix, excluding neutral ownership.
mt_host_enemy:
    xor eax, eax
    mov ecx, [esp+4]
    dec ecx
    cmp ecx, 5
    ja .Tenemy_done
    inc ecx
    mov edx, [0x46e8d0]
    cmp edx, ecx
    je .Tenemy_done
    dec edx
    cmp edx, 5
    ja .Tenemy_done
    inc edx
    imul edx, edx, 7
    add edx, ecx
    cmp dword ptr [0x47d878+edx*4], 0
    sete al
.Tenemy_done:
    ret
mt_host_cash:
    xor eax, eax
    mov ecx, [esp+4]
    dec ecx
    cmp ecx, 5
    ja .Tcash_done
    inc ecx
    mov eax, [0x47c958+ecx*4]
.Tcash_done:
    ret
mt_host_set_cash:
    mov ecx, [esp+4]
    dec ecx
    cmp ecx, 5
    ja .Tsetcash_done
    inc ecx
    mov eax, [esp+8]
    mov [0x47c958+ecx*4], eax
.Tsetcash_done:
    ret

# Pass stack arguments only to synchronous original receivers, excluding mission-specific scripts and buildings.
mt_host_order_eligible:
    xor eax, eax
    mov edx, [esp+4]
    test edx, edx
    jz .Teligible_done
    cmp dword ptr [edx+0x8c], 0
    jne .Teligible_done
    cmp dword ptr [edx+0x90], 0
    jle .Teligible_done
    mov ecx, [edx+0x18]
    test ecx, ecx
    jz .Teligible_done
    cmp dword ptr [ecx+0x14], 0
    jle .Teligible_done
    mov ecx, [edx+0xc]
    test ecx, ecx
    jz .Teligible_done
    cmp dword ptr [ecx+0x18], 1
    jne .Teligible_done
    cmp dword ptr [ecx+0x34], 0x419770
    jne .Teligible_done
    # Send commands only to initialized original receivers pointing to the current entity.
    cmp [ecx+0x3c], edx
    jne .Teligible_done
    inc eax
.Teligible_done:
    ret
mt_host_order:
    push ebp
    mov ebp, esp
    sub esp, 12
    mov eax, [ebp+8]
    mov ecx, [eax+0xc]
    mov eax, [eax+0x14]
    mov [esp], eax
    mov eax, [ebp+16]
    test eax, eax
    jnz .Torder_target
    mov eax, [ebp+20]
    shl eax, 8
.Torder_target:
    mov [esp+4], eax
    mov eax, [ebp+24]
    shl eax, 8
    mov [esp+8], eax
    mov eax, esp
    push eax
    push dword ptr [ebp+12]
    xor edx, edx
    call game_419770
    mov esp, ebp
    pop ebp
    mov eax, 1
    ret
mt_host_hostile:
    xor eax, eax
    mov ecx, [esp+4]
    mov edx, [esp+8]
    cmp ecx, 6
    ja .Thostile_done
    cmp edx, 1
    jl .Thostile_done
    cmp edx, 6
    ja .Thostile_done
    cmp ecx, edx
    je .Thostile_done
    imul ecx, ecx, 7
    add ecx, edx
    cmp dword ptr [0x47d878+ecx*4], 0
    sete al
.Thostile_done:
    ret
mt_host_head:
    mov eax, [0x47d958]
    ret
mt_host_sentinel:
    mov eax, 0x47d958
    ret

# Pause custom rules during simulation pauses, loading and shared modal screens.
mt_host_active:
    call mc_is_active
    test eax, eax
    jz .Tactive_done
    xor eax, eax
    cmp word ptr [0x47c714], 0
    jne .Tactive_done
    cmp dword ptr [mc_loading], 0
    jne .Tactive_done
    cmp dword ptr [mc_modal_owner], -1
    jne .Tactive_done
    inc eax
.Tactive_done:
    ret
mt_host_is_ai:
    mov ecx, [esp+4]
    xor eax, eax
    dec ecx
    cmp ecx, 5
    ja .Tai_done
    inc ecx
    cmp ecx, [0x46e8d0]
    je .Tai_done
    cmp dword ptr [0x464d84], 0
    je .Tai_done
    cmp dword ptr [0x46e8d8+ecx*4], 1
    jne .Tai_done
    inc eax
.Tai_done:
    ret

# Only initialized CPU controllers receive guard commands; exclude human slots and other mission scripts.
mt_host_guard_ai:
    push dword ptr [esp+4]
    call mt_host_is_ai
    add esp, 4
    test eax, eax
    jz .Tguard_ai_done
    xor eax, eax
    mov ecx, [esp+4]
    mov edx, [0x4778a0+ecx*4]
    test edx, edx
    jz .Tguard_ai_done
    cmp [edx+0x2a0], ecx
    jne .Tguard_ai_done
    mov ecx, [0x477880+ecx*4]
    test ecx, ecx
    jz .Tguard_ai_done
    cmp [ecx+0x3c], edx
    jne .Tguard_ai_done
    cmp dword ptr [ecx+0x34], 0x408900
    jne .Tguard_ai_done
    inc eax
.Tguard_ai_done:
    ret

# Hold only original strategy commands for assigned guards, preserving the original event calling convention.
mt_guard_stock_event:
    pushfd
    pushad
    mov ebp, esp
    push edx
    push dword ptr [ebp+44]
    call mt_guard_stock_block
    add esp, 8
    test eax, eax
    jnz .Tguard_stock_drop
    popad
    popfd
    push dword ptr [esp+8]
    push dword ptr [esp+8]
    call game_423750
    ret 8
.Tguard_stock_drop:
    popad
    popfd
    xor eax, eax
    ret 8

# The original generator creates both behavior script and owner, then registers the entity on the next update.
mt_host_spawn:
    mov ecx, [esp+8]
    mov edx, [esp+12]
    shl edx, 8
    mov eax, [esp+16]
    shl eax, 8
    push dword ptr [esp+4]
    push eax
    call game_44c920
    ret

# Change only count and initial delay in existing AI structures, preserving original production lists and target selection.
mt_host_airstrike:
    push dword ptr [esp+4]
    call mt_host_is_ai
    add esp, 4
    test eax, eax
    jz .Tair_done
    mov ecx, [esp+4]
    mov eax, [0x4778a0+ecx*4]
    test eax, eax
    jz .Tair_done
    cmp [eax+0x2a0], ecx
    jne .Tair_done
    mov edx, [esp+8]
    mov [eax+0x360], edx
    mov edx, [esp+12]
    mov [eax+0x35c], edx
.Tair_done:
    ret

# Treat absent controllers as pending; after creation, use the original remaining count to determine progress.
mt_host_airstrike_pending:
    mov ecx, [esp+4]
    mov eax, 1
    dec ecx
    cmp ecx, 5
    ja .Tair_pending_done
    inc ecx
    mov edx, [0x4778a0+ecx*4]
    test edx, edx
    jz .Tair_pending_done
    cmp [edx+0x2a0], ecx
    jne .Tair_pending_done
    xor eax, eax
    cmp dword ptr [edx+0x360], 0
    setg al
.Tair_pending_done:
    ret

mt_host_write:
    push ebx
    mov ebx, [esp+12]
    push dword ptr [esp+16]
    push ebx
    push 1
    push dword ptr [esp+20]
    call game_44db90
    add esp, 16
    cmp eax, ebx
    sete al
    movzx eax, al
    pop ebx
    ret
mt_host_read:
    push ebx
    mov ebx, [esp+12]
    push dword ptr [esp+16]
    push ebx
    push 1
    push dword ptr [esp+20]
    call game_44da10
    add esp, 16
    cmp eax, ebx
    sete al
    movzx eax, al
    pop ebx
    ret

# On maps without original objectives, keep the original objective coroutine waiting when custom outcome rules exist.
mt_goal_keepalive:
    pushad
    push dword ptr [esp+28]
    call mt_goal_flags
    add esp, 4
    mov [esp+28], eax
    call mt_needs_outcome
    test eax, eax
    jz .Tgoal_restore
    cmp dword ptr [esp+28], 0
    jne .Tgoal_restore
    mov dword ptr [esp+28], 0x80000000
.Tgoal_restore:
    popad
    test eax, eax
    mov [0x47a380], eax
    jmp game_425398

# Deliver outcomes only in the original mission-coroutine context; never yield directly from simulation callbacks.
mt_campaign_poll:
    pushad
    call mt_take_outcome
    test eax, eax
    jz .Tcampaign_original
    mov [esp+20], eax
    popad
    jmp game_42553b
.Tcampaign_original:
    popad
    cmp eax, 0x80000000
    jmp game_4253b3
mt_kaos_poll:
    call mt_take_outcome
    test eax, eax
    jnz .Tkaos_done
    jmp game_424dd0
.Tkaos_done:
    ret

# Stop custom rules when original objectives finish first, preventing additional spawns on the ending screen.
mt_outcome_dispatch:
    pushad
    call mt_native_outcome
    popad
    # Keep return addresses inside the original executable even when a coroutine yields.
    jmp game_4251d0

# Retain a saveable original function address in entity mode while delaying initial route setup.
mt_convoy_initialize:
    pushad
    push ecx
    call mt_convoy_allowed
    add esp, 4
    test eax, eax
    jz .Tconvoy_init_hold
    popad
    jmp game_4159f0
.Tconvoy_init_hold:
    popad
    mov dword ptr [ecx+0x40], 0x4159f0
    mov eax, [ecx+0x5c]
    mov dword ptr [eax+0x1c], 0
    mov dword ptr [eax+0x20], 0
    ret

# While held, skip only movement and route timers; return to the original call site after starting.
mt_convoy_update:
    pushad
    push esi
    call mt_convoy_allowed
    add esp, 4
    test eax, eax
    jnz .Tconvoy_update_run
    mov eax, [esi+0x5c]
    mov dword ptr [eax+0x1c], 0
    mov dword ptr [eax+0x20], 0
    popad
    jmp game_405982
.Tconvoy_update_run:
    popad
    mov ecx, esi
    push eax
    mov eax, 0x405971
    xchg eax, [esp]
    jmp dword ptr [esi+0x40]

mt_asset_tag: .asciz "K1TG"
mt_target_tag: .asciz "K1OT"
mt_goal_tag: .asciz "K1GO"
mt_marker_tag: .asciz "K1MK"

# Bind only where both the original creation serial and map prototype address are alive.
mt_target_created:
    mov [esi+0x130], eax
    pushfd
    pushad
    push dword ptr [edx+0x74]
    push eax
    call mt_target_bind
    add esp, 8
    popad
    popfd
    jmp game_44c7ea

# Spawn custom prisoners once for the designated player without duplicating original automatic spawns.
mt_prison_custom:
    pushfd
    pushad
    push dword ptr [esi+0x130]
    call mt_target_suppresses
    add esp, 4
    test eax, eax
    jz .Tprison_original
    mov dword ptr [esi+0x12c], 0
.Tprison_original:
    popad
    popfd
    push 0x50
    push 0x80000000
    jmp game_4073bc
