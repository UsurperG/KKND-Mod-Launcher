.intel_syntax noprefix
.text

# Capture modifiers at input start so releasing Ctrl before the button preserves the command.
.globl am_click_hook
am_click_hook:
    pushfd
    pushad
    mov dword ptr [am_ctrl_latch], 0
    mov eax, offset host_mouse_press
    test byte ptr [eax], 0x10
    jz .click_done
    call flow_is_active
    test eax, eax
    jz .click_done
    mov eax, offset host_pause
    cmp word ptr [eax], 0
    jne .click_done
    mov eax, offset host_keyboard
    mov eax, [eax]
    and eax, 0x30
    cmp eax, 0x10
    sete al
    movzx eax, al
    mov [am_ctrl_latch], eax
.click_done:
    popad
    popfd
    push ecx
    call flow_click_wrapper
    pop ecx
    ret

# Store the marker in four unused bytes of the move-command tail, preserving queue order.
.globl am_tag_hook
am_tag_hook:
    pushfd
    pushad
    mov edx, offset host_packet
    mov byte ptr [edx], 6
    mov dword ptr [edx+9], 0
    cmp dword ptr [am_ctrl_latch], 1
    jne .tag_done
    call flow_is_active
    test eax, eax
    jz .tag_done
    mov edx, offset host_packet
    mov dword ptr [edx+9], 0x4d41314b
.tag_done:
    push 0
    call flow_tag
    add esp, 4
    mov dword ptr [am_ctrl_latch], 0
    popad
    popfd
    jmp host_move_tag+7

# Clear the temporary packet marker after copying so it cannot leak into later input, including minimap clicks.
.globl am_queue_hook
am_queue_hook:
    pushfd
    mov dword ptr [host_packet+9], 0
    popfd
    mov edx, [edi+0x68]
    test edx, edx
    jmp host_queue_end+5

# Mark only consumed movement commands; other clicks and selection changes do not start attack move.
.globl am_gate_hook
am_gate_hook:
    pushfd
    pushad
    push ebp
    push esi
    call flow_dispatch
    add esp, 8
    mov dword ptr [am_move_param], 0
    cmp byte ptr [ebp], 6
    jne .gate_done
    cmp dword ptr [ebp+9], 0x4d41314b
    jne .gate_done
    mov dword ptr [ebp+9], 0
    call flow_is_active
    test eax, eax
    jz .gate_done
    mov eax, [esi+0x18]
    cmp eax, [host_player]
    jne .gate_done
    lea eax, [esi+0x28]
    mov [am_move_param], eax
.gate_done:
    popad
    popfd
    xor eax, eax
    mov al, [ebp]
    dec eax
    jmp host_dispatch+6

# Keep original dispatch and register or cancel only units receiving the player-action event.
.globl am_event_hook
am_event_hook:
    pushfd
    pushad
    mov ebp, esp
    push dword ptr [ebp+40]
    push dword ptr [ebp+20]
    push dword ptr [ebp+44]
    call am_observe
    add esp, 12
    popad
    popfd
    jmp flow_event_wrapper

# Check both slot and generation so a reused slot cannot inherit an old destination.
.globl am_state
am_state:
    push ebx
    mov ebx, [esp+8]
    push ebx
    call mc_entity_slot
    add esp, 4
    cmp eax, 599
    jae .state_none
    shl eax, 6
    add eax, offset am_states
    mov edx, [ebx+0x130]
    cmp [eax], edx
    jne .state_none
    test edx, edx
    jz .state_none
    mov edx, [ebx+0x14]
    cmp [eax+4], edx
    jne .state_none
    mov edx, [ebx+0x10]
    cmp [eax+8], edx
    jne .state_none
    cmp dword ptr [eax+20], 0
    je .state_none
    pop ebx
    ret
.state_none:
    xor eax, eax
    pop ebx
    ret

# Combat movement requires movement, damage and an actual weapon.
.globl am_combat_unit
am_combat_unit:
    mov ecx, [esp+4]
    cmp dword ptr [ecx+0x8c], 0
    jne .combat_no
    cmp dword ptr [ecx+0x90], 0
    jle .combat_no
    cmp dword ptr [ecx+0x5c], 0
    je .combat_no
    mov eax, [ecx+0x18]
    test eax, eax
    jz .combat_no
    cmp dword ptr [eax+0x14], 0
    jle .combat_no
    cmp dword ptr [eax+0x24], 0
    jle .combat_no
    mov edx, [eax+0x44]
    test edx, edx
    jz .combat_body
    mov edx, [edx+0x20]
    test edx, edx
    jnz .combat_weapon
