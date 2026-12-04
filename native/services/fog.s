.intel_syntax noprefix
.text
# Route only the original generator's preview body and placement cells through the dedicated updater.
.globl fog_preview_cell_hook
fog_preview_cell_hook:
    mov dword ptr [ecx+0x10], offset fog_preview_update
    jmp host_preview_cell_site+7
.globl fog_preview_body_hook
fog_preview_body_hook:
    mov dword ptr [eax+0x10], offset fog_preview_update
    jmp host_preview_body_site+7
# Add human-owner vision; multiplayer uses the same owner checks on every replica.
.globl fog_enemy_hook
fog_enemy_hook:
    # Do not pass targets cleared by vision updates to an unconditional original dereference.
    test edx, edx
    jz .enemy_empty
    pushad
    push edx
    push ecx
    call fog_target
    add esp, 8
    test eax, eax
    jz .enemy_denied
    popad
    mov eax, [edx+0x10]
    cmp eax, 0x43
    jmp host_enemy+6
.enemy_denied:
    popad
.enemy_empty:
    xor eax, eax
    ret
# Preserve the original fast calling convention and stack generation-ID argument for range checks.
.globl fog_body_hook
fog_body_hook:
    pushad
    # Forward the original stack generation ID to check target lifetime before vision.
    push dword ptr [esp+36]
    push edx
    push ecx
    call fog_range
    add esp, 12
    test eax, eax
    jz .body_denied
    popad
    push ecx
    push ebx
    mov ebx, edx
    push ebp
    jmp host_body_range+5
.body_denied:
    popad
    xor eax, eax
    ret 4
.globl fog_turret_hook
fog_turret_hook:
    pushad
    push dword ptr [esp+36]
    push edx
    push ecx
    call fog_range
    add esp, 12
    test eax, eax
    jz .turret_denied
    popad
    push ebx
    mov ebx, edx
    push ebp
    push esi
    jmp host_turret_range+5
.turret_denied:
    popad
    xor eax, eax
    ret 4
# Rectangle selection and attack-move iterators skip hidden enemies and return the next original result.
.globl fog_rect_hook
fog_rect_hook:
    call .rect_original
    test eax, eax
    jz .rect_return
    pushad
    push dword ptr [esp+32]
    push eax
    call fog_select_from
    add esp, 8
    test eax, eax
    jz .rect_skip
    popad
.rect_return:
    ret
.rect_skip:
    popad
    jmp fog_rect_hook
.rect_original:
    mov ecx, [host_rect_cursor]
    jmp host_rect_next+6
