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
cb_sprite_spawn:
    jmp 0x44c920
cb_nearby:
    jmp 0x40ed60
cb_terrain:
    jmp 0x40edc0
cb_research_cap:
    jmp 0x441650
cb_original_command:
    mov ecx, [0x468b10]
    jmp 0x448f46
.set cb_singleplayer, game_468b10
.set cb_map_width, game_4793a8
.set cb_map_height, game_478a5c
.set cb_resources, game_47a3a0
.set cb_roster, game_47a730
.set cb_commands, game_47ca30
.set cb_finish_address, game_4072d0
.set cb_event_address, game_4071e0
.set cb_idle_address, game_403660
.set cb_wait_address, game_402ac0
.set cb_hq_finish_address, game_431670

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

# Preserve the original hut neutral check and apply owner relations to registered buildings.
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
# Read new building costs during deferred construction registration by the input script.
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