.combat_body:
    mov edx, [eax+0x48]
    test edx, edx
    jz .combat_no
.combat_weapon:
    mov eax, [edx+0x14]
    or eax, [edx+0x18]
    or eax, [edx+0x1c]
    setnz al
    movzx eax, al
    ret
.combat_no:
    xor eax, eax
    ret

# Use the original unit classification to check whether the body or turret can damage the target.
am_can_hit:
    mov ecx, [esp+8]
    mov eax, [ecx+0x10]
    mov edx, 0x14
    cmp eax, 20
    jb .can_hit_weapon
    mov edx, 0x18
    cmp eax, 46
    jb .can_hit_weapon
    cmp eax, 74
    jae .can_hit_weapon
    mov edx, 0x1c
.can_hit_weapon:
    mov ecx, [esp+4]
    mov ecx, [ecx+0x18]
    mov eax, [ecx+0x48]
    test eax, eax
    jz .can_hit_turret
    cmp dword ptr [eax+edx], 0
    jg .can_hit_yes
.can_hit_turret:
    mov eax, [ecx+0x44]
    test eax, eax
    jz .can_hit_no
    mov eax, [eax+0x20]
    test eax, eax
    jz .can_hit_no
    cmp dword ptr [eax+edx], 0
    jle .can_hit_no
.can_hit_yes:
    mov eax, 1
    ret
.can_hit_no:
    xor eax, eax
    ret

.globl am_observe
am_observe:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    call flow_is_active
    test eax, eax
    jz .observe_done
    mov esi, [ebp+8]
    test esi, esi
    jz .observe_done
    mov ebx, [esi+0x3c]
    test ebx, ebx
    jz .observe_done
    push ebx
    call mc_entity_slot
    add esp, 4
    cmp eax, 599
    jae .observe_done
    cmp [ebx+0xc], esi
    jne .observe_done
    mov edx, [ebx+0x14]
    push eax
    push edx
    call flow_owner_active
    add esp, 4
    test eax, eax
    pop eax
    jz .observe_done
    shl eax, 6
    add eax, offset am_states
    mov edi, eax
    mov eax, [ebp+12]
    cmp eax, 0x5f4
    jne .observe_cancel
    mov eax, [ebp+16]
    test eax, eax
    jz .observe_done
    cmp eax, [am_move_param]
    jne .observe_clear
    mov edx, [eax+4]
    test edx, edx
    js .observe_done
    mov ecx, [host_map_width]
    shl ecx, 13
    cmp edx, ecx
    jae .observe_done
    mov edx, [eax+8]
    test edx, edx
    js .observe_done
    mov ecx, [host_map_height]
    shl ecx, 13
    cmp edx, ecx
    jae .observe_done
    push ebx
    call am_combat_unit
    add esp, 4
    test eax, eax
    jz .observe_clear
    push edi
    xor eax, eax
    mov ecx, 16
    rep stosd
    pop edi
    mov eax, [ebx+0x130]
    mov [edi], eax
    mov eax, [ebx+0x14]
    mov [edi+4], eax
    mov eax, [ebx+0x10]
    mov [edi+8], eax
    mov eax, [ebp+16]
    mov edx, [eax+4]
    mov [edi+12], edx
    mov edx, [eax+8]
    mov [edi+16], edx
    mov dword ptr [edi+20], 1
    inc dword ptr [am_generation]
    mov eax, [am_generation]
    mov [edi+28], eax
    jmp .observe_done
.observe_cancel:
    cmp eax, 0x5ed
    jb .observe_done
    cmp eax, 0x5f9
    jbe .observe_clear
    cmp eax, 0x605
    jb .observe_done
    cmp eax, 0x60c
    ja .observe_done
.observe_clear:
    mov dword ptr [edi+20], 0
.observe_done:
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret

