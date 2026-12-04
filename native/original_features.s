.intel_syntax noprefix
.text

# Enable original-feature extensions only in the two offline modes without changing network flags.
mc_original_active:
    xor eax, eax
    cmp dword ptr [mc_original_features], 0
    je .Oinactive
    cmp dword ptr [0x468b10], 1
    sete al
.Oinactive:
    ret

# Clear map prohibition tables in memory; the original game still checks actual facility levels and costs.
mc_original_unrestrict:
    pushad
    call mc_original_active
    test eax, eax
    jz .Ounrestrict_done
    mov eax, [mc_product_ban_address]
    test eax, eax
    jnz .Ounrestrict_write
    cmp dword ptr [mc_legacy_game], 0
    je .Ounrestrict_done
    mov edx, [0x47a280]
    # The legacy original table has 68 entries; do not write into filename strings following it.
    cmp edx, 68
    jae .Ounrestrict_done
    imul edx, edx, 48
    mov eax, [mc_original_airstrike_table]
    test eax, eax
    jz .Ounrestrict_done
    lea eax, [eax+edx-8]
.Ounrestrict_write:
    mov dword ptr [eax], 0
.Ounrestrict_done:
    popad
    ret

# Default research unlocking always overrides lower map caps, while each facility's own maximum remains.
# Apply to both offline modes regardless of old disabled settings; network play follows the original path.
mc_original_research:
    cmp dword ptr [0x468b10], 1
    jne .Oresearch_original
    mov eax, ecx
    ret
.Oresearch_original:
    cmp ecx, eax
    jge .Oresearch_return
    mov eax, ecx
.Oresearch_return:
    ret

# Validate airstrike asset version, length and coordinate count while preserving original units.
mc_original_airstrike_asset:
    call mc_original_active
    test eax, eax
    jz .Oasset_none
    cmp dword ptr [0x479d78], 0
    je .Oasset_none
    mov ecx, offset mc_original_airstrike_tag
    call game_41b360
    test eax, eax
    jz .Oasset_none
    mov eax, [eax]
    test eax, eax
    jz .Oasset_none
    cmp dword ptr [eax], 0x5341314b
    jne .Oasset_none
    cmp dword ptr [eax+12], 0
    jne .Oasset_none
    cmp dword ptr [eax+4], 1
    jne .Oasset_v2
    cmp dword ptr [eax+8], 32
    jne .Oasset_none
    ret
.Oasset_v2:
    cmp dword ptr [eax+4], 2
    jne .Oasset_none
    cmp dword ptr [eax+8], 64
    jne .Oasset_none
    cmp dword ptr [eax+36], 1
    ja .Oasset_none
    mov ecx, [eax+32]
    cmp ecx, 3
    ja .Oasset_none
    test ecx, ecx
    jz .Oasset_done
    dec ecx
.Oasset_coordinate:
    cmp dword ptr [eax+ecx*8+40], 0x7fffff
    ja .Oasset_none
    cmp dword ptr [eax+ecx*8+44], 0x7fffff
    ja .Oasset_none
    dec ecx
    jns .Oasset_coordinate
.Oasset_done:
    ret
.Oasset_none:
    xor eax, eax
    ret

# Prefer the current map's airstrike asset; never reuse previous mission data in Kaos.
# EAX is the owner; return the address of that owner's four original 16-bit settings.
mc_original_airstrike_settings:
    push ebx
    push esi
    push edi
    mov ebx, eax
    call mc_original_active
    test eax, eax
    jz .Osettings_none
    cmp ebx, 1
    jb .Osettings_none
    cmp ebx, 6
    ja .Osettings_none
    mov eax, [0x46e8d0]
    dec eax
    cmp eax, 5
    ja .Osettings_none
    push ebx
    call mt_airstrike_override
    add esp, 4
    test eax, eax
    jnz .Osettings_done
    call mc_original_airstrike_asset
    test eax, eax
    jz .Osettings_fallback
    add eax, 16
    jmp .Osettings_relation
