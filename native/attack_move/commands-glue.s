.intel_syntax noprefix
.text
# The adjacent defensive-building wait function uses the validated demolition function as its address base.
.set host_defense_wait, host_defense_death-16
.ifdef FLOW_FRAME_TRACE
# The build verifies diagnostic import-table spacing for both editions.
.set host_trace_file_create, host_time+0x78
.set host_trace_file_write, host_time+0x50
.set host_trace_file_flush, host_time+0xbc
.set host_trace_file_close, host_time+0xc4
.endif
# Handle ground clicks after original input updates; do not process ordinary commands or drags twice.
.globl flow_world_left_hook
flow_world_left_hook:
    pushfd
    pushad
    lea eax, [esp+52]
    push eax
    call flow_world_left
    add esp, 4
    test eax, eax
    jz .world_left_original
    popad
    popfd
    jmp host_world_loop
.world_left_original:
    popad
    popfd
    mov eax, [esp+0x28]
    xor ebp, ebp
    jmp host_world_left+6
# Prepare grayscale only after a successful original surface lock and preserve its return value.
# The shared dispatcher calls the original renderer, then passes its result to the observer.
.globl flow_shared_render_begin
flow_shared_render_begin:
    mov eax, [esp+4]
    cmp dword ptr [eax+28], 0
    je .shared_render_done
    call flow_render_begin
.shared_render_done:
    ret
.globl flow_shared_overlay
flow_shared_overlay:
    jmp flow_present

.ifndef FLOW_FRAME_TRACE
.globl flow_render_begin_hook
flow_render_begin_hook:
    call host_lock_surface
    test eax, eax
    jz .render_lock_failed
    pushfd
    pushad
    call flow_render_begin
    popad
    popfd
.render_lock_failed:
    ret
.endif
# Preserve the original registers and creation path around entity-state calls.
.globl flow_mode_esi
flow_mode_esi:
    mov ecx, esi
    jmp flow_mode_gate
.globl flow_mode_gate
flow_mode_gate:
    pushfd
    pushad
    push ecx
    call flow_mode_suspended
    add esp, 4
    test eax, eax
    jz .mode_run_original
    popad
    popfd
    xor eax, eax
    ret
.mode_run_original:
    popad
    popfd
    jmp dword ptr [ecx+0x40]
.globl flow_mode_ecx
flow_mode_ecx:
    push ecx
    call flow_mode_gate
    add esp, 4
    xor eax, eax
    ret
# Keep the pump's original state call and wait one tick at a time only while recycling a derrick.
.globl flow_drill_aux_hook
flow_drill_aux_hook:
    mov eax, [esp+4]
    mov ecx, [eax+0x3c]
    pushfd
    pushad
    push ecx
    call flow_drill_aux_suspended
    add esp, 4
    test eax, eax
    jz .drill_aux_original
    popad
    popfd
    ret
.drill_aux_original:
    popad
    popfd
    jmp dword ptr [ecx+0x10]
# After reverse playback, skip the initial explosion and use original registration and production-list cleanup.
.globl host_recycle_remove
host_recycle_remove:
    push ebx
    push esi
    push edi
    mov esi, ecx
    jmp host_building_death+15
# Use the dedicated cleanup path for defensive buildings, removing both the building and its independent turret.
.globl host_recycle_defense
host_recycle_defense:
    push esi
    mov esi, ecx
    jmp host_defense_death+27
# Skip extra explosions only for recycled buildings; preserve combat destruction effects.
.globl flow_recycle_afterfx
flow_recycle_afterfx:
    cmp dword ptr [ecx+0xdc], 0x52454359
    jne .recycle_afterfx_original
    cmp dword ptr [ecx+0x8c], 1
    jne .recycle_afterfx_original
    cmp dword ptr [ecx+0x130], 0
    jne .recycle_afterfx_original
    ret
.recycle_afterfx_original:
    jmp host_death_afterfx