# Compare distances with 64-bit integers at the original coordinate precision.
# Inspect all candidates within each unit's detection range, regardless of list order.
.globl am_nearest
am_nearest:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    sub esp, 40
    mov esi, [ebp+8]
    mov edi, [ebp+12]
    mov dword ptr [ebp-16], 0
    mov dword ptr [ebp-20], -1
    mov dword ptr [ebp-24], -1
    mov eax, [esi+0x18]
    mov eax, [eax+0x20]
    test eax, eax
    jle .nearest_done
    cmp eax, 0x7fffff
    ja .nearest_done
    shl eax, 8
    mul eax
    mov [ebp-28], eax
    mov [ebp-32], edx
    call mc_entity_first
    mov ebx, eax
.nearest_loop:
    test ebx, ebx
    jz .nearest_done
    cmp ebx, esi
    je .nearest_next
    cmp dword ptr [ebx+0x130], 0
    je .nearest_next
    cmp dword ptr [ebx+0x8c], 0
    jne .nearest_next
    cmp dword ptr [ebx+0x90], 0
    jle .nearest_next
    cmp dword ptr [ebx+0x5c], 0
    je .nearest_next
    mov ecx, [ebx+0x14]
    test ecx, ecx
    jz .nearest_next
    cmp ecx, [esi+0x14]
    je .nearest_next
    cmp ecx, 6
    ja .nearest_next
    cmp dword ptr [edi+48], 0
    je .nearest_enemy
    mov eax, [ebx+0x130]
    cmp eax, [edi+44]
    je .nearest_next
.nearest_enemy:
    mov ecx, [esi+0x14]
    mov edx, ebx
    call host_enemy
    test eax, eax
    jz .nearest_next
    mov ecx, [ebx+0x18]
    test ecx, ecx
    jz .nearest_next
    cmp dword ptr [ecx+0x10], 0
    jle .nearest_next
    push ebx
    push esi
    call am_can_hit
    add esp, 8
    test eax, eax
    jz .nearest_next
    mov eax, [ebx+0x5c]
    mov ecx, [esi+0x5c]
    mov edx, [eax+0x10]
    sub edx, [ecx+0x10]
    mov eax, edx
    imul edx
    mov [ebp-36], eax
    mov [ebp-40], edx
    mov eax, [ebx+0x5c]
    mov eax, [eax+0x14]
    sub eax, [ecx+0x14]
    imul eax
    add eax, [ebp-36]
    adc edx, [ebp-40]
    mov [ebp-36], eax
    mov [ebp-40], edx
    cmp edx, [ebp-32]
    ja .nearest_next
    jb .nearest_compare
    cmp eax, [ebp-28]
    ja .nearest_next
.nearest_compare:
    cmp edx, [ebp-24]
    ja .nearest_next
    jb .nearest_line
    cmp eax, [ebp-20]
    ja .nearest_next
    jb .nearest_line
    mov eax, [ebp-16]
    test eax, eax
    jz .nearest_line
    mov edx, [eax+0x130]
    cmp edx, [edi+24]
    je .nearest_next
    mov ecx, [ebx+0x130]
    cmp ecx, [edi+24]
    je .nearest_line
    cmp ecx, edx
    jae .nearest_next
.nearest_line:
    mov ecx, esi
    mov edx, ebx
    call host_target_line
    test eax, eax
    jz .nearest_next
    mov [ebp-16], ebx
    mov eax, [ebp-36]
    mov edx, [ebp-40]
    mov [ebp-20], eax
    mov [ebp-24], edx
.nearest_next:
    push ebx
    call mc_entity_next
    add esp, 4
    mov ebx, eax
    jmp .nearest_loop
.nearest_done:
    mov eax, [ebp-16]
    add esp, 40
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret

# Send generated commands directly only to synchronous scripts so parameter pointers never enter saves.
# The original handler uses these movement and attack parameters only during this call.
.globl am_issue
am_issue:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    sub esp, 12
    mov esi, [ebp+8]
    mov ebx, [ebp+12]
    mov ecx, [esi+0xc]
    cmp dword ptr [ecx+0x18], 1
    jne .issue_fail
    mov eax, [ecx+0x34]
    cmp eax, offset host_order_handler
    je .issue_ready
    cmp eax, offset host_pending_handler
    jne .issue_fail
.issue_ready:
    mov edx, [esi+0x14]
    mov [esp], edx
    mov edx, [ebp+16]
    test edx, edx
    jz .issue_move
    mov [esp+4], edx
    mov edx, 0x5f3
    jmp .issue_call
