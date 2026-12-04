.intel_syntax noprefix
.text

.macro ai_enter bytes=0
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi
    sub esp, \bytes
.endm
.macro ai_leave bytes=0
    add esp, \bytes
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret
.endm

# Public functions accept entity IDs instead of pointers and check current AI ownership on every call.
mc_ai_api_version:
    mov eax, 0x00010000
    ret
mc_ai_now:
    mov eax, [mc_ai_private_clock]
    ret
mc_ai_private_module:
    mov ecx, [esp+4]
    xor eax, eax
    cmp ecx, [mc_module_count]
    jae .Amod_end
    cmp ecx, 32
    jae .Amod_end
    bt [mc_ai_private_modules], ecx
    setc al
.Amod_end:
    ret
mc_ai_private_controller:
    call mc_is_active
    test eax, eax
    jz .Actl_end
    mov ecx, [esp+4]
    xor eax, eax
    cmp ecx, 1
    jb .Actl_end
    cmp ecx, 6
    ja .Actl_end
    cmp ecx, [0x46e8d0]
    je .Actl_end
    cmp dword ptr [0x46e8d8+ecx*4], 1
    jne .Actl_end
    cmp dword ptr [0x464d84], 0
    je .Actl_end
    mov eax, [0x4778a0+ecx*4]
    test eax, eax
    jz .Actl_end
    cmp [eax+0x2a0], ecx
    je .Actl_end
    xor eax, eax
.Actl_end:
    ret

# Measure expiry in shared ticks, excluding paused and inactive time.
mc_ai_private_ttl:
    mov eax, [esp+4]
    dec eax
    cmp eax, 3599
    setbe al
    movzx eax, al
    ret
mc_ai_private_lease:
    ai_enter
    mov ebx, [ebp+12]
    cmp ebx, 2
    ja .Alease_none
    push dword ptr [ebp+8]
    call mc_ai_private_controller
    add esp, 4
    test eax, eax
    jz .Alease_none
    mov edx, [ebp+8]
    lea edx, [edx+edx*2]
    add edx, ebx
    shl edx, 4
    lea esi, [mc_ai_private_leases+edx]
    cmp dword ptr [esi], 0
    je .Alease_return
    cmp [esi+12], eax
    jne .Alease_clear
    mov ecx, [mc_ai_private_clock]
    sub ecx, [esi+4]
    js .Alease_return
.Alease_clear:
    mov dword ptr [esi], 0
.Alease_return:
    mov eax, esi
    ai_leave
.Alease_none:
    xor eax, eax
    ai_leave

mc_ai_private_find:
    mov edx, [esp+4]
    mov ecx, [esp+8]
    test ecx, ecx
    jz .Afind_none
    mov eax, [0x47d958]
    push ebx
    mov ebx, 599
.Afind_next:
    test eax, eax
    jz .Afind_done_none
    cmp eax, 0x47d958
    je .Afind_done_none
    cmp [eax+0x130], ecx
    jne .Afind_advance
    cmp [eax+0x14], edx
    jne .Afind_done_none
    cmp dword ptr [eax+0x8c], 0
    jne .Afind_done_none
    cmp dword ptr [eax+0x90], 0
    jle .Afind_done_none
    pop ebx
    ret
.Afind_advance:
    mov eax, [eax]
    dec ebx
    jnz .Afind_next
.Afind_done_none:
    pop ebx
.Afind_none:
    xor eax, eax
    ret

# Return only that AI's living entities; do not expose enemy vision data.
mc_ai_private_entity_copy:
    ai_enter
    mov esi, [ebp+8]
    mov edi, [ebp+12]
    mov dword ptr [edi], 48
    mov dword ptr [edi+4], 1
    mov eax, [esi+0x130]
    mov [edi+8], eax
    mov eax, [esi+0x10]
    mov [edi+12], eax
    mov eax, [esi+0x14]
    mov [edi+16], eax
    mov eax, [esi+0x90]
    mov [edi+20], eax
    mov eax, [esi+0x18]
    test eax, eax
    jz .Acopy_no_stats
    mov eax, [eax+16]
.Acopy_no_stats:
    mov [edi+24], eax
    xor ecx, ecx
    xor edx, edx
    mov eax, [esi+0x5c]
    test eax, eax
    jz .Acopy_position
    mov ecx, [eax+0x10]
    mov edx, [eax+0x14]
