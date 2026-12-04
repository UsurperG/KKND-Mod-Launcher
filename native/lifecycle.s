.intel_syntax noprefix
.text

# Receive start, clock and drawing callbacks through shared hooks; external modules subscribe only to events.
mc_mission_reset:
    pushfd
    pushad
    call mc_reset_game
    popad
    popfd
    mov [0x47dc74], ebx
    jmp game_44c20c
mc_ai_clock_hook:
    inc dword ptr [0x47dc18]
    pushfd
    pushad
    call mc_tick
    popad
    popfd
    jmp game_44c4e1
mc_frame_hook:
    pushfd
    pushad
    mov eax, 7
    xor edx, edx
    xor ecx, ecx
    xor ebx, ebx
    call mc_emit
    call mc_frame
    call mc_sync_owners
    call mc_editor_tier_sync
    cmp dword ptr [mc_modal_owner], -1
    jne .Mframe_modal
    popad
    popfd
    call game_4274a0
    jmp game_423633
.Mframe_modal:
    call mc_render_modal
    popad
    popfd
    jmp game_423693
mc_mouse_hook:
    call game_428450
    pushfd
    pushad
    mov eax, 8
    xor edx, edx
    xor ecx, ecx
    xor ebx, ebx
    call mc_emit
    cmp dword ptr [mc_modal_owner], -1
    jne .Mframe_modal
    popad
    popfd
    jmp game_423642
mc_present:
    mov dword ptr [mc_drawing], 1
    call game_43b790
    mov dword ptr [mc_drawing], 0
    ret

# While modal, update input, sound and drawing without advancing simulation.
mc_render_modal:
    call game_41aa20
    call game_428450
    call game_43a390
    call game_439420
    call mc_present
    call game_40d4f0
    xor eax, eax
    mov [0x479b24], eax
    mov [0x479b18], eax
    mov [0x479b38], eax
    mov [0x479ce8], eax
    mov [0x479b40], eax
    ret

mc_save_hook:
    pushfd
    pushad
    push esi
    call mc_save_tail
    add esp, 4
    mov [esp+0x38], eax
    popad
    popfd
    jmp game_42173d
mc_load_hook:
    pushfd
    pushad
    push edi
    call mc_load_tail
    add esp, 4
    mov [esp+0x3c], eax
    popad
    popfd
    jmp game_421c33
mc_checksum:
    mov eax, 0x811c9dc5
.Mchecksum_loop:
    movzx edx, byte ptr [esi]
    xor eax, edx
    imul eax, eax, 0x01000193
    inc esi
    dec ecx
    jnz .Mchecksum_loop
    ret
mc_save_list_path: .zero 192
mc_save_slot_path: .zero 192