.issue_move:
    mov edx, [ebx+12]
    mov [esp+4], edx
    mov edx, [ebx+16]
    mov [esp+8], edx
    mov edx, 0x5f4
.issue_call:
    mov ebx, esp
    push ebx
    push edx
    xor edx, edx
    call eax
    mov eax, 1
    jmp .issue_done
.issue_fail:
    xor eax, eax
.issue_done:
    add esp, 12
    pop esi
    pop ebx
    pop ebp
    ret

# Replace only the target reference during combat, preserving firing state and turret delay.
.globl am_retarget
am_retarget:
    push ebx
    push esi
    mov ebx, [esp+12]
    mov esi, [esp+16]
    mov ecx, ebx
    mov edx, esi
    mov eax, [edx+0x130]
    mov [ecx+0xe0], edx
    mov [ecx+0xec], eax
    push eax
    call host_body_range
    test eax, eax
    jz .retarget_outside
    mov ecx, ebx
    mov edx, esi
    mov eax, [esi+0x130]
    mov [ecx+8], edx
    mov [ecx+0xf4], eax
    mov [ecx+0xe4], edx
    mov [ecx+0xf0], eax
    jmp .retarget_turret
.retarget_outside:
    mov dword ptr [ebx+8], 0
    mov dword ptr [ebx+0xe4], 0
.retarget_turret:
    mov ecx, [ebx+0x1c]
    test ecx, ecx
    jz .retarget_done
    mov edx, esi
    mov eax, [esi+0x130]
    mov [ecx+0xc], edx
    mov [ecx+0x30], eax
.retarget_done:
    pop esi
    pop ebx
    ret

# Reevaluate each unit's nearest enemy every simulation tick and resume its saved destination when none remain.
.globl am_tick
am_tick:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    sub esp, 4
    call flow_is_active
    test eax, eax
    jz .tick_done
    mov eax, offset host_pause
    cmp word ptr [eax], 0
    jne .tick_done
    call mc_entity_first
    mov ebx, eax
.tick_loop:
    test ebx, ebx
    jz .tick_done
    push ebx
    call am_state
    add esp, 4
    test eax, eax
    jz .tick_next
    mov esi, eax
    mov eax, [ebx+0x14]
    push eax
    call flow_owner_active
    add esp, 4
    test eax, eax
    jz .tick_clear
    push ebx
    call am_combat_unit
    add esp, 4
    test eax, eax
    jz .tick_clear
    mov eax, [ebx+0xc]
    cmp dword ptr [eax+0x18], 1
    jne .tick_next
    cmp dword ptr [eax+0x34], 0
    je .tick_next
    cmp dword ptr [esi+48], 0
    je .tick_position
    dec dword ptr [esi+48]
.tick_position:
    mov ecx, [ebx+0x5c]
    mov eax, [ecx+0x10]
    mov edx, [ecx+0x14]
    cmp [esi+32], eax
    jne .tick_progress
    cmp [esi+36], edx
    jne .tick_progress
    inc dword ptr [esi+40]
    jmp .tick_search
.tick_progress:
    mov [esi+32], eax
    mov [esi+36], edx
    mov dword ptr [esi+40], 0
.tick_search:
    push esi
    push ebx
    call am_nearest
    add esp, 8
    mov edi, eax
    test edi, edi
    jz .tick_no_enemy
    cmp dword ptr [esi+40], 240
    jb .tick_enemy
    push dword ptr [edi+0x130]
    mov edx, edi
    mov ecx, ebx
    call host_body_range
    test eax, eax
    jnz .tick_enemy
    push dword ptr [edi+0x130]
    mov edx, edi
    mov ecx, ebx
    call host_turret_range
    test eax, eax
    jnz .tick_enemy
    mov eax, [edi+0x130]
    mov [esi+44], eax
    mov dword ptr [esi+48], 180
    mov dword ptr [esi+40], 0
    jmp .tick_no_enemy
.tick_enemy:
    mov eax, [edi+0x130]
    cmp dword ptr [esi+20], 2
    jne .tick_attack
    cmp dword ptr [ebx+0xdc], 2
    je .tick_target
    mov eax, [ebx+0xc]
    cmp dword ptr [eax+0x34], offset host_pending_handler
    jne .tick_attack
    cmp word ptr [ebx+0x2a4], 2
    je .tick_pending_target