# Skip original debris creation only for the same marked buildings.
.globl flow_recycle_debris
flow_recycle_debris:
    cmp dword ptr [ecx+0xdc], 0x52454359
    jne .recycle_debris_original
    cmp dword ptr [ecx+0x8c], 1
    jne .recycle_debris_original
    cmp dword ptr [ecx+0x130], 0
    jne .recycle_debris_original
    ret
.recycle_debris_original:
    jmp host_death_debris
# Do not report recycling as a combat loss; clear the marker during final cleanup.
.globl flow_recycle_death_audio
flow_recycle_death_audio:
    cmp dword ptr [esi+0xdc], 0x52454359
    jne .recycle_death_audio_original
    cmp dword ptr [esi+0x8c], 1
    jne .recycle_death_audio_original
    cmp dword ptr [esi+0x130], 0
    jne .recycle_death_audio_original
    mov dword ptr [esi+0xdc], 0
    ret 12
.recycle_death_audio_original:
    # For the voice-patched prologue, continue at the target of the validated original call site.
    jmp host_building_death+0x35f60
# Do not register the reticle in the original script list; consume its events in the C wrapper.
.globl flow_point_receiver
flow_point_receiver:
    ret 8
# Change only the original minimap position arguments; preserve other registers and positioning behavior.
.globl flow_minimap_position_hook
flow_minimap_position_hook:
    pushfd
    pushad
    push esp
    call flow_minimap_args
    add esp, 4
    popad
    popfd
    push esi
    mov esi, [host_minimap_sprite]
    jmp host_minimap_position+7
# Validate the target before the original turret update, preserving input registers and wait-time updates.
.globl flow_turret_step_hook
flow_turret_step_hook:
    pushfd
    pushad
    push esi
    call flow_turret_guard
    add esp, 4
    popad
    popfd
    mov ecx, esi
    call dword ptr [esi+0x10]
    jmp host_turret_step+5
# Keep original waiting and message handling; change only the next frame interval.
.globl flow_speed_clock_hook
flow_speed_clock_hook:
    pushfd
    pushad
    push dword ptr [host_frame_period]
    call flow_speed_interval
    add esp, 4
    mov [esp+24], eax
    mov eax, [host_frame_deadline]
    mov [esp+28], eax
    popad
    popfd
    jmp host_frame_advance+11
# Draw the speed indicator immediately before the shared game/menu surface unlock.
.globl flow_speed_draw_hook
flow_speed_draw_hook:
    pushfd
    pushad
    call flow_present
    popad
    popfd
    mov edx, [host_unlock_arg]
    jmp host_speed_draw+6
# Replay the original prologue exactly and preserve each function's calling convention.
.globl flow_send_original
flow_send_original:
    push ebx
    mov eax, [host_event_free]
    jmp host_send_event+6
.globl flow_create_original
flow_create_original:
    push esi
    mov esi, ecx
    push edi
    push 0
    jmp host_create+6
.globl flow_click_original
flow_click_original:
    push ecx
    mov al, [host_mouse_press]
    jmp host_click+6
.globl flow_input_hook
flow_input_hook:
    call host_keyboard_read
    pushfd
    pushad
    push ebp
    call flow_input
    add esp, 4
    popad
    popfd
    jmp host_input+5
.globl flow_attack_tag_hook
flow_attack_tag_hook:
    pushfd
    pushad
    mov byte ptr [host_packet], 7
    push 1
    call flow_tag
    add esp, 4
    popad
    popfd
    jmp host_attack_tag+7
.globl flow_attack_end_hook
flow_attack_end_hook:
    pushfd
    mov dword ptr [host_packet+9], 0
    popfd
    mov ecx, [esi+0x68]
    test ecx, ecx
    jmp host_attack_end+5
.globl flow_right_hook
flow_right_hook:
    pushfd
    pushad
    push ebp
    call flow_right
    add esp, 4
    mov [esp+28], eax
    popad
    test eax, eax
    jz .right_original
    popfd
    jmp host_right_done
