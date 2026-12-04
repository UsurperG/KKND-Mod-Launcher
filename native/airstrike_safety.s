.intel_syntax noprefix
.code32
.text

# If bomb sprite allocation fails, restore the original active count and retry the drop after a short delay.
mc_original_airstrike_bomb_created:
    test eax, eax
    jz .Oairstrike_bomb_retry
    mov edx, [edi+8]
    mov ebx, eax
    jmp game_401715
.Oairstrike_bomb_retry:
    dec dword ptr [game_47bff8]
    mov dword ptr [esi+0x12c], 15
    jmp game_4017c7