.tick_attack:
    push edi
    push esi
    push ebx
    call am_issue
    add esp, 12
    test eax, eax
    jz .tick_next
    mov dword ptr [esi+20], 2
.tick_target:
    mov eax, [edi+0x130]
    mov [esi+24], eax
    cmp dword ptr [ebx+0xdc], 2
    jne .tick_pending_target
    push edi
    push ebx
    call am_retarget
    add esp, 8
    jmp .tick_next
.tick_pending_target:
    mov eax, [edi+0x130]
    mov [esi+24], eax
    mov [ebx+0x2a8], edi
    mov [ebx+0x2ac], eax
    jmp .tick_next
.tick_no_enemy:
    cmp dword ptr [esi+20], 2
    jne .tick_arrival
    push 0
    push esi
    push ebx
    call am_issue
    add esp, 12
    test eax, eax
    jz .tick_next
    mov dword ptr [esi+20], 1
    mov dword ptr [esi+24], 0
    mov dword ptr [esi+40], 0
    mov dword ptr [ebx+8], 0
    mov dword ptr [ebx+0xe4], 0
.tick_arrival:
    mov dword ptr [ebx+8], 0
    mov dword ptr [ebx+0xe4], 0
    mov eax, [ebx+0x1c]
    test eax, eax
    jz .tick_arrival_position
    # End a targetless turret's aiming state before the next original tick can dereference NULL.
    push eax
    call flow_turret_clear
    add esp, 4
.tick_arrival_position:
    mov ecx, [ebx+0x5c]
    mov eax, [ecx+0x10]
    xor eax, [esi+12]
    test eax, 0xffffe000
    jne .tick_blocked
    mov eax, [ecx+0x14]
    xor eax, [esi+16]
    test eax, 0xffffe000
    jne .tick_blocked
    cmp dword ptr [ebx+0xdc], 1
    jne .tick_clear
.tick_blocked:
    cmp dword ptr [esi+40], 600
    jb .tick_next
    cmp dword ptr [ebx+0xdc], 1
    je .tick_next
.tick_clear:
    mov dword ptr [esi+20], 0
.tick_next:
    push ebx
    call mc_entity_next
    add esp, 4
    mov ebx, eax
    jmp .tick_loop
.tick_done:
    add esp, 4
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret

# During attack move, bypass the body's original first-candidate search and validate the assigned nearest target.
.globl am_body_hook
am_body_hook:
    push ecx
    push ecx
    call am_body_select
    add esp, 4
    pop ecx
    cmp eax, -1
    jne .body_return
    sub esp, 0x18
    push ebx
    push ebp
    push esi
    push edi
    jmp host_body_search+7
.body_return:
    ret

# Also block the original chase search from redirecting movement toward the first enemy in the list.
.globl am_wander_hook
am_wander_hook:
    push ecx
    call flow_is_active
    test eax, eax
    jz .wander_original
    push dword ptr [esp]
    call flow_is_moving_patrol
    add esp, 4
    test eax, eax
    jnz .wander_managed
    push dword ptr [esp]
    call am_state
    add esp, 4
    test eax, eax
    jz .wander_original
.wander_managed:
    pop ecx
    xor eax, eax
    ret
.wander_original:
    pop ecx
    sub esp, 0x18
    mov eax, ecx
    push ebx
    jmp host_wander_search+6

# Confirm arrival through the original move-completion path even if the command type remains move.
.globl am_arrival_hook
am_arrival_hook:
    pushfd
    pushad
    push ecx
    call am_arrived
    add esp, 4
    push dword ptr [esp+24]
    call flow_arrived
    add esp, 4
    popad
    popfd
    push ebx
    push ebp
    push esi
    mov esi, ecx
    push edi
    jmp host_arrival+6
.globl am_arrived
am_arrived:
    push ebx
    mov ebx, [esp+8]
    call flow_is_active
    test eax, eax
    jz .arrived_done
    push ebx
    call am_state
    add esp, 4
    test eax, eax
    jz .arrived_done
    cmp dword ptr [eax+20], 1
    jne .arrived_done
    mov edx, [ebx+0x5c]
    test edx, edx
    jz .arrived_done
    mov ecx, [edx+0x10]
    xor ecx, [eax+12]
    test ecx, 0xffffe000
    jne .arrived_done
    mov ecx, [edx+0x14]
    xor ecx, [eax+16]
    test ecx, 0xffffe000
    jne .arrived_done
    mov dword ptr [eax+20], 0