.Acopy_position:
    mov [edi+28], ecx
    mov [edi+32], edx
    xor eax, eax
    xor ecx, ecx
    cmp dword ptr [esi+0x10], 46
    jb .Acopy_stage
    cmp dword ptr [esi+0x10], 66
    ja .Acopy_stage
    mov ecx, 1
    mov eax, [esi+0x20]
    test eax, eax
    jz .Acopy_stage
    mov eax, [eax+4]
.Acopy_stage:
    mov [edi+36], eax
    mov [edi+40], ecx
    mov eax, [mc_ai_private_clock]
    mov [edi+44], eax
    ai_leave

mc_ai_entity:
    ai_enter
    cmp dword ptr [ebp+20], 48
    jb .Aentity_invalid
    cmp dword ptr [ebp+16], 0
    je .Aentity_invalid
    push dword ptr [ebp+8]
    call mc_ai_private_controller
    add esp, 4
    test eax, eax
    jz .Aentity_unavailable
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_ai_private_find
    add esp, 8
    test eax, eax
    jz .Aentity_stale
    push dword ptr [ebp+16]
    push eax
    call mc_ai_private_entity_copy
    add esp, 8
    mov eax, 1
    ai_leave
.Aentity_invalid:
    mov eax, -1
    ai_leave
.Aentity_unavailable:
    mov eax, -2
    ai_leave
.Aentity_stale:
    mov eax, -6
    ai_leave

mc_ai_entities:
    ai_enter 4
    mov eax, [ebp+16]
    dec eax
    cmp eax, 598
    ja .Aentities_invalid
    cmp dword ptr [ebp+12], 0
    je .Aentities_invalid
    push dword ptr [ebp+8]
    call mc_ai_private_controller
    add esp, 4
    test eax, eax
    jz .Aentities_unavailable
    xor ebx, ebx
    mov esi, [0x47d958]
    mov edi, 599
.Aentities_next:
    test esi, esi
    jz .Aentities_done
    cmp esi, 0x47d958
    je .Aentities_done
    mov eax, [ebp+8]
    cmp [esi+0x14], eax
    jne .Aentities_skip
    cmp dword ptr [esi+0x90], 0
    jle .Aentities_skip
    cmp dword ptr [esi+0x8c], 0
    jne .Aentities_skip
    cmp dword ptr [esi+0x130], 0
    je .Aentities_skip
    imul eax, ebx, 48
    add eax, [ebp+12]
    push eax
    push esi
    call mc_ai_private_entity_copy
    add esp, 8
    inc ebx
    cmp ebx, [ebp+16]
    jae .Aentities_done
.Aentities_skip:
    mov esi, [esi]
    dec edi
    jnz .Aentities_next
.Aentities_done:
    mov eax, ebx
    ai_leave 4
.Aentities_invalid:
    mov eax, -1
    ai_leave 4
.Aentities_unavailable:
    mov eax, -2
    ai_leave 4

# Read the original AI account and unpaid orders without changing payments or lists.
mc_ai_snapshot:
    ai_enter 48
    cmp dword ptr [ebp+16], 48
    jb .Asnap_invalid
    cmp dword ptr [ebp+12], 0
    je .Asnap_invalid
    push dword ptr [ebp+8]
    call mc_ai_private_controller
    add esp, 4
    test eax, eax
    jz .Asnap_unavailable
    mov ebx, eax
    lea edi, [ebp-60]
    xor eax, eax
    mov ecx, 12
    rep stosd
    lea edi, [ebp-60]
    mov dword ptr [edi], 48
    mov dword ptr [edi+4], 1
    mov eax, [ebp+8]
    mov [edi+8], eax
    mov eax, [mc_ai_private_clock]
    mov [edi+16], eax
    mov eax, [ebx+0x2a8]
    test eax, eax
    jz .Asnap_unavailable
    mov [edi+44], eax
    mov eax, [eax]
    mov [edi+20], eax
    mov esi, [0x47a460]
    mov ebx, 128
.Asnap_group:
    test esi, esi
    jz .Asnap_units
    cmp esi, 0x47a460
    je .Asnap_units
    push ebx
    push esi
    lea ebx, [esi+8]
    mov esi, [ebx]
    mov ecx, 4096
.Asnap_payment:
    test esi, esi
    jz .Asnap_payment_done
    cmp esi, ebx
    je .Asnap_payment_done
    mov eax, [edi+44]
    cmp [esi+0x18], eax
    jne .Asnap_payment_next
    mov eax, [esi+0x14]
    test eax, eax
    jz .Asnap_bad_payment
    mov eax, [eax]
    test eax, eax
    js .Asnap_bad_payment
    add [edi+24], eax
    jo .Asnap_bad_payment
    mov eax, [esi+0x10]
    test eax, eax
    js .Asnap_bad_payment
    add [edi+28], eax
    jo .Asnap_bad_payment
    inc dword ptr [edi+32]
