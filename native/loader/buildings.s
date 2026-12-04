.intel_syntax noprefix
.text
# Entry points and calling-convention adapters preserve original function pointers.
cb_original_ctor:
    push esi
    push edi
    mov edi, [esp+12]
    jmp 0x4073d6
cb_entity_create:
    jmp 0x44c6c0
cb_remove_empty:
    jmp 0x426eb0
cb_build_init:
    jmp 0x402c90
cb_construct:
    jmp 0x402bc0
cb_sequence:
    jmp 0x427200
cb_schedule:
    jmp 0x445390
.set cb_finish_address, game_4072d0
.set cb_event_address, game_4071e0
.set cb_idle_address, game_403660
.set cb_wait_address, game_402ac0

cb_finish_hook:
    push ecx
    push ecx
    call cb_type
    add esp, 4
    pop ecx
    test eax, eax
    jnz cb_finish
    push esi
    mov esi, ecx
    mov eax, [esi+0x7c]
    jmp 0x4072d6
cb_event_hook:
    push ecx
    push edx
    push dword ptr [ecx+0x3c]
    call cb_type
    add esp, 4
    pop edx
    pop ecx
    test eax, eax
    jnz 0x402f40
    push esi
    mov esi, [ecx+0x3c]
    mov eax, [esi+0x8c]
    jmp 0x4071ea

# Keep the original hut's neutral check; apply owner relationships to registered buildings.
cb_enemy_hook:
    push ecx
    push edx
    push edx
    call cb_type
    add esp, 4
    pop edx
    pop ecx
    test eax, eax
    jnz 0x44ce23
    mov eax, 1
    ret
cb_ally_hook:
    push ecx
    push edx
    push edx
    call cb_type
    add esp, 4
    pop edx
    pop ecx
    test eax, eax
    jnz 0x44ce63
    mov eax, 1
    ret
# Deferred construction registration in the input script also reads the new building's cost.
cb_cost_hook:
    pushfd
    push ecx
    push edx
    push ecx
    call cb_type
    add esp, 4
    pop edx
    pop ecx
    test eax, eax
    jnz .cb_cost_custom
    mov eax, [ecx+0x10]
.cb_cost_custom:
    popfd
    push -1
    jmp 0x42c225
.balign 16
cb_footprints: .zero 3744