.arrived_done:
    pop ebx
    ret

am_body_select:
    push ebx
    mov ebx, [esp+8]
    push ebx
    call flow_ground_body
    add esp, 4
    cmp eax, -1
    jne .ground_body_done
    push ebx
    call flow_is_moving_patrol
    add esp, 4
    test eax, eax
    jnz .body_none
    call flow_is_active
    test eax, eax
    jz .body_original
    push ebx
    call am_state
    add esp, 4
    test eax, eax
    jz .body_original
    mov edx, [ebx+0xe0]
    test edx, edx
    jz .body_none
    cmp dword ptr [eax+20], 2
    jne .body_none
    mov eax, [eax+24]
    cmp eax, [edx+0x130]
    jne .body_none
    push eax
    mov ecx, ebx
    call host_body_range
    test eax, eax
    jz .body_none
    mov edx, [ebx+0xe0]
    mov [ebx+0xe4], edx
    mov edx, [edx+0x130]
    mov [ebx+0xf0], edx
    pop ebx
    ret
.body_none:
    mov dword ptr [ebx+0xe4], 0
    xor eax, eax
    pop ebx
    ret
.ground_body_done:
    pop ebx
    ret
.body_original:
    mov eax, -1
    pop ebx
    ret

# Use the same target for the turret without changing burst or reload counters.
.globl am_turret_hook
am_turret_hook:
    push ecx
    push ecx
    call am_turret_select
    add esp, 4
    pop ecx
    cmp eax, -1
    jne .turret_return
    sub esp, 0x20
    push ebx
    mov ebx, ecx
    jmp host_turret_search+6
.turret_return:
    ret
am_turret_select:
    push ebx
    push esi
    mov ebx, [esp+12]
    mov esi, [ebx+8]
    push ebx
    call flow_turret_select
    add esp, 4
    cmp eax, -1
    jne .turret_done
    call flow_is_active
    test eax, eax
    jz .turret_original
    push esi
    call am_state
    add esp, 4
    test eax, eax
    jz .turret_original
    cmp dword ptr [eax+20], 2
    jne .turret_none
    mov edx, [esi+0xe0]
    test edx, edx
    jz .turret_none
    mov eax, [eax+24]
    cmp eax, [edx+0x130]
    jne .turret_none
    push eax
    mov ecx, esi
    call host_turret_range
    test eax, eax
    jz .turret_none
    mov edx, [esi+0xe0]
    mov [ebx+0xc], edx
    mov edx, [edx+0x130]
    mov [ebx+0x30], edx
    jmp .turret_done
.turret_none:
    push ebx
    call flow_turret_clear
    add esp, 4
    xor eax, eax
    jmp .turret_done
.turret_original:
    mov eax, -1
.turret_done:
    pop esi
    pop ebx
    ret

# Clear click and unit state on initialization and transitions to inactive missions.
.globl am_reset
am_reset:
    pushad
    mov edi, offset am_states
    xor eax, eax
    mov ecx, 599*16
    rep stosd
    mov [am_ctrl_latch], eax
    mov [am_move_param], eax
    mov [am_generation], eax
    mov [am_pending_load], eax
    popad
    ret
.globl am_frame
am_frame:
    call flow_is_active
    test eax, eax
    jnz .frame_done
    jmp am_reset
.frame_done:
    ret

# Save generation IDs and destinations without pointers, with a checksum over all records.
.globl am_save
am_save:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    mov edi, offset am_io
    xor eax, eax
    mov ecx, 4800
    rep stosd
    mov dword ptr [am_io], 0x4d41314b
    mov dword ptr [am_io+4], 1
    mov dword ptr [am_io+8], 19200
    mov dword ptr [am_io+12], 599
    mov esi, offset am_states
    mov edi, offset am_io+32
    mov ebx, 599
.save_loop:
    cmp dword ptr [esi+20], 0
    je .save_next
    mov ecx, 8
    push esi
    push edi
    rep movsd
    pop edi
    pop esi