.Asnap_payment_next:
    mov esi, [esi]
    dec ecx
    jnz .Asnap_payment
.Asnap_bad_payment:
    pop esi
    pop ebx
    jmp .Asnap_unavailable
.Asnap_payment_done:
    pop esi
    pop ebx
.Asnap_group_next:
    mov esi, [esi]
    dec ebx
    jnz .Asnap_group
    jmp .Asnap_unavailable
.Asnap_units:
    mov esi, [0x47d958]
    mov ecx, 599
.Asnap_unit:
    test esi, esi
    jz .Asnap_copy
    cmp esi, 0x47d958
    je .Asnap_copy
    mov eax, [ebp+8]
    cmp [esi+0x14], eax
    jne .Asnap_unit_next
    cmp dword ptr [esi+0x90], 0
    jle .Asnap_unit_next
    cmp dword ptr [esi+0x8c], 0
    jne .Asnap_unit_next
    cmp dword ptr [esi+0x10], 46
    jb .Asnap_mobile
    cmp dword ptr [esi+0x10], 66
    ja .Asnap_mobile
    inc dword ptr [edi+40]
    jmp .Asnap_unit_next
.Asnap_mobile:
    inc dword ptr [edi+36]
.Asnap_unit_next:
    mov esi, [esi]
    dec ecx
    jnz .Asnap_unit
.Asnap_copy:
    mov dword ptr [edi+44], 0
    mov esi, edi
    mov edi, [ebp+12]
    mov ecx, 12
    rep movsd
    mov eax, 1
    ai_leave 48
.Asnap_invalid:
    mov eax, -1
    ai_leave 48
.Asnap_unavailable:
    mov eax, -2
    ai_leave 48

# Each production, research or unit-command service has one active provider lease.
mc_ai_claim:
    ai_enter
    push dword ptr [ebp+8]
    call mc_ai_private_module
    add esp, 4
    test eax, eax
    jz .Aclaim_invalid
    push dword ptr [ebp+20]
    call mc_ai_private_ttl
    add esp, 4
    test eax, eax
    jz .Aclaim_invalid
    cmp dword ptr [ebp+16], 2
    ja .Aclaim_invalid
    push dword ptr [ebp+16]
    push dword ptr [ebp+12]
    call mc_ai_private_lease
    add esp, 8
    test eax, eax
    jz .Aclaim_unavailable
    mov edx, [ebp+8]
    inc edx
    cmp dword ptr [eax], 0
    je .Aclaim_new
    cmp [eax], edx
    jne .Aclaim_busy
    jmp .Aclaim_refresh
.Aclaim_new:
    mov [eax], edx
    inc dword ptr [mc_ai_private_generation]
    mov ecx, [mc_ai_private_generation]
    mov [eax+8], ecx
.Aclaim_refresh:
    mov esi, eax
    mov ecx, [mc_ai_private_clock]
    add ecx, [ebp+20]
    mov [esi+4], ecx
    push dword ptr [ebp+12]
    call mc_ai_private_controller
    add esp, 4
    mov [esi+12], eax
    mov eax, 1
    ai_leave
.Aclaim_invalid:
    mov eax, -1
    ai_leave
.Aclaim_unavailable:
    mov eax, -2
    ai_leave
.Aclaim_busy:
    mov eax, -3
    ai_leave
mc_ai_holder:
    ai_enter
    cmp dword ptr [ebp+12], 2
    ja .Aholder_invalid
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_ai_private_lease
    add esp, 8
    test eax, eax
    jz .Aholder_unavailable
    mov eax, [eax]
    dec eax
    ai_leave
.Aholder_unavailable:
    mov eax, -2
    ai_leave
.Aholder_invalid:
    mov eax, -1
    ai_leave
mc_ai_release:
    ai_enter
    cmp dword ptr [ebp+16], 2
    ja .Arelease_invalid
    push dword ptr [ebp+8]
    call mc_ai_private_module
    add esp, 4
    test eax, eax
    jz .Arelease_invalid
    push dword ptr [ebp+16]
    push dword ptr [ebp+12]
    call mc_ai_private_lease
    add esp, 8
    test eax, eax
    jz .Arelease_unavailable
    mov edx, [ebp+8]
    inc edx
    cmp [eax], edx
    jne .Arelease_denied
    mov dword ptr [eax], 0
    mov eax, 1
    ai_leave