.right_original:
    popfd
    cmp word ptr [host_pause], 0
    jmp host_right+8

# Shift-drag keeps the current selection and adds only new candidates.
.globl flow_box_clear_hook
flow_box_clear_hook:
    pushfd
    pushad
    call flow_box_additive
    test eax, eax
    jz .box_clear_original
    popad
    popfd
    jmp host_box_keep
.box_clear_original:
    popad
    popfd
    mov byte ptr [host_packet], 3
    jmp host_box_clear+7
.globl flow_box_candidate_hook
flow_box_candidate_hook:
    pushfd
    pushad
    push ecx
    push esi
    call flow_box_candidate
    add esp, 8
    test eax, eax
    jz .box_reject
.box_accept:
    popad
    popfd
    mov eax, [esi+0x10]
    test eax, eax
    jmp host_box_candidate+5
.box_reject:
    popad
    popfd
    jmp host_box_next
.globl flow_box_finish_hook
flow_box_finish_hook:
    pushfd
    pushad
    push esi
    call flow_box_finish
    add esp, 4
    popad
    popfd
    mov edx, [edi+0x10]
    mov [edi+0x88], ebx
    jmp host_box_finish+9
.globl flow_box_end_hook
flow_box_end_hook:
    mov dword ptr [host_packet+9], 0
    mov dword ptr [flow_box_units], 0
    mov ecx, edi
    call host_sprite_free
    jmp host_box_end+7
.globl flow_bind_hook
flow_bind_hook:
    mov [host_entity_head], esi
    pushfd
    pushad
    push esi
    call flow_bind_spawn
    add esp, 4
    popad
    popfd
    jmp host_bind+6

# Divide the 64-bit intersection product to obtain a 32-bit quotient within the original coordinate range.
.globl __divdi3
__divdi3:
    mov eax, [esp+4]
    mov edx, [esp+8]
    idiv dword ptr [esp+12]
    cdq
    ret

# Freeze only recycled building-body frames; animate other sprites normally.
.globl flow_animation_hook
flow_animation_hook:
    pushfd
    pushad
    push ecx
    call flow_animation_suspended
    add esp, 4
    test eax, eax
    jnz .flow_animation_skip
    popad
    popfd
.ifdef FLOW_FRAME_TRACE
    # Record the original entry address and input image, then restore all registers and flags.
    pushfd
    pushad
    push dword ptr [esp+36]
    push 1
    push ecx
    call flow_frame_trace_record
    add esp, 12
    popad
    popfd
    push ecx
    call .flow_animation_original
    pushfd
    pushad
    mov edx, [esp+36]
    mov ecx, [esp+40]
    push ecx
    push 2
    push edx
    call flow_frame_trace_record
    add esp, 12
    popad
    popfd
    lea esp, [esp+4]
    ret
.flow_animation_original:
.endif
    push esi
    mov esi, ecx
    mov ecx, [esi+0x50]
    jmp host_sprite_advance+6
.flow_animation_skip:
    popad
    popfd
    ret

.ifdef FLOW_FRAME_TRACE
# Wrap the same original turret updater to distinguish its input from its result.
.globl flow_frame_trace_turret_hook
flow_frame_trace_turret_hook:
    pushfd
    pushad
    push dword ptr [esp+36]
    push 13
    push ecx
    call flow_frame_trace_record
    add esp, 12
    popad
    popfd
    push ecx
    call .frame_trace_turret_original
    pushfd
    pushad
    mov edx, [esp+36]
    mov ecx, [esp+40]
    push ecx
    push 14
    push edx
    call flow_frame_trace_record
    add esp, 12
    popad
    popfd
    lea esp, [esp+4]
    ret
.frame_trace_turret_original:
    mov eax, [ecx+0x7c]
    test eax, eax
    jmp host_trace_turret_update+5
.endif