.Osettings_fallback:
    cmp dword ptr [0x47c688], 0
    jne .Osettings_none
    mov eax, [mc_original_airstrike_table]
    test eax, eax
    jz .Osettings_none
    cmp dword ptr [mc_legacy_game], 0
    je .Osettings_relation
    mov ecx, [0x47a280]
    # Read only through the last original mission entry; custom maps use explicit assets or triggers.
    cmp ecx, 68
    jae .Osettings_none
    imul ecx, ecx, 48
    add eax, ecx
.Osettings_relation:
    mov ecx, [0x46e8d0]
    imul ecx, ecx, 7
    add ecx, ebx
    cmp dword ptr [0x47d878+ecx*4], 0
    je .Osettings_done
    add eax, 8
    jmp .Osettings_done
.Osettings_none:
    xor eax, eax
.Osettings_done:
    pop edi
    pop esi
    pop ebx
    ret

# Enable the normal AI airstrike path through valid map settings rather than owner IDs.
mc_original_airstrike_update:
    mov edi, [0x47a280]
    mov ebp, 2
    pushad
    mov eax, [esi+0x2a0]
    call mc_original_airstrike_settings
    mov [esp], eax
    popad
    test edi, edi
    jz .Oairstrike_original
    mov ecx, [esi+0x2a0]
    jmp game_409d07
.Oairstrike_original:
    mov edi, [0x47a280]
    jmp game_409cb2

# Store count and initial delay in each AI's original state to reuse existing save and load structures.
mc_original_airstrike_init:
    pushad
    mov eax, [esi+0x2a0]
    call mc_original_airstrike_settings
    test eax, eax
    jz .Oairstrike_init_done
    movzx edx, word ptr [eax]
    mov [esi+0x360], edx
    movzx edx, word ptr [eax+2]
    mov [esi+0x35c], edx
.Oairstrike_init_done:
    popad
    mov eax, [0x477878]
    jmp game_40b861

# Only explicit trigger airstrikes with specified targets bypass production-facility requirements; automatic AI airstrikes retain them.
mc_original_airstrike_facilities:
    pushad
    call mc_original_active
    test eax, eax
    jz .Oair_facilities_original
    push dword ptr [esi+0x2a0]
    call mt_airstrike_override
    add esp, 4
    test eax, eax
    jz .Oair_facilities_original
    call mc_original_airstrike_asset
    test eax, eax
    jz .Oair_facilities_original
    cmp dword ptr [eax+4], 2
    jne .Oair_facilities_original
    cmp dword ptr [eax+32], 0
    je .Oair_facilities_original
    popad
    jmp game_409d23
.Oair_facilities_original:
    popad
    mov ecx, [esi+0x78]
    lea eax, [esi+0x78]
    jmp game_409d1b

# If allocation fails, use the target-failure retry path without consuming a remaining strike.
mc_original_airstrike_spawn:
    push dword ptr [esp+8]
    push dword ptr [esp+8]
    call game_44c920
    test eax, eax
    jnz .Oair_spawn_return
    push eax
    call mc_original_active
    test eax, eax
    pop eax
    jz .Oair_spawn_return
    mov dword ptr [esp], 0x409d96
.Oair_spawn_return:
    ret 8

# Use the original target selector when no target is specified; otherwise convert map pixels to game coordinates.
mc_original_airstrike_target:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    mov esi, ecx
    mov ebx, edx
    mov eax, [esi+0x2a0]
    dec eax
    cmp eax, 5
    ja .Otarget_auto
    mov eax, [0x46e8d0]
    dec eax
    cmp eax, 5
    ja .Otarget_auto
    call mc_original_airstrike_asset
    test eax, eax
    jz .Otarget_auto
    cmp dword ptr [eax+4], 2
    jne .Otarget_auto
    cmp dword ptr [eax+32], 0
    je .Otarget_auto
    mov edi, eax
    mov ebx, [edi+32]
    cmp dword ptr [0x478a64], 0
    jle .Otarget_fail
    cmp dword ptr [0x478fa0], 0
    jle .Otarget_fail
    xor ecx, ecx