.Arelease_invalid:
    mov eax, -1
    ai_leave
.Arelease_unavailable:
    mov eax, -2
    ai_leave
.Arelease_denied:
    mov eax, -7
    ai_leave

# Check entity IDs and current owners to invalidate old command leases after capture.
mc_ai_private_entity_lease:
    ai_enter
    push dword ptr [ebp+8]
    call mc_ai_private_controller
    add esp, 4
    test eax, eax
    jz .Aelease_none
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_ai_private_find
    add esp, 8
    test eax, eax
    jz .Aelease_none
    lea esi, mc_ai_private_entity_leases
    mov ebx, 599
.Aelease_next:
    mov eax, [ebp+12]
    cmp [esi], eax
    jne .Aelease_advance
    mov eax, [ebp+8]
    cmp [esi+8], eax
    jne .Aelease_clear
    mov eax, [mc_ai_private_clock]
    sub eax, [esi+12]
    js .Aelease_found
.Aelease_clear:
    mov dword ptr [esi], 0
    jmp .Aelease_none
.Aelease_found:
    mov eax, esi
    ai_leave
.Aelease_advance:
    add esi, 20
    dec ebx
    jnz .Aelease_next
.Aelease_none:
    xor eax, eax
    ai_leave
mc_ai_claim_entity:
    ai_enter
    push dword ptr [ebp+8]
    call mc_ai_private_module
    add esp, 4
    test eax, eax
    jz .Aeclaim_invalid
    push dword ptr [ebp+20]
    call mc_ai_private_ttl
    add esp, 4
    test eax, eax
    jz .Aeclaim_invalid
    push dword ptr [ebp+12]
    call mc_ai_private_controller
    add esp, 4
    test eax, eax
    jz .Aeclaim_unavailable
    push dword ptr [ebp+16]
    push dword ptr [ebp+12]
    call mc_ai_private_find
    add esp, 8
    test eax, eax
    jz .Aeclaim_stale
    push dword ptr [ebp+16]
    push dword ptr [ebp+12]
    call mc_ai_private_entity_lease
    add esp, 8
    test eax, eax
    jz .Aeclaim_allocate
    mov esi, eax
    mov edx, [ebp+8]
    inc edx
    cmp [esi+4], edx
    jne .Aeclaim_busy
    jmp .Aeclaim_write
.Aeclaim_allocate:
    lea esi, mc_ai_private_entity_leases
    mov ebx, 599
.Aeclaim_scan:
    cmp dword ptr [esi], 0
    je .Aeclaim_new
    mov eax, [mc_ai_private_clock]
    sub eax, [esi+12]
    jns .Aeclaim_new
    push dword ptr [esi]
    push dword ptr [esi+8]
    call mc_ai_private_find
    add esp, 8
    test eax, eax
    jz .Aeclaim_new
    add esi, 20
    dec ebx
    jnz .Aeclaim_scan
    mov eax, -5
    ai_leave
.Aeclaim_new:
    inc dword ptr [mc_ai_private_generation]
    mov eax, [mc_ai_private_generation]
    mov [esi+16], eax
.Aeclaim_write:
    mov eax, [ebp+16]
    mov [esi], eax
    mov eax, [ebp+8]
    inc eax
    mov [esi+4], eax
    mov eax, [ebp+12]
    mov [esi+8], eax
    mov eax, [mc_ai_private_clock]
    add eax, [ebp+20]
    mov [esi+12], eax
    mov eax, 1
    ai_leave
.Aeclaim_invalid:
    mov eax, -1
    ai_leave
.Aeclaim_unavailable:
    mov eax, -2
    ai_leave
.Aeclaim_stale:
    mov eax, -6
    ai_leave
.Aeclaim_busy:
    mov eax, -3
    ai_leave
mc_ai_entity_holder:
    ai_enter
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_ai_private_entity_lease
    add esp, 8
    test eax, eax
    jz .Aeholder_none
    mov eax, [eax+4]
    dec eax
    ai_leave
.Aeholder_none:
    mov eax, -1
    ai_leave
mc_ai_release_entity:
    ai_enter
    push dword ptr [ebp+8]
    call mc_ai_private_module
    add esp, 4
    test eax, eax
    jz .Aerel_invalid
    push dword ptr [ebp+16]
    push dword ptr [ebp+12]
    call mc_ai_private_entity_lease
    add esp, 8
    test eax, eax
    jz .Aerel_stale
    mov edx, [ebp+8]
    inc edx
    cmp [eax+4], edx
    jne .Aerel_denied
    mov dword ptr [eax], 0
    mov eax, 1
    ai_leave