.save_next:
    add esi, 64
    add edi, 32
    dec ebx
    jnz .save_loop
    push 19168
    lea eax, am_io+32
    push eax
    call mc_hash_bytes
    add esp, 8
    mov [am_io+16], eax
    push dword ptr [ebp+8]
    push 19200
    push 1
    lea eax, am_io
    push eax
    call mc_write
    add esp, 16
    cmp eax, 19200
    sete al
    movzx eax, al
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret

# Reject corrupt state first; resolve fresh entity pointers by generation ID on load completion.
.globl am_load
am_load:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    call am_reset
    push dword ptr [ebp+8]
    push 19200
    push 1
    lea eax, am_io
    push eax
    call mc_read
    add esp, 16
    cmp eax, 19200
    jne .load_fail
    cmp dword ptr [am_io], 0x4d41314b
    jne .load_fail
    cmp dword ptr [am_io+4], 1
    jne .load_fail
    cmp dword ptr [am_io+8], 19200
    jne .load_fail
    cmp dword ptr [am_io+12], 599
    jne .load_fail
    push 19168
    lea eax, am_io+32
    push eax
    call mc_hash_bytes
    add esp, 8
    cmp eax, [am_io+16]
    jne .load_fail
    mov esi, offset am_io+32
    mov ebx, 599
.load_validate:
    cmp dword ptr [esi], 0
    je .load_next
    cmp dword ptr [esi+4], 1
    jb .load_fail
    cmp dword ptr [esi+4], 6
    ja .load_fail
    cmp dword ptr [esi+8], 255
    ja .load_fail
    cmp dword ptr [esi+12], 0
    jl .load_fail
    cmp dword ptr [esi+16], 0
    jl .load_fail
    cmp dword ptr [esi+20], 1
    jb .load_fail
    cmp dword ptr [esi+20], 2
    ja .load_fail
    lea edi, [esi+32]
    mov ecx, ebx
    dec ecx
    mov eax, [esi]
.load_duplicate:
    test ecx, ecx
    jz .load_next
    cmp [edi], eax
    je .load_fail
    add edi, 32
    dec ecx
    jmp .load_duplicate
.load_next:
    add esi, 32
    dec ebx
    jnz .load_validate
    mov dword ptr [am_pending_load], 1
    mov eax, 1
    jmp .load_done
.load_fail:
    xor eax, eax
.load_done:
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret
.globl am_loaded
am_loaded:
    push ebp
    push ebx
    push esi
    push edi
    cmp dword ptr [am_pending_load], 1
    jne .loaded_done
    mov dword ptr [am_pending_load], 0
    call mc_entity_first
    mov ebx, eax
.loaded_entity:
    test ebx, ebx
    jz .loaded_done
    mov esi, offset am_io+32
    mov ebp, 599
    mov eax, [ebx+0x130]
.loaded_find:
    test eax, eax
    jz .loaded_next
    cmp [esi], eax
    je .loaded_match
    add esi, 32
    dec ebp
    jnz .loaded_find
    jmp .loaded_next
.loaded_match:
    mov eax, [ebx+0x14]
    cmp eax, [esi+4]
    jne .loaded_next
    cmp eax, [host_player]
    jne .loaded_next
    mov eax, [ebx+0x10]
    cmp eax, [esi+8]
    jne .loaded_next
    mov eax, [host_map_width]
    shl eax, 13
    cmp [esi+12], eax
    jae .loaded_next
    mov eax, [host_map_height]
    shl eax, 13
    cmp [esi+16], eax
    jae .loaded_next
    push ebx
    call mc_entity_slot
    add esp, 4
    cmp eax, 599
    jae .loaded_next
    shl eax, 6
    add eax, offset am_states
    mov edi, eax
    mov ecx, 8
    rep movsd
.loaded_next:
    push ebx
    call mc_entity_next
    add esp, 4
    mov ebx, eax
    jmp .loaded_entity
.loaded_done:
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret

.balign 4
.globl am_ctrl_latch, am_move_param, am_generation, am_pending_load, am_states, am_io
am_ctrl_latch: .long 0
am_move_param: .long 0
am_generation: .long 0
am_pending_load: .long 0
am_states: .zero 599*64
am_io: .zero 19200