.Otarget_bounds:
    mov eax, [edi+ecx*8+40]
    shl eax, 8
    cmp eax, [0x478a64]
    jae .Otarget_fail
    mov edx, [edi+ecx*8+44]
    shl edx, 8
    cmp edx, [0x478fa0]
    jae .Otarget_fail
    inc ecx
    cmp ecx, ebx
    jb .Otarget_bounds
    cmp dword ptr [edi+36], 1
    je .Otarget_random
    # Recover sequence position from each owner's remaining count, avoiding a separate saved cursor.
    mov eax, [esi+0x2a0]
    call mc_original_airstrike_settings
    test eax, eax
    jz .Otarget_fail
    mov edx, eax
.Otarget_sequence:
    movzx eax, word ptr [edx]
    sub eax, [esi+0x360]
    jns .Otarget_modulo
    xor eax, eax
.Otarget_modulo:
    xor edx, edx
    div ebx
    mov eax, edx
    jmp .Otarget_selected
.Otarget_random:
    # Use original randomness for target selection, with no separate clock or arbitrary seed.
    mov ecx, ebx
    call game_40f2a0
.Otarget_selected:
    mov ecx, [edi+eax*8+40]
    shl ecx, 8
    mov edx, [edi+eax*8+44]
    shl edx, 8
    mov eax, [ebp+8]
    mov [eax], ecx
    mov eax, [ebp+12]
    mov [eax], edx
    mov eax, 1
    jmp .Otarget_return
.Otarget_fail:
    xor eax, eax
.Otarget_return:
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret 8
.Otarget_auto:
    mov ecx, esi
    mov edx, ebx
    pop edi
    pop esi
    pop ebx
    pop ebp
    jmp game_40b3e0

# Avoid division by zero in the original random function when the random extra delay is zero.
mc_original_airstrike_jitter:
    test ecx, ecx
    jnz .Ojitter_original
    push edx
    call mc_original_active
    test eax, eax
    pop edx
    jz .Ojitter_original
    xor eax, eax
    ret
.Ojitter_original:
    jmp game_40f2a0

# Preserve map-defined bunker rewards in Kaos; random rewards follow the original setting.
mc_original_bunker_contents:
    call mc_original_active
    test eax, eax
    jz .Obunker_mode
    xor eax, eax
    jmp game_4075ee
.Obunker_mode:
    mov eax, [0x47c688]
    jmp game_4075ee

# Disable the Kaos-only branch that replaced randomly selected tankers with other rewards.
mc_original_bunker_random:
    push edx
    mov edx, eax
    call mc_original_active
    test eax, eax
    mov eax, edx
    pop edx
    jz .Obunker_random_original
    xor eax, eax
    jmp game_40763b
.Obunker_random_original:
    mov eax, [0x47c688]
    jmp game_40763b

# Choose bunker tankers using the actual capturer's faction, not the current human player's ID.
mc_original_bunker_tanker:
    pushad
    call mc_original_active
    test eax, eax
    jz .Otanker_original
    cmp edi, 1
    jb .Otanker_original
    cmp edi, 6
    ja .Otanker_original
    mov eax, edi
    xor edx, edx
    call mc_ai_faction
    test eax, eax
    jz .Otanker_survivor
    cmp eax, 1
    je .Otanker_evolved
    cmp edi, [0x46e8d0]
    jne .Otanker_original
    call game_446fd0
    test eax, eax
    jz .Otanker_survivor
.Otanker_evolved:
    popad
    jmp game_4076f8
.Otanker_survivor:
    popad
    jmp game_4076ab
.Otanker_original:
    popad
    mov eax, [0x468b10]
    jmp game_40769f

mc_original_features: .long 0
mc_original_airstrike_table: .long 0
mc_original_airstrike_tag: .asciz "K1AS"