.Aerel_invalid:
    mov eax, -1
    ai_leave
.Aerel_stale:
    mov eax, -6
    ai_leave
.Aerel_denied:
    mov eax, -7
    ai_leave

# Keep requests in a fixed queue; fail without touching the game if no adapter is available.
mc_ai_private_enqueue:
    ai_enter 8
    push dword ptr [ebp+8]
    call mc_ai_private_module
    add esp, 4
    test eax, eax
    jz .Aenq_invalid
    push dword ptr [ebp+36]
    call mc_ai_private_ttl
    add esp, 4
    test eax, eax
    jz .Aenq_invalid
    mov eax, [ebp+16]
    dec eax
    push eax
    push dword ptr [ebp+12]
    call mc_ai_private_lease
    add esp, 8
    test eax, eax
    jz .Aenq_unavailable
    mov [ebp-16], eax
    mov edx, [eax]
    dec edx
    js .Aenq_no_adapter
    cmp dword ptr [mc_ai_private_adapters+edx*4], 0
    je .Aenq_no_adapter
    mov dword ptr [ebp-20], 0
    cmp dword ptr [ebp+16], 3
    jne .Aenq_start_scan
    push dword ptr [ebp+20]
    push dword ptr [ebp+12]
    call mc_ai_private_entity_lease
    add esp, 8
    test eax, eax
    jz .Aenq_denied
    mov edx, [ebp+8]
    inc edx
    cmp [eax+4], edx
    jne .Aenq_denied
    mov eax, [eax+16]
    mov [ebp-20], eax
.Aenq_start_scan:
    lea esi, mc_ai_private_requests
    xor edi, edi
    xor ebx, ebx
    mov ecx, 64
.Aenq_scan:
    cmp dword ptr [esi], 0
    je .Aenq_free
    mov eax, [ebp+8]
    cmp [esi+4], eax
    jne .Aenq_next
    inc ebx
    jmp .Aenq_next
.Aenq_free:
    test edi, edi
    jnz .Aenq_next
    mov edi, esi
.Aenq_next:
    add esi, 64
    dec ecx
    jnz .Aenq_scan
    test edi, edi
    jz .Aenq_full
    cmp ebx, 8
    jae .Aenq_full
.Aenq_token:
    inc dword ptr [mc_ai_private_token]
    and dword ptr [mc_ai_private_token], 0x7fffffff
    jz .Aenq_token
    mov eax, [mc_ai_private_token]
    lea esi, mc_ai_private_requests
    mov ecx, 64
.Aenq_collision:
    cmp [esi], eax
    je .Aenq_token
    add esi, 64
    dec ecx
    jnz .Aenq_collision
    mov [edi], eax
    mov eax, [ebp+8]
    mov [edi+4], eax
    mov esi, [ebp-16]
    mov eax, [esi]
    dec eax
    mov [edi+8], eax
    mov eax, [ebp+12]
    mov [edi+12], eax
    mov eax, [ebp+16]
    mov [edi+16], eax
    mov eax, [ebp+20]
    mov [edi+20], eax
    mov eax, [ebp+24]
    mov [edi+24], eax
    mov eax, [ebp+28]
    mov [edi+28], eax
    mov eax, [ebp+32]
    mov [edi+32], eax
    mov eax, [mc_ai_private_clock]
    mov [edi+44], eax
    add eax, [ebp+36]
    mov [edi+36], eax
    mov dword ptr [edi+40], 1
    mov eax, [esi+12]
    mov [edi+48], eax
    mov eax, [esi+8]
    mov [edi+52], eax
    mov eax, [ebp-20]
    mov [edi+56], eax
    mov eax, [edi]
    ai_leave 8
.Aenq_invalid:
    mov eax, -1
    ai_leave 8
.Aenq_unavailable:
    mov eax, -2
    ai_leave 8
.Aenq_no_adapter:
    mov eax, -4
    ai_leave 8
.Aenq_full:
    mov eax, -5
    ai_leave 8
.Aenq_denied:
    mov eax, -7
    ai_leave 8
mc_ai_request_production:
    ai_enter
    mov ebx, [ebp+16]
    cmp ebx, 66
    ja .Aprod_invalid
    cmp ebx, 46
    je .Aprod_invalid
    cmp ebx, 47
    je .Aprod_invalid
    lea esi, mc_survivor_products
    mov ecx, 2
.Aprod_row:
    movzx eax, byte ptr [esi]
    cmp eax, 255
    je .Aprod_table
    cmp eax, ebx
    je .Aprod_ok
    add esi, 4
    jmp .Aprod_row
.Aprod_table:
    dec ecx
    jz .Aprod_invalid
    lea esi, mc_evolved_products
    jmp .Aprod_row
.Aprod_ok:
    push dword ptr [ebp+20]
    push 0
    push 0
    push ebx
    push 0
    push 1
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_ai_private_enqueue
    add esp, 32
    ai_leave
.Aprod_invalid:
    mov eax, -1
    ai_leave
mc_ai_request_research:
    ai_enter
    mov eax, [ebp+20]
    sub eax, 2
    cmp eax, 3
    ja .Aresearch_invalid
    push dword ptr [ebp+12]
    call mc_ai_private_controller
    add esp, 4
    test eax, eax
    jz .Aresearch_unavailable
    push dword ptr [ebp+16]
    push dword ptr [ebp+12]
    call mc_ai_private_find
    add esp, 8
    test eax, eax
    jz .Aresearch_stale
    cmp dword ptr [eax+0x10], 46
    jb .Aresearch_invalid
    cmp dword ptr [eax+0x10], 66
    ja .Aresearch_invalid
    cmp dword ptr [eax+0x20], 0
    je .Aresearch_invalid
    push dword ptr [ebp+24]
    push 0
    push 0
    push dword ptr [ebp+20]
    push dword ptr [ebp+16]
    push 2
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_ai_private_enqueue
    add esp, 32
    ai_leave
.Aresearch_invalid:
    mov eax, -1
    ai_leave
.Aresearch_stale:
    mov eax, -6
    ai_leave
.Aresearch_unavailable:
    mov eax, -2
    ai_leave
mc_ai_request_command:
    ai_enter
    mov eax, [ebp+20]
    dec eax
    cmp eax, 2
    ja .Acommand_invalid
    cmp dword ptr [ebp+20], 1
    je .Acommand_owner
    cmp dword ptr [ebp+28], 0
    jne .Acommand_invalid
    cmp dword ptr [ebp+20], 2
    jne .Acommand_hold
    cmp dword ptr [ebp+24], 0
    je .Acommand_invalid
    jmp .Acommand_owner
.Acommand_hold:
    cmp dword ptr [ebp+24], 0
    jne .Acommand_invalid
.Acommand_owner:
    push dword ptr [ebp+16]
    push dword ptr [ebp+12]
    call mc_ai_entity_holder
    add esp, 8
    cmp eax, [ebp+8]
    jne .Acommand_denied
    push dword ptr [ebp+32]
    push dword ptr [ebp+28]
    push dword ptr [ebp+24]
    push dword ptr [ebp+20]
    push dword ptr [ebp+16]
    push 3
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_ai_private_enqueue
    add esp, 32
    ai_leave
.Acommand_invalid:
    mov eax, -1
    ai_leave
.Acommand_denied:
    mov eax, -7
    ai_leave

mc_ai_private_request:
    push dword ptr [esp+4]
    call mc_ai_private_module
    add esp, 4
    test eax, eax
    jz .Areq_none
    mov ecx, [esp+8]
    test ecx, ecx
    jz .Areq_none
    lea eax, mc_ai_private_requests
    mov edx, 64
.Areq_find:
    cmp [eax], ecx
    je .Areq_found
    add eax, 64
    dec edx
    jnz .Areq_find
.Areq_none:
    xor eax, eax
    ret
.Areq_found:
    mov edx, [esp+4]
    cmp [eax+4], edx
    je .Areq_end
    cmp [eax+8], edx
    jne .Areq_none
.Areq_end:
    ret

# Pass copies to adapters so argument changes cannot modify the queue or control rights.
mc_ai_private_request_copy:
    ai_enter
    mov esi, [ebp+8]
    mov edi, [ebp+12]
    mov dword ptr [edi], 64
    mov dword ptr [edi+4], 1
    mov eax, [esi]
    mov [edi+8], eax
    mov eax, [esi+40]
    mov [edi+12], eax
    mov eax, [esi+4]
    mov [edi+16], eax
    mov eax, [esi+8]
    mov [edi+20], eax
    mov eax, [esi+12]
    mov [edi+24], eax
    mov eax, [esi+16]
    mov [edi+28], eax
    mov eax, [esi+20]
    mov [edi+32], eax
    mov eax, [esi+24]
    mov [edi+36], eax
    mov eax, [esi+28]
    mov [edi+40], eax
    mov eax, [esi+32]
    mov [edi+44], eax
    mov eax, [esi+44]
    mov [edi+48], eax
    mov eax, [esi+36]
    mov [edi+52], eax
    mov eax, [mc_ai_private_clock]
    mov [edi+56], eax
    mov dword ptr [edi+60], 0
    ai_leave
mc_ai_request_info:
    ai_enter
    cmp dword ptr [ebp+20], 64
    jb .Ainfo_invalid
    cmp dword ptr [ebp+16], 0
    je .Ainfo_invalid
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_ai_private_request
    add esp, 8
    test eax, eax
    jz .Ainfo_stale
    push dword ptr [ebp+16]
    push eax
    call mc_ai_private_request_copy
    add esp, 8
    mov eax, 1
    ai_leave
.Ainfo_invalid:
    mov eax, -1
    ai_leave
.Ainfo_stale:
    mov eax, -6
    ai_leave
mc_ai_cancel:
    ai_enter
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_ai_private_request
    add esp, 8
    test eax, eax
    jz .Acancel_stale
    mov edx, [ebp+8]
    cmp [eax+4], edx
    jne .Acancel_denied
    cmp dword ptr [eax+40], 1
    jne .Acancel_stale
    mov dword ptr [eax+40], 5
    mov eax, 1
    ai_leave
.Acancel_stale:
    mov eax, -6
    ai_leave
.Acancel_denied:
    mov eax, -7
    ai_leave
mc_ai_forget:
    ai_enter
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_ai_private_request
    add esp, 8
    test eax, eax
    jz .Aforget_stale
    mov edx, [ebp+8]
    cmp [eax+4], edx
    jne .Aforget_denied
    cmp dword ptr [eax+40], 1
    je .Aforget_busy
    mov dword ptr [eax], 0
    mov eax, 1
    ai_leave
.Aforget_stale:
    mov eax, -6
    ai_leave
.Aforget_denied:
    mov eax, -7
    ai_leave
.Aforget_busy:
    mov eax, -3
    ai_leave

# Do not execute requests whose lease expired, facility changed owner or mission restarted.
mc_ai_private_request_valid:
    ai_enter
    mov esi, [ebp+8]
    mov eax, [mc_ai_private_clock]
    sub eax, [esi+36]
    jns .Avalid_expired
    mov eax, [esi+16]
    dec eax
    push eax
    push dword ptr [esi+12]
    call mc_ai_private_lease
    add esp, 8
    test eax, eax
    jz .Avalid_stale
    mov edx, [esi+8]
    inc edx
    cmp [eax], edx
    jne .Avalid_stale
    mov edx, [esi+52]
    cmp [eax+8], edx
    jne .Avalid_stale
    mov edx, [esi+48]
    cmp [eax+12], edx
    jne .Avalid_stale
    cmp dword ptr [esi+20], 0
    je .Avalid_ok
    push dword ptr [esi+20]
    push dword ptr [esi+12]
    call mc_ai_private_find
    add esp, 8
    test eax, eax
    jz .Avalid_stale
    cmp dword ptr [esi+16], 3
    jne .Avalid_ok
    push dword ptr [esi+20]
    push dword ptr [esi+12]
    call mc_ai_private_entity_lease
    add esp, 8
    test eax, eax
    jz .Avalid_stale
    mov edx, [esi+4]
    inc edx
    cmp [eax+4], edx
    jne .Avalid_stale
    mov edx, [esi+56]
    cmp [eax+16], edx
    jne .Avalid_stale
.Avalid_ok:
    mov eax, 1
    ai_leave
.Avalid_expired:
    mov dword ptr [esi+40], 4
    xor eax, eax
    ai_leave
.Avalid_stale:
    mov dword ptr [esi+40], 6
    xor eax, eax
    ai_leave
mc_ai_private_step:
    ai_enter 80
    cmp dword ptr [mc_ai_private_modules], 0
    je .Astep_done
    cmp dword ptr [mc_ai_private_dispatching], 0
    jne .Astep_done
    inc dword ptr [mc_ai_private_clock]
    mov dword ptr [mc_ai_private_dispatching], 1
    mov ebx, 64
    mov dword ptr [ebp-16], 8
.Astep_next:
    mov eax, [mc_ai_private_cursor]
    inc dword ptr [mc_ai_private_cursor]
    and dword ptr [mc_ai_private_cursor], 63
    shl eax, 6
    lea esi, [mc_ai_private_requests+eax]
    cmp dword ptr [esi], 0
    je .Astep_advance
    cmp dword ptr [esi+40], 1
    jne .Astep_advance
    push esi
    call mc_ai_private_request_valid
    add esp, 4
    test eax, eax
    jz .Astep_advance
    mov eax, [mc_ai_private_clock]
    cmp eax, [esi+44]
    je .Astep_advance
    mov eax, [esi]
    mov [ebp-20], eax
    lea edi, [ebp-84]
    push edi
    push esi
    call mc_ai_private_request_copy
    add esp, 8
    mov eax, [esi+8]
    mov edx, [mc_ai_private_adapters+eax*4]
    test edx, edx
    jz .Astep_rejected
    push edi
    push eax
    call edx
    add esp, 8
    mov [ebp-88], eax
    mov eax, [ebp-20]
    cmp [esi], eax
    jne .Astep_dispatched
    cmp dword ptr [esi+40], 1
    jne .Astep_dispatched
    push esi
    call mc_ai_private_request_valid
    add esp, 4
    test eax, eax
    jz .Astep_dispatched
    mov eax, [ebp-88]
    test eax, eax
    jz .Astep_dispatched
    cmp eax, 1
    jne .Astep_rejected
    mov dword ptr [esi+40], 2
    jmp .Astep_dispatched
.Astep_rejected:
    mov dword ptr [esi+40], 3
.Astep_dispatched:
    dec dword ptr [ebp-16]
    jz .Astep_finish
.Astep_advance:
    dec ebx
    jnz .Astep_next
.Astep_finish:
    mov dword ptr [mc_ai_private_dispatching], 0
.Astep_done:
    ai_leave 80

# Run the common tier check before callbacks. Callbacks may only reject eligible candidates.
mc_ai_private_order_gate:
    ai_enter 32
    push dword ptr [ebp+16]
    push dword ptr [ebp+12]
    push dword ptr [ebp+8]
    call mc_editor_tier_order_allowed
    add esp, 12
    test eax, eax
    jz .Agate_no
    cmp dword ptr [mc_ai_private_modules], 0
    je .Agate_yes
    cmp dword ptr [mc_ai_private_deciding], 0
    jne .Agate_no
    push 0
    push dword ptr [ebp+8]
    call mc_ai_private_lease
    add esp, 8
    test eax, eax
    jz .Agate_yes
    mov ebx, [eax]
    dec ebx
    js .Agate_yes
    mov edx, [mc_ai_private_decisions+ebx*4]
    test edx, edx
    jz .Agate_yes
    lea edi, [ebp-44]
    mov dword ptr [edi], 32
    mov dword ptr [edi+4], 1
    mov eax, [ebp+8]
    mov [edi+8], eax
    mov eax, [ebp+20]
    mov [edi+12], eax
    mov eax, [ebp+12]
    mov [edi+16], eax
    xor ecx, ecx
    mov eax, [ebp+16]
    test eax, eax
    jz .Agate_producer
    mov ecx, [eax+0x130]
.Agate_producer:
    mov [edi+20], ecx
    mov eax, [mc_ai_private_clock]
    mov [edi+24], eax
    mov dword ptr [edi+28], 0
    mov dword ptr [mc_ai_private_deciding], 1
    push edi
    push ebx
    call edx
    add esp, 8
    mov dword ptr [mc_ai_private_deciding], 0
    test eax, eax
    jnz .Agate_no
.Agate_yes:
    mov eax, 1
    ai_leave 32
.Agate_no:
    xor eax, eax
    ai_leave 32

# Do not save leases or requests; clear them on new missions and loads.
mc_ai_private_reset:
    pushad
    lea edi, mc_ai_private_ephemeral
    xor eax, eax
    lea ecx, mc_ai_private_end
    sub ecx, edi
    shr ecx, 2
    rep stosd
    popad
    ret
.balign 4
mc_ai_private_modules: .long 0
mc_ai_private_decisions: .zero 128
mc_ai_private_adapters: .zero 128
mc_ai_private_token: .long 0
mc_ai_private_ephemeral:
mc_ai_private_clock: .long 0
mc_ai_private_generation: .long 0
mc_ai_private_dispatching: .long 0
mc_ai_private_deciding: .long 0
mc_ai_private_cursor: .long 0
mc_ai_private_leases: .zero 336
mc_ai_private_entity_leases: .zero 11980
mc_ai_private_requests: .zero 4096
mc_ai_private_end:
