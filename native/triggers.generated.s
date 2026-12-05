# Generated map trigger code; source: triggers.c.
	.text
	.intel_syntax noprefix
	.globl	mc_map_hud_snapshot             # -- Begin function mc_map_hud_snapshot
	.p2align	4, 0x90
	.type	mc_map_hud_snapshot,@function
mc_map_hud_snapshot:                    # @mc_map_hud_snapshot
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 60
	mov	edi, dword ptr [ebp + 8]
	xor	esi, esi
	test	edi, edi
	je	.Lmt_BB0_69
# %bb.1:                                # %entry
	cmp	dword ptr [ebp + 12], 148
	jne	.Lmt_BB0_69
# %bb.2:                                # %lor.lhs.false1
	call	mt_host_active
	test	eax, eax
	je	.Lmt_BB0_69
# %bb.3:                                # %lor.lhs.false3
	call	mt_host_offline
	test	eax, eax
	je	.Lmt_BB0_69
# %bb.4:                                # %if.end
	call	mh_load
	test	eax, eax
	js	.Lmt_BB0_5
# %bb.6:                                # %if.end9
	je	.Lmt_BB0_69
# %bb.7:                                # %lor.lhs.false11
	mov	eax, dword ptr [mh_flags]
	test	al, 3
	je	.Lmt_BB0_69
# %bb.8:                                # %for.body.preheader
	mov	ecx, dword ptr [mh_rows+56]
	add	ecx, dword ptr [mh_rows+24]
	add	ecx, dword ptr [mh_rows+88]
	add	ecx, dword ptr [mh_rows+120]
	add	ecx, dword ptr [mh_rows+152]
	add	ecx, dword ptr [mh_rows+184]
	jne	.Lmt_BB0_10
# %bb.9:
	and	eax, -3
.Lmt_BB0_10:                               # %for.body.preheader
	mov	dword ptr [edi], eax
	test	al, 3
	je	.Lmt_BB0_69
# %bb.11:                               # %if.end24
	cmp	byte ptr [mt_initialized], 1
	jne	.Lmt_BB0_51
# %bb.12:                               # %if.end24
	test	byte ptr [mt_valid], 1
	je	.Lmt_BB0_51
# %bb.13:                               # %if.end24
	test	byte ptr [mt_failed], 1
	jne	.Lmt_BB0_51
# %bb.14:                               # %land.lhs.true29
	mov	eax, dword ptr [mt_seen_toc]
	cmp	eax, dword ptr [mh_toc]
	jne	.Lmt_BB0_51
# %bb.15:                               # %land.end
	mov	eax, dword ptr [mt_version]
	mov	dword ptr [ebp - 40], eax       # 4-byte Spill
	cmp	eax, 2
	jne	.Lmt_BB0_49
# %bb.16:                               # %land.end
	test	byte ptr [mh_goals_ready], 1
	jne	.Lmt_BB0_49
# %bb.17:                               # %if.then35
	mov	byte ptr [mh_goals_ready], 1
	mov	eax, dword ptr [mt_state+16]
	mov	dword ptr [ebp - 36], eax       # 4-byte Spill
	mov	al, 1
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	mov	dword ptr [ebp - 28], 0         # 4-byte Folded Spill
	mov	eax, dword ptr [mh_version]
	mov	dword ptr [ebp - 56], eax       # 4-byte Spill
	jmp	.Lmt_BB0_18
.Lmt_BB0_48:                               # %for.cond.cleanup42
                                        #   in Loop: Header=BB0_18 Depth=1
	test	byte ptr [ebp - 20], 1          # 1-byte Folded Reload
	mov	dword ptr [ebp - 20], 0         # 4-byte Folded Spill
	je	.Lmt_BB0_49
.Lmt_BB0_18:                               # %for.cond40.preheader
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_20 Depth 2
                                        #       Child Loop BB0_25 Depth 3
                                        #         Child Loop BB0_30 Depth 4
	cmp	dword ptr [ebp - 36], 0         # 4-byte Folded Reload
	je	.Lmt_BB0_48
# %bb.19:                               # %for.body43.preheader
                                        #   in Loop: Header=BB0_18 Depth=1
	xor	edx, edx
	jmp	.Lmt_BB0_20
	.p2align	4, 0x90
.Lmt_BB0_47:                               # %cleanup155
                                        #   in Loop: Header=BB0_20 Depth=2
	inc	edx
	cmp	edx, dword ptr [ebp - 36]       # 4-byte Folded Reload
	je	.Lmt_BB0_48
.Lmt_BB0_20:                               # %for.body43
                                        #   Parent Loop BB0_18 Depth=1
                                        # =>  This Loop Header: Depth=2
                                        #       Child Loop BB0_25 Depth 3
                                        #         Child Loop BB0_30 Depth 4
	mov	esi, dword ptr [4*edx + mt_rules]
	test	byte ptr [esi + 4], 1
	je	.Lmt_BB0_47
# %bb.21:                               # %lor.lhs.false48
                                        #   in Loop: Header=BB0_20 Depth=2
	mov	eax, dword ptr [esi + 16]
	test	eax, eax
	je	.Lmt_BB0_47
# %bb.22:                               # %if.end52
                                        #   in Loop: Header=BB0_20 Depth=2
	mov	edi, dword ptr [esi + 12]
	add	eax, edi
	shl	eax, 5
	mov	eax, dword ptr [esi + eax]
	cmp	eax, 3
	sete	cl
	or	cl, byte ptr [ebp - 20]         # 1-byte Folded Reload
	cmp	eax, 4
	sete	al
	or	al, cl
	test	al, 1
	je	.Lmt_BB0_47
# %bb.23:                               # %if.end52
                                        #   in Loop: Header=BB0_20 Depth=2
	test	edi, edi
	je	.Lmt_BB0_47
# %bb.24:                               # %for.body69.lr.ph
                                        #   in Loop: Header=BB0_20 Depth=2
	xor	eax, eax
	mov	dword ptr [ebp - 48], edx       # 4-byte Spill
	mov	dword ptr [ebp - 16], esi       # 4-byte Spill
	mov	dword ptr [ebp - 44], edi       # 4-byte Spill
	jmp	.Lmt_BB0_25
	.p2align	4, 0x90
.Lmt_BB0_46:                               # %cleanup147
                                        #   in Loop: Header=BB0_25 Depth=3
	mov	eax, dword ptr [ebp - 52]       # 4-byte Reload
	inc	eax
	cmp	eax, dword ptr [ebp - 44]       # 4-byte Folded Reload
	mov	edx, dword ptr [ebp - 48]       # 4-byte Reload
	mov	esi, dword ptr [ebp - 16]       # 4-byte Reload
	je	.Lmt_BB0_47
.Lmt_BB0_25:                               # %for.body69
                                        #   Parent Loop BB0_18 Depth=1
                                        #     Parent Loop BB0_20 Depth=2
                                        # =>    This Loop Header: Depth=3
                                        #         Child Loop BB0_30 Depth 4
	lea	ecx, [8*eax]
	test	byte ptr [ebp - 20], 1          # 1-byte Folded Reload
	mov	dword ptr [ebp - 52], eax       # 4-byte Spill
	je	.Lmt_BB0_26
# %bb.28:                               # %cond.false85
                                        #   in Loop: Header=BB0_25 Depth=3
	mov	edx, dword ptr [esi + 4*ecx + 32]
	mov	eax, edx
	and	eax, -2
	cmp	eax, 108
	jne	.Lmt_BB0_46
	jmp	.Lmt_BB0_29
	.p2align	4, 0x90
.Lmt_BB0_26:                               # %land.lhs.true73
                                        #   in Loop: Header=BB0_25 Depth=3
	test	dword ptr [esi + 4*ecx + 40], -3
	jne	.Lmt_BB0_46
# %bb.27:                               # %cond.true82
                                        #   in Loop: Header=BB0_25 Depth=3
	mov	edx, 102
	cmp	dword ptr [esi + 4*ecx + 32], 102
	jne	.Lmt_BB0_46
.Lmt_BB0_29:                               # %if.end92
                                        #   in Loop: Header=BB0_25 Depth=3
	mov	dword ptr [ebp - 24], ecx       # 4-byte Spill
	mov	edi, offset mh_rows+8
	xor	eax, eax
	mov	esi, 1
	mov	dword ptr [ebp - 60], edx       # 4-byte Spill
	mov	dword ptr [ebp - 32], edx       # 4-byte Spill
	jmp	.Lmt_BB0_30
.Lmt_BB0_42:                               #   in Loop: Header=BB0_30 Depth=4
	mov	dword ptr [ebp - 32], ecx       # 4-byte Spill
	.p2align	4, 0x90
.Lmt_BB0_45:                               # %cleanup.1
                                        #   in Loop: Header=BB0_30 Depth=4
	add	edi, 32
	add	eax, 2
	inc	esi
	cmp	eax, 12
	je	.Lmt_BB0_46
.Lmt_BB0_30:                               # %for.cond98.preheader
                                        #   Parent Loop BB0_18 Depth=1
                                        #     Parent Loop BB0_20 Depth=2
                                        #       Parent Loop BB0_25 Depth=3
                                        # =>      This Inner Loop Header: Depth=4
	mov	edx, 1
	mov	ecx, eax
	shl	edx, cl
	mov	ecx, dword ptr [ebp - 28]       # 4-byte Reload
	bt	ecx, eax
	jae	.Lmt_BB0_31
.Lmt_BB0_37:                               # %cleanup
                                        #   in Loop: Header=BB0_30 Depth=4
	mov	ecx, eax
	inc	cl
	mov	edx, 1
	shl	edx, cl
	movzx	ecx, cl
	mov	ebx, dword ptr [ebp - 28]       # 4-byte Reload
	bt	ebx, ecx
	jb	.Lmt_BB0_45
# %bb.38:                               # %lor.lhs.false106.1
                                        #   in Loop: Header=BB0_30 Depth=4
	test	byte ptr [ebp - 20], 1          # 1-byte Folded Reload
	je	.Lmt_BB0_39
# %bb.41:                               # %cond.false118.1
                                        #   in Loop: Header=BB0_30 Depth=4
	mov	ecx, dword ptr [ebp - 60]       # 4-byte Reload
	cmp	ecx, 109
	jne	.Lmt_BB0_42
# %bb.43:                               # %lor.lhs.false122.1
                                        #   in Loop: Header=BB0_30 Depth=4
	mov	dword ptr [ebp - 32], 109       # 4-byte Folded Spill
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	cmp	esi, dword ptr [ecx + 4*ebx + 36]
	jne	.Lmt_BB0_45
	jmp	.Lmt_BB0_44
	.p2align	4, 0x90
.Lmt_BB0_31:                               # %lor.lhs.false106
                                        #   in Loop: Header=BB0_30 Depth=4
	test	byte ptr [ebp - 20], 1          # 1-byte Folded Reload
	je	.Lmt_BB0_32
# %bb.34:                               # %cond.false118
                                        #   in Loop: Header=BB0_30 Depth=4
	cmp	dword ptr [ebp - 32], 108       # 4-byte Folded Reload
	jne	.Lmt_BB0_37
# %bb.35:                               # %lor.lhs.false122
                                        #   in Loop: Header=BB0_30 Depth=4
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	cmp	esi, dword ptr [ecx + 4*ebx + 36]
	jne	.Lmt_BB0_37
	jmp	.Lmt_BB0_36
.Lmt_BB0_32:                               # %cond.true108
                                        #   in Loop: Header=BB0_30 Depth=4
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ecx, dword ptr [ecx + 4*ebx + 36]
	cmp	ecx, dword ptr [edi - 4]
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	jne	.Lmt_BB0_33
.Lmt_BB0_36:                               # %if.end134
                                        #   in Loop: Header=BB0_30 Depth=4
	mov	ecx, dword ptr [ecx + 4*ebx + 44]
	mov	dword ptr [eax + eax + mh_targets], ecx
	or	byte ptr [eax + eax + mh_known], 1
	or	dword ptr [ebp - 28], edx       # 4-byte Folded Spill
	jmp	.Lmt_BB0_37
.Lmt_BB0_33:                               # %cleanup.thread
                                        #   in Loop: Header=BB0_30 Depth=4
	mov	ecx, eax
	inc	cl
	mov	edx, 1
	shl	edx, cl
	movzx	ecx, cl
	mov	ebx, dword ptr [ebp - 28]       # 4-byte Reload
	bt	ebx, ecx
	jb	.Lmt_BB0_45
	.p2align	4, 0x90
.Lmt_BB0_39:                               # %cond.true108.1
                                        #   in Loop: Header=BB0_30 Depth=4
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	mov	ecx, dword ptr [ecx + 4*ebx + 36]
	cmp	ecx, dword ptr [edi]
	jne	.Lmt_BB0_45
# %bb.40:                               # %cond.true108.1
                                        #   in Loop: Header=BB0_30 Depth=4
	cmp	dword ptr [ebp - 56], 1         # 4-byte Folded Reload
	je	.Lmt_BB0_45
.Lmt_BB0_44:                               # %if.end134.1
                                        #   in Loop: Header=BB0_30 Depth=4
	or	dword ptr [ebp - 28], edx       # 4-byte Folded Spill
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 24]       # 4-byte Reload
	mov	ecx, dword ptr [ecx + 4*edx + 44]
	mov	dword ptr [eax + eax + mh_maxima], ecx
	or	byte ptr [eax + eax + mh_known], 2
	jmp	.Lmt_BB0_45
.Lmt_BB0_5:
	mov	esi, -1
	jmp	.Lmt_BB0_69
.Lmt_BB0_51:                               # %if.end166.thread
	lea	eax, [edi + 4]
.Lmt_BB0_52:                               # %cond.end189.critedge
	mov	dword ptr [eax], 0
	xor	eax, eax
	xor	ecx, ecx
.Lmt_BB0_53:                               # %cond.end189
	mov	dword ptr [edi + 8], ecx
	mov	ecx, dword ptr [mh_maxima]
	mov	dword ptr [edi + 12], ecx
	mov	ecx, dword ptr [mh_rows+20]
	mov	dword ptr [edi + 16], ecx
	mov	ecx, dword ptr [mh_targets]
	mov	dword ptr [edi + 20], ecx
	xor	ecx, ecx
	cmp	dword ptr [mh_rows+24], 0
	setne	cl
	shl	ecx, 2
	or	ecx, dword ptr [mh_known]
	mov	dword ptr [edi + 24], ecx
	test	al, al
	je	.Lmt_BB0_54
# %bb.55:                               # %cond.true177.1
	mov	ecx, dword ptr [mh_rows+36]
	mov	ecx, dword ptr [4*ecx + mt_values+1044]
	mov	dword ptr [edi + 28], ecx
	mov	ecx, dword ptr [mh_rows+40]
	mov	ecx, dword ptr [4*ecx + mt_values+1044]
	jmp	.Lmt_BB0_56
.Lmt_BB0_54:                               # %cond.end189.critedge.1
	mov	dword ptr [edi + 28], 0
	xor	ecx, ecx
.Lmt_BB0_56:                               # %cond.end189.1
	mov	dword ptr [edi + 32], ecx
	mov	ecx, dword ptr [mh_maxima+4]
	mov	dword ptr [edi + 36], ecx
	mov	ecx, dword ptr [mh_rows+52]
	mov	dword ptr [edi + 40], ecx
	mov	ecx, dword ptr [mh_targets+4]
	mov	dword ptr [edi + 44], ecx
	xor	ecx, ecx
	cmp	dword ptr [mh_rows+56], 0
	setne	cl
	shl	ecx, 2
	or	ecx, dword ptr [mh_known+4]
	mov	dword ptr [edi + 48], ecx
	test	al, al
	je	.Lmt_BB0_57
# %bb.58:                               # %cond.true177.2
	mov	ecx, dword ptr [mh_rows+68]
	mov	ecx, dword ptr [4*ecx + mt_values+1044]
	mov	dword ptr [edi + 52], ecx
	mov	ecx, dword ptr [mh_rows+72]
	mov	ecx, dword ptr [4*ecx + mt_values+1044]
	jmp	.Lmt_BB0_59
.Lmt_BB0_57:                               # %cond.end189.critedge.2
	mov	dword ptr [edi + 52], 0
	xor	ecx, ecx
.Lmt_BB0_59:                               # %cond.end189.2
	mov	dword ptr [edi + 56], ecx
	mov	ecx, dword ptr [mh_maxima+8]
	mov	dword ptr [edi + 60], ecx
	mov	ecx, dword ptr [mh_rows+84]
	mov	dword ptr [edi + 64], ecx
	mov	ecx, dword ptr [mh_targets+8]
	mov	dword ptr [edi + 68], ecx
	xor	ecx, ecx
	cmp	dword ptr [mh_rows+88], 0
	setne	cl
	shl	ecx, 2
	or	ecx, dword ptr [mh_known+8]
	mov	dword ptr [edi + 72], ecx
	test	al, al
	je	.Lmt_BB0_60
# %bb.61:                               # %cond.true177.3
	mov	ecx, dword ptr [mh_rows+100]
	mov	ecx, dword ptr [4*ecx + mt_values+1044]
	mov	dword ptr [edi + 76], ecx
	mov	ecx, dword ptr [mh_rows+104]
	mov	ecx, dword ptr [4*ecx + mt_values+1044]
	jmp	.Lmt_BB0_62
.Lmt_BB0_60:                               # %cond.end189.critedge.3
	mov	dword ptr [edi + 76], 0
	xor	ecx, ecx
.Lmt_BB0_62:                               # %cond.end189.3
	mov	dword ptr [edi + 80], ecx
	mov	ecx, dword ptr [mh_maxima+12]
	mov	dword ptr [edi + 84], ecx
	mov	ecx, dword ptr [mh_rows+116]
	mov	dword ptr [edi + 88], ecx
	mov	ecx, dword ptr [mh_targets+12]
	mov	dword ptr [edi + 92], ecx
	xor	ecx, ecx
	cmp	dword ptr [mh_rows+120], 0
	setne	cl
	shl	ecx, 2
	or	ecx, dword ptr [mh_known+12]
	mov	dword ptr [edi + 96], ecx
	test	al, al
	je	.Lmt_BB0_63
# %bb.64:                               # %cond.true177.4
	mov	ecx, dword ptr [mh_rows+132]
	mov	ecx, dword ptr [4*ecx + mt_values+1044]
	mov	dword ptr [edi + 100], ecx
	mov	ecx, dword ptr [mh_rows+136]
	mov	ecx, dword ptr [4*ecx + mt_values+1044]
	jmp	.Lmt_BB0_65
.Lmt_BB0_63:                               # %cond.end189.critedge.4
	mov	dword ptr [edi + 100], 0
	xor	ecx, ecx
.Lmt_BB0_65:                               # %cond.end189.4
	mov	dword ptr [edi + 104], ecx
	mov	ecx, dword ptr [mh_maxima+16]
	mov	dword ptr [edi + 108], ecx
	mov	ecx, dword ptr [mh_rows+148]
	mov	dword ptr [edi + 112], ecx
	mov	ecx, dword ptr [mh_targets+16]
	mov	dword ptr [edi + 116], ecx
	xor	ecx, ecx
	cmp	dword ptr [mh_rows+152], 0
	setne	cl
	shl	ecx, 2
	or	ecx, dword ptr [mh_known+16]
	mov	dword ptr [edi + 120], ecx
	test	al, al
	je	.Lmt_BB0_66
# %bb.67:                               # %cond.true177.5
	mov	eax, dword ptr [mh_rows+164]
	mov	eax, dword ptr [4*eax + mt_values+1044]
	mov	dword ptr [edi + 124], eax
	mov	eax, dword ptr [mh_rows+168]
	mov	eax, dword ptr [4*eax + mt_values+1044]
	jmp	.Lmt_BB0_68
.Lmt_BB0_66:                               # %cond.end189.critedge.5
	mov	dword ptr [edi + 124], 0
	xor	eax, eax
.Lmt_BB0_68:                               # %cond.end189.5
	mov	dword ptr [edi + 128], eax
	mov	eax, dword ptr [mh_maxima+20]
	mov	dword ptr [edi + 132], eax
	mov	eax, dword ptr [mh_rows+180]
	mov	dword ptr [edi + 136], eax
	mov	eax, dword ptr [mh_targets+20]
	mov	dword ptr [edi + 140], eax
	xor	eax, eax
	cmp	dword ptr [mh_rows+184], 0
	setne	al
	shl	eax, 2
	or	eax, dword ptr [mh_known+20]
	mov	dword ptr [edi + 144], eax
	mov	esi, 1
.Lmt_BB0_69:                               # %return
	mov	eax, esi
	add	esp, 60
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB0_49:                               # %if.end166
	mov	edi, dword ptr [ebp + 8]
	lea	eax, [edi + 4]
	cmp	dword ptr [ebp - 40], 2         # 4-byte Folded Reload
	jne	.Lmt_BB0_52
# %bb.50:                               # %cond.true177
	mov	ecx, dword ptr [mh_rows+4]
	mov	ecx, dword ptr [4*ecx + mt_values+1044]
	mov	dword ptr [eax], ecx
	mov	eax, dword ptr [mh_rows+8]
	mov	ecx, dword ptr [4*eax + mt_values+1044]
	mov	al, 1
	jmp	.Lmt_BB0_53
.Lmt_func_end0:
	.size	mc_map_hud_snapshot, .Lmt_func_end0-mc_map_hud_snapshot
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function mh_load
	.type	mh_load,@function
mh_load:                                # @mh_load
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 108
	call	mt_host_toc
	mov	esi, eax
	cmp	dword ptr [mh_toc], eax
	jne	.Lmt_BB1_1
# %bb.2:                                # %if.end
	cmp	byte ptr [mh_checked], 0
	je	.Lmt_BB1_3
	jmp	.Lmt_BB1_34
.Lmt_BB1_1:                                # %if.end.thread
	mov	dword ptr [mh_binding_hash], 0
	mov	byte ptr [mh_uses_bindings], 0
	mov	byte ptr [mh_goals_ready], 0
	mov	dword ptr [mh_version], 0
	mov	byte ptr [mh_present], 0
	mov	byte ptr [mh_bad], 0
	mov	dword ptr [mh_flags], 0
.Lmt_BB1_3:                                # %if.then1
	mov	byte ptr [mh_checked], 1
	mov	dword ptr [mh_toc], esi
	mov	dword ptr [mh_rows+12], 0
	mov	dword ptr [mh_rows+16], 0
	mov	dword ptr [mh_rows+20], 0
	mov	dword ptr [mh_rows+28], 0
	mov	dword ptr [mh_rows], 1
	mov	dword ptr [mh_rows+4], 0
	mov	dword ptr [mh_rows+8], 6
	mov	dword ptr [mh_rows+24], 1
	mov	dword ptr [mh_known], 0
	mov	dword ptr [mh_maxima], 0
	mov	dword ptr [mh_targets], 0
	mov	dword ptr [mh_rows+44], 0
	mov	dword ptr [mh_rows+48], 0
	mov	dword ptr [mh_rows+52], 0
	mov	dword ptr [mh_rows+60], 0
	mov	dword ptr [mh_rows+32], 2
	mov	dword ptr [mh_rows+36], 1
	mov	dword ptr [mh_rows+40], 7
	mov	dword ptr [mh_rows+56], 1
	mov	dword ptr [mh_known+4], 0
	mov	dword ptr [mh_maxima+4], 0
	mov	dword ptr [mh_targets+4], 0
	mov	dword ptr [mh_rows+76], 0
	mov	dword ptr [mh_rows+80], 0
	mov	dword ptr [mh_rows+84], 0
	mov	dword ptr [mh_rows+92], 0
	mov	dword ptr [mh_rows+64], 3
	mov	dword ptr [mh_rows+68], 2
	mov	dword ptr [mh_rows+72], 8
	mov	dword ptr [mh_rows+88], 1
	mov	dword ptr [mh_known+8], 0
	mov	dword ptr [mh_maxima+8], 0
	mov	dword ptr [mh_targets+8], 0
	mov	dword ptr [mh_rows+108], 0
	mov	dword ptr [mh_rows+112], 0
	mov	dword ptr [mh_rows+116], 0
	mov	dword ptr [mh_rows+124], 0
	mov	dword ptr [mh_rows+96], 4
	mov	dword ptr [mh_rows+100], 3
	mov	dword ptr [mh_rows+104], 9
	mov	dword ptr [mh_rows+120], 1
	mov	dword ptr [mh_known+12], 0
	mov	dword ptr [mh_maxima+12], 0
	mov	dword ptr [mh_targets+12], 0
	mov	dword ptr [mh_rows+140], 0
	mov	dword ptr [mh_rows+144], 0
	mov	dword ptr [mh_rows+148], 0
	mov	dword ptr [mh_rows+156], 0
	mov	dword ptr [mh_rows+128], 5
	mov	dword ptr [mh_rows+132], 4
	mov	dword ptr [mh_rows+136], 10
	mov	dword ptr [mh_rows+152], 1
	mov	dword ptr [mh_known+16], 0
	mov	dword ptr [mh_maxima+16], 0
	mov	dword ptr [mh_targets+16], 0
	mov	dword ptr [mh_rows+172], 0
	mov	dword ptr [mh_rows+176], 0
	mov	dword ptr [mh_rows+180], 0
	mov	dword ptr [mh_rows+188], 0
	mov	dword ptr [mh_rows+160], 6
	mov	dword ptr [mh_rows+164], 5
	mov	dword ptr [mh_rows+168], 11
	mov	dword ptr [mh_rows+184], 1
	mov	dword ptr [mh_known+20], 0
	mov	dword ptr [mh_maxima+20], 0
	mov	dword ptr [mh_targets+20], 0
	mov	dword ptr [ebp - 32], 0
	test	esi, esi
	je	.Lmt_BB1_31
# %bb.4:                                # %cond.end
	lea	eax, [ebp - 32]
	mov	dword ptr [esp], eax
	call	mt_host_hud_asset
	test	eax, eax
	je	.Lmt_BB1_31
# %bb.5:                                # %if.then14
	xor	ecx, ecx
	mov	edx, -1024
	.p2align	4, 0x90
.Lmt_BB1_6:                                # %land.rhs
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [esi + edx + 1028], 0
	je	.Lmt_BB1_7
# %bb.37:                               # %for.body22
                                        #   in Loop: Header=BB1_6 Depth=1
	xor	ebx, ebx
	cmp	dword ptr [esi + edx + 1024], 1145581899
	sete	bl
	add	ecx, ebx
	add	edx, 8
	jne	.Lmt_BB1_6
.Lmt_BB1_7:                                # %for.cond.cleanup21
	cmp	ecx, 1
	jne	.Lmt_BB1_25
# %bb.8:                                # %for.cond.cleanup21
	cmp	dword ptr [ebp - 32], 208
	jb	.Lmt_BB1_25
# %bb.9:                                # %lor.lhs.false34
	cmp	dword ptr [eax], 1145581899
	jne	.Lmt_BB1_25
# %bb.10:                               # %lor.lhs.false37
	mov	ecx, dword ptr [eax + 4]
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	dec	ecx
	cmp	ecx, 1
	ja	.Lmt_BB1_25
# %bb.11:                               # %lor.lhs.false42
	cmp	dword ptr [eax + 8], 208
	jne	.Lmt_BB1_25
# %bb.12:                               # %lor.lhs.false45
	cmp	dword ptr [eax + 12], 7
	jbe	.Lmt_BB1_13
.Lmt_BB1_25:                               # %cleanup149
	mov	byte ptr [mh_bad], 1
	mov	eax, -1
	jmp	.Lmt_BB1_36
.Lmt_BB1_13:                               # %if.end49
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	dword ptr [mh_version], ecx
	mov	byte ptr [mh_present], 1
	xor	ecx, ecx
	jmp	.Lmt_BB1_14
.Lmt_BB1_29:                               # %if.end102
                                        #   in Loop: Header=BB1_14 Depth=1
	mov	esi, dword ptr [eax + 4*ebx + 28]
	mov	edi, dword ptr [ebp - 28]       # 4-byte Reload
	mov	dword ptr [4*edi + mh_targets], esi
	mov	dword ptr [4*edi + mh_maxima], ecx
	xor	edx, edx
	test	ecx, ecx
	setne	dl
	xor	ecx, ecx
	test	esi, esi
	setne	cl
	lea	ecx, [ecx + 2*edx]
	mov	dword ptr [4*edi + mh_known], ecx
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
	cmp	ecx, 6
	je	.Lmt_BB1_30
.Lmt_BB1_14:                               # %for.body55
                                        # =>This Inner Loop Header: Depth=1
	mov	edi, ecx
	shl	edi, 5
	mov	esi, dword ptr [eax + edi + 16]
	mov	edx, ecx
	mov	dword ptr [ebp - 28], ecx       # 4-byte Spill
	inc	ecx
	mov	dword ptr [ebp - 24], esi       # 4-byte Spill
	cmp	esi, ecx
	jne	.Lmt_BB1_25
# %bb.15:                               # %lor.lhs.false62
                                        #   in Loop: Header=BB1_14 Depth=1
	mov	ecx, dword ptr [ebp - 28]       # 4-byte Reload
	lea	ebx, [8*ecx]
	mov	esi, dword ptr [eax + 4*ebx + 20]
	cmp	esi, 255
	ja	.Lmt_BB1_25
# %bb.16:                               # %lor.lhs.false65
                                        #   in Loop: Header=BB1_14 Depth=1
	mov	ecx, dword ptr [eax + 4*ebx + 24]
	mov	dword ptr [ebp - 44], ecx       # 4-byte Spill
	cmp	ecx, 255
	ja	.Lmt_BB1_25
# %bb.17:                               # %lor.lhs.false68
                                        #   in Loop: Header=BB1_14 Depth=1
	mov	ecx, dword ptr [eax + 4*ebx + 28]
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
	test	ecx, ecx
	js	.Lmt_BB1_25
# %bb.18:                               # %lor.lhs.false71
                                        #   in Loop: Header=BB1_14 Depth=1
	mov	ecx, dword ptr [eax + 4*ebx + 32]
	test	ecx, ecx
	js	.Lmt_BB1_25
# %bb.19:                               # %lor.lhs.false74
                                        #   in Loop: Header=BB1_14 Depth=1
	mov	edx, dword ptr [eax + 4*ebx + 36]
	mov	dword ptr [ebp - 40], edx       # 4-byte Spill
	cmp	edx, 1
	ja	.Lmt_BB1_25
# %bb.20:                               # %lor.lhs.false77
                                        #   in Loop: Header=BB1_14 Depth=1
	cmp	dword ptr [eax + 4*ebx + 44], 0
	jne	.Lmt_BB1_25
# %bb.21:                               # %lor.lhs.false80
                                        #   in Loop: Header=BB1_14 Depth=1
	cmp	dword ptr [ebp - 16], 1         # 4-byte Folded Reload
	jne	.Lmt_BB1_26
# %bb.22:                               # %cond.true82
                                        #   in Loop: Header=BB1_14 Depth=1
	cmp	dword ptr [ebp - 20], 0         # 4-byte Folded Reload
	je	.Lmt_BB1_25
# %bb.23:                               # %cond.true82
                                        #   in Loop: Header=BB1_14 Depth=1
	test	ecx, ecx
	je	.Lmt_BB1_25
# %bb.24:                               # %lor.lhs.false88
                                        #   in Loop: Header=BB1_14 Depth=1
	xor	edx, edx
	cmp	dword ptr [eax + 4*ebx + 40], 0
	je	.Lmt_BB1_27
	jmp	.Lmt_BB1_25
.Lmt_BB1_26:                               # %cond.false91
                                        #   in Loop: Header=BB1_14 Depth=1
	mov	edx, dword ptr [eax + 4*ebx + 40]
	cmp	edx, 1
	ja	.Lmt_BB1_25
.Lmt_BB1_27:                               # %if.end95
                                        #   in Loop: Header=BB1_14 Depth=1
	mov	dword ptr [ebp - 36], esi       # 4-byte Spill
	mov	esi, dword ptr [ebp - 24]       # 4-byte Reload
	mov	dword ptr [edi + mh_rows], esi
	mov	esi, dword ptr [ebp - 36]       # 4-byte Reload
	mov	dword ptr [edi + mh_rows+4], esi
	mov	esi, dword ptr [ebp - 44]       # 4-byte Reload
	mov	dword ptr [edi + mh_rows+8], esi
	mov	esi, dword ptr [ebp - 20]       # 4-byte Reload
	mov	dword ptr [edi + mh_rows+12], esi
	mov	dword ptr [edi + mh_rows+16], ecx
	mov	esi, dword ptr [ebp - 40]       # 4-byte Reload
	mov	dword ptr [edi + mh_rows+20], esi
	mov	dword ptr [edi + mh_rows+24], edx
	cmp	dword ptr [ebp - 16], 1         # 4-byte Folded Reload
	mov	dword ptr [edi + mh_rows+28], 0
	jne	.Lmt_BB1_29
# %bb.28:                               # %if.then99
                                        #   in Loop: Header=BB1_14 Depth=1
	mov	dword ptr [edi + mh_rows+24], 1
	jmp	.Lmt_BB1_29
.Lmt_BB1_30:                               # %for.end118
	mov	eax, dword ptr [eax + 12]
	mov	dword ptr [mh_flags], eax
.Lmt_BB1_31:                               # %if.end124
	mov	eax, dword ptr [mh_rows]
	mov	dword ptr [ebp - 116], eax
	mov	eax, dword ptr [mh_rows+4]
	mov	dword ptr [ebp - 112], eax
	mov	eax, dword ptr [mh_rows+8]
	mov	dword ptr [ebp - 108], eax
	mov	eax, dword ptr [mh_rows+32]
	mov	dword ptr [ebp - 104], eax
	mov	eax, dword ptr [mh_rows+36]
	mov	dword ptr [ebp - 100], eax
	mov	eax, dword ptr [mh_rows+40]
	mov	dword ptr [ebp - 96], eax
	mov	eax, dword ptr [mh_rows+64]
	mov	dword ptr [ebp - 92], eax
	mov	eax, dword ptr [mh_rows+68]
	mov	dword ptr [ebp - 88], eax
	mov	eax, dword ptr [mh_rows+72]
	mov	dword ptr [ebp - 84], eax
	mov	eax, dword ptr [mh_rows+96]
	mov	dword ptr [ebp - 80], eax
	mov	eax, dword ptr [mh_rows+100]
	mov	dword ptr [ebp - 76], eax
	mov	eax, dword ptr [mh_rows+104]
	mov	dword ptr [ebp - 72], eax
	mov	eax, dword ptr [mh_rows+128]
	mov	dword ptr [ebp - 68], eax
	mov	eax, dword ptr [mh_rows+132]
	mov	dword ptr [ebp - 64], eax
	mov	eax, dword ptr [mh_rows+136]
	mov	dword ptr [ebp - 60], eax
	mov	eax, dword ptr [mh_rows+160]
	mov	dword ptr [ebp - 56], eax
	mov	eax, dword ptr [mh_rows+164]
	mov	dword ptr [ebp - 52], eax
	mov	eax, dword ptr [mh_rows+168]
	mov	dword ptr [ebp - 48], eax
	mov	eax, -2128831035
	mov	ecx, -72
	.p2align	4, 0x90
.Lmt_BB1_32:                               # %for.body.i233
                                        # =>This Inner Loop Header: Depth=1
	movzx	edx, byte ptr [ebp + ecx - 44]
	xor	edx, eax
	imul	eax, edx, 16777619
	inc	ecx
	jne	.Lmt_BB1_32
# %bb.33:                               # %checksum.exit
	mov	dword ptr [mh_binding_hash], eax
.Lmt_BB1_34:                               # %if.end153
	cmp	byte ptr [mh_bad], 0
	mov	eax, -1
	jne	.Lmt_BB1_36
# %bb.35:                               # %if.end153
	movzx	eax, byte ptr [mh_present]
.Lmt_BB1_36:                               # %cleanup159
	add	esp, 108
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end1:
	.size	mh_load, .Lmt_func_end1-mh_load
                                        # -- End function
	.globl	ap_pick                         # -- Begin function ap_pick
	.p2align	4, 0x90
	.type	ap_pick,@function
ap_pick:                                # @ap_pick
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 172
	mov	edi, dword ptr [ebp + 8]
	test	edi, edi
	je	.Lmt_BB2_38
# %bb.1:                                # %lor.lhs.false
	call	ap_ensure
	test	eax, eax
	je	.Lmt_BB2_38
# %bb.2:                                # %if.end
	mov	esi, dword ptr [edi + 672]
	lea	eax, [esi - 7]
	cmp	eax, -6
	jb	.Lmt_BB2_38
# %bb.3:                                # %lor.lhs.false4
	mov	dword ptr [esp], esi
	call	mt_host_is_ai
	test	eax, eax
	je	.Lmt_BB2_38
# %bb.4:                                # %if.end8
	mov	dword ptr [ebp - 16], esi       # 4-byte Spill
	lea	eax, [edi + 608]
	mov	esi, dword ptr [edi + 608]
	mov	dword ptr [ebp - 24], eax       # 4-byte Spill
	cmp	eax, esi
	je	.Lmt_BB2_38
# %bb.5:                                # %for.body.preheader
	xor	ebx, ebx
	mov	eax, 1
	mov	ecx, 1
	jmp	.Lmt_BB2_6
.Lmt_BB2_12:                               # %for.end
                                        #   in Loop: Header=BB2_6 Depth=1
	mov	dword ptr [ebp + 4*ebx - 180], esi
	inc	ebx
	mov	edi, ecx
	mov	ecx, dword ptr [esi + 8]
	mov	dword ptr [ebp - 20], edx       # 4-byte Spill
	call	ap_kind_mask
	mov	ecx, edi
	or	ecx, eax
	mov	esi, dword ptr [esi]
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	inc	eax
	cmp	dword ptr [ebp - 24], esi       # 4-byte Folded Reload
	je	.Lmt_BB2_13
.Lmt_BB2_6:                                # %for.body
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB2_11 Depth 2
	test	esi, esi
	je	.Lmt_BB2_38
# %bb.7:                                # %for.body
                                        #   in Loop: Header=BB2_6 Depth=1
	cmp	ebx, 31
	ja	.Lmt_BB2_38
# %bb.8:                                # %for.cond16.preheader
                                        #   in Loop: Header=BB2_6 Depth=1
	mov	edx, eax
	test	ebx, ebx
	je	.Lmt_BB2_12
# %bb.9:                                # %for.body19.preheader
                                        #   in Loop: Header=BB2_6 Depth=1
	xor	eax, eax
	.p2align	4, 0x90
.Lmt_BB2_11:                               # %for.body19
                                        #   Parent Loop BB2_6 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmp	dword ptr [ebp + 4*eax - 180], esi
	je	.Lmt_BB2_38
# %bb.10:                               # %for.cond16
                                        #   in Loop: Header=BB2_11 Depth=2
	inc	eax
	cmp	ebx, eax
	jne	.Lmt_BB2_11
	jmp	.Lmt_BB2_12
.Lmt_BB2_13:                               # %if.end35
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	eax, dword ptr [4*edx + ap_state+16]
	cmp	eax, 255
	jne	.Lmt_BB2_28
# %bb.14:                               # %if.then.i
	xor	esi, esi
	test	cl, 1
	jne	.Lmt_BB2_15
# %bb.16:                               # %for.inc.i
	test	cl, 2
	jne	.Lmt_BB2_17
.Lmt_BB2_18:                               # %for.inc.1.i
	test	cl, 4
	jne	.Lmt_BB2_19
.Lmt_BB2_20:                               # %for.inc.2.i
	test	cl, 8
	jne	.Lmt_BB2_21
.Lmt_BB2_22:                               # %for.inc.3.i
	test	cl, 16
	jne	.Lmt_BB2_23
.Lmt_BB2_25:                               # %for.inc.4.i
	test	esi, esi
	jne	.Lmt_BB2_24
# %bb.26:
	xor	eax, eax
	jmp	.Lmt_BB2_27
.Lmt_BB2_15:                               # %if.then2.i
	mov	dword ptr [ebp - 52], 0
	mov	esi, 1
	test	cl, 2
	je	.Lmt_BB2_18
.Lmt_BB2_17:                               # %if.then2.1.i
	mov	dword ptr [ebp + 4*esi - 52], 1
	inc	esi
	test	cl, 4
	je	.Lmt_BB2_20
.Lmt_BB2_19:                               # %if.then2.2.i
	mov	dword ptr [ebp + 4*esi - 52], 2
	inc	esi
	test	cl, 8
	je	.Lmt_BB2_22
.Lmt_BB2_21:                               # %if.then2.3.i
	mov	dword ptr [ebp + 4*esi - 52], 3
	inc	esi
	test	cl, 16
	je	.Lmt_BB2_25
.Lmt_BB2_23:                               # %for.inc.4.thread.i
	mov	dword ptr [ebp + 4*esi - 52], 4
	inc	esi
.Lmt_BB2_24:                               # %cond.true.i
	mov	edi, ecx
	call	ap_host_random
	mov	ecx, edi
	xor	edx, edx
	div	esi
	mov	eax, dword ptr [ebp + 4*edx - 52]
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
.Lmt_BB2_27:                               # %cond.end.i
	mov	dword ptr [4*edx + ap_state+16], eax
.Lmt_BB2_28:                               # %ap_style.exit
	mov	edx, ecx
	xor	ecx, ecx
	bt	edx, eax
	jae	.Lmt_BB2_30
# %bb.29:                               # %ap_style.exit
	mov	ecx, eax
.Lmt_BB2_30:                               # %ap_style.exit
	cmp	eax, 4
	ja	.Lmt_BB2_38
# %bb.31:                               # %ap_style.exit
	test	ecx, ecx
	je	.Lmt_BB2_38
# %bb.32:                               # %if.end39
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	eax, dword ptr [4*edx + ap_state+44]
	mov	dword ptr [ebp - 32], eax       # 4-byte Spill
	cmp	eax, 3
	mov	eax, offset ap_state+72
	jne	.Lmt_BB2_34
# %bb.33:                               # %if.end39
	mov	eax, offset ap_state+100
.Lmt_BB2_34:                               # %if.end39
	mov	eax, dword ptr [eax + 4*edx]
	xor	esi, esi
	xor	edx, edx
	div	ebx
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	mov	eax, 1
                                        # kill: def $cl killed $cl killed $ecx
	shl	eax, cl
	mov	dword ptr [ebp - 28], eax       # 4-byte Spill
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
.Lmt_BB2_36:                               # %for.body49
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	cmp	dword ptr [ebp - 32], 3         # 4-byte Folded Reload
	setne	byte ptr [ebp - 24]             # 1-byte Folded Spill
	mov	edi, esi
	mov	eax, dword ptr [ebp - 16]       # 4-byte Reload
	add	eax, esi
	xor	edx, edx
	div	ebx
	mov	esi, dword ptr [ebp + 4*edx - 180]
	mov	ecx, dword ptr [esi + 8]
	call	ap_kind_mask
	test	dword ptr [ebp - 28], eax       # 4-byte Folded Reload
	sete	al
	cmp	byte ptr [ebp - 24], al         # 1-byte Folded Reload
	jne	.Lmt_BB2_37
# %bb.35:                               # %for.cond45
                                        #   in Loop: Header=BB2_36 Depth=1
	mov	esi, edi
	inc	esi
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	dec	eax
	jne	.Lmt_BB2_36
	jmp	.Lmt_BB2_38
.Lmt_BB2_37:                               # %if.then57
	mov	eax, dword ptr [ebp + 8]
	mov	dword ptr [eax + 628], esi
.Lmt_BB2_38:                               # %cleanup.cont76
	add	esp, 172
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end2:
	.size	ap_pick, .Lmt_func_end2-ap_pick
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ap_ensure
	.type	ap_ensure,@function
ap_ensure:                              # @ap_ensure
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	call	mt_host_offline
	xor	esi, esi
	test	eax, eax
	je	.Lmt_BB3_31
# %bb.1:                                # %if.end.i
	mov	dword ptr [ebp - 16], 0
	lea	eax, [ebp - 16]
	mov	dword ptr [esp], eax
	call	ap_host_asset
	test	eax, eax
	je	.Lmt_BB3_31
# %bb.2:                                # %if.end.i
	cmp	dword ptr [ebp - 16], 44
	jb	.Lmt_BB3_31
# %bb.3:                                # %lor.lhs.false3.i
	cmp	dword ptr [eax], 1346449739
	jne	.Lmt_BB3_31
# %bb.4:                                # %lor.lhs.false5.i
	cmp	dword ptr [eax + 4], 1
	jne	.Lmt_BB3_31
# %bb.5:                                # %lor.lhs.false8.i
	cmp	dword ptr [eax + 8], 44
	jne	.Lmt_BB3_31
# %bb.6:                                # %lor.lhs.false11.i
	cmp	dword ptr [eax + 12], 1
	ja	.Lmt_BB3_31
# %bb.7:                                # %lor.lhs.false14.i
	cmp	dword ptr [eax + 16], 0
	jne	.Lmt_BB3_31
# %bb.8:                                # %for.cond.preheader.i
	cmp	dword ptr [eax + 20], 4
	ja	.Lmt_BB3_31
# %bb.9:                                # %for.cond.i
	cmp	dword ptr [eax + 24], 4
	ja	.Lmt_BB3_31
# %bb.10:                               # %for.cond.1.i
	cmp	dword ptr [eax + 28], 4
	ja	.Lmt_BB3_31
# %bb.11:                               # %for.cond.2.i
	cmp	dword ptr [eax + 32], 4
	ja	.Lmt_BB3_31
# %bb.12:                               # %for.cond.3.i
	cmp	dword ptr [eax + 36], 4
	ja	.Lmt_BB3_31
# %bb.13:                               # %for.cond.4.i
	cmp	dword ptr [eax + 40], 5
	jae	.Lmt_BB3_31
# %bb.14:                               # %if.end
	mov	ecx, -2128831035
	mov	edx, -44
.Lmt_BB3_15:                               # %for.body.i
                                        # =>This Inner Loop Header: Depth=1
	movzx	esi, byte ptr [eax + edx + 44]
	xor	esi, ecx
	imul	ecx, esi, 16777619
	inc	edx
	jne	.Lmt_BB3_15
# %bb.16:                               # %checksum.exit
	mov	edi, eax
	mov	esi, 1
	cmp	byte ptr [ap_initialized], 1
	jne	.Lmt_BB3_18
# %bb.17:                               # %checksum.exit
	cmp	dword ptr [ap_state+12], ecx
	je	.Lmt_BB3_31
.Lmt_BB3_18:                               # %for.body.i15.preheader
	mov	dword ptr [ap_state+16], 0
	mov	dword ptr [ap_state+20], 0
	mov	dword ptr [ap_state+24], 0
	mov	dword ptr [ap_state+28], 0
	mov	dword ptr [ap_state+32], 0
	mov	dword ptr [ap_state+36], 0
	mov	dword ptr [ap_state+40], 0
	mov	dword ptr [ap_state+44], 0
	mov	dword ptr [ap_state+48], 0
	mov	dword ptr [ap_state+52], 0
	mov	dword ptr [ap_state+56], 0
	mov	dword ptr [ap_state+60], 0
	mov	dword ptr [ap_state+64], 0
	mov	dword ptr [ap_state+68], 0
	mov	dword ptr [ap_state+72], 0
	mov	dword ptr [ap_state+76], 0
	mov	dword ptr [ap_state+80], 0
	mov	dword ptr [ap_state+84], 0
	mov	dword ptr [ap_state+88], 0
	mov	dword ptr [ap_state+92], 0
	mov	dword ptr [ap_state+96], 0
	mov	dword ptr [ap_state+100], 0
	mov	dword ptr [ap_state+104], 0
	mov	dword ptr [ap_state+108], 0
	mov	dword ptr [ap_state+112], 0
	mov	dword ptr [ap_state+116], 0
	mov	dword ptr [ap_state+120], 0
	mov	dword ptr [ap_state+124], 0
	mov	dword ptr [ap_state+128], 0
	mov	dword ptr [ap_state], 1397764427
	mov	dword ptr [ap_state+4], 1
	mov	dword ptr [ap_state+8], 132
	mov	dword ptr [ap_state+12], ecx
	call	ap_host_chaos
	mov	ebx, 255
	test	eax, eax
	mov	eax, 255
	jne	.Lmt_BB3_20
# %bb.19:                               # %cond.false
	mov	eax, dword ptr [edi + 20]
.Lmt_BB3_20:                               # %cond.end
	mov	dword ptr [ap_state+20], eax
	call	ap_host_chaos
	test	eax, eax
	jne	.Lmt_BB3_22
# %bb.21:                               # %cond.false.1
	mov	ebx, dword ptr [edi + 24]
.Lmt_BB3_22:                               # %cond.end.1
	mov	dword ptr [ap_state+24], ebx
	call	ap_host_chaos
	mov	ebx, 255
	test	eax, eax
	mov	eax, 255
	jne	.Lmt_BB3_24
# %bb.23:                               # %cond.false.2
	mov	eax, dword ptr [edi + 28]
.Lmt_BB3_24:                               # %cond.end.2
	mov	dword ptr [ap_state+28], eax
	call	ap_host_chaos
	test	eax, eax
	jne	.Lmt_BB3_26
# %bb.25:                               # %cond.false.3
	mov	ebx, dword ptr [edi + 32]
.Lmt_BB3_26:                               # %cond.end.3
	mov	dword ptr [ap_state+32], ebx
	call	ap_host_chaos
	mov	ebx, 255
	test	eax, eax
	mov	eax, 255
	jne	.Lmt_BB3_28
# %bb.27:                               # %cond.false.4
	mov	eax, dword ptr [edi + 36]
.Lmt_BB3_28:                               # %cond.end.4
	mov	dword ptr [ap_state+36], eax
	call	ap_host_chaos
	test	eax, eax
	jne	.Lmt_BB3_30
# %bb.29:                               # %cond.false.5
	mov	ebx, dword ptr [edi + 40]
.Lmt_BB3_30:                               # %cond.end.5
	mov	dword ptr [ap_state+40], ebx
	mov	byte ptr [ap_initialized], 1
.Lmt_BB3_31:                               # %cleanup
	mov	eax, esi
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end3:
	.size	ap_ensure, .Lmt_func_end3-ap_ensure
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ap_kind_mask
	.type	ap_kind_mask,@function
ap_kind_mask:                           # @ap_kind_mask
# %bb.0:                                # %entry
	mov	eax, 1
	cmp	ecx, 123
	jg	.Lmt_BB4_24
# %bb.1:                                # %entry
	cmp	ecx, 110
	jle	.Lmt_BB4_2
# %bb.12:                               # %entry
	cmp	ecx, 114
	jle	.Lmt_BB4_13
# %bb.17:                               # %entry
	cmp	ecx, 117
	jg	.Lmt_BB4_21
# %bb.18:                               # %entry
	cmp	ecx, 115
	je	.Lmt_BB4_50
# %bb.19:                               # %entry
	cmp	ecx, 117
	jne	.Lmt_BB4_65
# %bb.20:                               # %if.then.fold.split48
	mov	eax, 10
	jmp	.Lmt_BB4_60
.Lmt_BB4_24:                               # %entry
	cmp	ecx, 137
	jle	.Lmt_BB4_25
# %bb.34:                               # %entry
	cmp	ecx, 144
	jle	.Lmt_BB4_35
# %bb.39:                               # %entry
	cmp	ecx, 146
	jg	.Lmt_BB4_43
# %bb.40:                               # %entry
	cmp	ecx, 145
	je	.Lmt_BB4_58
# %bb.41:                               # %entry
	cmp	ecx, 146
	jne	.Lmt_BB4_65
# %bb.42:                               # %if.then.fold.split61
	mov	eax, 23
	jmp	.Lmt_BB4_60
.Lmt_BB4_2:                                # %entry
	cmp	ecx, 100
	jg	.Lmt_BB4_8
# %bb.3:                                # %entry
	cmp	ecx, 97
	je	.Lmt_BB4_4
# %bb.5:                                # %entry
	cmp	ecx, 98
	je	.Lmt_BB4_60
# %bb.6:                                # %entry
	cmp	ecx, 100
	jne	.Lmt_BB4_65
# %bb.7:                                # %if.then.fold.split40
	mov	eax, 2
	jmp	.Lmt_BB4_60
.Lmt_BB4_25:                               # %entry
	cmp	ecx, 133
	jg	.Lmt_BB4_30
# %bb.26:                               # %entry
	cmp	ecx, 124
	je	.Lmt_BB4_52
# %bb.27:                               # %entry
	cmp	ecx, 131
	je	.Lmt_BB4_53
# %bb.28:                               # %entry
	cmp	ecx, 132
	jne	.Lmt_BB4_65
# %bb.29:                               # %if.then.fold.split53
	mov	eax, 15
	jmp	.Lmt_BB4_60
.Lmt_BB4_13:                               # %entry
	cmp	ecx, 111
	je	.Lmt_BB4_48
# %bb.14:                               # %entry
	cmp	ecx, 112
	je	.Lmt_BB4_49
# %bb.15:                               # %entry
	cmp	ecx, 114
	jne	.Lmt_BB4_65
# %bb.16:                               # %if.then.fold.split46
	mov	eax, 8
	jmp	.Lmt_BB4_60
.Lmt_BB4_35:                               # %entry
	cmp	ecx, 138
	je	.Lmt_BB4_56
# %bb.36:                               # %entry
	cmp	ecx, 143
	je	.Lmt_BB4_57
# %bb.37:                               # %entry
	cmp	ecx, 144
	jne	.Lmt_BB4_65
# %bb.38:                               # %if.then.fold.split59
	mov	eax, 21
	jmp	.Lmt_BB4_60
.Lmt_BB4_8:                                # %entry
	cmp	ecx, 101
	je	.Lmt_BB4_46
# %bb.9:                                # %entry
	cmp	ecx, 102
	je	.Lmt_BB4_47
# %bb.10:                               # %entry
	cmp	ecx, 103
	jne	.Lmt_BB4_65
# %bb.11:                               # %if.then.fold.split43
	mov	eax, 5
	jmp	.Lmt_BB4_60
.Lmt_BB4_30:                               # %entry
	cmp	ecx, 134
	je	.Lmt_BB4_54
# %bb.31:                               # %entry
	cmp	ecx, 135
	je	.Lmt_BB4_55
# %bb.32:                               # %entry
	cmp	ecx, 136
	jne	.Lmt_BB4_65
# %bb.33:                               # %if.then.fold.split56
	mov	eax, 18
	jmp	.Lmt_BB4_60
.Lmt_BB4_21:                               # %entry
	cmp	ecx, 118
	je	.Lmt_BB4_51
# %bb.22:                               # %entry
	cmp	ecx, 119
	jne	.Lmt_BB4_65
# %bb.23:                               # %if.then.fold.split50
	mov	eax, 12
	jmp	.Lmt_BB4_60
.Lmt_BB4_43:                               # %entry
	cmp	ecx, 147
	je	.Lmt_BB4_59
# %bb.44:                               # %entry
	cmp	ecx, 149
	jne	.Lmt_BB4_65
# %bb.45:                               # %if.then.fold.split63
	mov	eax, 25
	jmp	.Lmt_BB4_60
.Lmt_BB4_50:                               # %if.then.fold.split47
	mov	eax, 9
	jmp	.Lmt_BB4_60
.Lmt_BB4_58:                               # %if.then.fold.split60
	mov	eax, 22
	jmp	.Lmt_BB4_60
.Lmt_BB4_51:                               # %if.then.fold.split49
	mov	eax, 11
	jmp	.Lmt_BB4_60
.Lmt_BB4_59:                               # %if.then.fold.split62
	mov	eax, 24
	jmp	.Lmt_BB4_60
.Lmt_BB4_48:                               # %if.then.fold.split44
	mov	eax, 6
	jmp	.Lmt_BB4_60
.Lmt_BB4_56:                               # %if.then.fold.split57
	mov	eax, 19
	jmp	.Lmt_BB4_60
.Lmt_BB4_4:
	xor	eax, eax
	jmp	.Lmt_BB4_60
.Lmt_BB4_52:                               # %if.then.fold.split51
	mov	eax, 13
	jmp	.Lmt_BB4_60
.Lmt_BB4_46:                               # %if.then.fold.split41
	mov	eax, 3
	jmp	.Lmt_BB4_60
.Lmt_BB4_54:                               # %if.then.fold.split54
	mov	eax, 16
	jmp	.Lmt_BB4_60
.Lmt_BB4_49:                               # %if.then.fold.split45
	mov	eax, 7
	jmp	.Lmt_BB4_60
.Lmt_BB4_57:                               # %if.then.fold.split58
	mov	eax, 20
	jmp	.Lmt_BB4_60
.Lmt_BB4_53:                               # %if.then.fold.split52
	mov	eax, 14
	jmp	.Lmt_BB4_60
.Lmt_BB4_47:                               # %if.then.fold.split42
	mov	eax, 4
	jmp	.Lmt_BB4_60
.Lmt_BB4_55:                               # %if.then.fold.split55
	mov	eax, 17
.Lmt_BB4_60:                               # %if.then
	movzx	ecx, byte ptr [eax + ap_types]
	movzx	edx, byte ptr [ecx + ap_tiers]
	mov	dh, dl
	dec	dh
	mov	ecx, 1032255
	bt	ecx, eax
	mov	cl, 2
	sbb	cl, 0
	mov	eax, 1
	cmp	dh, 3
	jae	.Lmt_BB4_62
# %bb.61:
	bts	eax, ecx
.Lmt_BB4_62:                               # %if.then
	push	ebp
	mov	ebp, esp
	push	esi
	mov	esi, 4
                                        # kill: def $cl killed $cl killed $ecx
	shl	esi, cl
	cmp	dl, 3
	jae	.Lmt_BB4_64
# %bb.63:                               # %if.then
	xor	esi, esi
.Lmt_BB4_64:                               # %if.then
	or	eax, esi
	pop	esi
	pop	ebp
.Lmt_BB4_65:                               # %cleanup
	ret
.Lmt_func_end4:
	.size	ap_kind_mask, .Lmt_func_end4-ap_kind_mask
                                        # -- End function
	.globl	ap_advance                      # -- Begin function ap_advance
	.p2align	4, 0x90
	.type	ap_advance,@function
ap_advance:                             # @ap_advance
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	mov	edi, dword ptr [ebp + 8]
	test	edi, edi
	je	.Lmt_BB5_15
# %bb.1:                                # %lor.lhs.false
	call	ap_ensure
	test	eax, eax
	je	.Lmt_BB5_15
# %bb.2:                                # %if.end
	mov	esi, dword ptr [edi + 672]
	lea	eax, [esi - 1]
	cmp	eax, 5
	ja	.Lmt_BB5_15
# %bb.3:                                # %land.lhs.true3
	mov	dword ptr [esp], esi
	call	mt_host_is_ai
	test	eax, eax
	je	.Lmt_BB5_15
# %bb.4:                                # %if.then6
	mov	eax, dword ptr [4*esi + ap_state+16]
	mov	dword ptr [ebp - 16], eax       # 4-byte Spill
	dec	eax
	cmp	eax, 3
	ja	.Lmt_BB5_14
# %bb.5:                                # %if.then6
	mov	eax, dword ptr [edi + 608]
	test	eax, eax
	je	.Lmt_BB5_14
# %bb.6:                                # %land.lhs.true14.lr.ph
	lea	ecx, [edi + 608]
	mov	ebx, 1
	.p2align	4, 0x90
.Lmt_BB5_7:                                # %land.lhs.true14
                                        # =>This Inner Loop Header: Depth=1
	cmp	ecx, eax
	je	.Lmt_BB5_14
# %bb.8:                                # %land.lhs.true14
                                        #   in Loop: Header=BB5_7 Depth=1
	lea	edx, [ebx - 1]
	cmp	edx, 31
	ja	.Lmt_BB5_14
# %bb.9:                                # %for.body
                                        #   in Loop: Header=BB5_7 Depth=1
	cmp	eax, dword ptr [edi + 628]
	je	.Lmt_BB5_10
# %bb.13:                               # %for.inc
                                        #   in Loop: Header=BB5_7 Depth=1
	mov	eax, dword ptr [eax]
	inc	ebx
	test	eax, eax
	jne	.Lmt_BB5_7
	jmp	.Lmt_BB5_14
.Lmt_BB5_10:                               # %if.then19
	mov	ecx, dword ptr [eax + 8]
	call	ap_kind_mask
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	bt	eax, ecx
	mov	eax, offset ap_state+100
	jae	.Lmt_BB5_12
# %bb.11:                               # %if.then19
	mov	eax, offset ap_state+72
.Lmt_BB5_12:                               # %if.then19
	and	ebx, 31
	mov	dword ptr [eax + 4*esi], ebx
.Lmt_BB5_14:                               # %cleanup
	mov	eax, dword ptr [4*esi + ap_state+44]
	inc	eax
	and	eax, 3
	mov	dword ptr [4*esi + ap_state+44], eax
.Lmt_BB5_15:                               # %return
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end5:
	.size	ap_advance, .Lmt_func_end5-ap_advance
                                        # -- End function
	.globl	ab_threshold                    # -- Begin function ab_threshold
	.p2align	4, 0x90
	.type	ab_threshold,@function
ab_threshold:                           # @ab_threshold
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 108
	mov	esi, dword ptr [ebp + 12]
	mov	ebx, dword ptr [ebp + 8]
	test	ebx, ebx
	je	.Lmt_BB6_12
# %bb.1:                                # %lor.lhs.false.i
	call	mt_host_active
	test	eax, eax
	je	.Lmt_BB6_12
# %bb.2:                                # %if.end.i
	mov	edi, dword ptr [ebx + 672]
	lea	eax, [edi - 1]
	cmp	eax, 5
	ja	.Lmt_BB6_12
# %bb.3:                                # %land.lhs.true3.i
	mov	dword ptr [esp], edi
	call	mt_host_guard_ai
	test	eax, eax
	je	.Lmt_BB6_12
# %bb.4:                                # %land.lhs.true6.i
	mov	dword ptr [esp], edi
	call	ab_host_controller
	cmp	eax, ebx
	jne	.Lmt_BB6_12
# %bb.5:                                # %lor.lhs.false
	mov	dword ptr [esp], edi
	mov	dword ptr [esp + 4], 2
	call	ab_host_override
	test	eax, eax
	je	.Lmt_BB6_6
.Lmt_BB6_12:                               # %cleanup28
	mov	eax, esi
	add	esp, 108
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB6_6:                                # %if.end
	lea	edx, [ebp - 100]
	mov	ecx, edi
	call	ab_policy
	test	esi, esi
	js	.Lmt_BB6_12
# %bb.7:                                # %if.end
	test	eax, eax
	je	.Lmt_BB6_12
# %bb.8:                                # %if.end
	cmp	dword ptr [ebp - 100], 0
	je	.Lmt_BB6_12
# %bb.9:                                # %if.end9
	cmp	esi, 1
	adc	esi, 0
	mov	edi, dword ptr [ebp - 92]
	mov	ebx, dword ptr [ebp - 88]
	mov	eax, esi
	xor	edx, edx
	div	ebx
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	mov	ecx, eax
	mov	eax, 2147483647
	xor	edx, edx
	div	edi
	cmp	ecx, eax
	mov	esi, 2147483647
	ja	.Lmt_BB6_12
# %bb.10:                               # %if.end17
	imul	ecx, edi
	mov	eax, dword ptr [ebp - 16]       # 4-byte Reload
	imul	eax, edi
	lea	eax, [ebx + eax - 1]
	xor	edx, edx
	div	ebx
	mov	edx, eax
	xor	edx, 2147483647
	cmp	ecx, edx
	ja	.Lmt_BB6_12
# %bb.11:                               # %if.end17
	add	eax, ecx
	mov	esi, eax
	jmp	.Lmt_BB6_12
.Lmt_func_end6:
	.size	ab_threshold, .Lmt_func_end6-ab_threshold
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_policy
	.type	ab_policy,@function
ab_policy:                              # @ab_policy
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	mov	esi, edx
	mov	edi, ecx
	call	ab_config
	test	eax, eax
	je	.Lmt_BB7_1
# %bb.2:                                # %if.end
	cmp	dword ptr [eax + 4], 2
	jne	.Lmt_BB7_3
# %bb.7:                                # %if.then4
	imul	ecx, edi, 84
	mov	edx, dword ptr [eax + ecx + 16]
	mov	dword ptr [esi], edx
	mov	edx, dword ptr [eax + ecx + 20]
	mov	dword ptr [esi + 4], edx
	mov	edx, dword ptr [eax + ecx + 24]
	mov	dword ptr [esi + 8], edx
	mov	edx, dword ptr [eax + ecx + 28]
	mov	dword ptr [esi + 12], edx
	mov	edx, dword ptr [eax + ecx + 32]
	mov	dword ptr [esi + 16], edx
	mov	edx, dword ptr [eax + ecx + 36]
	mov	dword ptr [esi + 20], edx
	mov	edx, dword ptr [eax + ecx + 40]
	mov	dword ptr [esi + 24], edx
	mov	edx, dword ptr [eax + ecx + 44]
	mov	dword ptr [esi + 28], edx
	mov	edx, dword ptr [eax + ecx + 48]
	mov	dword ptr [esi + 32], edx
	mov	edx, dword ptr [eax + ecx + 52]
	mov	dword ptr [esi + 36], edx
	mov	edx, dword ptr [eax + ecx + 56]
	mov	dword ptr [esi + 40], edx
	mov	edx, dword ptr [eax + ecx + 60]
	mov	dword ptr [esi + 44], edx
	mov	edx, dword ptr [eax + ecx + 64]
	mov	dword ptr [esi + 48], edx
	mov	edx, dword ptr [eax + ecx + 68]
	mov	dword ptr [esi + 52], edx
	mov	edx, dword ptr [eax + ecx + 72]
	mov	dword ptr [esi + 56], edx
	mov	edx, dword ptr [eax + ecx + 76]
	mov	dword ptr [esi + 60], edx
	mov	edx, dword ptr [eax + ecx + 80]
	mov	dword ptr [esi + 64], edx
	mov	edx, dword ptr [eax + ecx + 84]
	mov	dword ptr [esi + 68], edx
	mov	edx, dword ptr [eax + ecx + 88]
	mov	dword ptr [esi + 72], edx
	mov	edx, dword ptr [eax + ecx + 92]
	mov	dword ptr [esi + 76], edx
	mov	eax, dword ptr [eax + ecx + 96]
	mov	dword ptr [esi + 80], eax
	mov	eax, 1
	jmp	.Lmt_BB7_6
.Lmt_BB7_1:
	xor	eax, eax
	jmp	.Lmt_BB7_6
.Lmt_BB7_3:                                # %for.body.i65.preheader
	mov	dword ptr [esi], 0
	mov	dword ptr [esi + 4], 0
	mov	dword ptr [esi + 8], 0
	mov	dword ptr [esi + 12], 0
	mov	dword ptr [esi + 16], 0
	mov	dword ptr [esi + 20], 0
	mov	dword ptr [esi + 24], 0
	mov	dword ptr [esi + 28], 0
	mov	dword ptr [esi + 32], 0
	mov	dword ptr [esi + 36], 0
	mov	dword ptr [esi + 40], 0
	mov	dword ptr [esi + 44], 0
	mov	dword ptr [esi + 48], 0
	mov	dword ptr [esi + 52], 0
	mov	dword ptr [esi + 56], 0
	mov	dword ptr [esi + 60], 0
	mov	dword ptr [esi + 64], 0
	mov	dword ptr [esi + 68], 0
	mov	dword ptr [esi + 72], 0
	mov	dword ptr [esi + 76], 0
	mov	dword ptr [esi + 80], 0
	mov	ecx, dword ptr [eax + 8*edi + 16]
	mov	dword ptr [esi], ecx
	mov	edi, dword ptr [eax + 8*edi + 20]
	xor	eax, eax
	test	edi, edi
	setne	al
	xor	edx, edx
	cmp	ecx, 2
	sete	dl
	inc	edx
	xor	ebx, ebx
	cmp	ecx, 1
	sete	bl
	inc	ebx
	xor	ecx, ecx
	cmp	edi, 4
	sete	cl
	shl	eax, 2
	test	edi, edi
	mov	dword ptr [esi + 4], edi
	mov	dword ptr [esi + 8], edx
	mov	dword ptr [esi + 12], ebx
	mov	dword ptr [esi + 16], 10
	mov	dword ptr [esi + 24], 1
	mov	dword ptr [esi + 28], 1000
	mov	dword ptr [esi + 36], 4
	mov	dword ptr [esi + 40], 2
	mov	dword ptr [esi + 44], ecx
	lea	ecx, [ecx + ecx]
	mov	dword ptr [esi + 32], ecx
	mov	dword ptr [esi + 48], eax
	mov	eax, 1
	je	.Lmt_BB7_6
# %bb.4:                                # %for.body.preheader
	xor	ecx, ecx
	.p2align	4, 0x90
.Lmt_BB7_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	mov	edx, dword ptr [esi + 4]
	shl	edx, 4
	mov	edx, dword ptr [edx + 4*ecx + ab_policy.actions]
	mov	dword ptr [esi + 4*ecx + 52], edx
	inc	ecx
	cmp	ecx, dword ptr [esi + 48]
	jb	.Lmt_BB7_5
.Lmt_BB7_6:                                # %cleanup
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end7:
	.size	ab_policy, .Lmt_func_end7-ab_policy
                                        # -- End function
	.globl	ab_research_complete            # -- Begin function ab_research_complete
	.p2align	4, 0x90
	.type	ab_research_complete,@function
ab_research_complete:                   # @ab_research_complete
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	mov	edi, dword ptr [ebp + 8]
	xor	esi, esi
	test	edi, edi
	je	.Lmt_BB8_33
# %bb.1:                                # %lor.lhs.false
	call	ab_ensure
	test	eax, eax
	je	.Lmt_BB8_33
# %bb.2:                                # %if.end
	mov	ebx, dword ptr [edi + 60]
	test	ebx, ebx
	je	.Lmt_BB8_33
# %bb.3:                                # %if.end4
	mov	ecx, dword ptr [ebx + 20]
	lea	eax, [ecx - 7]
	cmp	eax, -6
	jb	.Lmt_BB8_33
# %bb.4:                                # %lor.lhs.false8
	mov	eax, dword ptr [4*ecx + ab_state+44]
	cmp	eax, dword ptr [ebx + 304]
	jne	.Lmt_BB8_33
# %bb.5:                                # %lor.lhs.false12
	cmp	dword ptr [4*ecx + ab_state+72], 0
	je	.Lmt_BB8_33
# %bb.6:                                # %if.end16
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	call	mt_host_sentinel
	mov	esi, eax
	call	mt_host_head
	test	eax, eax
	je	.Lmt_BB8_7
# %bb.8:                                # %land.lhs.true.preheader.i
	mov	dword ptr [ebp - 20], 0         # 4-byte Folded Spill
	xor	ecx, ecx
	jmp	.Lmt_BB8_9
	.p2align	4, 0x90
.Lmt_BB8_19:                               # %for.inc.i
                                        #   in Loop: Header=BB8_9 Depth=1
	inc	ecx
	mov	eax, dword ptr [eax]
	test	eax, eax
	je	.Lmt_BB8_20
.Lmt_BB8_9:                                # %land.lhs.true.i
                                        # =>This Inner Loop Header: Depth=1
	cmp	eax, esi
	je	.Lmt_BB8_20
# %bb.10:                               # %land.lhs.true.i
                                        #   in Loop: Header=BB8_9 Depth=1
	cmp	ecx, 598
	ja	.Lmt_BB8_20
# %bb.11:                               # %for.body.i
                                        #   in Loop: Header=BB8_9 Depth=1
	mov	edx, dword ptr [ebp + 12]
	cmp	dword ptr [eax + 304], edx
	jne	.Lmt_BB8_19
# %bb.12:                               # %land.lhs.true4.i
                                        #   in Loop: Header=BB8_9 Depth=1
	cmp	dword ptr [eax + 140], 0
	jne	.Lmt_BB8_19
# %bb.13:                               # %land.lhs.true2.i.i
                                        #   in Loop: Header=BB8_9 Depth=1
	cmp	dword ptr [ebp + 12], 0
	je	.Lmt_BB8_19
# %bb.14:                               # %land.lhs.true2.i.i
                                        #   in Loop: Header=BB8_9 Depth=1
	cmp	dword ptr [eax + 144], 0
	jle	.Lmt_BB8_19
# %bb.15:                               # %land.lhs.true7.i.i
                                        #   in Loop: Header=BB8_9 Depth=1
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [eax + 20], edx
	jne	.Lmt_BB8_19
# %bb.16:                               # %land.lhs.true10.i.i
                                        #   in Loop: Header=BB8_9 Depth=1
	cmp	dword ptr [eax + 92], 0
	je	.Lmt_BB8_19
# %bb.17:                               # %ab_live.exit.i
                                        #   in Loop: Header=BB8_9 Depth=1
	cmp	dword ptr [eax + 12], 0
	je	.Lmt_BB8_19
# %bb.18:
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	jmp	.Lmt_BB8_20
.Lmt_BB8_7:
	mov	dword ptr [ebp - 20], 0         # 4-byte Folded Spill
.Lmt_BB8_20:
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [ebx + 140], 0
	je	.Lmt_BB8_21
.Lmt_BB8_32:                               # %if.end39
	mov	dword ptr [4*ecx + ab_state+100], 0
	mov	dword ptr [4*ecx + ab_state+72], 0
	mov	dword ptr [4*ecx + ab_state+44], 0
	mov	esi, 1
.Lmt_BB8_33:                               # %return
	mov	eax, esi
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB8_21:                               # %land.lhs.true2.i
	cmp	dword ptr [ebx + 144], 0
	jle	.Lmt_BB8_32
# %bb.22:                               # %land.lhs.true4.i66
	cmp	dword ptr [ebx + 304], 0
	je	.Lmt_BB8_32
# %bb.23:                               # %land.lhs.true7.i
	cmp	dword ptr [ebx + 20], ecx
	jne	.Lmt_BB8_32
# %bb.24:                               # %land.lhs.true10.i
	cmp	dword ptr [ebx + 92], 0
	je	.Lmt_BB8_32
# %bb.25:                               # %ab_live.exit
	cmp	dword ptr [ebx + 12], 0
	je	.Lmt_BB8_32
# %bb.26:                               # %land.lhs.true
	cmp	dword ptr [ebp - 20], 0         # 4-byte Folded Reload
	je	.Lmt_BB8_32
# %bb.27:                               # %land.lhs.true
	mov	eax, dword ptr [ebp + 12]
	cmp	dword ptr [4*ecx + ab_state+72], eax
	jne	.Lmt_BB8_32
# %bb.28:                               # %land.lhs.true24
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	mov	eax, dword ptr [eax + 32]
	test	eax, eax
	je	.Lmt_BB8_32
# %bb.29:                               # %land.lhs.true27
	mov	esi, dword ptr [eax + 4]
	inc	esi
	cmp	esi, dword ptr [4*ecx + ab_state+100]
	jne	.Lmt_BB8_32
# %bb.30:                               # %land.lhs.true32
	sub	esp, 12
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	push	dword ptr [eax + 16]
	call	ab_host_cap
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	add	esp, 16
	cmp	esi, eax
	jg	.Lmt_BB8_32
# %bb.31:                               # %if.then37
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	push	dword ptr [eax + 12]
	push	0
	push	1543
	push	edi
	call	ab_host_event
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	add	esp, 16
	jmp	.Lmt_BB8_32
.Lmt_func_end8:
	.size	ab_research_complete, .Lmt_func_end8-ab_research_complete
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_ensure
	.type	ab_ensure,@function
ab_ensure:                              # @ab_ensure
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	esi
	push	eax
	call	ab_config
	test	eax, eax
	je	.Lmt_BB9_1
# %bb.2:                                # %if.end
	mov	edx, dword ptr [eax + 8]
	mov	ecx, -2128831035
	test	edx, edx
	je	.Lmt_BB9_4
	.p2align	4, 0x90
.Lmt_BB9_3:                                # %for.body.i
                                        # =>This Inner Loop Header: Depth=1
	movzx	esi, byte ptr [eax]
	xor	esi, ecx
	imul	ecx, esi, 16777619
	inc	eax
	dec	edx
	jne	.Lmt_BB9_3
.Lmt_BB9_4:                                # %checksum.exit
	mov	eax, 1
	cmp	byte ptr [ab_initialized], 1
	jne	.Lmt_BB9_6
# %bb.5:                                # %checksum.exit
	cmp	dword ptr [ab_state+12], ecx
	je	.Lmt_BB9_7
.Lmt_BB9_6:                                # %if.then3
	mov	dword ptr [ab_state+16], 0
	mov	dword ptr [ab_state+20], 0
	mov	dword ptr [ab_state+24], 0
	mov	dword ptr [ab_state+28], 0
	mov	dword ptr [ab_state+32], 0
	mov	dword ptr [ab_state+36], 0
	mov	dword ptr [ab_state+40], 0
	mov	dword ptr [ab_state+44], 0
	mov	dword ptr [ab_state+48], 0
	mov	dword ptr [ab_state+52], 0
	mov	dword ptr [ab_state+56], 0
	mov	dword ptr [ab_state+60], 0
	mov	dword ptr [ab_state+64], 0
	mov	dword ptr [ab_state+68], 0
	mov	dword ptr [ab_state+72], 0
	mov	dword ptr [ab_state+76], 0
	mov	dword ptr [ab_state+80], 0
	mov	dword ptr [ab_state+84], 0
	mov	dword ptr [ab_state+88], 0
	mov	dword ptr [ab_state+92], 0
	mov	dword ptr [ab_state+96], 0
	mov	dword ptr [ab_state+100], 0
	mov	dword ptr [ab_state+104], 0
	mov	dword ptr [ab_state+108], 0
	mov	dword ptr [ab_state+112], 0
	mov	dword ptr [ab_state+116], 0
	mov	dword ptr [ab_state+120], 0
	mov	dword ptr [ab_state+124], 0
	mov	dword ptr [ab_state+128], 0
	mov	dword ptr [ab_state], 1396846923
	mov	dword ptr [ab_state+4], 2
	mov	dword ptr [ab_state+8], 132
	mov	dword ptr [ab_state+12], ecx
	mov	byte ptr [ab_initialized], 1
	jmp	.Lmt_BB9_7
.Lmt_BB9_1:
	xor	eax, eax
.Lmt_BB9_7:                                # %cleanup
	add	esp, 4
	pop	esi
	pop	ebp
	ret
.Lmt_func_end9:
	.size	ab_ensure, .Lmt_func_end9-ab_ensure
                                        # -- End function
	.globl	ab_tick                         # -- Begin function ab_tick
	.p2align	4, 0x90
	.type	ab_tick,@function
ab_tick:                                # @ab_tick
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 124
	call	ab_ensure
	test	eax, eax
	je	.Lmt_BB10_33
# %bb.1:                                # %if.end
	mov	esi, dword ptr [ebp + 8]
	test	esi, esi
	je	.Lmt_BB10_33
# %bb.2:                                # %lor.lhs.false.i
	call	mt_host_active
	test	eax, eax
	je	.Lmt_BB10_33
# %bb.3:                                # %if.end.i
	mov	edi, dword ptr [esi + 672]
	lea	eax, [edi - 1]
	cmp	eax, 5
	ja	.Lmt_BB10_33
# %bb.4:                                # %land.lhs.true3.i
	sub	esp, 12
	push	edi
	call	mt_host_guard_ai
	add	esp, 16
	test	eax, eax
	je	.Lmt_BB10_33
# %bb.5:                                # %land.lhs.true6.i
	sub	esp, 12
	push	edi
	call	ab_host_controller
	add	esp, 16
	cmp	eax, esi
	je	.Lmt_BB10_6
.Lmt_BB10_33:                              # %cleanup.cont108
	add	esp, 124
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB10_6:                               # %lor.lhs.false
	lea	edx, [ebp - 124]
	mov	ecx, edi
	call	ab_policy
	test	eax, eax
	je	.Lmt_BB10_33
# %bb.7:                                # %lor.lhs.false
	mov	ebx, dword ptr [ebp - 76]
	test	ebx, ebx
	je	.Lmt_BB10_33
# %bb.8:                                # %if.end8
	sub	esp, 8
	push	0
	push	edi
	call	ab_host_override
	add	esp, 16
	test	eax, eax
	jne	.Lmt_BB10_33
# %bb.9:                                # %lor.lhs.false11
	sub	esp, 8
	push	1
	push	edi
	call	ab_host_override
	add	esp, 16
	test	eax, eax
	jne	.Lmt_BB10_33
# %bb.10:                               # %lor.lhs.false14
	sub	esp, 8
	push	2
	push	edi
	call	ab_host_override
	add	esp, 16
	test	eax, eax
	jne	.Lmt_BB10_33
# %bb.11:                               # %if.end18
	mov	ecx, dword ptr [4*edi + ab_state+16]
	inc	ecx
	mov	eax, dword ptr [ebp - 108]
	mov	dword ptr [ebp - 16], eax       # 4-byte Spill
	mov	eax, dword ptr [ebp - 104]
	mov	edx, dword ptr [ebp - 100]
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	add	edx, eax
	imul	edx, dword ptr [ebp - 16]       # 4-byte Folded Reload
	xor	eax, eax
	cmp	ecx, edx
	je	.Lmt_BB10_13
# %bb.12:                               # %if.end18
	mov	eax, ecx
.Lmt_BB10_13:                              # %if.end18
	mov	dword ptr [4*edi + ab_state+16], eax
	mov	eax, ecx
	xor	edx, edx
	div	dword ptr [ebp - 16]            # 4-byte Folded Reload
	test	edx, edx
	jne	.Lmt_BB10_33
# %bb.14:                               # %if.end18
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	imul	eax, dword ptr [ebp - 16]       # 4-byte Folded Reload
	cmp	ecx, eax
	jbe	.Lmt_BB10_33
# %bb.15:                               # %if.end29
	mov	ecx, dword ptr [esi + 676]
	cmp	ecx, 2
	sete	dl
	lea	eax, [ecx - 1]
	cmp	eax, 1
	ja	.Lmt_BB10_33
# %bb.16:                               # %if.end37
	mov	byte ptr [ebp - 24], dl         # 1-byte Spill
	xor	edx, edx
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	cmp	ecx, 2
	sete	dl
	mov	dword ptr [ebp - 40], 0
	or	edx, 58
	sub	esp, 12
	lea	eax, [ebp - 40]
	mov	ecx, edi
	push	eax
	call	ab_count
	add	esp, 16
	mov	eax, dword ptr [ebp - 40]
	test	eax, eax
	je	.Lmt_BB10_33
# %bb.17:                               # %if.end42
	mov	eax, dword ptr [eax + 92]
	mov	ecx, dword ptr [eax + 16]
	mov	dword ptr [ebp - 32], ecx       # 4-byte Spill
	mov	eax, dword ptr [eax + 20]
	mov	dword ptr [ebp - 28], eax       # 4-byte Spill
	mov	ecx, esi
	mov	edx, edi
	call	ab_free
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	cmp	dword ptr [ebp - 80], 0
	je	.Lmt_BB10_19
# %bb.18:                               # %if.then49
	sub	esp, 12
	mov	ecx, esi
	mov	edx, edi
	push	dword ptr [ebp - 92]
	call	ab_army_reserve
	add	esp, 16
	sub	dword ptr [ebp - 20], eax       # 4-byte Folded Spill
	jle	.Lmt_BB10_33
.Lmt_BB10_19:                              # %if.end55
	xor	eax, eax
	movzx	ecx, byte ptr [ebp - 24]        # 1-byte Folded Reload
	mov	al, cl
	mov	dword ptr [ebp - 24], eax       # 4-byte Spill
	xor	eax, eax
	cmp	dword ptr [ebp - 16], 2         # 4-byte Folded Reload
	sete	al
	add	eax, 65
	mov	dword ptr [ebp - 36], eax       # 4-byte Spill
	xor	ecx, ecx
	jmp	.Lmt_BB10_20
.Lmt_BB10_29:                              # %land.lhs.true76
                                        #   in Loop: Header=BB10_20 Depth=1
	sub	esp, 12
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	mov	ecx, esi
	mov	edx, edi
	lea	eax, [ebp - 124]
	push	eax
	push	dword ptr [ebp - 20]            # 4-byte Folded Reload
	push	dword ptr [ebp - 28]            # 4-byte Folded Reload
	push	dword ptr [ebp - 32]            # 4-byte Folded Reload
	push	dword ptr [ebp - 24]            # 4-byte Folded Reload
	call	ab_facilities
.Lmt_BB10_30:                              # %land.lhs.true87
                                        #   in Loop: Header=BB10_20 Depth=1
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	add	esp, 32
	test	eax, eax
	je	.Lmt_BB10_32
	jmp	.Lmt_BB10_33
.Lmt_BB10_20:                              # %for.body
                                        # =>This Inner Loop Header: Depth=1
	mov	eax, dword ptr [ebp + 4*ecx - 72]
	cmp	eax, 2
	jg	.Lmt_BB10_24
# %bb.21:                               # %for.body
                                        #   in Loop: Header=BB10_20 Depth=1
	cmp	eax, 1
	je	.Lmt_BB10_28
# %bb.22:                               # %for.body
                                        #   in Loop: Header=BB10_20 Depth=1
	cmp	eax, 2
	jne	.Lmt_BB10_32
# %bb.23:                               # %land.lhs.true69
                                        #   in Loop: Header=BB10_20 Depth=1
	sub	esp, 12
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	mov	ecx, esi
	mov	edx, edi
	lea	eax, [ebp - 124]
	push	eax
	push	dword ptr [ebp - 20]            # 4-byte Folded Reload
	push	dword ptr [ebp - 28]            # 4-byte Folded Reload
	push	dword ptr [ebp - 32]            # 4-byte Folded Reload
	push	dword ptr [ebp - 24]            # 4-byte Folded Reload
	call	ab_expand
	jmp	.Lmt_BB10_30
.Lmt_BB10_24:                              # %for.body
                                        #   in Loop: Header=BB10_20 Depth=1
	cmp	eax, 3
	je	.Lmt_BB10_29
# %bb.25:                               # %for.body
                                        #   in Loop: Header=BB10_20 Depth=1
	cmp	eax, 4
	jne	.Lmt_BB10_32
# %bb.26:                               # %land.lhs.true83
                                        #   in Loop: Header=BB10_20 Depth=1
	sub	esp, 12
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	mov	ecx, edi
	mov	edx, dword ptr [ebp - 36]       # 4-byte Reload
	push	0
	call	ab_count
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	add	esp, 16
	test	eax, eax
	jne	.Lmt_BB10_32
# %bb.27:                               # %land.lhs.true87
                                        #   in Loop: Header=BB10_20 Depth=1
	sub	esp, 12
	mov	ecx, esi
	mov	edx, edi
	lea	eax, [ebp - 124]
	push	eax
	push	dword ptr [ebp - 20]            # 4-byte Folded Reload
	push	dword ptr [ebp - 28]            # 4-byte Folded Reload
	push	dword ptr [ebp - 32]            # 4-byte Folded Reload
	push	dword ptr [ebp - 36]            # 4-byte Folded Reload
	call	ab_build
	jmp	.Lmt_BB10_30
.Lmt_BB10_28:                              # %land.lhs.true62
                                        #   in Loop: Header=BB10_20 Depth=1
	sub	esp, 12
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	mov	ecx, edi
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	lea	eax, [ebp - 124]
	push	eax
	call	ab_research
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	add	esp, 16
	test	eax, eax
	jne	.Lmt_BB10_33
.Lmt_BB10_32:                              # %if.end92
                                        #   in Loop: Header=BB10_20 Depth=1
	inc	ecx
	cmp	ebx, ecx
	jne	.Lmt_BB10_20
	jmp	.Lmt_BB10_33
.Lmt_func_end10:
	.size	ab_tick, .Lmt_func_end10-ab_tick
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_count
	.type	ab_count,@function
ab_count:                               # @ab_count
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	mov	esi, edx
	mov	edi, ecx
	call	mt_host_sentinel
	mov	ebx, eax
	call	mt_host_head
	test	eax, eax
	je	.Lmt_BB11_1
# %bb.2:                                # %land.lhs.true.lr.ph
	mov	ecx, eax
	xor	edx, edx
	xor	eax, eax
	jmp	.Lmt_BB11_3
.Lmt_BB11_1:
	xor	eax, eax
.Lmt_BB11_18:                              # %for.cond.cleanup
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB11_16:                              # %if.end
                                        #   in Loop: Header=BB11_3 Depth=1
	inc	eax
	mov	esi, dword ptr [ebp - 16]       # 4-byte Reload
	.p2align	4, 0x90
.Lmt_BB11_17:                              # %for.inc
                                        #   in Loop: Header=BB11_3 Depth=1
	inc	edx
	mov	ecx, dword ptr [ecx]
	test	ecx, ecx
	je	.Lmt_BB11_18
.Lmt_BB11_3:                               # %land.lhs.true
                                        # =>This Inner Loop Header: Depth=1
	cmp	ecx, ebx
	je	.Lmt_BB11_18
# %bb.4:                                # %land.lhs.true
                                        #   in Loop: Header=BB11_3 Depth=1
	cmp	edx, 599
	jae	.Lmt_BB11_18
# %bb.5:                                # %for.body
                                        #   in Loop: Header=BB11_3 Depth=1
	cmp	dword ptr [ecx + 140], 0
	jne	.Lmt_BB11_17
# %bb.6:                                # %land.lhs.true2.i
                                        #   in Loop: Header=BB11_3 Depth=1
	cmp	dword ptr [ecx + 144], 0
	jle	.Lmt_BB11_17
# %bb.7:                                # %land.lhs.true4.i
                                        #   in Loop: Header=BB11_3 Depth=1
	cmp	dword ptr [ecx + 304], 0
	je	.Lmt_BB11_17
# %bb.8:                                # %land.lhs.true7.i
                                        #   in Loop: Header=BB11_3 Depth=1
	cmp	dword ptr [ecx + 20], edi
	jne	.Lmt_BB11_17
# %bb.9:                                # %land.lhs.true10.i
                                        #   in Loop: Header=BB11_3 Depth=1
	cmp	dword ptr [ecx + 92], 0
	je	.Lmt_BB11_17
# %bb.10:                               # %ab_live.exit
                                        #   in Loop: Header=BB11_3 Depth=1
	cmp	dword ptr [ecx + 12], 0
	je	.Lmt_BB11_17
# %bb.11:                               # %land.lhs.true5
                                        #   in Loop: Header=BB11_3 Depth=1
	cmp	dword ptr [ecx + 16], esi
	jne	.Lmt_BB11_17
# %bb.12:                               # %land.lhs.true7
                                        #   in Loop: Header=BB11_3 Depth=1
	cmp	dword ptr [ecx + 32], 0
	je	.Lmt_BB11_17
# %bb.13:                               # %if.then
                                        #   in Loop: Header=BB11_3 Depth=1
	mov	dword ptr [ebp - 16], esi       # 4-byte Spill
	mov	esi, dword ptr [ebp + 8]
	test	esi, esi
	je	.Lmt_BB11_16
# %bb.14:                               # %land.lhs.true11
                                        #   in Loop: Header=BB11_3 Depth=1
	cmp	dword ptr [esi], 0
	jne	.Lmt_BB11_16
# %bb.15:                               # %if.then13
                                        #   in Loop: Header=BB11_3 Depth=1
	mov	dword ptr [esi], ecx
	jmp	.Lmt_BB11_16
.Lmt_func_end11:
	.size	ab_count, .Lmt_func_end11-ab_count
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_free
	.type	ab_free,@function
ab_free:                                # @ab_free
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	mov	esi, edx
	mov	edi, ecx
	mov	dword ptr [esp], edx
	call	mt_host_cash
	mov	ebx, eax
	xor	eax, eax
	test	ebx, ebx
	jle	.Lmt_BB12_28
# %bb.1:                                # %if.end
	mov	ecx, dword ptr [edi + 844]
	test	ecx, ecx
	jle	.Lmt_BB12_3
# %bb.2:                                # %if.then2
	sub	ebx, ecx
	jbe	.Lmt_BB12_28
.Lmt_BB12_3:                               # %if.end6
	mov	eax, dword ptr [edi + 120]
	test	eax, eax
	je	.Lmt_BB12_11
# %bb.4:                                # %land.lhs.true.preheader
	add	edi, 120
	xor	ecx, ecx
	jmp	.Lmt_BB12_6
	.p2align	4, 0x90
.Lmt_BB12_5:                               # %for.inc
                                        #   in Loop: Header=BB12_6 Depth=1
	inc	ecx
	mov	eax, dword ptr [eax]
	test	eax, eax
	je	.Lmt_BB12_11
.Lmt_BB12_6:                               # %land.lhs.true
                                        # =>This Inner Loop Header: Depth=1
	cmp	edi, eax
	je	.Lmt_BB12_11
# %bb.7:                                # %land.lhs.true
                                        #   in Loop: Header=BB12_6 Depth=1
	cmp	ecx, 31
	ja	.Lmt_BB12_11
# %bb.8:                                # %for.body
                                        #   in Loop: Header=BB12_6 Depth=1
	mov	edx, dword ptr [eax + 12]
	test	edx, edx
	jle	.Lmt_BB12_5
# %bb.9:                                # %if.then12
                                        #   in Loop: Header=BB12_6 Depth=1
	sub	ebx, edx
	jg	.Lmt_BB12_5
.Lmt_BB12_10:
	xor	eax, eax
	jmp	.Lmt_BB12_28
.Lmt_BB12_11:                              # %for.end.critedge
	call	mt_host_sentinel
	mov	edi, eax
	call	mt_host_head
	test	eax, eax
	je	.Lmt_BB12_27
# %bb.12:                               # %land.lhs.true24.preheader
	mov	ecx, eax
	xor	edx, edx
	mov	eax, ebx
	jmp	.Lmt_BB12_14
	.p2align	4, 0x90
.Lmt_BB12_13:                              # %for.inc53
                                        #   in Loop: Header=BB12_14 Depth=1
	inc	edx
	mov	ecx, dword ptr [ecx]
	test	ecx, ecx
	je	.Lmt_BB12_28
.Lmt_BB12_14:                              # %land.lhs.true24
                                        # =>This Inner Loop Header: Depth=1
	cmp	ecx, edi
	je	.Lmt_BB12_28
# %bb.15:                               # %land.lhs.true24
                                        #   in Loop: Header=BB12_14 Depth=1
	cmp	edx, 598
	ja	.Lmt_BB12_28
# %bb.16:                               # %for.body30
                                        #   in Loop: Header=BB12_14 Depth=1
	cmp	dword ptr [ecx + 140], 0
	jne	.Lmt_BB12_13
# %bb.17:                               # %land.lhs.true2.i
                                        #   in Loop: Header=BB12_14 Depth=1
	cmp	dword ptr [ecx + 144], 0
	jle	.Lmt_BB12_13
# %bb.18:                               # %land.lhs.true4.i
                                        #   in Loop: Header=BB12_14 Depth=1
	cmp	dword ptr [ecx + 304], 0
	je	.Lmt_BB12_13
# %bb.19:                               # %land.lhs.true7.i
                                        #   in Loop: Header=BB12_14 Depth=1
	cmp	dword ptr [ecx + 20], esi
	jne	.Lmt_BB12_13
# %bb.20:                               # %land.lhs.true10.i
                                        #   in Loop: Header=BB12_14 Depth=1
	cmp	dword ptr [ecx + 92], 0
	je	.Lmt_BB12_13
# %bb.21:                               # %ab_live.exit
                                        #   in Loop: Header=BB12_14 Depth=1
	cmp	dword ptr [ecx + 12], 0
	je	.Lmt_BB12_13
# %bb.22:                               # %land.lhs.true33
                                        #   in Loop: Header=BB12_14 Depth=1
	mov	ebx, dword ptr [ecx + 16]
	add	ebx, -65
	cmp	ebx, 1
	ja	.Lmt_BB12_13
# %bb.23:                               # %land.lhs.true39
                                        #   in Loop: Header=BB12_14 Depth=1
	mov	ebx, dword ptr [ecx + 32]
	test	ebx, ebx
	je	.Lmt_BB12_13
# %bb.24:                               # %if.then42
                                        #   in Loop: Header=BB12_14 Depth=1
	mov	ebx, dword ptr [ebx + 8]
	test	ebx, ebx
	jle	.Lmt_BB12_13
# %bb.25:                               # %if.then46
                                        #   in Loop: Header=BB12_14 Depth=1
	sub	eax, ebx
	jg	.Lmt_BB12_13
	jmp	.Lmt_BB12_10
.Lmt_BB12_27:
	mov	eax, ebx
.Lmt_BB12_28:                              # %cleanup63
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end12:
	.size	ab_free, .Lmt_func_end12-ab_free
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_army_reserve
	.type	ab_army_reserve,@function
ab_army_reserve:                        # @ab_army_reserve
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 44
	mov	dword ptr [ebp - 24], edx       # 4-byte Spill
	cmp	dword ptr [ebp + 8], 0
	je	.Lmt_BB13_1
# %bb.2:                                # %if.end
	mov	edi, dword ptr [ecx + 608]
	mov	dword ptr [ebp - 28], 0
	mov	dword ptr [ebp - 32], 0
	mov	dword ptr [ebp - 36], 0
	mov	dword ptr [ebp - 40], 0
	mov	dword ptr [ebp - 44], 0
	test	edi, edi
	je	.Lmt_BB13_74
# %bb.3:                                # %land.lhs.true.preheader
	add	ecx, 608
	xor	edx, edx
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
	jmp	.Lmt_BB13_4
.Lmt_BB13_72:                              # %land.lhs.true32
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	dword ptr [ebp + 4*esi - 276], eax
	.p2align	4, 0x90
.Lmt_BB13_73:                              # %cleanup43
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	inc	edx
	mov	edi, dword ptr [edi]
	test	edi, edi
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	je	.Lmt_BB13_74
.Lmt_BB13_4:                               # %land.lhs.true
                                        # =>This Inner Loop Header: Depth=1
	cmp	ecx, edi
	je	.Lmt_BB13_74
# %bb.5:                                # %land.lhs.true
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	edx, 31
	ja	.Lmt_BB13_74
# %bb.6:                                # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, dword ptr [edi + 8]
	cmp	eax, 123
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	jg	.Lmt_BB13_30
# %bb.7:                                # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 110
	jle	.Lmt_BB13_8
# %bb.18:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 114
	jle	.Lmt_BB13_19
# %bb.23:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 117
	jg	.Lmt_BB13_27
# %bb.24:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 115
	je	.Lmt_BB13_57
# %bb.25:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 117
	jne	.Lmt_BB13_73
# %bb.26:                               # %if.then14.fold.split142
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 10
	jmp	.Lmt_BB13_67
	.p2align	4, 0x90
.Lmt_BB13_30:                              # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 137
	jle	.Lmt_BB13_31
# %bb.40:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 144
	jle	.Lmt_BB13_41
# %bb.45:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 146
	jg	.Lmt_BB13_49
# %bb.46:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 145
	je	.Lmt_BB13_65
# %bb.47:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 146
	jne	.Lmt_BB13_73
# %bb.48:                               # %if.then14.fold.split155
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 23
	jmp	.Lmt_BB13_67
	.p2align	4, 0x90
.Lmt_BB13_8:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 100
	jg	.Lmt_BB13_14
# %bb.9:                                # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 97
	je	.Lmt_BB13_10
# %bb.11:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 98
	je	.Lmt_BB13_52
# %bb.12:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 100
	jne	.Lmt_BB13_73
# %bb.13:                               # %if.then14.fold.split134
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 2
	jmp	.Lmt_BB13_67
	.p2align	4, 0x90
.Lmt_BB13_31:                              # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 133
	jg	.Lmt_BB13_36
# %bb.32:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 124
	je	.Lmt_BB13_59
# %bb.33:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 131
	je	.Lmt_BB13_60
# %bb.34:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 132
	jne	.Lmt_BB13_73
# %bb.35:                               # %if.then14.fold.split147
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 15
	jmp	.Lmt_BB13_67
.Lmt_BB13_19:                              # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 111
	je	.Lmt_BB13_55
# %bb.20:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 112
	je	.Lmt_BB13_56
# %bb.21:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 114
	jne	.Lmt_BB13_73
# %bb.22:                               # %if.then14.fold.split140
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 8
	jmp	.Lmt_BB13_67
.Lmt_BB13_41:                              # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 138
	je	.Lmt_BB13_63
# %bb.42:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 143
	je	.Lmt_BB13_64
# %bb.43:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 144
	jne	.Lmt_BB13_73
# %bb.44:                               # %if.then14.fold.split153
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 21
	jmp	.Lmt_BB13_67
.Lmt_BB13_14:                              # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 101
	je	.Lmt_BB13_53
# %bb.15:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 102
	je	.Lmt_BB13_54
# %bb.16:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 103
	jne	.Lmt_BB13_73
# %bb.17:                               # %if.then14.fold.split137
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 5
	jmp	.Lmt_BB13_67
.Lmt_BB13_36:                              # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 134
	je	.Lmt_BB13_61
# %bb.37:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 135
	je	.Lmt_BB13_62
# %bb.38:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 136
	jne	.Lmt_BB13_73
# %bb.39:                               # %if.then14.fold.split150
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 18
	jmp	.Lmt_BB13_67
.Lmt_BB13_27:                              # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 118
	je	.Lmt_BB13_58
# %bb.28:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 119
	jne	.Lmt_BB13_73
# %bb.29:                               # %if.then14.fold.split144
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 12
	jmp	.Lmt_BB13_67
.Lmt_BB13_49:                              # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 147
	je	.Lmt_BB13_66
# %bb.50:                               # %for.cond3.preheader
                                        #   in Loop: Header=BB13_4 Depth=1
	cmp	eax, 149
	jne	.Lmt_BB13_73
# %bb.51:                               # %if.then14.fold.split157
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 25
	jmp	.Lmt_BB13_67
.Lmt_BB13_57:                              # %if.then14.fold.split141
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 9
	jmp	.Lmt_BB13_67
.Lmt_BB13_65:                              # %if.then14.fold.split154
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 22
	jmp	.Lmt_BB13_67
.Lmt_BB13_58:                              # %if.then14.fold.split143
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 11
	jmp	.Lmt_BB13_67
.Lmt_BB13_66:                              # %if.then14.fold.split156
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 24
	jmp	.Lmt_BB13_67
.Lmt_BB13_55:                              # %if.then14.fold.split138
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 6
	jmp	.Lmt_BB13_67
.Lmt_BB13_63:                              # %if.then14.fold.split151
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 19
	jmp	.Lmt_BB13_67
.Lmt_BB13_10:                              #   in Loop: Header=BB13_4 Depth=1
	xor	eax, eax
	jmp	.Lmt_BB13_67
.Lmt_BB13_59:                              # %if.then14.fold.split145
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 13
	jmp	.Lmt_BB13_67
.Lmt_BB13_53:                              # %if.then14.fold.split135
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 3
	jmp	.Lmt_BB13_67
.Lmt_BB13_61:                              # %if.then14.fold.split148
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 16
	jmp	.Lmt_BB13_67
.Lmt_BB13_56:                              # %if.then14.fold.split139
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 7
	jmp	.Lmt_BB13_67
.Lmt_BB13_64:                              # %if.then14.fold.split152
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 20
	jmp	.Lmt_BB13_67
.Lmt_BB13_52:                              # %if.then14.fold.split
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 1
	jmp	.Lmt_BB13_67
.Lmt_BB13_60:                              # %if.then14.fold.split146
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 14
	jmp	.Lmt_BB13_67
.Lmt_BB13_54:                              # %if.then14.fold.split136
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 4
	jmp	.Lmt_BB13_67
.Lmt_BB13_62:                              # %if.then14.fold.split149
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, 17
	.p2align	4, 0x90
.Lmt_BB13_67:                              # %if.then14
                                        #   in Loop: Header=BB13_4 Depth=1
	movzx	ebx, byte ptr [eax + ap_types]
	mov	dword ptr [esp], ebx
	call	ab_host_product
	movzx	esi, ah
	lea	eax, [esi - 63]
	cmp	eax, -5
	jb	.Lmt_BB13_73
# %bb.68:                               # %lor.lhs.false21
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
	mov	edx, ebx
	call	ab_producer
	test	eax, eax
	je	.Lmt_BB13_73
# %bb.69:                               # %if.end25
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
	mov	dword ptr [esp + 4], eax
	mov	dword ptr [esp], ebx
	call	ab_host_quote
	lea	ecx, [eax - 1]
	cmp	ecx, 8388606
	ja	.Lmt_BB13_73
# %bb.70:                               # %land.lhs.true32
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	ecx, dword ptr [ebp + 4*esi - 276]
	cmp	eax, ecx
	ja	.Lmt_BB13_72
# %bb.71:                               # %land.lhs.true32
                                        #   in Loop: Header=BB13_4 Depth=1
	mov	eax, ecx
	jmp	.Lmt_BB13_72
.Lmt_BB13_74:                              # %for.body54.preheader
	xor	esi, esi
	xor	edx, edx
	.p2align	4, 0x90
.Lmt_BB13_76:                              # %for.body54
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB13_78 Depth 2
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	call	mt_host_sentinel
	mov	edi, eax
	call	mt_host_head
	test	eax, eax
	mov	ecx, 0
	je	.Lmt_BB13_90
# %bb.77:                               # %land.lhs.true.i.preheader
                                        #   in Loop: Header=BB13_76 Depth=1
	lea	ecx, [esi + 58]
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
	xor	edx, edx
	xor	ecx, ecx
	jmp	.Lmt_BB13_78
.Lmt_BB13_84:                              #   in Loop: Header=BB13_78 Depth=2
	mov	ecx, ebx
	.p2align	4, 0x90
.Lmt_BB13_89:                              # %for.inc.i
                                        #   in Loop: Header=BB13_78 Depth=2
	inc	edx
	mov	eax, dword ptr [eax]
	test	eax, eax
	je	.Lmt_BB13_90
.Lmt_BB13_78:                              # %land.lhs.true.i
                                        #   Parent Loop BB13_76 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmp	eax, edi
	je	.Lmt_BB13_90
# %bb.79:                               # %land.lhs.true.i
                                        #   in Loop: Header=BB13_78 Depth=2
	cmp	edx, 598
	ja	.Lmt_BB13_90
# %bb.80:                               # %for.body.i
                                        #   in Loop: Header=BB13_78 Depth=2
	cmp	dword ptr [eax + 140], 0
	jne	.Lmt_BB13_89
# %bb.81:                               # %land.lhs.true2.i.i
                                        #   in Loop: Header=BB13_78 Depth=2
	cmp	dword ptr [eax + 144], 0
	jle	.Lmt_BB13_89
# %bb.82:                               # %land.lhs.true4.i.i
                                        #   in Loop: Header=BB13_78 Depth=2
	cmp	dword ptr [eax + 304], 0
	je	.Lmt_BB13_89
# %bb.83:                               # %land.lhs.true7.i.i
                                        #   in Loop: Header=BB13_78 Depth=2
	mov	ebx, ecx
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
	cmp	dword ptr [eax + 20], ecx
	jne	.Lmt_BB13_84
# %bb.85:                               # %land.lhs.true10.i.i
                                        #   in Loop: Header=BB13_78 Depth=2
	cmp	dword ptr [eax + 92], 0
	mov	ecx, ebx
	je	.Lmt_BB13_89
# %bb.86:                               # %ab_live.exit.i
                                        #   in Loop: Header=BB13_78 Depth=2
	cmp	dword ptr [eax + 12], 0
	je	.Lmt_BB13_89
# %bb.87:                               # %land.lhs.true5.i
                                        #   in Loop: Header=BB13_78 Depth=2
	mov	ebx, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	dword ptr [eax + 16], ebx
	jne	.Lmt_BB13_89
# %bb.88:                               # %land.lhs.true7.i
                                        #   in Loop: Header=BB13_78 Depth=2
	cmp	dword ptr [eax + 32], 1
	sbb	ecx, -1
	jmp	.Lmt_BB13_89
	.p2align	4, 0x90
.Lmt_BB13_90:                              # %ab_count.exit
                                        #   in Loop: Header=BB13_76 Depth=1
	cmp	ecx, 32
	mov	eax, 8388607
	ja	.Lmt_BB13_96
# %bb.91:                               # %ab_count.exit
                                        #   in Loop: Header=BB13_76 Depth=1
	mov	edi, dword ptr [ebp + 4*esi - 44]
	cmp	edi, 8388607
	ja	.Lmt_BB13_96
# %bb.92:                               # %lor.lhs.false62
                                        #   in Loop: Header=BB13_76 Depth=1
	test	edi, edi
	je	.Lmt_BB13_93
# %bb.94:                               # %land.lhs.true64
                                        #   in Loop: Header=BB13_76 Depth=1
	imul	edi, dword ptr [ebp + 8]
	xor	edx, edx
	div	edi
	cmp	ecx, eax
	mov	eax, 8388607
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jbe	.Lmt_BB13_95
	jmp	.Lmt_BB13_96
	.p2align	4, 0x90
.Lmt_BB13_93:                              #   in Loop: Header=BB13_76 Depth=1
	xor	edi, edi
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
.Lmt_BB13_95:                              # %cleanup76
                                        #   in Loop: Header=BB13_76 Depth=1
	imul	edi, ecx
	add	edx, edi
	cmp	edx, 8388608
	jae	.Lmt_BB13_96
# %bb.75:                               # %for.cond50
                                        #   in Loop: Header=BB13_76 Depth=1
	inc	esi
	cmp	esi, 5
	mov	eax, edx
	jne	.Lmt_BB13_76
	jmp	.Lmt_BB13_96
.Lmt_BB13_1:
	xor	eax, eax
.Lmt_BB13_96:                              # %return
	add	esp, 44
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end13:
	.size	ab_army_reserve, .Lmt_func_end13-ab_army_reserve
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_research
	.type	ab_research,@function
ab_research:                            # @ab_research
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 28
	mov	edi, edx
	mov	esi, ecx
	call	ab_host_research_ready
	test	eax, eax
	je	.Lmt_BB14_16
# %bb.1:                                # %if.end
	mov	dword ptr [ebp - 28], edi       # 4-byte Spill
	mov	edi, dword ptr [4*esi + ab_state+44]
	call	mt_host_sentinel
	mov	ebx, eax
	call	mt_host_head
	test	eax, eax
	je	.Lmt_BB14_15
# %bb.2:                                # %land.lhs.true.preheader.i
	xor	ecx, ecx
	jmp	.Lmt_BB14_4
	.p2align	4, 0x90
.Lmt_BB14_3:                               # %for.inc.i
                                        #   in Loop: Header=BB14_4 Depth=1
	inc	ecx
	mov	eax, dword ptr [eax]
	test	eax, eax
	je	.Lmt_BB14_15
.Lmt_BB14_4:                               # %land.lhs.true.i
                                        # =>This Inner Loop Header: Depth=1
	cmp	eax, ebx
	je	.Lmt_BB14_15
# %bb.5:                                # %land.lhs.true.i
                                        #   in Loop: Header=BB14_4 Depth=1
	cmp	ecx, 598
	ja	.Lmt_BB14_15
# %bb.6:                                # %for.body.i
                                        #   in Loop: Header=BB14_4 Depth=1
	cmp	dword ptr [eax + 304], edi
	jne	.Lmt_BB14_3
# %bb.7:                                # %land.lhs.true4.i
                                        #   in Loop: Header=BB14_4 Depth=1
	cmp	dword ptr [eax + 140], 0
	jne	.Lmt_BB14_3
# %bb.8:                                # %land.lhs.true2.i.i
                                        #   in Loop: Header=BB14_4 Depth=1
	test	edi, edi
	je	.Lmt_BB14_3
# %bb.9:                                # %land.lhs.true2.i.i
                                        #   in Loop: Header=BB14_4 Depth=1
	cmp	dword ptr [eax + 144], 0
	jle	.Lmt_BB14_3
# %bb.10:                               # %land.lhs.true7.i.i
                                        #   in Loop: Header=BB14_4 Depth=1
	cmp	dword ptr [eax + 20], esi
	jne	.Lmt_BB14_3
# %bb.11:                               # %land.lhs.true10.i.i
                                        #   in Loop: Header=BB14_4 Depth=1
	cmp	dword ptr [eax + 92], 0
	je	.Lmt_BB14_3
# %bb.12:                               # %ab_live.exit.i
                                        #   in Loop: Header=BB14_4 Depth=1
	cmp	dword ptr [eax + 12], 0
	je	.Lmt_BB14_3
# %bb.13:                               # %land.lhs.true
	mov	eax, dword ptr [eax + 32]
	test	eax, eax
	je	.Lmt_BB14_15
# %bb.14:                               # %land.lhs.true5
	xor	ecx, ecx
	cmp	dword ptr [eax + 8], 0
	jg	.Lmt_BB14_17
.Lmt_BB14_15:                              # %if.end9
	mov	eax, dword ptr [ebp + 8]
	mov	dword ptr [4*esi + ab_state+100], 0
	mov	dword ptr [4*esi + ab_state+72], 0
	mov	dword ptr [4*esi + ab_state+44], 0
	mov	ecx, 300
	add	ecx, dword ptr [eax + 28]
	cmp	ecx, dword ptr [ebp - 28]       # 4-byte Folded Reload
	jle	.Lmt_BB14_18
.Lmt_BB14_16:                              # %return
	xor	ecx, ecx
.Lmt_BB14_17:                              # %return
	mov	eax, ecx
	add	esp, 28
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB14_18:                              # %if.end12
	call	mt_host_sentinel
	mov	edi, eax
	call	mt_host_head
	test	eax, eax
	mov	ecx, 0
	je	.Lmt_BB14_17
# %bb.19:                               # %land.lhs.true16.preheader
	xor	edx, edx
	xor	ebx, ebx
	mov	dword ptr [ebp - 28], 0         # 4-byte Folded Spill
	jmp	.Lmt_BB14_22
.Lmt_BB14_44:                              #   in Loop: Header=BB14_22 Depth=1
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
.Lmt_BB14_20:                              #   in Loop: Header=BB14_22 Depth=1
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	.p2align	4, 0x90
.Lmt_BB14_21:                              # %for.inc
                                        #   in Loop: Header=BB14_22 Depth=1
	inc	ebx
	mov	eax, dword ptr [eax]
	test	eax, eax
	je	.Lmt_BB14_46
.Lmt_BB14_22:                              # %land.lhs.true16
                                        # =>This Inner Loop Header: Depth=1
	cmp	eax, edi
	je	.Lmt_BB14_46
# %bb.23:                               # %land.lhs.true16
                                        #   in Loop: Header=BB14_22 Depth=1
	cmp	ebx, 599
	jae	.Lmt_BB14_46
# %bb.24:                               # %for.body
                                        #   in Loop: Header=BB14_22 Depth=1
	cmp	dword ptr [eax + 140], 0
	jne	.Lmt_BB14_21
# %bb.25:                               # %land.lhs.true2.i
                                        #   in Loop: Header=BB14_22 Depth=1
	cmp	dword ptr [eax + 144], 0
	jle	.Lmt_BB14_21
# %bb.26:                               # %land.lhs.true4.i130
                                        #   in Loop: Header=BB14_22 Depth=1
	cmp	dword ptr [eax + 304], 0
	je	.Lmt_BB14_21
# %bb.27:                               # %land.lhs.true7.i
                                        #   in Loop: Header=BB14_22 Depth=1
	cmp	dword ptr [eax + 20], esi
	jne	.Lmt_BB14_21
# %bb.28:                               # %land.lhs.true10.i
                                        #   in Loop: Header=BB14_22 Depth=1
	cmp	dword ptr [eax + 92], 0
	je	.Lmt_BB14_21
# %bb.29:                               # %ab_live.exit
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	mov	edx, dword ptr [eax + 12]
	test	edx, edx
	je	.Lmt_BB14_20
# %bb.30:                               # %lor.lhs.false
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	ecx, dword ptr [eax + 32]
	test	ecx, ecx
	je	.Lmt_BB14_20
# %bb.31:                               # %if.end24
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
	mov	ecx, dword ptr [eax + 16]
	mov	dword ptr [ebp - 24], ecx       # 4-byte Spill
	add	ecx, -65
	cmp	ecx, 1
	ja	.Lmt_BB14_37
# %bb.32:                               # %land.lhs.true32
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	mov	eax, dword ptr [edx + 52]
	mov	dword ptr [ebp - 24], eax       # 4-byte Spill
	call	ab_host_lab_handler
	cmp	dword ptr [ebp - 24], eax       # 4-byte Folded Reload
	jne	.Lmt_BB14_44
# %bb.33:                               # %land.lhs.true36
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	mov	ecx, dword ptr [eax + 32]
	cmp	dword ptr [ecx + 8], 0
	mov	ecx, eax
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	je	.Lmt_BB14_35
# %bb.34:                               # %land.lhs.true36
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	ecx, edx
.Lmt_BB14_35:                              # %land.lhs.true36
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	edx, ecx
	jmp	.Lmt_BB14_21
.Lmt_BB14_37:                              # %if.end41
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
	add	ecx, -58
	cmp	ecx, 4
	ja	.Lmt_BB14_20
# %bb.38:                               # %if.end41
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	mov	ecx, dword ptr [ecx + 4]
	test	ecx, ecx
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	je	.Lmt_BB14_21
# %bb.39:                               # %if.end41
                                        #   in Loop: Header=BB14_22 Depth=1
	cmp	ecx, 4
	ja	.Lmt_BB14_21
# %bb.40:                               # %land.lhs.true49
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	sub	esp, 12
	push	dword ptr [ebp - 24]            # 4-byte Folded Reload
	mov	dword ptr [ebp - 24], ecx       # 4-byte Spill
	call	ab_host_cap
	add	esp, 16
	cmp	dword ptr [ebp - 24], eax       # 4-byte Folded Reload
	jge	.Lmt_BB14_44
# %bb.41:                               # %land.lhs.true52
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	ecx, dword ptr [ebp - 28]       # 4-byte Reload
	test	ecx, ecx
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	je	.Lmt_BB14_43
# %bb.42:                               # %lor.lhs.false54
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	ecx, dword ptr [ecx + 32]
	mov	edx, dword ptr [ebp - 24]       # 4-byte Reload
	cmp	edx, dword ptr [ecx + 4]
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jae	.Lmt_BB14_21
.Lmt_BB14_43:                              # %if.then58
                                        #   in Loop: Header=BB14_22 Depth=1
	mov	dword ptr [ebp - 28], eax       # 4-byte Spill
	jmp	.Lmt_BB14_21
.Lmt_BB14_46:                              # %for.cond.cleanup
	xor	ecx, ecx
	test	edx, edx
	je	.Lmt_BB14_17
# %bb.47:                               # %for.cond.cleanup
	mov	edi, dword ptr [ebp - 28]       # 4-byte Reload
	test	edi, edi
	je	.Lmt_BB14_17
# %bb.48:                               # %if.end65
	mov	eax, dword ptr [edx + 304]
	mov	dword ptr [4*esi + ab_state+44], eax
	mov	eax, dword ptr [edi + 304]
	mov	dword ptr [4*esi + ab_state+72], eax
	mov	eax, dword ptr [edi + 32]
	mov	eax, dword ptr [eax + 4]
	inc	eax
	mov	dword ptr [4*esi + ab_state+100], eax
	push	dword ptr [edx + 12]
	push	edi
	push	1544
	push	0
	mov	edi, edx
	call	ab_host_event
	add	esp, 16
	mov	eax, dword ptr [edi + 32]
	mov	ecx, 1
	cmp	dword ptr [eax + 8], 0
	jg	.Lmt_BB14_17
# %bb.49:                               # %if.then78
	mov	dword ptr [4*esi + ab_state+100], 0
	mov	dword ptr [4*esi + ab_state+72], 0
	mov	dword ptr [4*esi + ab_state+44], 0
	jmp	.Lmt_BB14_16
.Lmt_func_end14:
	.size	ab_research, .Lmt_func_end14-ab_research
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_expand
	.type	ab_expand,@function
ab_expand:                              # @ab_expand
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 44
	mov	dword ptr [ebp - 36], edx       # 4-byte Spill
	mov	dword ptr [ebp - 40], ecx       # 4-byte Spill
	mov	edi, dword ptr [ebp + 8]
	call	mt_host_sentinel
	mov	ebx, eax
	call	mt_host_head
	test	eax, eax
	je	.Lmt_BB15_13
# %bb.1:                                # %land.lhs.true.i.preheader
	lea	ecx, [edi + 46]
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	xor	esi, esi
	xor	ecx, ecx
	jmp	.Lmt_BB15_3
	.p2align	4, 0x90
.Lmt_BB15_2:                               # %for.inc.i
                                        #   in Loop: Header=BB15_3 Depth=1
	inc	esi
	mov	eax, dword ptr [eax]
	test	eax, eax
	je	.Lmt_BB15_14
.Lmt_BB15_3:                               # %land.lhs.true.i
                                        # =>This Inner Loop Header: Depth=1
	cmp	eax, ebx
	je	.Lmt_BB15_14
# %bb.4:                                # %land.lhs.true.i
                                        #   in Loop: Header=BB15_3 Depth=1
	cmp	esi, 598
	ja	.Lmt_BB15_14
# %bb.5:                                # %for.body.i
                                        #   in Loop: Header=BB15_3 Depth=1
	cmp	dword ptr [eax + 140], 0
	jne	.Lmt_BB15_2
# %bb.6:                                # %land.lhs.true2.i.i
                                        #   in Loop: Header=BB15_3 Depth=1
	cmp	dword ptr [eax + 144], 0
	jle	.Lmt_BB15_2
# %bb.7:                                # %land.lhs.true4.i.i
                                        #   in Loop: Header=BB15_3 Depth=1
	cmp	dword ptr [eax + 304], 0
	je	.Lmt_BB15_2
# %bb.8:                                # %land.lhs.true7.i.i
                                        #   in Loop: Header=BB15_3 Depth=1
	mov	edx, dword ptr [ebp - 36]       # 4-byte Reload
	cmp	dword ptr [eax + 20], edx
	jne	.Lmt_BB15_2
# %bb.9:                                # %land.lhs.true10.i.i
                                        #   in Loop: Header=BB15_3 Depth=1
	cmp	dword ptr [eax + 92], 0
	je	.Lmt_BB15_2
# %bb.10:                               # %ab_live.exit.i
                                        #   in Loop: Header=BB15_3 Depth=1
	cmp	dword ptr [eax + 12], 0
	je	.Lmt_BB15_2
# %bb.11:                               # %land.lhs.true5.i
                                        #   in Loop: Header=BB15_3 Depth=1
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [eax + 16], edx
	jne	.Lmt_BB15_2
# %bb.12:                               # %land.lhs.true7.i
                                        #   in Loop: Header=BB15_3 Depth=1
	cmp	dword ptr [eax + 32], 1
	sbb	ecx, -1
	jmp	.Lmt_BB15_2
.Lmt_BB15_13:
	xor	ecx, ecx
.Lmt_BB15_14:                              # %ab_count.exit
	mov	eax, dword ptr [ebp + 24]
	cmp	ecx, dword ptr [eax + 36]
	jae	.Lmt_BB15_30
# %bb.15:                               # %lor.lhs.false
	add	edi, 21
	call	mt_host_sentinel
	mov	ebx, eax
	call	mt_host_head
	test	eax, eax
	je	.Lmt_BB15_29
# %bb.16:                               # %land.lhs.true.i94.preheader
	xor	edx, edx
	xor	ecx, ecx
	mov	esi, dword ptr [ebp - 36]       # 4-byte Reload
	jmp	.Lmt_BB15_18
	.p2align	4, 0x90
.Lmt_BB15_17:                              # %for.inc.i105
                                        #   in Loop: Header=BB15_18 Depth=1
	inc	edx
	mov	eax, dword ptr [eax]
	test	eax, eax
	je	.Lmt_BB15_28
.Lmt_BB15_18:                              # %land.lhs.true.i94
                                        # =>This Inner Loop Header: Depth=1
	cmp	eax, ebx
	je	.Lmt_BB15_28
# %bb.19:                               # %land.lhs.true.i94
                                        #   in Loop: Header=BB15_18 Depth=1
	cmp	edx, 598
	ja	.Lmt_BB15_28
# %bb.20:                               # %for.body.i102
                                        #   in Loop: Header=BB15_18 Depth=1
	cmp	dword ptr [eax + 140], 0
	jne	.Lmt_BB15_17
# %bb.21:                               # %land.lhs.true2.i.i109
                                        #   in Loop: Header=BB15_18 Depth=1
	cmp	dword ptr [eax + 144], 0
	jle	.Lmt_BB15_17
# %bb.22:                               # %land.lhs.true4.i.i112
                                        #   in Loop: Header=BB15_18 Depth=1
	cmp	dword ptr [eax + 304], 0
	je	.Lmt_BB15_17
# %bb.23:                               # %land.lhs.true7.i.i115
                                        #   in Loop: Header=BB15_18 Depth=1
	cmp	dword ptr [eax + 20], esi
	jne	.Lmt_BB15_17
# %bb.24:                               # %land.lhs.true10.i.i118
                                        #   in Loop: Header=BB15_18 Depth=1
	cmp	dword ptr [eax + 92], 0
	je	.Lmt_BB15_17
# %bb.25:                               # %ab_live.exit.i121
                                        #   in Loop: Header=BB15_18 Depth=1
	cmp	dword ptr [eax + 12], 0
	je	.Lmt_BB15_17
# %bb.26:                               # %land.lhs.true5.i124
                                        #   in Loop: Header=BB15_18 Depth=1
	cmp	dword ptr [eax + 16], edi
	jne	.Lmt_BB15_17
# %bb.27:                               # %land.lhs.true7.i127
                                        #   in Loop: Header=BB15_18 Depth=1
	cmp	dword ptr [eax + 32], 1
	sbb	ecx, -1
	jmp	.Lmt_BB15_17
.Lmt_BB15_28:                              # %ab_count.exit132
	test	ecx, ecx
	jne	.Lmt_BB15_30
.Lmt_BB15_29:                              # %lor.lhs.false3
	mov	ecx, dword ptr [ebp - 40]       # 4-byte Reload
	mov	edx, edi
	call	ab_pending
	test	eax, eax
	je	.Lmt_BB15_32
.Lmt_BB15_30:                              # %cleanup59
	xor	eax, eax
	add	esp, 44
.Lmt_BB15_31:                              # %cleanup59
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB15_32:                              # %if.end
	call	ab_host_oil
	test	eax, eax
	je	.Lmt_BB15_30
# %bb.33:                               # %cond.end
	mov	ebx, dword ptr [eax]
	test	ebx, ebx
	je	.Lmt_BB15_30
# %bb.34:                               # %land.lhs.true.preheader
	mov	dword ptr [ebp - 28], 0         # 4-byte Folded Spill
	mov	ecx, 2147483647
	xor	esi, esi
	mov	dword ptr [ebp - 32], edi       # 4-byte Spill
	mov	dword ptr [ebp - 24], eax       # 4-byte Spill
	jmp	.Lmt_BB15_38
.Lmt_BB15_52:                              #   in Loop: Header=BB15_38 Depth=1
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	edi, eax
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
	.p2align	4, 0x90
.Lmt_BB15_37:                              # %cleanup42
                                        #   in Loop: Header=BB15_38 Depth=1
	inc	esi
	mov	ebx, dword ptr [ebx]
	test	ebx, ebx
	je	.Lmt_BB15_53
.Lmt_BB15_38:                              # %land.lhs.true
                                        # =>This Inner Loop Header: Depth=1
	cmp	eax, ebx
	je	.Lmt_BB15_53
# %bb.39:                               # %land.lhs.true
                                        #   in Loop: Header=BB15_38 Depth=1
	cmp	esi, 256
	jae	.Lmt_BB15_53
# %bb.40:                               # %for.body
                                        #   in Loop: Header=BB15_38 Depth=1
	mov	edx, dword ptr [ebx + 8]
	test	edx, edx
	je	.Lmt_BB15_37
# %bb.41:                               # %lor.lhs.false14
                                        #   in Loop: Header=BB15_38 Depth=1
	cmp	dword ptr [ebx + 12], 0
	jle	.Lmt_BB15_37
# %bb.42:                               # %lor.lhs.false17
                                        #   in Loop: Header=BB15_38 Depth=1
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	mov	ecx, dword ptr [ebx + 16]
	test	ecx, ecx
	je	.Lmt_BB15_46
# %bb.43:                               # %land.lhs.true19
                                        #   in Loop: Header=BB15_38 Depth=1
	cmp	dword ptr [ecx + 140], 0
	jne	.Lmt_BB15_46
# %bb.44:                               # %land.lhs.true22
                                        #   in Loop: Header=BB15_38 Depth=1
	mov	ecx, dword ptr [ecx + 304]
	cmp	ecx, dword ptr [ebx + 20]
	je	.Lmt_BB15_36
	.p2align	4, 0x90
.Lmt_BB15_46:                              # %if.end27
                                        #   in Loop: Header=BB15_38 Depth=1
	mov	eax, edi
	mov	edi, dword ptr [edx + 16]
	mov	edx, dword ptr [edx + 20]
	mov	ecx, edx
	or	ecx, edi
	js	.Lmt_BB15_52
# %bb.47:                               # %land.lhs.true2.i
                                        #   in Loop: Header=BB15_38 Depth=1
	mov	dword ptr [ebp - 20], edx       # 4-byte Spill
	mov	dword ptr [ebp - 44], edi       # 4-byte Spill
	shr	edi, 8
	call	mt_host_width
	cmp	edi, eax
	jge	.Lmt_BB15_35
# %bb.48:                               # %ab_point.exit
                                        #   in Loop: Header=BB15_38 Depth=1
	mov	edi, dword ptr [ebp - 20]       # 4-byte Reload
	shr	edi, 8
	call	mt_host_height
	cmp	edi, eax
	jge	.Lmt_BB15_35
# %bb.49:                               # %if.end33
                                        #   in Loop: Header=BB15_38 Depth=1
	mov	eax, dword ptr [ebp - 44]       # 4-byte Reload
	sub	eax, dword ptr [ebp + 12]
	sar	eax, 13
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	sub	ecx, dword ptr [ebp + 16]
	sar	ecx, 13
	imul	eax, eax
	imul	ecx, ecx
	add	ecx, eax
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
	cmp	ecx, edx
	mov	ecx, ebx
	mov	edi, dword ptr [ebp - 32]       # 4-byte Reload
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
	jl	.Lmt_BB15_51
# %bb.50:                               # %if.end33
                                        #   in Loop: Header=BB15_38 Depth=1
	mov	dword ptr [ebp - 20], edx       # 4-byte Spill
	mov	ecx, dword ptr [ebp - 28]       # 4-byte Reload
.Lmt_BB15_51:                              # %if.end33
                                        #   in Loop: Header=BB15_38 Depth=1
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	mov	dword ptr [ebp - 28], ecx       # 4-byte Spill
	mov	ecx, edx
	jmp	.Lmt_BB15_37
.Lmt_BB15_35:                              #   in Loop: Header=BB15_38 Depth=1
	mov	edi, dword ptr [ebp - 32]       # 4-byte Reload
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
.Lmt_BB15_36:                              # %cleanup42
                                        #   in Loop: Header=BB15_38 Depth=1
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB15_37
.Lmt_BB15_53:                              # %for.cond.cleanup
	mov	eax, dword ptr [ebp - 28]       # 4-byte Reload
	test	eax, eax
	je	.Lmt_BB15_30
# %bb.54:                               # %land.rhs47
	mov	eax, dword ptr [eax + 8]
	sub	esp, 8
	mov	ecx, dword ptr [ebp - 40]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 36]       # 4-byte Reload
	push	dword ptr [ebp + 24]
	push	dword ptr [ebp + 20]
	push	1
	push	dword ptr [eax + 20]
	push	dword ptr [eax + 16]
	push	edi
	call	ab_queue
	add	esp, 76
	jmp	.Lmt_BB15_31
.Lmt_func_end15:
	.size	ab_expand, .Lmt_func_end15-ab_expand
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_facilities
	.type	ab_facilities,@function
ab_facilities:                          # @ab_facilities
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 44
	mov	dword ptr [ebp - 24], edx       # 4-byte Spill
	mov	dword ptr [ebp - 36], ecx       # 4-byte Spill
	mov	eax, dword ptr [ebp + 8]
	lea	ecx, [eax + 58]
	mov	dword ptr [ebp - 52], ecx
	lea	ecx, [eax + 60]
	mov	dword ptr [ebp - 48], ecx
	xor	edx, edx
	xor	ecx, ecx
	test	eax, eax
	setne	cl
	lea	eax, [4*ecx + 58]
	mov	dword ptr [ebp - 44], eax
	sete	dl
	xor	edx, 3
	mov	dword ptr [ebp - 32], edx       # 4-byte Spill
	mov	byte ptr [ebp - 13], 1          # 1-byte Folded Spill
	xor	edi, edi
	jmp	.Lmt_BB16_1
	.p2align	4, 0x90
.Lmt_BB16_18:                              # %ab_build.exit
                                        #   in Loop: Header=BB16_1 Depth=1
	test	byte ptr [ebp - 14], 1          # 1-byte Folded Reload
	mov	edi, dword ptr [ebp - 28]       # 4-byte Reload
	jne	.Lmt_BB16_20
.Lmt_BB16_19:                              # %for.inc
                                        #   in Loop: Header=BB16_1 Depth=1
	inc	edi
	cmp	edi, dword ptr [ebp - 32]       # 4-byte Folded Reload
	setb	byte ptr [ebp - 13]             # 1-byte Folded Spill
	je	.Lmt_BB16_20
.Lmt_BB16_1:                               # %for.body
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB16_3 Depth 2
                                        #     Child Loop BB16_17 Depth 2
	mov	eax, dword ptr [ebp + 4*edi - 52]
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	call	mt_host_sentinel
	mov	ebx, eax
	call	mt_host_head
	test	eax, eax
	mov	ecx, 0
	je	.Lmt_BB16_14
# %bb.2:                                # %land.lhs.true.i.preheader
                                        #   in Loop: Header=BB16_1 Depth=1
	xor	edx, edx
	xor	ecx, ecx
	jmp	.Lmt_BB16_3
	.p2align	4, 0x90
.Lmt_BB16_13:                              # %for.inc.i
                                        #   in Loop: Header=BB16_3 Depth=2
	inc	edx
	mov	eax, dword ptr [eax]
	test	eax, eax
	je	.Lmt_BB16_14
.Lmt_BB16_3:                               # %land.lhs.true.i
                                        #   Parent Loop BB16_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmp	eax, ebx
	je	.Lmt_BB16_14
# %bb.4:                                # %land.lhs.true.i
                                        #   in Loop: Header=BB16_3 Depth=2
	cmp	edx, 598
	ja	.Lmt_BB16_14
# %bb.5:                                # %for.body.i
                                        #   in Loop: Header=BB16_3 Depth=2
	cmp	dword ptr [eax + 140], 0
	jne	.Lmt_BB16_13
# %bb.6:                                # %land.lhs.true2.i.i
                                        #   in Loop: Header=BB16_3 Depth=2
	cmp	dword ptr [eax + 144], 0
	jle	.Lmt_BB16_13
# %bb.7:                                # %land.lhs.true4.i.i
                                        #   in Loop: Header=BB16_3 Depth=2
	cmp	dword ptr [eax + 304], 0
	je	.Lmt_BB16_13
# %bb.8:                                # %land.lhs.true7.i.i
                                        #   in Loop: Header=BB16_3 Depth=2
	mov	esi, dword ptr [ebp - 24]       # 4-byte Reload
	cmp	dword ptr [eax + 20], esi
	jne	.Lmt_BB16_13
# %bb.9:                                # %land.lhs.true10.i.i
                                        #   in Loop: Header=BB16_3 Depth=2
	cmp	dword ptr [eax + 92], 0
	je	.Lmt_BB16_13
# %bb.10:                               # %ab_live.exit.i
                                        #   in Loop: Header=BB16_3 Depth=2
	cmp	dword ptr [eax + 12], 0
	je	.Lmt_BB16_13
# %bb.11:                               # %land.lhs.true5.i
                                        #   in Loop: Header=BB16_3 Depth=2
	mov	esi, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	dword ptr [eax + 16], esi
	jne	.Lmt_BB16_13
# %bb.12:                               # %land.lhs.true7.i
                                        #   in Loop: Header=BB16_3 Depth=2
	cmp	dword ptr [eax + 32], 1
	sbb	ecx, -1
	jmp	.Lmt_BB16_13
	.p2align	4, 0x90
.Lmt_BB16_14:                              # %ab_count.exit
                                        #   in Loop: Header=BB16_1 Depth=1
	mov	eax, dword ptr [ebp + 24]
	cmp	ecx, dword ptr [eax + 40]
	jae	.Lmt_BB16_19
# %bb.15:                               # %land.lhs.true
                                        #   in Loop: Header=BB16_1 Depth=1
	mov	dword ptr [ebp - 28], edi       # 4-byte Spill
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	add	eax, ecx
	mov	dword ptr [ebp - 40], eax       # 4-byte Spill
	mov	byte ptr [ebp - 14], 1          # 1-byte Folded Spill
	xor	esi, esi
	xor	edi, edi
	.p2align	4, 0x90
.Lmt_BB16_17:                              # %for.body.i19
                                        #   Parent Loop BB16_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	mov	eax, dword ptr [ebp - 40]       # 4-byte Reload
	lea	ecx, [eax + edi]
	and	ecx, 7
	mov	eax, esi
	and	eax, 24576
	add	eax, 24576
	mov	ebx, dword ptr [4*ecx + ab_build.dx]
	imul	ebx, eax
	imul	eax, dword ptr [4*ecx + ab_build.dy]
	add	ebx, dword ptr [ebp + 12]
	add	eax, dword ptr [ebp + 16]
	sub	esp, 8
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 24]       # 4-byte Reload
	push	dword ptr [ebp + 24]
	push	dword ptr [ebp + 20]
	push	0
	push	eax
	push	ebx
	push	dword ptr [ebp - 20]            # 4-byte Folded Reload
	call	ab_queue
	add	esp, 32
	test	eax, eax
	jne	.Lmt_BB16_18
# %bb.16:                               # %for.cond.i
                                        #   in Loop: Header=BB16_17 Depth=2
	cmp	edi, 23
	lea	edi, [edi + 1]
	setb	byte ptr [ebp - 14]             # 1-byte Folded Spill
	add	esi, 1024
	cmp	edi, 24
	jne	.Lmt_BB16_17
	jmp	.Lmt_BB16_18
.Lmt_BB16_20:                              # %cleanup
	movzx	eax, byte ptr [ebp - 13]        # 1-byte Folded Reload
	and	eax, 1
	add	esp, 44
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end16:
	.size	ab_facilities, .Lmt_func_end16-ab_facilities
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_build
	.type	ab_build,@function
ab_build:                               # @ab_build
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 28
	mov	dword ptr [ebp - 24], ecx       # 4-byte Spill
	mov	byte ptr [ebp - 13], 1          # 1-byte Folded Spill
	mov	eax, dword ptr [ebp + 8]
	mov	dword ptr [ebp - 28], edx       # 4-byte Spill
	add	eax, edx
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	xor	esi, esi
	xor	edi, edi
	.p2align	4, 0x90
.Lmt_BB17_2:                               # %for.body
                                        # =>This Inner Loop Header: Depth=1
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	lea	ecx, [eax + edi]
	and	ecx, 7
	mov	eax, esi
	and	eax, 24576
	add	eax, 24576
	mov	ebx, dword ptr [4*ecx + ab_build.dx]
	imul	ebx, eax
	imul	eax, dword ptr [4*ecx + ab_build.dy]
	add	ebx, dword ptr [ebp + 12]
	add	eax, dword ptr [ebp + 16]
	sub	esp, 8
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 28]       # 4-byte Reload
	push	dword ptr [ebp + 24]
	push	dword ptr [ebp + 20]
	push	0
	push	eax
	push	ebx
	push	dword ptr [ebp + 8]
	call	ab_queue
	add	esp, 32
	test	eax, eax
	jne	.Lmt_BB17_3
# %bb.1:                                # %for.cond
                                        #   in Loop: Header=BB17_2 Depth=1
	cmp	edi, 23
	lea	edi, [edi + 1]
	setb	byte ptr [ebp - 13]             # 1-byte Folded Spill
	add	esi, 1024
	cmp	edi, 24
	jne	.Lmt_BB17_2
.Lmt_BB17_3:                               # %cleanup9
	movzx	eax, byte ptr [ebp - 13]        # 1-byte Folded Reload
	and	eax, 1
	add	esp, 28
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end17:
	.size	ab_build, .Lmt_func_end17-ab_build
                                        # -- End function
	.globl	mt_target_bind                  # -- Begin function mt_target_bind
	.p2align	4, 0x90
	.type	mt_target_bind,@function
mt_target_bind:                         # @mt_target_bind
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	edi
	push	esi
	mov	esi, dword ptr [ebp + 8]
	test	esi, esi
	je	.Lmt_BB18_9
# %bb.1:                                # %entry
	mov	edi, dword ptr [ebp + 12]
	test	edi, edi
	je	.Lmt_BB18_9
# %bb.2:                                # %lor.lhs.false2
	call	targets_ensure
	test	eax, eax
	je	.Lmt_BB18_9
# %bb.3:                                # %for.cond.preheader
	mov	ecx, dword ptr [mt_ref_count]
	test	ecx, ecx
	je	.Lmt_BB18_9
# %bb.4:                                # %for.body.preheader
	xor	eax, eax
	.p2align	4, 0x90
.Lmt_BB18_5:                               # %for.body
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [4*eax + mt_refs], edi
	je	.Lmt_BB18_6
# %bb.8:                                # %for.inc
                                        #   in Loop: Header=BB18_5 Depth=1
	inc	eax
	cmp	ecx, eax
	jne	.Lmt_BB18_5
	jmp	.Lmt_BB18_9
.Lmt_BB18_6:                               # %if.then5
	cmp	dword ptr [4*eax + mt_ids], 0
	jne	.Lmt_BB18_9
# %bb.7:                                # %if.then8
	mov	dword ptr [4*eax + mt_ids], esi
.Lmt_BB18_9:                               # %for.end
	pop	esi
	pop	edi
	pop	ebp
	ret
.Lmt_func_end18:
	.size	mt_target_bind, .Lmt_func_end18-mt_target_bind
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function targets_ensure
	.type	targets_ensure,@function
targets_ensure:                         # @targets_ensure
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 76
	call	mt_host_toc
	mov	esi, eax
	mov	dword ptr [ebp - 68], 0
	call	mt_host_data
	mov	edi, eax
	xor	eax, eax
	test	esi, esi
	je	.Lmt_BB19_47
# %bb.1:                                # %if.end
	cmp	byte ptr [mt_target_ready], 1
	jne	.Lmt_BB19_3
# %bb.2:                                # %if.then3
	cmp	dword ptr [mt_target_toc], esi
	sete	al
	and	al, byte ptr [mt_target_ok]
	movzx	eax, al
	jmp	.Lmt_BB19_47
.Lmt_BB19_3:                               # %if.end5
	mov	byte ptr [mt_target_ready], 1
	mov	dword ptr [mt_target_toc], esi
	lea	eax, [ebp - 68]
	mov	dword ptr [esp], eax
	call	mt_host_target_asset
	test	eax, eax
	je	.Lmt_BB19_43
# %bb.4:                                # %if.end9
	mov	ebx, eax
	test	edi, edi
	mov	eax, 0
	je	.Lmt_BB19_47
# %bb.5:                                # %if.end9
	mov	edx, dword ptr [ebp - 68]
	cmp	edx, 16
	jb	.Lmt_BB19_47
# %bb.6:                                # %lor.lhs.false12
	cmp	dword ptr [ebx], 1414476107
	jne	.Lmt_BB19_47
# %bb.7:                                # %lor.lhs.false14
	cmp	dword ptr [ebx + 4], 1
	jne	.Lmt_BB19_47
# %bb.8:                                # %lor.lhs.false17
	mov	ecx, dword ptr [ebx + 8]
	test	cl, 3
	jne	.Lmt_BB19_47
# %bb.9:                                # %lor.lhs.false17
	mov	dword ptr [ebp - 40], ecx       # 4-byte Spill
	add	ecx, -16
	cmp	ecx, 17152
	ja	.Lmt_BB19_47
# %bb.10:                               # %lor.lhs.false17
	mov	ecx, dword ptr [ebp - 40]       # 4-byte Reload
	cmp	ecx, edx
	ja	.Lmt_BB19_47
# %bb.11:                               # %lor.lhs.false29
	mov	ecx, dword ptr [ebx + 12]
	lea	edx, [ecx - 65]
	cmp	edx, -64
	jb	.Lmt_BB19_47
# %bb.12:                               # %for.body45.lr.ph
	mov	edx, dword ptr [ebp - 40]       # 4-byte Reload
	mov	eax, edx
	xor	eax, -844532783
	imul	eax, eax, 16777619
	xor	ecx, eax
	imul	eax, ecx, 16777619
	mov	dword ptr [ebp - 32], eax       # 4-byte Spill
	shr	edx, 2
	mov	eax, dword ptr [mt_ref_count]
	mov	dword ptr [ebp - 44], eax       # 4-byte Spill
	mov	eax, dword ptr [mt_member_count]
	mov	dword ptr [ebp - 36], eax       # 4-byte Spill
	lea	eax, [edi + 4]
	mov	dword ptr [ebp - 76], eax       # 4-byte Spill
	add	esi, -60
	xor	eax, eax
	mov	dword ptr [ebp - 20], 4         # 4-byte Folded Spill
	mov	dword ptr [ebp - 24], 0         # 4-byte Folded Spill
	mov	dword ptr [ebp - 40], edx       # 4-byte Spill
.Lmt_BB19_13:                              # %for.body45
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB19_23 Depth 2
                                        #     Child Loop BB19_25 Depth 2
                                        #       Child Loop BB19_33 Depth 3
                                        #       Child Loop BB19_45 Depth 3
	mov	ecx, edx
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	sub	ecx, edx
	cmp	ecx, 3
	jb	.Lmt_BB19_47
# %bb.14:                               # %if.end48
                                        #   in Loop: Header=BB19_13 Depth=1
	mov	ecx, edx
	mov	edx, dword ptr [ebx + 4*edx]
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	test	edx, edx
	je	.Lmt_BB19_47
# %bb.15:                               # %if.end48
                                        #   in Loop: Header=BB19_13 Depth=1
	mov	edx, ecx
	mov	ecx, dword ptr [ebx + 4*ecx + 4]
	test	ecx, ecx
	je	.Lmt_BB19_47
# %bb.16:                               # %if.end48
                                        #   in Loop: Header=BB19_13 Depth=1
	mov	dword ptr [ebp - 28], ecx       # 4-byte Spill
	cmp	ecx, 599
	ja	.Lmt_BB19_47
# %bb.17:                               # %if.end48
                                        #   in Loop: Header=BB19_13 Depth=1
	mov	ecx, dword ptr [ebx + 4*edx + 8]
	mov	dword ptr [ebp - 52], ecx       # 4-byte Spill
	cmp	ecx, 1
	ja	.Lmt_BB19_47
# %bb.18:                               # %if.end48
                                        #   in Loop: Header=BB19_13 Depth=1
	add	edx, 3
	mov	ecx, dword ptr [ebp - 40]       # 4-byte Reload
	mov	dword ptr [ebp - 20], edx       # 4-byte Spill
	sub	ecx, edx
	mov	edx, dword ptr [ebp - 28]       # 4-byte Reload
	cmp	ecx, edx
	jb	.Lmt_BB19_47
# %bb.19:                               # %if.end48
                                        #   in Loop: Header=BB19_13 Depth=1
	mov	dword ptr [ebp - 48], ebx       # 4-byte Spill
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
	add	ecx, edx
	cmp	ecx, 4096
	ja	.Lmt_BB19_47
# %bb.20:                               # %for.cond69.preheader
                                        #   in Loop: Header=BB19_13 Depth=1
	cmp	dword ptr [ebp - 24], 0         # 4-byte Folded Reload
	je	.Lmt_BB19_24
# %bb.21:                               # %for.body72.preheader
                                        #   in Loop: Header=BB19_13 Depth=1
	mov	ebx, offset mt_groups
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
.Lmt_BB19_23:                              # %for.body72
                                        #   Parent Loop BB19_13 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [ebx], edx
	je	.Lmt_BB19_47
# %bb.22:                               # %for.cond69
                                        #   in Loop: Header=BB19_23 Depth=2
	add	ebx, 16
	dec	ecx
	jne	.Lmt_BB19_23
.Lmt_BB19_24:                              # %for.body95.lr.ph
                                        #   in Loop: Header=BB19_13 Depth=1
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
	shl	ecx, 4
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	dword ptr [ecx + mt_groups], edx
	mov	edx, dword ptr [ebp - 36]       # 4-byte Reload
	mov	dword ptr [ecx + mt_groups+4], edx
	mov	edx, dword ptr [ebp - 28]       # 4-byte Reload
	mov	dword ptr [ecx + mt_groups+8], edx
	mov	ebx, dword ptr [ebp - 52]       # 4-byte Reload
	mov	dword ptr [ecx + mt_groups+12], ebx
	mov	ecx, dword ptr [ebp - 32]       # 4-byte Reload
	xor	ecx, dword ptr [ebp - 16]       # 4-byte Folded Reload
	imul	ecx, ecx, 16777619
	xor	ecx, edx
	imul	ecx, ecx, 16777619
	xor	ecx, ebx
	imul	ecx, ecx, 16777619
	mov	dword ptr [ebp - 32], ecx       # 4-byte Spill
	mov	ebx, dword ptr [ebp - 20]       # 4-byte Reload
	add	edx, ebx
	mov	dword ptr [ebp - 28], edx       # 4-byte Spill
	mov	edx, dword ptr [ebp - 36]       # 4-byte Reload
	lea	ecx, [4*edx + mt_members]
	mov	dword ptr [ebp - 72], ecx       # 4-byte Spill
	mov	dword ptr [ebp - 60], 0         # 4-byte Folded Spill
	mov	ecx, dword ptr [ebp - 44]       # 4-byte Reload
	mov	dword ptr [ebp - 56], ecx       # 4-byte Spill
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	jmp	.Lmt_BB19_25
.Lmt_BB19_39:                              # %for.inc150
                                        #   in Loop: Header=BB19_25 Depth=2
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	dword ptr [4*ecx + mt_members], edx
	mov	ebx, dword ptr [ebp - 20]       # 4-byte Reload
	inc	ebx
	lea	edx, [ecx + 1]
	mov	dword ptr [mt_member_count], edx
	mov	ecx, dword ptr [ebp - 64]       # 4-byte Reload
	sub	ecx, edi
	xor	ecx, dword ptr [ebp - 32]       # 4-byte Folded Reload
	imul	ecx, ecx, 16777619
	mov	dword ptr [ebp - 32], ecx       # 4-byte Spill
	inc	dword ptr [ebp - 60]            # 4-byte Folded Spill
	cmp	ebx, dword ptr [ebp - 28]       # 4-byte Folded Reload
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	je	.Lmt_BB19_40
.Lmt_BB19_25:                              # %for.body95
                                        #   Parent Loop BB19_13 Depth=1
                                        # =>  This Loop Header: Depth=2
                                        #       Child Loop BB19_33 Depth 3
                                        #       Child Loop BB19_45 Depth 3
	mov	ecx, dword ptr [ebp - 48]       # 4-byte Reload
	mov	ecx, dword ptr [ecx + 4*ebx]
	cmp	ecx, dword ptr [ebp - 76]       # 4-byte Folded Reload
	jb	.Lmt_BB19_46
# %bb.26:                               # %for.body95
                                        #   in Loop: Header=BB19_25 Depth=2
	cmp	ecx, esi
	ja	.Lmt_BB19_46
# %bb.27:                               # %lor.lhs.false103
                                        #   in Loop: Header=BB19_25 Depth=2
	cmp	dword ptr [ebp - 52], 0         # 4-byte Folded Reload
	je	.Lmt_BB19_29
# %bb.28:                               # %land.lhs.true
                                        #   in Loop: Header=BB19_25 Depth=2
	mov	edx, ecx
	mov	ecx, dword ptr [ecx]
	and	ecx, -2
	cmp	ecx, 2
	mov	ecx, edx
	jne	.Lmt_BB19_46
.Lmt_BB19_29:                              # %if.end109
                                        #   in Loop: Header=BB19_25 Depth=2
	mov	dword ptr [ebp - 20], ebx       # 4-byte Spill
	mov	ebx, dword ptr [ebp - 56]       # 4-byte Reload
	test	ebx, ebx
	mov	dword ptr [ebp - 64], ecx       # 4-byte Spill
	je	.Lmt_BB19_30
# %bb.32:                               # %for.body112.preheader
                                        #   in Loop: Header=BB19_25 Depth=2
	xor	edx, edx
.Lmt_BB19_33:                              # %for.body112
                                        #   Parent Loop BB19_13 Depth=1
                                        #     Parent Loop BB19_25 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	cmp	dword ptr [4*edx + mt_refs], ecx
	je	.Lmt_BB19_31
# %bb.34:                               # %for.inc117
                                        #   in Loop: Header=BB19_33 Depth=3
	inc	edx
	cmp	ebx, edx
	jne	.Lmt_BB19_33
# %bb.35:                               #   in Loop: Header=BB19_25 Depth=2
	mov	edx, ebx
	jmp	.Lmt_BB19_36
.Lmt_BB19_30:                              #   in Loop: Header=BB19_25 Depth=2
	xor	edx, edx
.Lmt_BB19_31:                              # %for.end119
                                        #   in Loop: Header=BB19_25 Depth=2
	cmp	edx, ebx
	jne	.Lmt_BB19_38
.Lmt_BB19_36:                              # %if.then121
                                        #   in Loop: Header=BB19_25 Depth=2
	cmp	ebx, 598
	ja	.Lmt_BB19_46
# %bb.37:                               # %if.end124
                                        #   in Loop: Header=BB19_25 Depth=2
	lea	ecx, [ebx + 1]
	mov	dword ptr [ebp - 44], ecx       # 4-byte Spill
	mov	dword ptr [mt_ref_count], ecx
	mov	ecx, dword ptr [ebp - 64]       # 4-byte Reload
	mov	dword ptr [4*ebx + mt_refs], ecx
	mov	ecx, dword ptr [ebp - 44]       # 4-byte Reload
	mov	dword ptr [ebp - 56], ecx       # 4-byte Spill
.Lmt_BB19_38:                              # %if.end127
                                        #   in Loop: Header=BB19_25 Depth=2
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [ebp - 36], ecx       # 4-byte Folded Reload
	mov	ebx, dword ptr [ebp - 72]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 60]       # 4-byte Reload
	jae	.Lmt_BB19_39
.Lmt_BB19_45:                              # %for.body132
                                        #   Parent Loop BB19_13 Depth=1
                                        #     Parent Loop BB19_25 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	cmp	dword ptr [ebx], edx
	je	.Lmt_BB19_46
# %bb.44:                               # %for.cond129
                                        #   in Loop: Header=BB19_45 Depth=3
	add	ebx, 4
	dec	ecx
	jne	.Lmt_BB19_45
	jmp	.Lmt_BB19_39
.Lmt_BB19_40:                              # %for.inc161
                                        #   in Loop: Header=BB19_13 Depth=1
	inc	dword ptr [ebp - 24]            # 4-byte Folded Spill
	mov	ebx, dword ptr [ebp - 48]       # 4-byte Reload
	mov	ecx, dword ptr [ebx + 12]
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
	cmp	ecx, dword ptr [ebp - 16]       # 4-byte Folded Reload
	mov	ecx, dword ptr [ebp - 28]       # 4-byte Reload
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
	mov	dword ptr [ebp - 36], edx       # 4-byte Spill
	mov	edx, dword ptr [ebp - 40]       # 4-byte Reload
	jb	.Lmt_BB19_13
# %bb.41:                               # %cleanup163
	mov	esi, dword ptr [ebp - 16]       # 4-byte Reload
	xor	eax, eax
	cmp	ecx, edx
	jne	.Lmt_BB19_47
# %bb.42:                               # %if.end168
	mov	dword ptr [mt_group_count], esi
	mov	eax, dword ptr [ebp - 32]       # 4-byte Reload
	mov	dword ptr [mt_target_hash], eax
.Lmt_BB19_43:                              # %cleanup174
	mov	byte ptr [mt_target_ok], 1
	mov	eax, 1
.Lmt_BB19_47:                              # %cleanup174
	add	esp, 76
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB19_46:
	xor	eax, eax
	jmp	.Lmt_BB19_47
.Lmt_func_end19:
	.size	targets_ensure, .Lmt_func_end19-targets_ensure
                                        # -- End function
	.globl	mt_target_suppresses            # -- Begin function mt_target_suppresses
	.p2align	4, 0x90
	.type	mt_target_suppresses,@function
mt_target_suppresses:                   # @mt_target_suppresses
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	mov	eax, dword ptr [ebp + 8]
	xor	esi, esi
	test	eax, eax
	je	.Lmt_BB20_23
# %bb.1:                                # %lor.lhs.false
	call	targets_ensure
	test	eax, eax
	je	.Lmt_BB20_23
# %bb.2:                                # %lor.lhs.false
	cmp	dword ptr [mt_group_count], 0
	je	.Lmt_BB20_23
# %bb.3:                                # %for.body.preheader
	xor	esi, esi
	jmp	.Lmt_BB20_4
	.p2align	4, 0x90
.Lmt_BB20_21:                              # %for.inc19
                                        #   in Loop: Header=BB20_4 Depth=1
	inc	esi
	cmp	esi, dword ptr [mt_group_count]
	jae	.Lmt_BB20_22
.Lmt_BB20_4:                               # %for.body
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB20_8 Depth 2
                                        #       Child Loop BB20_11 Depth 3
                                        #     Child Loop BB20_19 Depth 2
	mov	ebx, esi
	shl	ebx, 4
	test	byte ptr [ebx + mt_groups+12], 1
	je	.Lmt_BB20_21
# %bb.5:                                # %lor.lhs.false3
                                        #   in Loop: Header=BB20_4 Depth=1
	mov	edi, dword ptr [ebx + mt_groups]
	call	ensure
	test	eax, eax
	je	.Lmt_BB20_21
# %bb.6:                                # %for.cond.preheader.i
                                        #   in Loop: Header=BB20_4 Depth=1
	mov	eax, dword ptr [mt_state+16]
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	test	eax, eax
	je	.Lmt_BB20_21
# %bb.7:                                # %for.body.i.preheader
                                        #   in Loop: Header=BB20_4 Depth=1
	mov	dword ptr [ebp - 16], ebx       # 4-byte Spill
	xor	edx, edx
	mov	cl, 1
	jmp	.Lmt_BB20_8
	.p2align	4, 0x90
.Lmt_BB20_14:                              # %for.inc20.i
                                        #   in Loop: Header=BB20_8 Depth=2
	inc	edx
	cmp	edx, dword ptr [ebp - 20]       # 4-byte Folded Reload
	setb	cl
	je	.Lmt_BB20_15
.Lmt_BB20_8:                               # %for.body.i
                                        #   Parent Loop BB20_4 Depth=1
                                        # =>  This Loop Header: Depth=2
                                        #       Child Loop BB20_11 Depth 3
	mov	eax, dword ptr [4*edx + mt_rules]
	test	byte ptr [eax + 4], 1
	je	.Lmt_BB20_14
# %bb.9:                                # %for.cond5.preheader.i
                                        #   in Loop: Header=BB20_8 Depth=2
	mov	ebx, dword ptr [eax + 12]
	test	ebx, ebx
	je	.Lmt_BB20_14
# %bb.10:                               # %for.body9.i.preheader
                                        #   in Loop: Header=BB20_8 Depth=2
	add	eax, 36
	jmp	.Lmt_BB20_11
	.p2align	4, 0x90
.Lmt_BB20_13:                              # %for.inc.i
                                        #   in Loop: Header=BB20_11 Depth=3
	add	eax, 32
	dec	ebx
	je	.Lmt_BB20_14
.Lmt_BB20_11:                              # %for.body9.i
                                        #   Parent Loop BB20_4 Depth=1
                                        #     Parent Loop BB20_8 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	cmp	dword ptr [eax - 4], 7
	jne	.Lmt_BB20_13
# %bb.12:                               # %land.lhs.true.i
                                        #   in Loop: Header=BB20_11 Depth=3
	cmp	dword ptr [eax], edi
	jne	.Lmt_BB20_13
.Lmt_BB20_15:                              # %target_group_enabled.exit
                                        #   in Loop: Header=BB20_4 Depth=1
	test	cl, 1
	mov	edi, dword ptr [ebp + 8]
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	je	.Lmt_BB20_21
# %bb.16:                               # %for.cond8.preheader
                                        #   in Loop: Header=BB20_4 Depth=1
	mov	eax, dword ptr [ecx + mt_groups+8]
	test	eax, eax
	je	.Lmt_BB20_21
# %bb.17:                               # %for.body11.lr.ph
                                        #   in Loop: Header=BB20_4 Depth=1
	mov	ecx, dword ptr [ecx + mt_groups+4]
	lea	ecx, [4*ecx + mt_members]
	.p2align	4, 0x90
.Lmt_BB20_19:                              # %for.body11
                                        #   Parent Loop BB20_4 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	mov	edx, dword ptr [ecx]
	cmp	dword ptr [4*edx + mt_ids], edi
	je	.Lmt_BB20_20
# %bb.18:                               # %for.cond8
                                        #   in Loop: Header=BB20_19 Depth=2
	add	ecx, 4
	dec	eax
	jne	.Lmt_BB20_19
	jmp	.Lmt_BB20_21
.Lmt_BB20_20:
	mov	esi, 1
	jmp	.Lmt_BB20_23
.Lmt_BB20_22:
	xor	esi, esi
.Lmt_BB20_23:                              # %return
	mov	eax, esi
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end20:
	.size	mt_target_suppresses, .Lmt_func_end20-mt_target_suppresses
                                        # -- End function
	.globl	mt_guard_stock_block            # -- Begin function mt_guard_stock_block
	.p2align	4, 0x90
	.type	mt_guard_stock_block,@function
mt_guard_stock_block:                   # @mt_guard_stock_block
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	xor	esi, esi
	cmp	byte ptr [mt_guard_present], 1
	jne	.Lmt_BB21_19
# %bb.1:                                # %entry
	test	byte ptr [mt_valid], 1
	je	.Lmt_BB21_19
# %bb.2:                                # %entry
	test	byte ptr [mt_failed], 1
	jne	.Lmt_BB21_19
# %bb.3:                                # %entry
	cmp	dword ptr [mt_state+28], 0
	jne	.Lmt_BB21_19
# %bb.4:                                # %lor.lhs.false6
	call	mt_host_active
	test	eax, eax
	je	.Lmt_BB21_19
# %bb.5:                                # %lor.lhs.false8
	mov	eax, dword ptr [ebp + 8]
	test	eax, eax
	je	.Lmt_BB21_19
# %bb.6:                                # %lor.lhs.false8
	mov	ecx, dword ptr [ebp + 12]
	add	ecx, -1523
	cmp	ecx, 1
	ja	.Lmt_BB21_19
# %bb.7:                                # %if.end
	mov	edx, dword ptr [eax + 60]
	test	edx, edx
	je	.Lmt_BB21_19
# %bb.8:                                # %lor.lhs.false13
	cmp	dword ptr [edx + 12], eax
	jne	.Lmt_BB21_19
# %bb.9:                                # %for.cond.preheader
	xor	edi, edi
	mov	bl, 1
	mov	esi, offset mt_guard_units+16
	jmp	.Lmt_BB21_10
	.p2align	4, 0x90
.Lmt_BB21_17:                              # %if.end41
                                        #   in Loop: Header=BB21_10 Depth=1
	cmp	edi, 598
	lea	edi, [edi + 1]
	setb	bl
	add	esi, 32
	cmp	edi, 599
	je	.Lmt_BB21_18
.Lmt_BB21_10:                              # %for.body
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [esi - 16], edx
	jne	.Lmt_BB21_17
# %bb.11:                               # %land.lhs.true21
                                        #   in Loop: Header=BB21_10 Depth=1
	mov	eax, dword ptr [esi - 12]
	cmp	eax, dword ptr [edx + 304]
	jne	.Lmt_BB21_17
# %bb.12:                               # %land.lhs.true24
                                        #   in Loop: Header=BB21_10 Depth=1
	mov	eax, dword ptr [esi]
	cmp	eax, dword ptr [edx + 20]
	jne	.Lmt_BB21_17
# %bb.13:                               # %land.lhs.true27
                                        #   in Loop: Header=BB21_10 Depth=1
	mov	ecx, dword ptr [esi - 4]
	cmp	ecx, dword ptr [edx + 16]
	jne	.Lmt_BB21_17
# %bb.14:                               # %land.lhs.true30
                                        #   in Loop: Header=BB21_10 Depth=1
	mov	ecx, dword ptr [esi - 8]
	cmp	dword ptr [4*ecx + mt_guard_active], 0
	je	.Lmt_BB21_17
# %bb.15:                               # %land.lhs.true33
                                        #   in Loop: Header=BB21_10 Depth=1
	mov	dword ptr [esp], eax
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	call	mt_host_guard_ai
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	test	eax, eax
	je	.Lmt_BB21_17
# %bb.16:                               # %land.lhs.true37
                                        #   in Loop: Header=BB21_10 Depth=1
	mov	dword ptr [esp], edx
	call	mt_host_order_eligible
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	test	eax, eax
	je	.Lmt_BB21_17
.Lmt_BB21_18:                              # %cleanup42
	movzx	esi, bl
	and	esi, 1
.Lmt_BB21_19:                              # %return
	mov	eax, esi
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end21:
	.size	mt_guard_stock_block, .Lmt_func_end21-mt_guard_stock_block
                                        # -- End function
	.globl	mt_reset                        # -- Begin function mt_reset
	.p2align	4, 0x90
	.type	mt_reset,@function
mt_reset:                               # @mt_reset
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	mov	eax, -19168
	.p2align	4, 0x90
.Lmt_BB22_1:                               # %for.body.i.i
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [eax + mt_guard_units+19168], 0
	add	eax, 4
	jne	.Lmt_BB22_1
# %bb.2:                                # %for.body.i1.i.preheader
	mov	eax, -256
	.p2align	4, 0x90
.Lmt_BB22_3:                               # %for.body.i1.i
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [eax + mt_guard_active+256], 0
	add	eax, 4
	jne	.Lmt_BB22_3
# %bb.4:                                # %for.body.i7.i.preheader
	mov	eax, -256
	.p2align	4, 0x90
.Lmt_BB22_5:                               # %for.body.i7.i
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [eax + mt_guard_count+256], 0
	add	eax, 4
	jne	.Lmt_BB22_5
# %bb.6:                                # %clear_words.exit12.i
	mov	byte ptr [mt_guard_present], 0
	mov	eax, -256
	.p2align	4, 0x90
.Lmt_BB22_7:                               # %for.body.i13.i
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [eax + mt_guard_recruit+256], 0
	add	eax, 4
	jne	.Lmt_BB22_7
# %bb.8:                                # %guard_reset.exit
	mov	dword ptr [mh_binding_hash], 0
	mov	byte ptr [mh_uses_bindings], 0
	mov	byte ptr [mh_goals_ready], 0
	mov	dword ptr [mh_version], 0
	mov	byte ptr [mh_present], 0
	mov	byte ptr [mh_bad], 0
	mov	dword ptr [mh_flags], 0
	mov	dword ptr [mh_toc], 0
	mov	byte ptr [mh_checked], 0
	mov	byte ptr [ap_initialized], 0
	mov	dword ptr [ap_state], 0
	mov	dword ptr [ap_state+4], 0
	mov	dword ptr [ap_state+8], 0
	mov	dword ptr [ap_state+12], 0
	mov	dword ptr [ap_state+16], 0
	mov	dword ptr [ap_state+20], 0
	mov	dword ptr [ap_state+24], 0
	mov	dword ptr [ap_state+28], 0
	mov	dword ptr [ap_state+32], 0
	mov	dword ptr [ap_state+36], 0
	mov	dword ptr [ap_state+40], 0
	mov	dword ptr [ap_state+44], 0
	mov	dword ptr [ap_state+48], 0
	mov	dword ptr [ap_state+52], 0
	mov	dword ptr [ap_state+56], 0
	mov	dword ptr [ap_state+60], 0
	mov	dword ptr [ap_state+64], 0
	mov	dword ptr [ap_state+68], 0
	mov	dword ptr [ap_state+72], 0
	mov	dword ptr [ap_state+76], 0
	mov	dword ptr [ap_state+80], 0
	mov	dword ptr [ap_state+84], 0
	mov	dword ptr [ap_state+88], 0
	mov	dword ptr [ap_state+92], 0
	mov	dword ptr [ap_state+96], 0
	mov	dword ptr [ap_state+100], 0
	mov	dword ptr [ap_state+104], 0
	mov	dword ptr [ap_state+108], 0
	mov	dword ptr [ap_state+112], 0
	mov	dword ptr [ap_state+116], 0
	mov	dword ptr [ap_state+120], 0
	mov	dword ptr [ap_state+124], 0
	mov	dword ptr [ap_state+128], 0
	mov	byte ptr [ab_initialized], 0
	mov	dword ptr [ab_state], 0
	mov	dword ptr [ab_state+4], 0
	mov	dword ptr [ab_state+8], 0
	mov	dword ptr [ab_state+12], 0
	mov	dword ptr [ab_state+16], 0
	mov	dword ptr [ab_state+20], 0
	mov	dword ptr [ab_state+24], 0
	mov	dword ptr [ab_state+28], 0
	mov	dword ptr [ab_state+32], 0
	mov	dword ptr [ab_state+36], 0
	mov	dword ptr [ab_state+40], 0
	mov	dword ptr [ab_state+44], 0
	mov	dword ptr [ab_state+48], 0
	mov	dword ptr [ab_state+52], 0
	mov	dword ptr [ab_state+56], 0
	mov	dword ptr [ab_state+60], 0
	mov	dword ptr [ab_state+64], 0
	mov	dword ptr [ab_state+68], 0
	mov	dword ptr [ab_state+72], 0
	mov	dword ptr [ab_state+76], 0
	mov	dword ptr [ab_state+80], 0
	mov	dword ptr [ab_state+84], 0
	mov	dword ptr [ab_state+88], 0
	mov	dword ptr [ab_state+92], 0
	mov	dword ptr [ab_state+96], 0
	mov	dword ptr [ab_state+100], 0
	mov	dword ptr [ab_state+104], 0
	mov	dword ptr [ab_state+108], 0
	mov	dword ptr [ab_state+112], 0
	mov	dword ptr [ab_state+116], 0
	mov	dword ptr [ab_state+120], 0
	mov	dword ptr [ab_state+124], 0
	mov	dword ptr [ab_state+128], 0
	mov	dword ptr [mt_target_hash], 0
	mov	byte ptr [mt_target_ok], 0
	mov	byte ptr [mt_target_ready], 0
	mov	dword ptr [mt_target_toc], 0
	mov	dword ptr [mt_member_count], 0
	mov	dword ptr [mt_ref_count], 0
	mov	dword ptr [mt_group_count], 0
	mov	eax, -2396
	.p2align	4, 0x90
.Lmt_BB22_9:                               # %for.body.i.i1
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [eax + mt_ids+2396], 0
	add	eax, 4
	jne	.Lmt_BB22_9
# %bb.10:                               # %for.body.i.preheader
	mov	eax, -2168
	.p2align	4, 0x90
.Lmt_BB22_11:                              # %for.body.i
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [eax + mt_state+2168], 0
	add	eax, 4
	jne	.Lmt_BB22_11
# %bb.12:                               # %for.body.i6.preheader
	mov	eax, -3352
	.p2align	4, 0x90
.Lmt_BB22_13:                              # %for.body.i6
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [eax + mt_values+3352], 0
	add	eax, 4
	jne	.Lmt_BB22_13
# %bb.14:                               # %clear_words.exit11
	mov	dword ptr [mt_version], 0
	mov	dword ptr [mt_seen_toc], 0
	mov	dword ptr [mt_has_terminal], 0
	mov	byte ptr [mt_failed], 0
	mov	byte ptr [mt_valid], 0
	mov	byte ptr [mt_initialized], 0
	mov	byte ptr [mt_convoy_started], 0
	mov	dword ptr [mt_has_convoy], 0
	mov	byte ptr [mt_engine_uses_areas], 0
	mov	dword ptr [mt_area_hash], 0
	mov	byte ptr [mt_area_valid], 0
	mov	byte ptr [mt_area_ready], 0
	mov	dword ptr [mt_area_count], 0
	pop	ebp
	ret
.Lmt_func_end22:
	.size	mt_reset, .Lmt_func_end22-mt_reset
                                        # -- End function
	.globl	mt_load_failed                  # -- Begin function mt_load_failed
	.p2align	4, 0x90
	.type	mt_load_failed,@function
mt_load_failed:                         # @mt_load_failed
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	sub	esp, 8
	call	ensure
	mov	byte ptr [mt_failed], 1
	mov	dword ptr [mt_state+28], 1
	mov	dword ptr [mt_state+24], 0
	add	esp, 8
	pop	ebp
	ret
.Lmt_func_end23:
	.size	mt_load_failed, .Lmt_func_end23-mt_load_failed
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ensure
	.type	ensure,@function
ensure:                                 # @ensure
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 60
	call	mt_host_toc
	mov	ecx, eax
	mov	dword ptr [ebp - 48], 0
	xor	eax, eax
	cmp	byte ptr [mt_failed], 0
	jne	.Lmt_BB24_68
# %bb.1:                                # %entry
	test	ecx, ecx
	je	.Lmt_BB24_68
# %bb.2:                                # %if.end
	cmp	byte ptr [mt_initialized], 1
	jne	.Lmt_BB24_5
# %bb.3:                                # %if.then3
	cmp	dword ptr [mt_seen_toc], ecx
	jne	.Lmt_BB24_65
# %bb.4:                                # %if.end5
	movzx	eax, byte ptr [mt_valid]
	jmp	.Lmt_BB24_68
.Lmt_BB24_5:                               # %if.end6
	mov	byte ptr [mt_initialized], 1
	mov	dword ptr [mt_seen_toc], ecx
	call	targets_ensure
	test	eax, eax
	je	.Lmt_BB24_66
# %bb.6:                                # %if.end10
	lea	eax, [ebp - 48]
	mov	dword ptr [esp], eax
	call	mt_host_asset
	test	eax, eax
	je	.Lmt_BB24_67
# %bb.7:                                # %if.end10
	mov	ecx, eax
	mov	edi, dword ptr [ebp - 48]
	cmp	edi, 16
	mov	eax, 0
	jb	.Lmt_BB24_68
# %bb.8:                                # %lor.lhs.false15
	cmp	dword ptr [ecx], 1196699979
	jne	.Lmt_BB24_68
# %bb.9:                                # %lor.lhs.false17
	mov	esi, dword ptr [ecx + 4]
	lea	edx, [esi - 1]
	cmp	edx, 1
	ja	.Lmt_BB24_68
# %bb.10:                               # %lor.lhs.false22
	mov	edx, dword ptr [ecx + 8]
	cmp	edx, 16
	jb	.Lmt_BB24_68
# %bb.11:                               # %lor.lhs.false25
	cmp	esi, 1
	mov	ebx, 67600
	je	.Lmt_BB24_13
# %bb.12:                               # %lor.lhs.false25
	mov	ebx, 165920
.Lmt_BB24_13:                              # %lor.lhs.false25
	cmp	edx, ebx
	ja	.Lmt_BB24_68
# %bb.14:                               # %lor.lhs.false25
	cmp	edx, edi
	ja	.Lmt_BB24_68
# %bb.15:                               # %lor.lhs.false25
	mov	edi, edx
	and	edi, 3
	jne	.Lmt_BB24_68
# %bb.16:                               # %lor.lhs.false36
	mov	edi, dword ptr [ecx + 12]
	cmp	edi, 64
	ja	.Lmt_BB24_68
# %bb.17:                               # %if.end40
	mov	dword ptr [mt_version], esi
	mov	ebx, 16
	cmp	esi, 2
	jne	.Lmt_BB24_24
# %bb.18:                               # %if.then43
	cmp	edx, 32
	jb	.Lmt_BB24_68
# %bb.19:                               # %lor.lhs.false46
	cmp	dword ptr [ecx + 16], 256
	jne	.Lmt_BB24_68
# %bb.20:                               # %lor.lhs.false49
	cmp	dword ptr [ecx + 20], 256
	jne	.Lmt_BB24_68
# %bb.21:                               # %lor.lhs.false52
	cmp	dword ptr [ecx + 24], 64
	jne	.Lmt_BB24_68
# %bb.22:                               # %lor.lhs.false55
	cmp	dword ptr [ecx + 28], 0
	jne	.Lmt_BB24_68
# %bb.23:
	mov	ebx, 32
.Lmt_BB24_24:                              # %if.end60
	xor	eax, eax
	test	edi, edi
	je	.Lmt_BB24_69
# %bb.25:                               # %for.body.preheader
	mov	dword ptr [ebp - 32], 0         # 4-byte Folded Spill
	mov	dword ptr [ebp - 36], 0         # 4-byte Folded Spill
	mov	dword ptr [ebp - 24], 0         # 4-byte Folded Spill
.Lmt_BB24_26:                              # %for.body
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB24_44 Depth 2
                                        #     Child Loop BB24_48 Depth 2
                                        #     Child Loop BB24_55 Depth 2
	mov	edi, dword ptr [ecx + 8]
	sub	edi, ebx
	jb	.Lmt_BB24_67
# %bb.27:                               # %lor.lhs.false65
                                        #   in Loop: Header=BB24_26 Depth=1
	cmp	edi, 32
	jb	.Lmt_BB24_67
# %bb.28:                               # %if.end69
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	edx, dword ptr [ecx + ebx]
	mov	dword ptr [ebp - 28], edx       # 4-byte Spill
	add	edx, -65536
	cmp	edx, -65535
	jb	.Lmt_BB24_67
# %bb.29:                               # %lor.lhs.false75
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	dword ptr [ebp - 52], ebx       # 4-byte Spill
	lea	edx, [ecx + ebx]
	mov	esi, dword ptr [edx + 4]
	mov	dword ptr [ebp - 40], esi       # 4-byte Spill
	cmp	esi, 3
	ja	.Lmt_BB24_67
# %bb.30:                               # %lor.lhs.false78
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	esi, dword ptr [edx + 12]
	mov	ebx, esi
	mov	dword ptr [ebp - 20], esi       # 4-byte Spill
	cmp	esi, 16
	ja	.Lmt_BB24_67
# %bb.31:                               # %lor.lhs.false81
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	mov	edx, dword ptr [edx + 16]
	test	edx, edx
	je	.Lmt_BB24_67
# %bb.32:                               # %lor.lhs.false84
                                        #   in Loop: Header=BB24_26 Depth=1
	cmp	dword ptr [mt_version], 1
	mov	ebx, 16
	je	.Lmt_BB24_34
# %bb.33:                               # %lor.lhs.false84
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	ebx, 64
.Lmt_BB24_34:                              # %lor.lhs.false84
                                        #   in Loop: Header=BB24_26 Depth=1
	cmp	edx, ebx
	ja	.Lmt_BB24_67
# %bb.35:                               # %lor.lhs.false89
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	esi, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ebx, dword ptr [esi + 20]
	mov	esi, dword ptr [ebp - 20]       # 4-byte Reload
	add	esi, edx
	shl	esi, 5
	add	esi, 32
	cmp	ebx, esi
	jne	.Lmt_BB24_67
# %bb.36:                               # %lor.lhs.false89
                                        #   in Loop: Header=BB24_26 Depth=1
	cmp	ebx, edi
	ja	.Lmt_BB24_67
# %bb.37:                               # %lor.lhs.false100
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	esi, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [esi + 24], 0
	jne	.Lmt_BB24_67
# %bb.38:                               # %lor.lhs.false103
                                        #   in Loop: Header=BB24_26 Depth=1
	cmp	dword ptr [esi + 28], 0
	jne	.Lmt_BB24_67
# %bb.39:                               # %if.end107
                                        #   in Loop: Header=BB24_26 Depth=1
	cmp	dword ptr [ebp - 40], 2         # 4-byte Folded Reload
	mov	edi, dword ptr [esi + 8]
	jae	.Lmt_BB24_41
# %bb.40:                               # %cond.false
                                        #   in Loop: Header=BB24_26 Depth=1
	test	edi, edi
	je	.Lmt_BB24_42
	jmp	.Lmt_BB24_67
.Lmt_BB24_41:                              # %cond.true
                                        #   in Loop: Header=BB24_26 Depth=1
	test	edi, edi
	jle	.Lmt_BB24_67
.Lmt_BB24_42:                              # %if.end119
                                        #   in Loop: Header=BB24_26 Depth=1
	cmp	dword ptr [ebp - 32], 0         # 4-byte Folded Reload
	je	.Lmt_BB24_46
# %bb.43:                               # %for.body123.preheader
                                        #   in Loop: Header=BB24_26 Depth=1
	xor	edi, edi
.Lmt_BB24_44:                              # %for.body123
                                        #   Parent Loop BB24_26 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	mov	esi, dword ptr [4*edi + mt_rules]
	mov	ebx, dword ptr [ebp - 28]       # 4-byte Reload
	cmp	dword ptr [esi], ebx
	je	.Lmt_BB24_67
# %bb.45:                               # %for.cond120
                                        #   in Loop: Header=BB24_44 Depth=2
	inc	edi
	cmp	dword ptr [ebp - 32], edi       # 4-byte Folded Reload
	jne	.Lmt_BB24_44
.Lmt_BB24_46:                              # %for.cond131.preheader
                                        #   in Loop: Header=BB24_26 Depth=1
	cmp	dword ptr [ebp - 20], 0         # 4-byte Folded Reload
	je	.Lmt_BB24_51
# %bb.47:                               # %for.body135.lr.ph
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	edi, ecx
	mov	eax, dword ptr [ebp - 16]       # 4-byte Reload
	lea	esi, [eax + 32]
	xor	ebx, ebx
.Lmt_BB24_48:                              # %for.body135
                                        #   Parent Loop BB24_26 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	mov	ecx, esi
	call	condition_valid
	test	eax, eax
	je	.Lmt_BB24_67
# %bb.49:                               # %for.cond131
                                        #   in Loop: Header=BB24_48 Depth=2
	inc	ebx
	add	esi, 32
	mov	eax, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	ebx, dword ptr [eax + 12]
	jb	.Lmt_BB24_48
# %bb.50:                               # %for.cond149.preheader.loopexit
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	edx, dword ptr [eax + 16]
	xor	eax, eax
	mov	ecx, edi
.Lmt_BB24_51:                              # %for.cond149.preheader
                                        #   in Loop: Header=BB24_26 Depth=1
	test	edx, edx
	je	.Lmt_BB24_62
# %bb.52:                               # %for.body153.lr.ph
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	ebx, dword ptr [ebp - 16]       # 4-byte Reload
	lea	eax, [ebx + 32]
	mov	dword ptr [ebp - 40], eax       # 4-byte Spill
	mov	eax, dword ptr [ebx + 4]
	mov	dword ptr [ebp - 28], eax       # 4-byte Spill
	xor	esi, esi
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	mov	dword ptr [ebp - 44], ecx       # 4-byte Spill
	jmp	.Lmt_BB24_55
.Lmt_BB24_53:                              # %land.lhs.true179
                                        #   in Loop: Header=BB24_55 Depth=2
	mov	dword ptr [ebp - 36], ebx       # 4-byte Spill
	mov	edi, edx
	mov	dword ptr [ebp - 20], edx       # 4-byte Spill
	mov	ebx, dword ptr [ebp - 16]       # 4-byte Reload
.Lmt_BB24_54:                              # %for.inc186
                                        #   in Loop: Header=BB24_55 Depth=2
	inc	esi
	mov	edx, dword ptr [ebx + 16]
	cmp	esi, edx
	jae	.Lmt_BB24_63
.Lmt_BB24_55:                              # %for.body153
                                        #   Parent Loop BB24_26 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	mov	edi, dword ptr [ebx + 12]
	add	edi, esi
	shl	edi, 5
	add	edi, dword ptr [ebp - 40]       # 4-byte Folded Reload
	mov	eax, dword ptr [ebp - 28]       # 4-byte Reload
	mov	dword ptr [esp + 4], eax
	mov	dword ptr [esp], edx
	mov	ecx, edi
	mov	edx, esi
	call	action_valid
	test	eax, eax
	je	.Lmt_BB24_67
# %bb.56:                               # %if.end164
                                        #   in Loop: Header=BB24_55 Depth=2
	mov	eax, dword ptr [ebx + 4]
	mov	dword ptr [ebp - 28], eax       # 4-byte Spill
	test	al, 1
	jne	.Lmt_BB24_58
# %bb.57:                               #   in Loop: Header=BB24_55 Depth=2
	mov	edi, dword ptr [ebp - 20]       # 4-byte Reload
	xor	eax, eax
	mov	ecx, dword ptr [ebp - 44]       # 4-byte Reload
	jmp	.Lmt_BB24_54
.Lmt_BB24_58:                              # %land.lhs.true179
                                        #   in Loop: Header=BB24_55 Depth=2
	mov	edi, dword ptr [edi]
	lea	eax, [edi - 3]
	cmp	eax, 6
	mov	ebx, 1
	mov	edx, 1
	mov	eax, 0
	mov	ecx, dword ptr [ebp - 44]       # 4-byte Reload
	jb	.Lmt_BB24_60
# %bb.59:                               # %land.lhs.true179
                                        #   in Loop: Header=BB24_55 Depth=2
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
.Lmt_BB24_60:                              # %land.lhs.true179
                                        #   in Loop: Header=BB24_55 Depth=2
	cmp	edi, 9
	je	.Lmt_BB24_53
# %bb.61:                               # %land.lhs.true179
                                        #   in Loop: Header=BB24_55 Depth=2
	mov	ebx, dword ptr [ebp - 36]       # 4-byte Reload
	jmp	.Lmt_BB24_53
.Lmt_BB24_62:                              #   in Loop: Header=BB24_26 Depth=1
	mov	edi, dword ptr [ebp - 24]       # 4-byte Reload
	mov	ebx, dword ptr [ebp - 16]       # 4-byte Reload
.Lmt_BB24_63:                              # %for.inc197
                                        #   in Loop: Header=BB24_26 Depth=1
	mov	dword ptr [ebp - 24], edi       # 4-byte Spill
	mov	edx, dword ptr [ebp - 32]       # 4-byte Reload
	mov	dword ptr [4*edx + mt_rules], ebx
	mov	ebx, dword ptr [ebp - 52]       # 4-byte Reload
	add	ebx, dword ptr [ecx + ebx + 20]
	inc	edx
	mov	dword ptr [ebp - 32], edx       # 4-byte Spill
	cmp	edx, dword ptr [ecx + 12]
	jb	.Lmt_BB24_26
# %bb.64:                               # %for.end201.loopexit
	mov	edx, dword ptr [ecx + 8]
	mov	edi, dword ptr [ebp - 36]       # 4-byte Reload
	jmp	.Lmt_BB24_70
.Lmt_BB24_65:                              # %if.then4
	mov	byte ptr [mt_failed], 1
	mov	dword ptr [mt_state+28], 1
	jmp	.Lmt_BB24_68
.Lmt_BB24_66:                              # %if.then9
	mov	byte ptr [mt_failed], 1
.Lmt_BB24_67:
	xor	eax, eax
.Lmt_BB24_68:                              # %cleanup224
	add	esp, 60
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB24_69:
	mov	dword ptr [ebp - 24], 0         # 4-byte Folded Spill
	xor	edi, edi
.Lmt_BB24_70:                              # %for.end201
	cmp	ebx, edx
	jne	.Lmt_BB24_68
# %bb.71:                               # %if.end205
	mov	dword ptr [mt_payload], ecx
	mov	byte ptr [mt_valid], 1
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
	mov	dword ptr [mt_has_terminal], eax
	mov	dword ptr [mt_has_convoy], edi
	mov	dword ptr [mt_state], 1398026571
	mov	eax, dword ptr [mt_version]
	mov	dword ptr [mt_state+4], eax
	mov	dword ptr [mt_state+8], 2168
	mov	edx, dword ptr [ecx + 8]
	mov	eax, -2128831035
	test	edx, edx
	je	.Lmt_BB24_74
# %bb.72:                               # %for.body.i.preheader
	mov	esi, ecx
.Lmt_BB24_73:                              # %for.body.i
                                        # =>This Inner Loop Header: Depth=1
	movzx	edi, byte ptr [esi]
	xor	edi, eax
	imul	eax, edi, 16777619
	inc	esi
	dec	edx
	jne	.Lmt_BB24_73
.Lmt_BB24_74:                              # %checksum.exit
	xor	eax, dword ptr [mt_target_hash]
	xor	edx, edx
	cmp	byte ptr [mt_engine_uses_areas], 0
	jne	.Lmt_BB24_77
# %bb.75:                               # %checksum.exit
	xor	esi, esi
	jmp	.Lmt_BB24_78
.Lmt_BB24_77:
	mov	esi, dword ptr [mt_area_hash]
.Lmt_BB24_78:                              # %checksum.exit
	xor	eax, esi
	cmp	byte ptr [mh_uses_bindings], 0
	je	.Lmt_BB24_80
# %bb.79:
	mov	edx, dword ptr [mh_binding_hash]
.Lmt_BB24_80:                              # %checksum.exit
	xor	eax, edx
	mov	dword ptr [mt_state+12], eax
	mov	ecx, dword ptr [ecx + 12]
	mov	dword ptr [mt_state+16], ecx
	mov	dword ptr [mt_values], 1448358219
	mov	dword ptr [mt_values+4], 1
	mov	dword ptr [mt_values+8], 3352
	mov	dword ptr [mt_values+12], eax
	mov	eax, 1
	jmp	.Lmt_BB24_68
.Lmt_func_end24:
	.size	ensure, .Lmt_func_end24-ensure
                                        # -- End function
	.globl	mt_needs_outcome                # -- Begin function mt_needs_outcome
	.p2align	4, 0x90
	.type	mt_needs_outcome,@function
mt_needs_outcome:                       # @mt_needs_outcome
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	sub	esp, 8
	call	ensure
	test	eax, eax
	setne	al
	cmp	dword ptr [mt_has_terminal], 0
	setne	cl
	and	cl, al
	movzx	eax, cl
	add	esp, 8
	pop	ebp
	ret
.Lmt_func_end25:
	.size	mt_needs_outcome, .Lmt_func_end25-mt_needs_outcome
                                        # -- End function
	.globl	mt_goal_flags                   # -- Begin function mt_goal_flags
	.p2align	4, 0x90
	.type	mt_goal_flags,@function
mt_goal_flags:                          # @mt_goal_flags
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	esi
	sub	esp, 20
	mov	esi, dword ptr [ebp + 8]
	mov	dword ptr [ebp - 8], 0
	lea	eax, [ebp - 8]
	mov	dword ptr [esp], eax
	call	mt_host_goal_asset
	test	eax, eax
	je	.Lmt_BB26_8
# %bb.1:                                # %entry
	cmp	dword ptr [ebp - 8], 20
	jb	.Lmt_BB26_8
# %bb.2:                                # %land.lhs.true1
	cmp	dword ptr [eax], 1330065739
	jne	.Lmt_BB26_8
# %bb.3:                                # %land.lhs.true3
	cmp	dword ptr [eax + 4], 1
	jne	.Lmt_BB26_8
# %bb.4:                                # %land.lhs.true6
	cmp	dword ptr [eax + 8], 20
	jne	.Lmt_BB26_8
# %bb.5:                                # %land.lhs.true9
	cmp	dword ptr [eax + 12], 1
	jne	.Lmt_BB26_8
# %bb.6:                                # %land.lhs.true12
	cmp	dword ptr [eax + 16], 0
	jne	.Lmt_BB26_8
# %bb.7:
	and	esi, -256
.Lmt_BB26_8:                               # %if.end
	mov	eax, esi
	add	esp, 20
	pop	esi
	pop	ebp
	ret
.Lmt_func_end26:
	.size	mt_goal_flags, .Lmt_func_end26-mt_goal_flags
                                        # -- End function
	.globl	mt_take_outcome                 # -- Begin function mt_take_outcome
	.p2align	4, 0x90
	.type	mt_take_outcome,@function
mt_take_outcome:                        # @mt_take_outcome
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	esi
	push	eax
	call	mt_host_active
	xor	esi, esi
	test	eax, eax
	je	.Lmt_BB27_3
# %bb.1:                                # %lor.lhs.false
	call	ensure
	test	eax, eax
	je	.Lmt_BB27_3
# %bb.2:                                # %if.end
	mov	esi, dword ptr [mt_state+24]
	mov	dword ptr [mt_state+24], 0
.Lmt_BB27_3:                               # %return
	mov	eax, esi
	add	esp, 4
	pop	esi
	pop	ebp
	ret
.Lmt_func_end27:
	.size	mt_take_outcome, .Lmt_func_end27-mt_take_outcome
                                        # -- End function
	.globl	mt_native_outcome               # -- Begin function mt_native_outcome
	.p2align	4, 0x90
	.type	mt_native_outcome,@function
mt_native_outcome:                      # @mt_native_outcome
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	mov	dword ptr [mt_state+24], 0
	mov	dword ptr [mt_state+28], 1
	pop	ebp
	ret
.Lmt_func_end28:
	.size	mt_native_outcome, .Lmt_func_end28-mt_native_outcome
                                        # -- End function
	.globl	mt_convoy_allowed               # -- Begin function mt_convoy_allowed
	.p2align	4, 0x90
	.type	mt_convoy_allowed,@function
mt_convoy_allowed:                      # @mt_convoy_allowed
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	esi
	push	eax
	mov	esi, dword ptr [ebp + 8]
	call	mt_host_offline
	mov	ecx, eax
	test	esi, esi
	mov	eax, 1
	je	.Lmt_BB29_12
# %bb.1:                                # %entry
	test	ecx, ecx
	je	.Lmt_BB29_12
# %bb.2:                                # %lor.lhs.false2
	cmp	dword ptr [esi + 16], 25
	jne	.Lmt_BB29_12
# %bb.3:                                # %lor.lhs.false3
	cmp	dword ptr [esi + 140], 0
	jne	.Lmt_BB29_12
# %bb.4:                                # %lor.lhs.false6
	cmp	dword ptr [esi + 144], 0
	jle	.Lmt_BB29_12
# %bb.5:                                # %if.end
	mov	ecx, dword ptr [esi + 12]
	mov	al, 1
	test	ecx, ecx
	je	.Lmt_BB29_11
# %bb.6:                                # %lor.lhs.false11
	cmp	dword ptr [ecx + 12], -905969649
	jne	.Lmt_BB29_11
# %bb.7:                                # %lor.lhs.false14
	cmp	dword ptr [esi + 92], 0
	je	.Lmt_BB29_11
# %bb.8:                                # %if.end18
	call	ensure
	test	eax, eax
	je	.Lmt_BB29_9
# %bb.10:                               # %if.end24
	cmp	dword ptr [mt_has_convoy], 0
	sete	al
	or	al, byte ptr [mt_convoy_started]
	jmp	.Lmt_BB29_11
.Lmt_BB29_9:                               # %if.then21
	movzx	eax, byte ptr [mt_failed]
	cmp	dword ptr [mt_has_convoy], 0
	sete	cl
	xor	al, 1
	or	al, cl
.Lmt_BB29_11:                              # %cleanup
	movzx	eax, al
	and	eax, 1
.Lmt_BB29_12:                              # %return
	add	esp, 4
	pop	esi
	pop	ebp
	ret
.Lmt_func_end29:
	.size	mt_convoy_allowed, .Lmt_func_end29-mt_convoy_allowed
                                        # -- End function
	.globl	mt_airstrike_override           # -- Begin function mt_airstrike_override
	.p2align	4, 0x90
	.type	mt_airstrike_override,@function
mt_airstrike_override:                  # @mt_airstrike_override
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	edi
	push	esi
	mov	edi, dword ptr [ebp + 8]
	lea	eax, [edi - 7]
	xor	esi, esi
	cmp	eax, -6
	jb	.Lmt_BB30_6
# %bb.1:                                # %entry
	test	byte ptr [mt_failed], 1
	jne	.Lmt_BB30_6
# %bb.2:                                # %entry
	test	byte ptr [mt_valid], 1
	je	.Lmt_BB30_6
# %bb.3:                                # %lor.lhs.false5
	call	mt_host_human
	cmp	eax, edi
	je	.Lmt_BB30_6
# %bb.4:                                # %lor.lhs.false7
	shl	edi, 2
	mov	esi, dword ptr [edi + 2*edi + mt_state+2080]
	test	esi, esi
	je	.Lmt_BB30_6
# %bb.5:                                # %lor.lhs.false7
	lea	esi, [edi + 2*edi + mt_state+2084]
.Lmt_BB30_6:                               # %return
	mov	eax, esi
	pop	esi
	pop	edi
	pop	ebp
	ret
.Lmt_func_end30:
	.size	mt_airstrike_override, .Lmt_func_end30-mt_airstrike_override
                                        # -- End function
	.globl	mt_tick                         # -- Begin function mt_tick
	.p2align	4, 0x90
	.type	mt_tick,@function
mt_tick:                                # @mt_tick
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 124
	call	mt_host_active
	test	eax, eax
	je	.Lmt_BB31_370
# %bb.1:                                # %lor.lhs.false
	call	ensure
	test	eax, eax
	je	.Lmt_BB31_370
# %bb.2:                                # %lor.lhs.false
	cmp	dword ptr [mt_state+28], 0
	jne	.Lmt_BB31_370
# %bb.3:                                # %if.end
	mov	eax, dword ptr [mt_state+20]
	cmp	eax, 2147483646
	ja	.Lmt_BB31_5
# %bb.4:                                # %if.then5
	inc	eax
	mov	dword ptr [mt_state+20], eax
.Lmt_BB31_5:                               # %if.end6
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB31_12
# %bb.6:                                # %for.body.preheader
	mov	eax, -768
	jmp	.Lmt_BB31_8
	.p2align	4, 0x90
.Lmt_BB31_7:                               # %if.end16
                                        #   in Loop: Header=BB31_8 Depth=1
	add	eax, 12
	je	.Lmt_BB31_12
.Lmt_BB31_8:                               # %for.body
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [eax + mt_values+2840], 0
	je	.Lmt_BB31_7
# %bb.9:                                # %land.lhs.true
                                        #   in Loop: Header=BB31_8 Depth=1
	cmp	dword ptr [eax + mt_values+2844], 0
	jne	.Lmt_BB31_7
# %bb.10:                               # %land.lhs.true12
                                        #   in Loop: Header=BB31_8 Depth=1
	mov	ecx, dword ptr [eax + mt_values+2836]
	test	ecx, ecx
	je	.Lmt_BB31_7
# %bb.11:                               # %if.then14
                                        #   in Loop: Header=BB31_8 Depth=1
	dec	ecx
	mov	dword ptr [eax + mt_values+2836], ecx
	jmp	.Lmt_BB31_7
.Lmt_BB31_12:                              # %if.end18
	call	mt_host_head
	mov	esi, eax
	call	mt_host_sentinel
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	mov	byte ptr [mt_snapshot_ok], 0
	mov	dword ptr [mt_nodes], 0
	mov	dword ptr [mt_observed_count], 0
	mov	dword ptr [mt_enemy_mask], 0
	mov	dword ptr [esp], 1
	call	mt_host_enemy
	test	eax, eax
	je	.Lmt_BB31_14
# %bb.13:                               # %if.then.i
	or	byte ptr [mt_enemy_mask], 2
.Lmt_BB31_14:                              # %for.inc.i
	mov	dword ptr [esp], 2
	call	mt_host_enemy
	test	eax, eax
	je	.Lmt_BB31_16
# %bb.15:                               # %if.then.1.i
	or	byte ptr [mt_enemy_mask], 4
.Lmt_BB31_16:                              # %for.inc.1.i
	mov	dword ptr [esp], 3
	call	mt_host_enemy
	test	eax, eax
	je	.Lmt_BB31_18
# %bb.17:                               # %if.then.2.i
	or	byte ptr [mt_enemy_mask], 8
.Lmt_BB31_18:                              # %for.inc.2.i
	mov	dword ptr [esp], 4
	call	mt_host_enemy
	test	eax, eax
	je	.Lmt_BB31_20
# %bb.19:                               # %if.then.3.i
	or	byte ptr [mt_enemy_mask], 16
.Lmt_BB31_20:                              # %for.inc.3.i
	mov	dword ptr [esp], 5
	call	mt_host_enemy
	test	eax, eax
	je	.Lmt_BB31_22
# %bb.21:                               # %if.then.4.i
	or	byte ptr [mt_enemy_mask], 32
.Lmt_BB31_22:                              # %for.inc.4.i
	mov	dword ptr [esp], 6
	call	mt_host_enemy
	test	eax, eax
	je	.Lmt_BB31_24
# %bb.23:                               # %if.then.5.i
	or	byte ptr [mt_enemy_mask], 64
.Lmt_BB31_24:                              # %for.inc.5.i
	cmp	esi, dword ptr [ebp - 20]       # 4-byte Folded Reload
	je	.Lmt_BB31_45
# %bb.25:                               # %while.body.preheader.i
	mov	eax, dword ptr [mt_nodes]
	jmp	.Lmt_BB31_29
.Lmt_BB31_26:                              # %cond.end.thread.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	dword ptr [ebx + edi + mt_observed+16], 0
	mov	dword ptr [ebx + edi + mt_observed+8], 0
	xor	ecx, ecx
.Lmt_BB31_27:                              # %cond.end32.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	dword ptr [ebx + edi + mt_observed+12], ecx
.Lmt_BB31_28:                              # %if.end34.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	esi, dword ptr [esi]
	cmp	dword ptr [ebp - 20], esi       # 4-byte Folded Reload
	je	.Lmt_BB31_45
.Lmt_BB31_29:                              # %while.body.i
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB31_39 Depth 2
	test	esi, esi
	je	.Lmt_BB31_46
# %bb.30:                               # %while.body.i
                                        #   in Loop: Header=BB31_29 Depth=1
	cmp	eax, 598
	ja	.Lmt_BB31_46
# %bb.31:                               # %if.end7.i
                                        #   in Loop: Header=BB31_29 Depth=1
	inc	eax
	mov	dword ptr [mt_nodes], eax
	cmp	dword ptr [esi + 140], 0
	jne	.Lmt_BB31_28
# %bb.32:                               # %land.lhs.true.i
                                        #   in Loop: Header=BB31_29 Depth=1
	cmp	dword ptr [esi + 144], 0
	jle	.Lmt_BB31_28
# %bb.33:                               # %if.then12.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	ebx, dword ptr [mt_observed_count]
	lea	ecx, [ebx + 1]
	mov	dword ptr [mt_observed_count], ecx
	lea	ecx, [ebx + 8*ebx]
	lea	edi, [ecx + 2*ecx]
	mov	ecx, dword ptr [esi + 16]
	mov	dword ptr [ebx + edi + mt_observed+4], ecx
	mov	ecx, dword ptr [esi + 20]
	mov	dword ptr [ebx + edi + mt_observed], ecx
	mov	ecx, dword ptr [esi + 92]
	mov	edx, dword ptr [esi + 304]
	mov	dword ptr [ebx + edi + mt_observed+20], edx
	mov	dword ptr [ebx + edi + mt_observed+24], esi
	test	ecx, ecx
	je	.Lmt_BB31_26
# %bb.34:                               # %if.then20.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	dword ptr [ebp - 44], edx       # 4-byte Spill
	test	edx, edx
	je	.Lmt_BB31_44
# %bb.35:                               # %if.then20.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	edx, dword ptr [ecx + 116]
	mov	dword ptr [ebp - 28], edx       # 4-byte Spill
	test	edx, edx
	je	.Lmt_BB31_44
# %bb.36:                               # %lor.lhs.false2.i.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	dword ptr [ebp - 24], ecx       # 4-byte Spill
	call	targets_ensure
	test	eax, eax
	mov	eax, dword ptr [mt_nodes]
	je	.Lmt_BB31_43
# %bb.37:                               # %for.cond.preheader.i.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	ecx, dword ptr [mt_ref_count]
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	test	ecx, ecx
	je	.Lmt_BB31_43
# %bb.38:                               # %for.body.i.i.preheader
                                        #   in Loop: Header=BB31_29 Depth=1
	xor	ecx, ecx
	.p2align	4, 0x90
.Lmt_BB31_39:                              # %for.body.i.i
                                        #   Parent Loop BB31_29 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	mov	edx, dword ptr [ebp - 28]       # 4-byte Reload
	cmp	dword ptr [4*ecx + mt_refs], edx
	je	.Lmt_BB31_41
# %bb.40:                               # %for.inc.i.i
                                        #   in Loop: Header=BB31_39 Depth=2
	inc	ecx
	cmp	dword ptr [ebp - 16], ecx       # 4-byte Folded Reload
	jne	.Lmt_BB31_39
	jmp	.Lmt_BB31_43
.Lmt_BB31_41:                              # %if.then5.i.i
                                        #   in Loop: Header=BB31_29 Depth=1
	cmp	dword ptr [4*ecx + mt_ids], 0
	jne	.Lmt_BB31_43
# %bb.42:                               # %if.then8.i.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	edx, dword ptr [ebp - 44]       # 4-byte Reload
	mov	dword ptr [4*ecx + mt_ids], edx
.Lmt_BB31_43:                              # %cond.true28.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
.Lmt_BB31_44:                              # %cond.true28.i
                                        #   in Loop: Header=BB31_29 Depth=1
	mov	dword ptr [ebx + edi + mt_observed+16], 1
	mov	edx, ecx
	mov	ecx, dword ptr [ecx + 16]
	sar	ecx, 8
	mov	dword ptr [ebx + edi + mt_observed+8], ecx
	mov	ecx, dword ptr [edx + 20]
	sar	ecx, 8
	jmp	.Lmt_BB31_27
.Lmt_BB31_45:                              # %while.end.i
	mov	byte ptr [mt_snapshot_ok], 1
.Lmt_BB31_46:                              # %snapshot.exit
	mov	ecx, dword ptr [mt_state+16]
	cmp	byte ptr [mt_guard_present], 1
	jne	.Lmt_BB31_170
# %bb.47:                               # %for.cond.preheader.i
	test	ecx, ecx
	je	.Lmt_BB31_68
# %bb.48:                               # %for.body.i.preheader
	xor	edx, edx
	jmp	.Lmt_BB31_52
	.p2align	4, 0x90
.Lmt_BB31_49:                              # %land.rhs.i
                                        #   in Loop: Header=BB31_52 Depth=1
	mov	eax, dword ptr [ebp - 28]       # 4-byte Reload
	mov	eax, dword ptr [eax + 4]
	mov	dword ptr [esp], eax
	call	mt_host_guard_ai
	test	eax, eax
	setne	al
.Lmt_BB31_50:                              # %land.end.i
                                        #   in Loop: Header=BB31_52 Depth=1
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
.Lmt_BB31_51:                              # %land.end.i
                                        #   in Loop: Header=BB31_52 Depth=1
	movzx	eax, al
	mov	dword ptr [4*edx + mt_guard_active], eax
	inc	edx
	cmp	edx, dword ptr [mt_state+16]
	jae	.Lmt_BB31_68
.Lmt_BB31_52:                              # %for.body.i
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB31_65 Depth 2
	mov	edi, dword ptr [4*edx + mt_rules]
	test	byte ptr [edi + 4], 1
	mov	esi, 0
	je	.Lmt_BB31_58
# %bb.53:                               # %lor.lhs.false.i.i
                                        #   in Loop: Header=BB31_52 Depth=1
	mov	eax, edx
	shl	eax, 5
	cmp	dword ptr [eax + mt_state+48], 0
	je	.Lmt_BB31_58
# %bb.54:                               # %lor.lhs.false4.i.i
                                        #   in Loop: Header=BB31_52 Depth=1
	mov	eax, dword ptr [eax + mt_state+40]
	cmp	eax, dword ptr [edi + 16]
	jae	.Lmt_BB31_58
# %bb.55:                               # %if.end.i.i
                                        #   in Loop: Header=BB31_52 Depth=1
	add	eax, dword ptr [edi + 12]
	shl	eax, 5
	cmp	dword ptr [edi + eax + 32], 111
	je	.Lmt_BB31_57
# %bb.56:                               # %if.end.i.i
                                        #   in Loop: Header=BB31_52 Depth=1
	xor	esi, esi
	jmp	.Lmt_BB31_58
.Lmt_BB31_57:                              #   in Loop: Header=BB31_52 Depth=1
	lea	esi, [edi + eax + 32]
	.p2align	4, 0x90
.Lmt_BB31_58:                              # %guard_clause.exit.i
                                        #   in Loop: Header=BB31_52 Depth=1
	mov	dword ptr [4*edx + mt_guard_count], 0
	cmp	dword ptr [4*edx + mt_guard_active], 0
	je	.Lmt_BB31_60
# %bb.59:                               # %lor.rhs.i
                                        #   in Loop: Header=BB31_52 Depth=1
	mov	eax, dword ptr [mt_state+20]
	add	eax, edx
	imul	eax, eax, -286331153
	ror	eax
	cmp	eax, 143165577
	setb	al
	jmp	.Lmt_BB31_61
	.p2align	4, 0x90
.Lmt_BB31_60:                              #   in Loop: Header=BB31_52 Depth=1
	mov	al, 1
.Lmt_BB31_61:                              # %lor.end.i
                                        #   in Loop: Header=BB31_52 Depth=1
	movzx	eax, al
	mov	dword ptr [4*edx + mt_guard_recruit], eax
	xor	eax, eax
	cmp	byte ptr [mt_snapshot_ok], 1
	jne	.Lmt_BB31_51
# %bb.62:                               # %lor.end.i
                                        #   in Loop: Header=BB31_52 Depth=1
	test	esi, esi
	je	.Lmt_BB31_51
# %bb.63:                               # %land.lhs.true7.i
                                        #   in Loop: Header=BB31_52 Depth=1
	mov	dword ptr [ebp - 28], esi       # 4-byte Spill
	mov	dword ptr [ebp - 20], edx       # 4-byte Spill
	cmp	dword ptr [edi + 12], 0
	je	.Lmt_BB31_49
# %bb.64:                               # %for.body.i.i402.preheader
                                        #   in Loop: Header=BB31_52 Depth=1
	lea	esi, [edi + 32]
	xor	ebx, ebx
	.p2align	4, 0x90
.Lmt_BB31_65:                              # %for.body.i.i402
                                        #   Parent Loop BB31_52 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	mov	ecx, esi
	call	matches
	test	eax, eax
	je	.Lmt_BB31_67
# %bb.66:                               # %for.cond.i.i
                                        #   in Loop: Header=BB31_65 Depth=2
	inc	ebx
	add	esi, 32
	cmp	ebx, dword ptr [edi + 12]
	jb	.Lmt_BB31_65
	jmp	.Lmt_BB31_49
.Lmt_BB31_67:                              #   in Loop: Header=BB31_52 Depth=1
	xor	eax, eax
	jmp	.Lmt_BB31_50
.Lmt_BB31_68:                              # %for.body17.i.preheader
	xor	edx, edx
	jmp	.Lmt_BB31_72
	.p2align	4, 0x90
.Lmt_BB31_69:                              # %guard_observed.exit.thread.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	esi, dword ptr [ebp - 20]       # 4-byte Reload
	lea	edi, [esi + mt_guard_units+8]
	mov	edx, dword ptr [ebp - 28]       # 4-byte Reload
.Lmt_BB31_70:                              # %if.then29.i
                                        #   in Loop: Header=BB31_72 Depth=1
	lea	eax, [esi + mt_guard_units]
	mov	ecx, dword ptr [edi]
	mov	dword ptr [4*ecx + mt_guard_recruit], 1
	mov	dword ptr [eax], 0
	mov	dword ptr [eax + 4], 0
	mov	dword ptr [eax + 8], 0
	mov	dword ptr [eax + 12], 0
	mov	dword ptr [eax + 16], 0
	mov	dword ptr [eax + 20], 0
	mov	dword ptr [eax + 24], 0
	mov	dword ptr [eax + 28], 0
.Lmt_BB31_71:                              # %cleanup36.i
                                        #   in Loop: Header=BB31_72 Depth=1
	inc	edx
	cmp	edx, 599
	je	.Lmt_BB31_96
.Lmt_BB31_72:                              # %for.body17.i
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB31_76 Depth 2
	mov	ecx, edx
	shl	ecx, 5
	mov	eax, dword ptr [ecx + mt_guard_units]
	test	eax, eax
	je	.Lmt_BB31_71
# %bb.73:                               # %if.end21.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
	mov	dword ptr [ebp - 28], edx       # 4-byte Spill
	mov	ecx, dword ptr [mt_observed_count]
	test	ecx, ecx
	je	.Lmt_BB31_69
# %bb.74:                               # %for.body.lr.ph.i.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	lea	edx, [edx + mt_guard_units+4]
	mov	ebx, offset mt_observed+24
	jmp	.Lmt_BB31_76
	.p2align	4, 0x90
.Lmt_BB31_75:                              # %for.inc.i.i393
                                        #   in Loop: Header=BB31_76 Depth=2
	add	ebx, 28
	dec	ecx
	je	.Lmt_BB31_69
.Lmt_BB31_76:                              # %for.body.i263.i
                                        #   Parent Loop BB31_72 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmp	dword ptr [ebx], eax
	jne	.Lmt_BB31_75
# %bb.77:                               # %land.lhs.true.i.i
                                        #   in Loop: Header=BB31_76 Depth=2
	mov	edi, dword ptr [ebx - 4]
	cmp	edi, dword ptr [edx]
	jne	.Lmt_BB31_75
# %bb.78:                               # %land.lhs.true5.i.i
                                        #   in Loop: Header=BB31_76 Depth=2
	mov	esi, dword ptr [ebx - 24]
	cmp	esi, dword ptr [edx + 12]
	jne	.Lmt_BB31_75
# %bb.79:                               # %land.lhs.true8.i.i
                                        #   in Loop: Header=BB31_76 Depth=2
	mov	esi, dword ptr [ebx - 20]
	cmp	esi, dword ptr [edx + 8]
	jne	.Lmt_BB31_75
# %bb.80:                               # %guard_observed.exit.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	lea	edx, [ecx + mt_guard_units+8]
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	mov	ecx, dword ptr [ecx + mt_guard_units+8]
	cmp	dword ptr [4*ecx + mt_guard_active], 0
	je	.Lmt_BB31_95
# %bb.81:                               # %lor.lhs.false26.i
                                        #   in Loop: Header=BB31_72 Depth=1
	cmp	esi, 78
	ja	.Lmt_BB31_95
# %bb.82:                               # %lor.lhs.false26.i
                                        #   in Loop: Header=BB31_72 Depth=1
	test	edi, edi
	je	.Lmt_BB31_95
# %bb.83:                               # %lor.lhs.false26.i
                                        #   in Loop: Header=BB31_72 Depth=1
	cmp	dword ptr [ebx - 8], 0
	je	.Lmt_BB31_95
# %bb.84:                               # %lor.lhs.false6.i.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	dword ptr [esp], eax
	call	mt_host_order_eligible
	test	eax, eax
	je	.Lmt_BB31_95
# %bb.85:                               # %if.end.i273.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	eax, dword ptr [ebx]
	test	byte ptr [eax + 292], -128
	jne	.Lmt_BB31_95
# %bb.86:                               # %lor.lhs.false10.i.i
                                        #   in Loop: Header=BB31_72 Depth=1
	cmp	dword ptr [eax + 300], 0
	mov	edx, dword ptr [ebp - 28]       # 4-byte Reload
	mov	esi, dword ptr [ebp - 20]       # 4-byte Reload
	mov	edi, dword ptr [ebp - 16]       # 4-byte Reload
	jne	.Lmt_BB31_70
# %bb.87:                               # %if.end15.i.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	ecx, dword ptr [eax + 24]
	cmp	dword ptr [ecx + 36], 0
	jle	.Lmt_BB31_70
# %bb.88:                               # %if.end21.i.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	eax, dword ptr [ecx + 68]
	test	eax, eax
	je	.Lmt_BB31_90
# %bb.89:                               # %cond.end.i.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	eax, dword ptr [eax + 32]
	test	eax, eax
	jne	.Lmt_BB31_91
.Lmt_BB31_90:                              # %if.end28.i.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	eax, dword ptr [ecx + 72]
	test	eax, eax
	je	.Lmt_BB31_70
.Lmt_BB31_91:                              # %land.rhs.i.i
                                        #   in Loop: Header=BB31_72 Depth=1
	cmp	dword ptr [eax + 20], 0
	jne	.Lmt_BB31_94
# %bb.92:                               # %lor.lhs.false32.i.i
                                        #   in Loop: Header=BB31_72 Depth=1
	cmp	dword ptr [eax + 24], 0
	jne	.Lmt_BB31_94
# %bb.93:                               # %guard_eligible.exit.i
                                        #   in Loop: Header=BB31_72 Depth=1
	cmp	dword ptr [eax + 28], 0
	je	.Lmt_BB31_70
.Lmt_BB31_94:                              # %if.end32.i
                                        #   in Loop: Header=BB31_72 Depth=1
	mov	eax, dword ptr [edi]
	inc	dword ptr [4*eax + mt_guard_count]
	jmp	.Lmt_BB31_71
.Lmt_BB31_95:                              #   in Loop: Header=BB31_72 Depth=1
	mov	edx, dword ptr [ebp - 28]       # 4-byte Reload
	mov	esi, dword ptr [ebp - 20]       # 4-byte Reload
	mov	edi, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_70
.Lmt_BB31_96:                              # %for.cond.cleanup16.i
	mov	ecx, dword ptr [mt_state+16]
	cmp	byte ptr [mt_snapshot_ok], 1
	jne	.Lmt_BB31_170
# %bb.97:                               # %for.cond.cleanup16.i
	test	ecx, ecx
	je	.Lmt_BB31_170
# %bb.98:                               # %for.body51.i.preheader
	mov	dword ptr [ebp - 40], 0         # 4-byte Folded Spill
	mov	edi, 32
	.p2align	4, 0x90
.Lmt_BB31_99:                              # %for.body51.i
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB31_112 Depth 2
                                        #       Child Loop BB31_118 Depth 3
                                        #         Child Loop BB31_134 Depth 4
                                        #       Child Loop BB31_144 Depth 3
                                        #     Child Loop BB31_149 Depth 2
                                        #       Child Loop BB31_158 Depth 3
	mov	eax, dword ptr [mt_state+20]
	add	eax, dword ptr [ebp - 40]       # 4-byte Folded Reload
	xor	edx, edx
	div	ecx
	cmp	dword ptr [4*edx + mt_guard_active], 0
	je	.Lmt_BB31_168
# %bb.100:                              # %if.end58.i
                                        #   in Loop: Header=BB31_99 Depth=1
	mov	eax, dword ptr [4*edx + mt_rules]
	xor	ebx, ebx
	test	byte ptr [eax + 4], 1
	je	.Lmt_BB31_101
# %bb.102:                              # %lor.lhs.false.i284.i
                                        #   in Loop: Header=BB31_99 Depth=1
	mov	ecx, edx
	shl	ecx, 5
	cmp	dword ptr [ecx + mt_state+48], 0
	je	.Lmt_BB31_101
# %bb.103:                              # %lor.lhs.false4.i287.i
                                        #   in Loop: Header=BB31_99 Depth=1
	mov	esi, edx
	mov	ecx, dword ptr [ecx + mt_state+40]
	cmp	ecx, dword ptr [eax + 16]
	jae	.Lmt_BB31_108
# %bb.104:                              # %if.end.i292.i
                                        #   in Loop: Header=BB31_99 Depth=1
	add	ecx, dword ptr [eax + 12]
	shl	ecx, 5
	cmp	dword ptr [eax + ecx + 32], 111
	je	.Lmt_BB31_107
# %bb.105:                              # %if.end.i292.i
                                        #   in Loop: Header=BB31_99 Depth=1
	xor	ebx, ebx
	jmp	.Lmt_BB31_108
	.p2align	4, 0x90
.Lmt_BB31_101:                             #   in Loop: Header=BB31_99 Depth=1
	mov	esi, edx
.Lmt_BB31_108:                             # %guard_clause.exit300.i
                                        #   in Loop: Header=BB31_99 Depth=1
	mov	ecx, dword ptr [ebx + 8]
	call	engine_area
	mov	dword ptr [ebp - 88], eax       # 4-byte Spill
	cmp	dword ptr [4*esi + mt_guard_recruit], 0
	mov	dword ptr [ebp - 44], esi       # 4-byte Spill
	mov	dword ptr [ebp - 28], ebx       # 4-byte Spill
	je	.Lmt_BB31_148
# %bb.109:                              # %land.lhs.true65.lr.ph.i
                                        #   in Loop: Header=BB31_99 Depth=1
	mov	edx, esi
	jmp	.Lmt_BB31_112
	.p2align	4, 0x90
.Lmt_BB31_110:                             # %if.then122.i
                                        #   in Loop: Header=BB31_112 Depth=2
	mov	esi, dword ptr [ebp - 16]       # 4-byte Reload
	mov	eax, dword ptr [esi + 24]
	mov	dword ptr [ecx], eax
	mov	eax, dword ptr [esi + 20]
	mov	dword ptr [ecx + 4], eax
	mov	dword ptr [ecx + 8], edx
	mov	eax, dword ptr [esi + 4]
	mov	dword ptr [ecx + 12], eax
	mov	eax, dword ptr [esi]
	mov	dword ptr [ecx + 16], eax
	mov	eax, dword ptr [4*edx + mt_guard_count]
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	lea	edx, [eax + 1]
	mov	eax, dword ptr [ebp - 44]       # 4-byte Reload
	mov	dword ptr [4*eax + mt_guard_count], edx
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	mov	dword ptr [esp + 4], eax
	mov	dword ptr [esp], ebx
	mov	edx, esi
	call	guard_order
	mov	edx, dword ptr [ebp - 44]       # 4-byte Reload
	dec	edi
.Lmt_BB31_111:                             # %cleanup141.i
                                        #   in Loop: Header=BB31_112 Depth=2
	cmp	dword ptr [4*edx + mt_guard_recruit], 0
	je	.Lmt_BB31_147
.Lmt_BB31_112:                             # %land.lhs.true65.i
                                        #   Parent Loop BB31_99 Depth=1
                                        # =>  This Loop Header: Depth=2
                                        #       Child Loop BB31_118 Depth 3
                                        #         Child Loop BB31_134 Depth 4
                                        #       Child Loop BB31_144 Depth 3
	mov	eax, dword ptr [4*edx + mt_guard_count]
	cmp	eax, dword ptr [ebx + 12]
	jae	.Lmt_BB31_147
# %bb.113:                              # %land.lhs.true65.i
                                        #   in Loop: Header=BB31_112 Depth=2
	test	edi, edi
	je	.Lmt_BB31_147
# %bb.114:                              # %for.cond74.preheader.i
                                        #   in Loop: Header=BB31_112 Depth=2
	cmp	dword ptr [mt_observed_count], 0
	je	.Lmt_BB31_148
# %bb.115:                              # %for.body77.i.preheader
                                        #   in Loop: Header=BB31_112 Depth=2
	mov	dword ptr [ebp - 24], edi       # 4-byte Spill
	mov	dword ptr [ebp - 60], -1        # 4-byte Folded Spill
	xor	esi, esi
	mov	dword ptr [ebp - 52], -1        # 4-byte Folded Spill
	mov	dword ptr [ebp - 16], 0         # 4-byte Folded Spill
	jmp	.Lmt_BB31_118
.Lmt_BB31_116:                             #   in Loop: Header=BB31_118 Depth=3
	mov	ebx, dword ptr [ebp - 28]       # 4-byte Reload
	.p2align	4, 0x90
.Lmt_BB31_117:                             # %cleanup104.i
                                        #   in Loop: Header=BB31_118 Depth=3
	inc	esi
	cmp	esi, dword ptr [mt_observed_count]
	jae	.Lmt_BB31_142
.Lmt_BB31_118:                             # %for.body77.i
                                        #   Parent Loop BB31_99 Depth=1
                                        #     Parent Loop BB31_112 Depth=2
                                        # =>    This Loop Header: Depth=3
                                        #         Child Loop BB31_134 Depth 4
	lea	eax, [esi + 8*esi]
	lea	edi, [eax + 2*eax]
	mov	eax, dword ptr [esi + edi + mt_observed]
	cmp	eax, dword ptr [ebx + 4]
	jne	.Lmt_BB31_117
# %bb.119:                              # %lor.lhs.false82.i
                                        #   in Loop: Header=BB31_118 Depth=3
	cmp	dword ptr [esi + edi + mt_observed+16], 0
	je	.Lmt_BB31_117
# %bb.120:                              # %lor.lhs.false.i303.i
                                        #   in Loop: Header=BB31_118 Depth=3
	cmp	dword ptr [esi + edi + mt_observed+20], 0
	je	.Lmt_BB31_117
# %bb.121:                              # %lor.lhs.false2.i306.i
                                        #   in Loop: Header=BB31_118 Depth=3
	cmp	dword ptr [esi + edi + mt_observed+4], 78
	ja	.Lmt_BB31_117
# %bb.122:                              # %lor.lhs.false6.i309.i
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	eax, dword ptr [esi + edi + mt_observed+24]
	mov	dword ptr [esp], eax
	call	mt_host_order_eligible
	test	eax, eax
	je	.Lmt_BB31_117
# %bb.123:                              # %if.end.i313.i
                                        #   in Loop: Header=BB31_118 Depth=3
	lea	eax, [esi + edi + mt_observed+24]
	mov	eax, dword ptr [eax]
	test	byte ptr [eax + 292], -128
	jne	.Lmt_BB31_117
# %bb.124:                              # %lor.lhs.false10.i318.i
                                        #   in Loop: Header=BB31_118 Depth=3
	cmp	dword ptr [eax + 300], 0
	jne	.Lmt_BB31_117
# %bb.125:                              # %if.end15.i321.i
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	edx, dword ptr [eax + 24]
	cmp	dword ptr [edx + 36], 0
	jle	.Lmt_BB31_117
# %bb.126:                              # %if.end21.i325.i
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	ecx, dword ptr [edx + 68]
	test	ecx, ecx
	je	.Lmt_BB31_128
# %bb.127:                              # %cond.end.i328.i
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	ecx, dword ptr [ecx + 32]
	test	ecx, ecx
	jne	.Lmt_BB31_129
.Lmt_BB31_128:                             # %if.end28.i342.i
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	ecx, dword ptr [edx + 72]
	test	ecx, ecx
	je	.Lmt_BB31_117
.Lmt_BB31_129:                             # %land.rhs.i331.i
                                        #   in Loop: Header=BB31_118 Depth=3
	cmp	dword ptr [ecx + 20], 0
	jne	.Lmt_BB31_132
# %bb.130:                              # %lor.lhs.false32.i336.i
                                        #   in Loop: Header=BB31_118 Depth=3
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB31_132
# %bb.131:                              # %guard_eligible.exit345.i
                                        #   in Loop: Header=BB31_118 Depth=3
	cmp	dword ptr [ecx + 28], 0
	je	.Lmt_BB31_117
.Lmt_BB31_132:                             # %for.body.i346.i.preheader
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	dword ptr [ebp - 32], eax       # 4-byte Spill
	lea	eax, [esi + edi + mt_observed]
	mov	dword ptr [ebp - 64], eax       # 4-byte Spill
	mov	eax, dword ptr [ebp - 32]       # 4-byte Reload
	xor	ecx, ecx
	mov	bl, 1
	mov	edx, -19168
	jmp	.Lmt_BB31_134
	.p2align	4, 0x90
.Lmt_BB31_133:                             # %for.inc.i349.i
                                        #   in Loop: Header=BB31_134 Depth=4
	cmp	ecx, 598
	lea	ecx, [ecx + 1]
	setb	bl
	add	edx, 32
	je	.Lmt_BB31_136
.Lmt_BB31_134:                             # %for.body.i346.i
                                        #   Parent Loop BB31_99 Depth=1
                                        #     Parent Loop BB31_112 Depth=2
                                        #       Parent Loop BB31_118 Depth=3
                                        # =>      This Inner Loop Header: Depth=4
	cmp	dword ptr [edx + mt_guard_units+19168], eax
	jne	.Lmt_BB31_133
# %bb.135:                              # %land.lhs.true.i353.i
                                        #   in Loop: Header=BB31_134 Depth=4
	mov	eax, dword ptr [edx + mt_guard_units+19172]
	mov	byte ptr [ebp - 20], bl         # 1-byte Spill
	mov	ebx, dword ptr [ebp - 64]       # 4-byte Reload
	cmp	eax, dword ptr [ebx + 20]
	movzx	ebx, byte ptr [ebp - 20]        # 1-byte Folded Reload
	mov	eax, dword ptr [ebp - 32]       # 4-byte Reload
	jne	.Lmt_BB31_133
.Lmt_BB31_136:                             # %guard_taken.exit.i
                                        #   in Loop: Header=BB31_118 Depth=3
	test	bl, 1
	jne	.Lmt_BB31_116
# %bb.137:                              # %if.end89.i
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	eax, dword ptr [esi + edi + mt_observed+8]
	mov	edi, dword ptr [esi + edi + mt_observed+12]
	mov	ebx, dword ptr [ebp - 88]       # 4-byte Reload
	mov	ecx, dword ptr [ebx + 12]
	add	ecx, dword ptr [ebx + 4]
	mov	edx, ecx
	shr	edx, 31
	add	edx, ecx
	mov	ecx, dword ptr [ebx + 16]
	sar	edx
	sub	eax, edx
	add	ecx, dword ptr [ebx + 8]
	mov	edx, ecx
	shr	edx, 31
	add	edx, ecx
	sar	edx
	sub	edi, edx
	imul	eax
	mov	ecx, edx
	mov	ebx, eax
	mov	eax, edi
	imul	edi
	add	eax, ebx
	adc	edx, ecx
	cmp	eax, dword ptr [ebp - 60]       # 4-byte Folded Reload
	mov	ecx, edx
	sbb	ecx, dword ptr [ebp - 52]       # 4-byte Folded Reload
	mov	ebx, dword ptr [ebp - 28]       # 4-byte Reload
	jae	.Lmt_BB31_139
.Lmt_BB31_138:                             # %if.then102.i
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	ecx, dword ptr [ebp - 64]       # 4-byte Reload
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	mov	dword ptr [ebp - 60], eax       # 4-byte Spill
	mov	dword ptr [ebp - 52], edx       # 4-byte Spill
	jmp	.Lmt_BB31_117
.Lmt_BB31_139:                             # %lor.lhs.false95.i
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	ecx, eax
	xor	ecx, dword ptr [ebp - 60]       # 4-byte Folded Reload
	mov	edi, edx
	xor	edi, dword ptr [ebp - 52]       # 4-byte Folded Reload
	or	edi, ecx
	jne	.Lmt_BB31_117
# %bb.140:                              # %lor.lhs.false95.i
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	edi, dword ptr [ebp - 16]       # 4-byte Reload
	test	edi, edi
	je	.Lmt_BB31_117
# %bb.141:                              # %land.lhs.true99.i
                                        #   in Loop: Header=BB31_118 Depth=3
	mov	ecx, dword ptr [ebp - 64]       # 4-byte Reload
	mov	ecx, dword ptr [ecx + 20]
	cmp	ecx, dword ptr [edi + 20]
	jae	.Lmt_BB31_117
	jmp	.Lmt_BB31_138
	.p2align	4, 0x90
.Lmt_BB31_142:                             # %for.cond.cleanup76.i
                                        #   in Loop: Header=BB31_112 Depth=2
	cmp	dword ptr [ebp - 16], 0         # 4-byte Folded Reload
	je	.Lmt_BB31_146
# %bb.143:                              # %for.body118.i.preheader
                                        #   in Loop: Header=BB31_112 Depth=2
	mov	ecx, offset mt_guard_units
	mov	eax, 599
	mov	edi, dword ptr [ebp - 24]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 44]       # 4-byte Reload
	.p2align	4, 0x90
.Lmt_BB31_144:                             # %for.body118.i
                                        #   Parent Loop BB31_99 Depth=1
                                        #     Parent Loop BB31_112 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	cmp	dword ptr [ecx], 0
	je	.Lmt_BB31_110
# %bb.145:                              # %for.inc137.i
                                        #   in Loop: Header=BB31_144 Depth=3
	add	ecx, 32
	dec	eax
	jne	.Lmt_BB31_144
	jmp	.Lmt_BB31_111
.Lmt_BB31_146:                             #   in Loop: Header=BB31_99 Depth=1
	mov	edi, dword ptr [ebp - 24]       # 4-byte Reload
.Lmt_BB31_147:                             # %while.end.i395
                                        #   in Loop: Header=BB31_99 Depth=1
	test	edi, edi
	je	.Lmt_BB31_172
.Lmt_BB31_148:                             # %for.body153.i.preheader
                                        #   in Loop: Header=BB31_99 Depth=1
	xor	esi, esi
	xor	edx, edx
	.p2align	4, 0x90
.Lmt_BB31_149:                             # %for.body153.i
                                        #   Parent Loop BB31_99 Depth=1
                                        # =>  This Loop Header: Depth=2
                                        #       Child Loop BB31_158 Depth 3
	mov	eax, esi
	shl	eax, 5
	mov	ecx, dword ptr [eax + mt_guard_units]
	test	ecx, ecx
	je	.Lmt_BB31_154
# %bb.150:                              # %lor.lhs.false158.i
                                        #   in Loop: Header=BB31_149 Depth=2
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	mov	edx, dword ptr [ebp - 44]       # 4-byte Reload
	cmp	dword ptr [eax + mt_guard_units+8], edx
	jne	.Lmt_BB31_153
# %bb.151:                              # %if.end162.i
                                        #   in Loop: Header=BB31_149 Depth=2
	mov	edx, dword ptr [mt_state+20]
	add	edx, esi
	imul	edx, edx, -286331153
	ror	edx
	cmp	edx, 143165576
	jbe	.Lmt_BB31_155
# %bb.152:                              #   in Loop: Header=BB31_149 Depth=2
	mov	eax, edi
	mov	edi, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_165
	.p2align	4, 0x90
.Lmt_BB31_153:                             #   in Loop: Header=BB31_149 Depth=2
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
.Lmt_BB31_154:                             # %cleanup171.i
                                        #   in Loop: Header=BB31_149 Depth=2
	cmp	esi, 597
	jbe	.Lmt_BB31_166
	jmp	.Lmt_BB31_167
.Lmt_BB31_155:                             # %if.then166.i
                                        #   in Loop: Header=BB31_149 Depth=2
	mov	dword ptr [ebp - 24], edi       # 4-byte Spill
	mov	edi, dword ptr [mt_observed_count]
	xor	edx, edx
	test	edi, edi
	je	.Lmt_BB31_164
# %bb.156:                              # %for.body.lr.ph.i358.i
                                        #   in Loop: Header=BB31_149 Depth=2
	mov	dword ptr [ebp - 32], eax       # 4-byte Spill
	lea	edx, [eax + mt_guard_units+4]
	mov	dword ptr [ebp - 20], edx       # 4-byte Spill
	mov	edx, offset mt_observed
	jmp	.Lmt_BB31_158
	.p2align	4, 0x90
.Lmt_BB31_157:                             # %for.inc.i367.i
                                        #   in Loop: Header=BB31_158 Depth=3
	add	edx, 28
	dec	edi
	je	.Lmt_BB31_162
.Lmt_BB31_158:                             # %for.body.i362.i
                                        #   Parent Loop BB31_99 Depth=1
                                        #     Parent Loop BB31_149 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	cmp	dword ptr [edx + 24], ecx
	jne	.Lmt_BB31_157
# %bb.159:                              # %land.lhs.true.i371.i
                                        #   in Loop: Header=BB31_158 Depth=3
	mov	ebx, dword ptr [edx + 20]
	mov	eax, ecx
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	ebx, dword ptr [ecx]
	mov	ecx, eax
	mov	ebx, dword ptr [ebp - 28]       # 4-byte Reload
	jne	.Lmt_BB31_157
# %bb.160:                              # %land.lhs.true5.i374.i
                                        #   in Loop: Header=BB31_158 Depth=3
	mov	ebx, dword ptr [edx]
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	ebx, dword ptr [ecx + 12]
	mov	ecx, eax
	mov	ebx, dword ptr [ebp - 28]       # 4-byte Reload
	jne	.Lmt_BB31_157
# %bb.161:                              # %land.lhs.true8.i376.i
                                        #   in Loop: Header=BB31_158 Depth=3
	mov	ebx, dword ptr [edx + 4]
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	ebx, dword ptr [ecx + 8]
	mov	ecx, eax
	mov	ebx, dword ptr [ebp - 28]       # 4-byte Reload
	jne	.Lmt_BB31_157
	jmp	.Lmt_BB31_163
.Lmt_BB31_162:                             #   in Loop: Header=BB31_149 Depth=2
	xor	edx, edx
.Lmt_BB31_163:                             # %guard_observed.exit379.i
                                        #   in Loop: Header=BB31_149 Depth=2
	mov	eax, dword ptr [ebp - 32]       # 4-byte Reload
.Lmt_BB31_164:                             # %guard_observed.exit379.i
                                        #   in Loop: Header=BB31_149 Depth=2
	lea	ecx, [eax + mt_guard_units]
	mov	edi, dword ptr [ebp - 16]       # 4-byte Reload
	mov	dword ptr [esp + 4], edi
	mov	dword ptr [esp], ebx
	call	guard_order
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
	dec	eax
.Lmt_BB31_165:                             # %if.end169.i
                                        #   in Loop: Header=BB31_149 Depth=2
	inc	edi
	mov	edx, edi
	mov	edi, eax
	cmp	esi, 597
	ja	.Lmt_BB31_167
.Lmt_BB31_166:                             # %cleanup171.i
                                        #   in Loop: Header=BB31_149 Depth=2
	inc	esi
	test	edi, edi
	jne	.Lmt_BB31_149
.Lmt_BB31_167:                             # %cleanup178.i.loopexit
                                        #   in Loop: Header=BB31_99 Depth=1
	mov	ecx, dword ptr [mt_state+16]
.Lmt_BB31_168:                             # %cleanup178.i
                                        #   in Loop: Header=BB31_99 Depth=1
	mov	eax, dword ptr [ebp - 40]       # 4-byte Reload
	inc	eax
	mov	dword ptr [ebp - 40], eax       # 4-byte Spill
	cmp	eax, ecx
	jae	.Lmt_BB31_170
# %bb.169:                              # %cleanup178.i
                                        #   in Loop: Header=BB31_99 Depth=1
	test	edi, edi
	jne	.Lmt_BB31_99
	jmp	.Lmt_BB31_170
.Lmt_BB31_107:                             #   in Loop: Header=BB31_99 Depth=1
	lea	ebx, [eax + ecx + 32]
	jmp	.Lmt_BB31_108
.Lmt_BB31_170:                             # %guard_tick.exit
	cmp	dword ptr [mt_version], 2
	je	.Lmt_BB31_173
.Lmt_BB31_171:                             # %guard_tick.exit
	mov	dword ptr [ebp - 28], 0         # 4-byte Folded Spill
	test	ecx, ecx
	jne	.Lmt_BB31_174
	jmp	.Lmt_BB31_370
.Lmt_BB31_172:                             # %while.end.i395.guard_tick.exit.loopexit_crit_edge
	mov	ecx, dword ptr [mt_state+16]
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB31_171
.Lmt_BB31_173:
	mov	eax, dword ptr [mt_values+16]
	mov	dword ptr [ebp - 28], eax       # 4-byte Spill
	test	ecx, ecx
	je	.Lmt_BB31_370
.Lmt_BB31_174:                             # %for.body23.preheader
	xor	edx, edx
	mov	dword ptr [ebp - 40], 32        # 4-byte Folded Spill
	mov	dword ptr [ebp - 20], 32        # 4-byte Folded Spill
	mov	dword ptr [ebp - 52], 0         # 4-byte Folded Spill
	jmp	.Lmt_BB31_177
	.p2align	4, 0x90
.Lmt_BB31_181:                             # %land.lhs.true36
                                        #   in Loop: Header=BB31_177 Depth=1
	cmp	dword ptr [edi], 0
	je	.Lmt_BB31_183
	.p2align	4, 0x90
.Lmt_BB31_175:                             #   in Loop: Header=BB31_177 Depth=1
	mov	edi, dword ptr [ebp - 20]       # 4-byte Reload
.Lmt_BB31_176:                             # %for.inc270
                                        #   in Loop: Header=BB31_177 Depth=1
	inc	edx
	mov	ecx, dword ptr [mt_state+16]
	cmp	edx, ecx
	mov	dword ptr [ebp - 20], edi       # 4-byte Spill
	jae	.Lmt_BB31_370
.Lmt_BB31_177:                             # %for.body23
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB31_193 Depth 2
                                        #     Child Loop BB31_200 Depth 2
                                        #       Child Loop BB31_224 Depth 3
                                        #       Child Loop BB31_292 Depth 3
                                        #       Child Loop BB31_321 Depth 3
                                        #       Child Loop BB31_207 Depth 3
                                        #       Child Loop BB31_239 Depth 3
	mov	eax, dword ptr [ebp - 28]       # 4-byte Reload
	lea	esi, [edx + eax]
	cmp	esi, ecx
	mov	eax, 0
	jb	.Lmt_BB31_179
# %bb.178:                              # %for.body23
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	eax, ecx
.Lmt_BB31_179:                             # %for.body23
                                        #   in Loop: Header=BB31_177 Depth=1
	sub	esi, eax
	mov	ebx, dword ptr [4*esi + mt_rules]
	mov	eax, dword ptr [ebx + 4]
	test	al, 1
	je	.Lmt_BB31_175
# %bb.180:                              # %lor.lhs.false32
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	ecx, esi
	shl	ecx, 5
	lea	edi, [ecx + mt_state+32]
	test	al, 2
	je	.Lmt_BB31_181
.Lmt_BB31_183:                             # %lor.lhs.false38
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	dword ptr [ebp - 88], edi       # 4-byte Spill
	mov	eax, dword ptr [mt_state+20]
	cmp	eax, dword ptr [ecx + mt_state+36]
	jb	.Lmt_BB31_175
# %bb.185:                              # %if.end41
                                        #   in Loop: Header=BB31_177 Depth=1
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB31_190
# %bb.186:                              # %land.lhs.true43
                                        #   in Loop: Header=BB31_177 Depth=1
	cmp	dword ptr [4*esi + mt_values+2836], 0
	je	.Lmt_BB31_190
# %bb.187:                              # %if.then46
                                        #   in Loop: Header=BB31_177 Depth=1
	cmp	eax, dword ptr [4*esi + mt_values+3092]
	jb	.Lmt_BB31_175
# %bb.189:                              # %if.end50
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	dword ptr [4*esi + mt_values+3092], 0
	mov	dword ptr [4*esi + mt_values+2836], 0
.Lmt_BB31_190:                             # %if.end53
                                        #   in Loop: Header=BB31_177 Depth=1
	lea	eax, [ecx + mt_state+48]
	mov	dword ptr [ebp - 100], eax      # 4-byte Spill
	cmp	dword ptr [ecx + mt_state+48], 0
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	mov	dword ptr [ebp - 32], esi       # 4-byte Spill
	mov	dword ptr [ebp - 84], ecx       # 4-byte Spill
	jne	.Lmt_BB31_197
# %bb.191:                              # %for.cond56.preheader
                                        #   in Loop: Header=BB31_177 Depth=1
	cmp	dword ptr [ebx + 12], 0
	je	.Lmt_BB31_196
# %bb.192:                              # %for.body59.preheader
                                        #   in Loop: Header=BB31_177 Depth=1
	lea	edi, [ebx + 32]
	xor	esi, esi
	.p2align	4, 0x90
.Lmt_BB31_193:                             # %for.body59
                                        #   Parent Loop BB31_177 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	mov	ecx, edi
	call	matches
	test	eax, eax
	mov	eax, dword ptr [ebx + 12]
	je	.Lmt_BB31_195
# %bb.194:                              # %for.inc65
                                        #   in Loop: Header=BB31_193 Depth=2
	inc	esi
	add	edi, 32
	cmp	esi, eax
	jb	.Lmt_BB31_193
.Lmt_BB31_195:                             # %for.end67
                                        #   in Loop: Header=BB31_177 Depth=1
	cmp	esi, eax
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	esi, dword ptr [ebp - 32]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 84]       # 4-byte Reload
	jne	.Lmt_BB31_175
.Lmt_BB31_196:                             # %cleanup.thread
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	eax, dword ptr [ebp - 100]      # 4-byte Reload
	mov	dword ptr [eax], 1
.Lmt_BB31_197:                             # %if.end73
                                        #   in Loop: Header=BB31_177 Depth=1
	lea	eax, [ecx + mt_state+40]
	mov	dword ptr [ebp - 60], eax       # 4-byte Spill
	mov	eax, dword ptr [ecx + mt_state+40]
	cmp	eax, dword ptr [ebx + 16]
	jae	.Lmt_BB31_343
# %bb.198:                              # %while.body.lr.ph
                                        #   in Loop: Header=BB31_177 Depth=1
	lea	edi, [ebx + 32]
	mov	dword ptr [ebp - 108], edi      # 4-byte Spill
	lea	ecx, [ecx + mt_state+44]
	mov	dword ptr [ebp - 64], ecx       # 4-byte Spill
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	mov	dword ptr [ebp - 24], ebx       # 4-byte Spill
	jmp	.Lmt_BB31_200
	.p2align	4, 0x90
.Lmt_BB31_199:                             # %cleanup214
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	eax, dword ptr [ebx + 16]
	mov	ecx, dword ptr [ebp - 44]       # 4-byte Reload
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
	jae	.Lmt_BB31_343
.Lmt_BB31_200:                             # %while.body
                                        #   Parent Loop BB31_177 Depth=1
                                        # =>  This Loop Header: Depth=2
                                        #       Child Loop BB31_224 Depth 3
                                        #       Child Loop BB31_292 Depth 3
                                        #       Child Loop BB31_321 Depth 3
                                        #       Child Loop BB31_207 Depth 3
                                        #       Child Loop BB31_239 Depth 3
	sub	ecx, 1
	jb	.Lmt_BB31_368
# %bb.201:                              # %if.end82
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [ebp - 44], ecx       # 4-byte Spill
	add	eax, dword ptr [ebx + 12]
	shl	eax, 5
	mov	ecx, dword ptr [ebp - 108]      # 4-byte Reload
	lea	edi, [ecx + eax]
	mov	ebx, dword ptr [ebx + eax + 32]
	cmp	ebx, 8
	jg	.Lmt_BB31_219
# %bb.202:                              # %if.end82
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 1
	je	.Lmt_BB31_237
# %bb.203:                              # %if.end82
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 2
	jne	.Lmt_BB31_227
# %bb.204:                              # %if.then134
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	esi, 1
	mov	ebx, -72
	jmp	.Lmt_BB31_207
.Lmt_BB31_205:                             # %if.end36.i
                                        #   in Loop: Header=BB31_207 Depth=3
	mov	dword ptr [ebx + mt_state+2164], 1
	mov	eax, dword ptr [edi + 8]
	mov	word ptr [ebx + mt_state+2168], ax
	mov	ecx, dword ptr [edi + 12]
	mov	word ptr [ebx + mt_state+2170], cx
	movzx	edx, word ptr [edi + 16]
	mov	word ptr [ebx + mt_state+2172], dx
	movzx	edx, word ptr [edi + 20]
	mov	word ptr [ebx + mt_state+2174], dx
	mov	dword ptr [esp + 8], ecx
	mov	dword ptr [esp + 4], eax
	mov	dword ptr [esp], esi
	call	mt_host_airstrike
	.p2align	4, 0x90
.Lmt_BB31_206:                             # %for.inc55.i
                                        #   in Loop: Header=BB31_207 Depth=3
	inc	esi
	add	ebx, 12
	je	.Lmt_BB31_226
.Lmt_BB31_207:                             # %for.body.i408
                                        #   Parent Loop BB31_177 Depth=1
                                        #     Parent Loop BB31_200 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	call	mt_host_human
	cmp	esi, eax
	je	.Lmt_BB31_206
# %bb.208:                              # %lor.lhs.false.i
                                        #   in Loop: Header=BB31_207 Depth=3
	mov	eax, dword ptr [edi + 4]
	cmp	eax, -1
	je	.Lmt_BB31_210
# %bb.209:                              # %lor.lhs.false.i
                                        #   in Loop: Header=BB31_207 Depth=3
	cmp	esi, eax
	jne	.Lmt_BB31_206
.Lmt_BB31_210:                             # %if.end.i
                                        #   in Loop: Header=BB31_207 Depth=3
	cmp	eax, -1
	jne	.Lmt_BB31_212
# %bb.211:                              # %land.lhs.true7.i413
                                        #   in Loop: Header=BB31_207 Depth=3
	mov	dword ptr [esp], esi
	call	mt_host_is_ai
	test	eax, eax
	je	.Lmt_BB31_206
.Lmt_BB31_212:                             # %if.end10.i
                                        #   in Loop: Header=BB31_207 Depth=3
	movzx	eax, word ptr [ebx + mt_state+2174]
	cmp	ax, word ptr [edi + 20]
	jne	.Lmt_BB31_205
# %bb.213:                              # %if.end10.i
                                        #   in Loop: Header=BB31_207 Depth=3
	movzx	eax, word ptr [edi + 16]
	cmp	word ptr [ebx + mt_state+2172], ax
	jne	.Lmt_BB31_205
# %bb.214:                              # %if.end10.i
                                        #   in Loop: Header=BB31_207 Depth=3
	movzx	eax, word ptr [edi + 12]
	cmp	word ptr [ebx + mt_state+2170], ax
	jne	.Lmt_BB31_205
# %bb.215:                              # %if.end10.i
                                        #   in Loop: Header=BB31_207 Depth=3
	mov	eax, dword ptr [edi + 8]
	cmp	word ptr [ebx + mt_state+2168], ax
	jne	.Lmt_BB31_205
# %bb.216:                              # %if.end10.i
                                        #   in Loop: Header=BB31_207 Depth=3
	cmp	dword ptr [ebx + mt_state+2164], 0
	je	.Lmt_BB31_205
# %bb.217:                              # %if.end10.i
                                        #   in Loop: Header=BB31_207 Depth=3
	test	eax, eax
	jle	.Lmt_BB31_205
# %bb.218:                              # %land.lhs.true32.i
                                        #   in Loop: Header=BB31_207 Depth=3
	mov	dword ptr [esp], esi
	call	mt_host_airstrike_pending
	test	eax, eax
	jne	.Lmt_BB31_206
	jmp	.Lmt_BB31_205
	.p2align	4, 0x90
.Lmt_BB31_219:                             # %if.end82
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 9
	je	.Lmt_BB31_246
# %bb.220:                              # %if.end82
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 111
	jne	.Lmt_BB31_227
# %bb.221:                              # %if.then138
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	byte ptr [mt_snapshot_ok], 1
	jne	.Lmt_BB31_342
# %bb.222:                              # %lor.lhs.false140
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	esi, dword ptr [4*esi + mt_rules]
	cmp	dword ptr [esi + 12], 0
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	je	.Lmt_BB31_363
# %bb.223:                              # %for.body.i417.preheader
                                        #   in Loop: Header=BB31_200 Depth=2
	lea	edi, [esi + 32]
	xor	ebx, ebx
	.p2align	4, 0x90
.Lmt_BB31_224:                             # %for.body.i417
                                        #   Parent Loop BB31_177 Depth=1
                                        #     Parent Loop BB31_200 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	mov	ecx, edi
	call	matches
	test	eax, eax
	je	.Lmt_BB31_226
# %bb.225:                              # %for.cond.i
                                        #   in Loop: Header=BB31_224 Depth=3
	inc	ebx
	add	edi, 32
	cmp	ebx, dword ptr [esi + 12]
	jb	.Lmt_BB31_224
	jmp	.Lmt_BB31_341
	.p2align	4, 0x90
.Lmt_BB31_226:                             #   in Loop: Header=BB31_200 Depth=2
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_332
.Lmt_BB31_227:                             # %if.else149
                                        #   in Loop: Header=BB31_200 Depth=2
	lea	ecx, [ebx - 106]
	cmp	ecx, 2
	ja	.Lmt_BB31_247
# %bb.228:                              # %if.then155
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	eax, dword ptr [edi + 4]
	cmp	eax, -2
	jne	.Lmt_BB31_230
# %bb.229:                              # %cond.true.i
                                        #   in Loop: Header=BB31_200 Depth=2
	call	mt_host_human
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ebx, dword ptr [edi]
.Lmt_BB31_230:                             # %cond.end.i
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 106
	mov	dword ptr [ebp - 36], eax       # 4-byte Spill
	jne	.Lmt_BB31_255
# %bb.231:                              # %if.then.i444
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [esp], eax
	call	mt_host_cash
	test	eax, eax
	jg	.Lmt_BB31_233
# %bb.232:                              # %if.then.i444
                                        #   in Loop: Header=BB31_200 Depth=2
	xor	eax, eax
.Lmt_BB31_233:                             # %if.then.i444
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	edx, dword ptr [edi + 8]
	mov	ecx, dword ptr [edi + 12]
	test	edx, edx
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	je	.Lmt_BB31_285
# %bb.234:                              # %if.then.i444
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	edx, 1
	jne	.Lmt_BB31_282
# %bb.235:                              # %cond.true17.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	edx, eax
	xor	edx, 2147483647
	cmp	ecx, edx
	mov	edx, 2147483647
	ja	.Lmt_BB31_284
# %bb.236:                              # %cond.true17.i
                                        #   in Loop: Header=BB31_200 Depth=2
	add	eax, ecx
	jmp	.Lmt_BB31_283
.Lmt_BB31_237:                             # %while.cond92.preheader
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	eax, dword ptr [ebp - 64]       # 4-byte Reload
	mov	eax, dword ptr [eax]
	mov	ecx, dword ptr [edi + 12]
	cmp	eax, ecx
	jae	.Lmt_BB31_252
# %bb.238:                              # %while.body95.lr.ph
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	esi, dword ptr [ebp - 52]       # 4-byte Reload
	mov	ebx, dword ptr [ebp - 40]       # 4-byte Reload
	add	esi, ebx
	mov	dword ptr [ebp - 36], esi       # 4-byte Spill
	mov	esi, ebx
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	.p2align	4, 0x90
.Lmt_BB31_239:                             # %while.body95
                                        #   Parent Loop BB31_177 Depth=1
                                        #     Parent Loop BB31_200 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	sub	esi, 1
	jb	.Lmt_BB31_277
# %bb.240:                              # %if.end101
                                        #   in Loop: Header=BB31_239 Depth=3
	cmp	byte ptr [mt_snapshot_ok], 1
	jne	.Lmt_BB31_278
# %bb.241:                              # %lor.lhs.false103
                                        #   in Loop: Header=BB31_239 Depth=3
	mov	edx, dword ptr [mt_nodes]
	add	edx, dword ptr [ebp - 52]       # 4-byte Folded Reload
	cmp	edx, 598
	ja	.Lmt_BB31_279
# %bb.242:                              # %if.end107
                                        #   in Loop: Header=BB31_239 Depth=3
	mov	eax, dword ptr [edi + 4]
	cmp	eax, -2
	jne	.Lmt_BB31_244
# %bb.243:                              # %cond.true111
                                        #   in Loop: Header=BB31_239 Depth=3
	call	mt_host_human
.Lmt_BB31_244:                             # %cond.end115
                                        #   in Loop: Header=BB31_239 Depth=3
	mov	ecx, dword ptr [edi + 8]
	mov	edx, dword ptr [edi + 16]
	mov	ebx, dword ptr [edi + 20]
	mov	dword ptr [esp + 12], ebx
	mov	dword ptr [esp + 8], edx
	mov	dword ptr [esp + 4], ecx
	mov	dword ptr [esp], eax
	call	mt_host_spawn
	test	eax, eax
	mov	ecx, dword ptr [ebp - 64]       # 4-byte Reload
	mov	eax, dword ptr [ecx]
	je	.Lmt_BB31_280
# %bb.245:                              # %if.end123
                                        #   in Loop: Header=BB31_239 Depth=3
	inc	eax
	mov	dword ptr [ecx], eax
	inc	dword ptr [ebp - 52]            # 4-byte Folded Spill
	mov	ecx, dword ptr [edi + 12]
	cmp	eax, ecx
	mov	dword ptr [ebp - 40], esi       # 4-byte Spill
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	jb	.Lmt_BB31_239
	jmp	.Lmt_BB31_254
.Lmt_BB31_246:                             # %if.then148
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	byte ptr [mt_convoy_started], 1
.Lmt_BB31_332:                             #   in Loop: Header=BB31_200 Depth=2
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	jmp	.Lmt_BB31_333
.Lmt_BB31_247:                             # %if.else160
                                        #   in Loop: Header=BB31_200 Depth=2
	lea	ecx, [ebx - 109]
	cmp	ecx, 1
	ja	.Lmt_BB31_261
# %bb.248:                              # %if.then166
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ecx, dword ptr [edi + 4]
	mov	esi, dword ptr [edi + 8]
	shl	ecx, 5
	xor	edx, edx
	cmp	ebx, 109
	setne	dl
	mov	eax, dword ptr [ecx + 4*edx + mh_rows-28]
	mov	ecx, dword ptr [edi + 12]
	test	esi, esi
	je	.Lmt_BB31_281
# %bb.249:                              # %if.then166
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	edx, dword ptr [4*eax + mt_values+1044]
	cmp	esi, 1
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	jne	.Lmt_BB31_286
# %bb.250:                              # %cond.true20.i.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	esi, edx
	xor	esi, 2147483647
	cmp	ecx, esi
	mov	esi, 2147483647
	ja	.Lmt_BB31_288
# %bb.251:                              # %cond.true20.i.i
                                        #   in Loop: Header=BB31_200 Depth=2
	add	edx, ecx
	jmp	.Lmt_BB31_287
.Lmt_BB31_252:                             #   in Loop: Header=BB31_200 Depth=2
	mov	esi, dword ptr [ebp - 40]       # 4-byte Reload
.Lmt_BB31_253:                             # %while.end
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
.Lmt_BB31_254:                             # %while.end
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	eax, ecx
	mov	dword ptr [ebp - 40], esi       # 4-byte Spill
	mov	esi, dword ptr [ebp - 32]       # 4-byte Reload
	je	.Lmt_BB31_333
	jmp	.Lmt_BB31_343
.Lmt_BB31_255:                             # %if.end.i424
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	byte ptr [mt_snapshot_ok], 1
	jne	.Lmt_BB31_342
# %bb.256:                              # %if.end35.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ecx, dword ptr [edi + 12]
	call	engine_area
	mov	ebx, eax
	mov	ecx, dword ptr [edi + 16]
	call	engine_area
	mov	dword ptr [ebp - 72], ebx       # 4-byte Spill
	test	ebx, ebx
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	je	.Lmt_BB31_366
# %bb.257:                              # %if.end35.i
                                        #   in Loop: Header=BB31_200 Depth=2
	test	eax, eax
	je	.Lmt_BB31_366
# %bb.258:                              # %if.end43.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ecx, eax
	mov	edx, dword ptr [eax + 12]
	mov	eax, dword ptr [eax + 4]
	mov	dword ptr [ebp - 48], eax       # 4-byte Spill
	mov	eax, dword ptr [ecx + 8]
	mov	dword ptr [ebp - 56], eax       # 4-byte Spill
	sub	edx, dword ptr [ebp - 48]       # 4-byte Folded Reload
	mov	eax, edx
	shr	eax, 31
	add	eax, edx
	sar	eax
	add	eax, dword ptr [ebp - 48]       # 4-byte Folded Reload
	mov	dword ptr [ebp - 96], eax       # 4-byte Spill
	mov	dword ptr [ebp - 48], ecx       # 4-byte Spill
	mov	ecx, dword ptr [ecx + 16]
	mov	edx, dword ptr [ebp - 56]       # 4-byte Reload
	sub	ecx, edx
	mov	eax, ecx
	shr	eax, 31
	add	eax, ecx
	sar	eax
	add	eax, edx
	mov	dword ptr [ebp - 92], eax       # 4-byte Spill
	cmp	dword ptr [edi], 108
	mov	eax, dword ptr [mt_observed_count]
	jne	.Lmt_BB31_276
# %bb.259:                              # %for.cond.preheader.i434
                                        #   in Loop: Header=BB31_200 Depth=2
	test	eax, eax
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	je	.Lmt_BB31_343
# %bb.260:                              # %for.body.i435.preheader
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [ebp - 80], -1        # 4-byte Folded Spill
	mov	dword ptr [ebp - 56], 0         # 4-byte Folded Spill
	mov	ebx, offset mt_observed
	mov	dword ptr [ebp - 76], -1        # 4-byte Folded Spill
	xor	esi, esi
	mov	ecx, dword ptr [ebp - 48]       # 4-byte Reload
	jmp	.Lmt_BB31_292
.Lmt_BB31_261:                             # %if.else167
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 101
	jl	.Lmt_BB31_269
# %bb.262:                              # %if.then170
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 102
	jg	.Lmt_BB31_306
# %bb.263:                              # %if.then170
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 101
	je	.Lmt_BB31_314
# %bb.264:                              # %if.then170
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 102
	jne	.Lmt_BB31_310
# %bb.265:                              # %if.then10.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	eax, dword ptr [edi + 4]
	mov	esi, dword ptr [edi + 8]
	mov	ecx, dword ptr [edi + 12]
	test	esi, esi
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	je	.Lmt_BB31_340
# %bb.266:                              # %if.then10.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	edx, dword ptr [4*eax + mt_values+1044]
	cmp	esi, 1
	jne	.Lmt_BB31_337
# %bb.267:                              # %cond.true20.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	esi, edx
	xor	esi, 2147483647
	cmp	ecx, esi
	mov	esi, 2147483647
	ja	.Lmt_BB31_339
# %bb.268:                              # %cond.true20.i
                                        #   in Loop: Header=BB31_200 Depth=2
	add	ecx, edx
	mov	esi, ecx
	jmp	.Lmt_BB31_339
.Lmt_BB31_269:                             # %if.else171
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 5
	jl	.Lmt_BB31_272
# %bb.270:                              # %land.lhs.true174
                                        #   in Loop: Header=BB31_200 Depth=2
	and	ebx, 2147483645
	xor	edx, edx
	cmp	ebx, 5
	setne	dl
	add	edx, 3
	mov	ecx, edi
	call	count_matches
	test	eax, eax
	je	.Lmt_BB31_367
# %bb.271:                              # %land.lhs.true174.if.end183_crit_edge
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ebx, dword ptr [edi]
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
.Lmt_BB31_272:                             # %if.end183
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ecx, 2
	cmp	ebx, 6
	ja	.Lmt_BB31_336
# %bb.273:                              # %if.end183
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	esi, 104
	bt	esi, ebx
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	jae	.Lmt_BB31_275
# %bb.274:                              #   in Loop: Header=BB31_200 Depth=2
	mov	ecx, 1
.Lmt_BB31_275:                             # %lor.end192
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [mt_state+24], ecx
	mov	dword ptr [mt_state+28], 1
	jmp	.Lmt_BB31_333
.Lmt_BB31_276:                             #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [ebp - 56], 0         # 4-byte Folded Spill
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
	jmp	.Lmt_BB31_304
.Lmt_BB31_277:                             # %if.then97
                                        #   in Loop: Header=BB31_200 Depth=2
	xor	esi, esi
	cmp	dword ptr [mt_version], 1
	mov	edi, dword ptr [ebp - 36]       # 4-byte Reload
	mov	dword ptr [ebp - 52], edi       # 4-byte Spill
	jne	.Lmt_BB31_254
	jmp	.Lmt_BB31_370
.Lmt_BB31_278:                             #   in Loop: Header=BB31_200 Depth=2
	mov	esi, dword ptr [ebp - 40]       # 4-byte Reload
	jmp	.Lmt_BB31_254
.Lmt_BB31_279:                             #   in Loop: Header=BB31_200 Depth=2
	mov	esi, dword ptr [ebp - 40]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_254
.Lmt_BB31_280:                             # %cond.end115.while.end.loopexit.loopexit_crit_edge
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ecx, dword ptr [edi + 12]
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_253
.Lmt_BB31_281:                             #   in Loop: Header=BB31_200 Depth=2
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	jmp	.Lmt_BB31_289
.Lmt_BB31_282:                             # %cond.false23.i
                                        #   in Loop: Header=BB31_200 Depth=2
	xor	edx, edx
	sub	eax, ecx
	jb	.Lmt_BB31_284
.Lmt_BB31_283:                             # %cond.false23.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	edx, eax
.Lmt_BB31_284:                             # %cond.false23.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ecx, edx
.Lmt_BB31_285:                             # %cond.end32.i448
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [esp + 4], ecx
	mov	eax, dword ptr [ebp - 36]       # 4-byte Reload
	mov	dword ptr [esp], eax
	call	mt_host_set_cash
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_333
.Lmt_BB31_286:                             # %cond.false26.i.i
                                        #   in Loop: Header=BB31_200 Depth=2
	xor	esi, esi
	sub	edx, ecx
	jb	.Lmt_BB31_288
.Lmt_BB31_287:                             # %cond.false26.i.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	esi, edx
.Lmt_BB31_288:                             # %cond.false26.i.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ecx, esi
.Lmt_BB31_289:                             # %mh_change.exit
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [4*eax + mt_values+1044], ecx
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_333
.Lmt_BB31_290:                             #   in Loop: Header=BB31_292 Depth=3
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 48]       # 4-byte Reload
	.p2align	4, 0x90
.Lmt_BB31_291:                             # %cleanup.i
                                        #   in Loop: Header=BB31_292 Depth=3
	inc	esi
	mov	eax, dword ptr [mt_observed_count]
	add	ebx, 28
	cmp	esi, eax
	jae	.Lmt_BB31_303
.Lmt_BB31_292:                             # %for.body.i435
                                        #   Parent Loop BB31_177 Depth=1
                                        #     Parent Loop BB31_200 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	cmp	dword ptr [ebx + 16], 0
	je	.Lmt_BB31_291
# %bb.293:                              # %land.lhs.true.i.i439
                                        #   in Loop: Header=BB31_292 Depth=3
	mov	eax, dword ptr [ebx + 8]
	cmp	eax, dword ptr [ecx + 4]
	jl	.Lmt_BB31_291
# %bb.294:                              # %land.lhs.true1.i.i
                                        #   in Loop: Header=BB31_292 Depth=3
	cmp	eax, dword ptr [ecx + 12]
	jge	.Lmt_BB31_291
# %bb.295:                              # %land.lhs.true4.i.i
                                        #   in Loop: Header=BB31_292 Depth=3
	mov	eax, dword ptr [ebx + 12]
	cmp	eax, dword ptr [ecx + 8]
	jl	.Lmt_BB31_291
# %bb.296:                              # %engine_inside.exit.i
                                        #   in Loop: Header=BB31_292 Depth=3
	cmp	eax, dword ptr [ecx + 16]
	jge	.Lmt_BB31_291
# %bb.297:                              # %lor.lhs.false58.i
                                        #   in Loop: Header=BB31_292 Depth=3
	mov	eax, dword ptr [ebx]
	mov	dword ptr [esp + 4], eax
	mov	eax, dword ptr [ebp - 36]       # 4-byte Reload
	mov	dword ptr [esp], eax
	call	mt_host_hostile
	test	eax, eax
	je	.Lmt_BB31_290
# %bb.298:                              # %if.end62.i
                                        #   in Loop: Header=BB31_292 Depth=3
	mov	eax, dword ptr [ebx + 8]
	mov	ecx, dword ptr [ebx + 12]
	sub	eax, dword ptr [ebp - 96]       # 4-byte Folded Reload
	sub	ecx, dword ptr [ebp - 92]       # 4-byte Folded Reload
	imul	eax
	mov	dword ptr [ebp - 68], edx       # 4-byte Spill
	mov	dword ptr [ebp - 104], eax      # 4-byte Spill
	mov	eax, ecx
	imul	ecx
	add	eax, dword ptr [ebp - 104]      # 4-byte Folded Reload
	adc	edx, dword ptr [ebp - 68]       # 4-byte Folded Reload
	cmp	eax, dword ptr [ebp - 80]       # 4-byte Folded Reload
	mov	dword ptr [ebp - 68], edx       # 4-byte Spill
	mov	ecx, edx
	sbb	ecx, dword ptr [ebp - 76]       # 4-byte Folded Reload
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 48]       # 4-byte Reload
	jae	.Lmt_BB31_300
.Lmt_BB31_299:                             # %if.then80.i
                                        #   in Loop: Header=BB31_292 Depth=3
	mov	dword ptr [ebp - 80], eax       # 4-byte Spill
	mov	eax, dword ptr [ebp - 68]       # 4-byte Reload
	mov	dword ptr [ebp - 76], eax       # 4-byte Spill
	mov	dword ptr [ebp - 56], ebx       # 4-byte Spill
	jmp	.Lmt_BB31_291
.Lmt_BB31_300:                             # %lor.lhs.false72.i
                                        #   in Loop: Header=BB31_292 Depth=3
	mov	ecx, eax
	xor	ecx, dword ptr [ebp - 80]       # 4-byte Folded Reload
	mov	edx, dword ptr [ebp - 68]       # 4-byte Reload
	xor	edx, dword ptr [ebp - 76]       # 4-byte Folded Reload
	or	edx, ecx
	jne	.Lmt_BB31_290
# %bb.301:                              # %lor.lhs.false72.i
                                        #   in Loop: Header=BB31_292 Depth=3
	mov	edx, dword ptr [ebp - 56]       # 4-byte Reload
	test	edx, edx
	je	.Lmt_BB31_290
# %bb.302:                              # %land.lhs.true76.i
                                        #   in Loop: Header=BB31_292 Depth=3
	mov	ecx, dword ptr [ebx + 20]
	cmp	ecx, dword ptr [edx + 20]
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 48]       # 4-byte Reload
	jae	.Lmt_BB31_291
	jmp	.Lmt_BB31_299
.Lmt_BB31_303:                             # %for.cond.cleanup.i
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	dword ptr [ebp - 56], 0         # 4-byte Folded Reload
	mov	esi, dword ptr [ebp - 32]       # 4-byte Reload
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
	je	.Lmt_BB31_343
.Lmt_BB31_304:                             # %if.end86.i
                                        #   in Loop: Header=BB31_200 Depth=2
	test	eax, eax
	je	.Lmt_BB31_333
# %bb.305:                              # %for.body92.lr.ph.i
                                        #   in Loop: Header=BB31_200 Depth=2
	xor	esi, esi
	mov	ebx, offset mt_observed+24
	jmp	.Lmt_BB31_321
.Lmt_BB31_306:                             # %if.then170
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 103
	je	.Lmt_BB31_317
# %bb.307:                              # %if.then170
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	ebx, 104
	jne	.Lmt_BB31_310
# %bb.308:                              # %if.then49.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	eax, dword ptr [edi + 4]
	lea	eax, [eax + 2*eax]
	cmp	dword ptr [4*eax + mt_values+2072], 0
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	je	.Lmt_BB31_333
# %bb.309:                              # %if.then55.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ecx, dword ptr [edi + 8]
	mov	dword ptr [4*eax + mt_values+2076], ecx
	jmp	.Lmt_BB31_333
.Lmt_BB31_310:                             # %if.else58.i
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	dword ptr [edi + 4], 0
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	je	.Lmt_BB31_333
# %bb.311:                              # %if.then61.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [4*esi + mt_values+2836], 1
	mov	eax, dword ptr [edi + 4]
	mov	ecx, dword ptr [mt_state+20]
	mov	edx, ecx
	xor	edx, 2147483647
	cmp	eax, edx
	mov	edx, 2147483647
	ja	.Lmt_BB31_313
# %bb.312:                              # %if.then61.i
                                        #   in Loop: Header=BB31_200 Depth=2
	add	ecx, eax
	mov	edx, ecx
.Lmt_BB31_313:                             # %if.then61.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [4*esi + mt_values+3092], edx
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_333
.Lmt_BB31_314:                             # %if.then.i462
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	eax, dword ptr [edi + 4]
	mov	ecx, dword ptr [edi + 8]
	cmp	ecx, 2
	jne	.Lmt_BB31_316
# %bb.315:                              # %cond.true.i468
                                        #   in Loop: Header=BB31_200 Depth=2
	xor	ecx, ecx
	cmp	dword ptr [4*eax + mt_values+20], 0
	sete	cl
.Lmt_BB31_316:                             # %cond.end.i465
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [4*eax + mt_values+20], ecx
	jmp	.Lmt_BB31_332
.Lmt_BB31_317:                             # %if.then42.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	eax, dword ptr [edi + 4]
	shl	eax, 2
	mov	dword ptr [eax + 2*eax + mt_values+2072], 1
	mov	dword ptr [eax + 2*eax + mt_values+2076], 0
	mov	ecx, dword ptr [edi + 8]
	mov	dword ptr [eax + 2*eax + mt_values+2068], ecx
	jmp	.Lmt_BB31_332
.Lmt_BB31_318:                             # %cond.true121.i
                                        #   in Loop: Header=BB31_321 Depth=3
	mov	ecx, dword ptr [ecx + 24]
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
.Lmt_BB31_319:                             # %cond.end124.i
                                        #   in Loop: Header=BB31_321 Depth=3
	mov	al, dl
	add	eax, 1523
	mov	edx, dword ptr [ebx]
	mov	ecx, dword ptr [ebp - 92]       # 4-byte Reload
	mov	dword ptr [esp + 16], ecx
	mov	ecx, dword ptr [ebp - 96]       # 4-byte Reload
	mov	dword ptr [esp + 12], ecx
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	mov	dword ptr [esp + 8], ecx
	mov	dword ptr [esp + 4], eax
	mov	dword ptr [esp], edx
	call	mt_host_order
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
	.p2align	4, 0x90
.Lmt_BB31_320:                             # %cleanup127.i
                                        #   in Loop: Header=BB31_321 Depth=3
	inc	esi
	add	ebx, 28
	cmp	esi, dword ptr [mt_observed_count]
	jae	.Lmt_BB31_332
.Lmt_BB31_321:                             # %for.body92.i
                                        #   Parent Loop BB31_177 Depth=1
                                        #     Parent Loop BB31_200 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	cmp	dword ptr [ebx - 24], ecx
	jne	.Lmt_BB31_320
# %bb.322:                              # %lor.lhs.false98.i
                                        #   in Loop: Header=BB31_321 Depth=3
	mov	eax, dword ptr [edi + 8]
	cmp	eax, -1
	je	.Lmt_BB31_324
# %bb.323:                              # %land.lhs.true102.i
                                        #   in Loop: Header=BB31_321 Depth=3
	cmp	eax, dword ptr [ebx - 20]
	jne	.Lmt_BB31_320
.Lmt_BB31_324:                             # %lor.lhs.false106.i
                                        #   in Loop: Header=BB31_321 Depth=3
	cmp	dword ptr [ebx - 8], 0
	je	.Lmt_BB31_320
# %bb.325:                              # %land.lhs.true.i200.i
                                        #   in Loop: Header=BB31_321 Depth=3
	mov	eax, dword ptr [ebx - 16]
	mov	ecx, dword ptr [ebp - 72]       # 4-byte Reload
	cmp	eax, dword ptr [ecx + 4]
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
	jl	.Lmt_BB31_320
# %bb.326:                              # %land.lhs.true1.i204.i
                                        #   in Loop: Header=BB31_321 Depth=3
	mov	ecx, dword ptr [ebp - 72]       # 4-byte Reload
	cmp	eax, dword ptr [ecx + 12]
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
	jge	.Lmt_BB31_320
# %bb.327:                              # %land.lhs.true4.i208.i
                                        #   in Loop: Header=BB31_321 Depth=3
	mov	eax, dword ptr [ebx - 12]
	mov	ecx, dword ptr [ebp - 72]       # 4-byte Reload
	cmp	eax, dword ptr [ecx + 8]
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
	jl	.Lmt_BB31_320
# %bb.328:                              # %engine_inside.exit215.i
                                        #   in Loop: Header=BB31_321 Depth=3
	mov	ecx, dword ptr [ebp - 72]       # 4-byte Reload
	cmp	eax, dword ptr [ecx + 16]
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
	jge	.Lmt_BB31_320
# %bb.329:                              # %if.end110.i
                                        #   in Loop: Header=BB31_321 Depth=3
	mov	eax, dword ptr [ebx]
	mov	dword ptr [esp], eax
	call	mt_host_order_eligible
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	test	eax, eax
	je	.Lmt_BB31_320
# %bb.330:                              # %if.end114.i
                                        #   in Loop: Header=BB31_321 Depth=3
	xor	eax, eax
	cmp	dword ptr [edi], 107
	sete	dl
	mov	ecx, dword ptr [ebp - 56]       # 4-byte Reload
	test	ecx, ecx
	jne	.Lmt_BB31_318
# %bb.331:                              #   in Loop: Header=BB31_321 Depth=3
	mov	dword ptr [ebp - 20], 0         # 4-byte Folded Spill
	jmp	.Lmt_BB31_319
.Lmt_BB31_336:                             #   in Loop: Header=BB31_200 Depth=2
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	jmp	.Lmt_BB31_275
.Lmt_BB31_337:                             # %cond.false26.i
                                        #   in Loop: Header=BB31_200 Depth=2
	xor	esi, esi
	sub	edx, ecx
	jb	.Lmt_BB31_339
# %bb.338:                              # %cond.false26.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	esi, edx
.Lmt_BB31_339:                             # %cond.false26.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	ecx, esi
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
.Lmt_BB31_340:                             # %cond.end35.i
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	dword ptr [4*eax + mt_values+1044], ecx
	.p2align	4, 0x90
.Lmt_BB31_333:                             # %if.end200
                                        #   in Loop: Header=BB31_200 Depth=2
	mov	eax, dword ptr [ebp - 64]       # 4-byte Reload
	mov	dword ptr [eax], 0
	mov	ecx, dword ptr [ebp - 60]       # 4-byte Reload
	mov	eax, dword ptr [ecx]
	inc	eax
	mov	dword ptr [ecx], eax
	cmp	dword ptr [mt_state+28], 0
	jne	.Lmt_BB31_370
# %bb.334:                              # %if.end207
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	dword ptr [mt_version], 2
	mov	esi, dword ptr [ebp - 32]       # 4-byte Reload
	jne	.Lmt_BB31_199
# %bb.335:                              # %land.lhs.true209
                                        #   in Loop: Header=BB31_200 Depth=2
	cmp	dword ptr [4*esi + mt_values+2836], 0
	je	.Lmt_BB31_199
# %bb.361:                              #   in Loop: Header=BB31_177 Depth=1
	mov	eax, 2
	mov	edi, dword ptr [ebp - 44]       # 4-byte Reload
	jmp	.Lmt_BB31_344
.Lmt_BB31_341:                             #   in Loop: Header=BB31_177 Depth=1
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	esi, dword ptr [ebp - 32]       # 4-byte Reload
.Lmt_BB31_342:                             # %while.end217thread-pre-split
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
.Lmt_BB31_343:                             # %while.end217thread-pre-split
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	eax, dword ptr [mt_version]
	mov	edi, dword ptr [ebp - 20]       # 4-byte Reload
.Lmt_BB31_344:                             # %while.end217
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	ecx, dword ptr [ebp - 60]       # 4-byte Reload
	mov	ecx, dword ptr [ecx]
	cmp	ecx, dword ptr [ebx + 16]
	jne	.Lmt_BB31_356
# %bb.345:                              # %land.lhs.true221
                                        #   in Loop: Header=BB31_177 Depth=1
	cmp	eax, 2
	jne	.Lmt_BB31_347
# %bb.346:                              # %land.lhs.true223
                                        #   in Loop: Header=BB31_177 Depth=1
	cmp	dword ptr [4*esi + mt_values+2836], 0
	jne	.Lmt_BB31_357
.Lmt_BB31_347:                             # %if.then226
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	dword ptr [ebp - 44], edi       # 4-byte Spill
	mov	edx, dword ptr [ebp - 88]       # 4-byte Reload
	mov	ecx, dword ptr [edx]
	cmp	ecx, 2147483646
	ja	.Lmt_BB31_349
# %bb.348:                              # %if.then229
                                        #   in Loop: Header=BB31_177 Depth=1
	inc	ecx
	mov	dword ptr [edx], ecx
.Lmt_BB31_349:                             # %if.end232
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	ecx, dword ptr [ebp - 100]      # 4-byte Reload
	mov	dword ptr [ecx], 0
	mov	ecx, dword ptr [ebp - 84]       # 4-byte Reload
	mov	dword ptr [ecx + mt_state+44], 0
	mov	ecx, dword ptr [ebp - 60]       # 4-byte Reload
	mov	dword ptr [ecx], 0
	mov	esi, dword ptr [ebx + 8]
	mov	edi, dword ptr [mt_state+20]
	mov	ecx, edi
	xor	ecx, 2147483647
	cmp	esi, ecx
	mov	ecx, 2147483647
	mov	edx, 2147483647
	ja	.Lmt_BB31_351
# %bb.350:                              # %if.end232
                                        #   in Loop: Header=BB31_177 Depth=1
	add	esi, edi
	mov	edx, esi
.Lmt_BB31_351:                             # %if.end232
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	esi, dword ptr [ebp - 84]       # 4-byte Reload
	lea	esi, [esi + mt_state+36]
	mov	dword ptr [esi], edx
	cmp	edx, edi
	je	.Lmt_BB31_353
# %bb.352:                              # %if.end232
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	ecx, edx
.Lmt_BB31_353:                             # %if.end232
                                        #   in Loop: Header=BB31_177 Depth=1
	test	byte ptr [ebx + 4], 2
	mov	edi, dword ptr [ebp - 44]       # 4-byte Reload
	jne	.Lmt_BB31_355
# %bb.354:                              # %if.end232
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	ecx, edx
.Lmt_BB31_355:                             # %if.end232
                                        #   in Loop: Header=BB31_177 Depth=1
	mov	dword ptr [esi], ecx
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	esi, dword ptr [ebp - 32]       # 4-byte Reload
.Lmt_BB31_356:                             # %if.end255
                                        #   in Loop: Header=BB31_177 Depth=1
	cmp	eax, 2
	jne	.Lmt_BB31_176
.Lmt_BB31_357:                             # %land.lhs.true257
                                        #   in Loop: Header=BB31_177 Depth=1
	test	edi, edi
	je	.Lmt_BB31_359
# %bb.358:                              # %land.lhs.true257
                                        #   in Loop: Header=BB31_177 Depth=1
	cmp	dword ptr [ebp - 40], 0         # 4-byte Folded Reload
	jne	.Lmt_BB31_176
.Lmt_BB31_359:                             # %if.then261
                                        #   in Loop: Header=BB31_177 Depth=1
	inc	esi
	mov	eax, esi
	xor	edx, edx
	div	dword ptr [mt_state+16]
	mov	dword ptr [mt_values+16], edx
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_176
.Lmt_BB31_363:                             #   in Loop: Header=BB31_177 Depth=1
	mov	esi, dword ptr [ebp - 32]       # 4-byte Reload
	jmp	.Lmt_BB31_343
.Lmt_BB31_366:                             #   in Loop: Header=BB31_177 Depth=1
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_343
.Lmt_BB31_367:                             #   in Loop: Header=BB31_177 Depth=1
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB31_342
.Lmt_BB31_368:                             # %if.then77
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB31_370
# %bb.369:                              # %if.then79
	mov	eax, dword ptr [ebp - 32]       # 4-byte Reload
	inc	eax
	xor	edx, edx
	div	dword ptr [mt_state+16]
	mov	dword ptr [mt_values+16], edx
.Lmt_BB31_370:                             # %cleanup.cont280
	add	esp, 124
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end31:
	.size	mt_tick, .Lmt_func_end31-mt_tick
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function matches
	.type	matches,@function
matches:                                # @matches
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 28
	mov	eax, dword ptr [ecx]
	mov	edx, eax
	and	edx, -2
	cmp	edx, 108
	jne	.Lmt_BB32_4
# %bb.1:                                # %if.then
	mov	edx, dword ptr [ecx + 4]
	mov	esi, dword ptr [ecx + 8]
	shl	edx, 5
	xor	ebx, ebx
	cmp	eax, 108
	setne	bl
	mov	eax, dword ptr [edx + 4*ebx + mh_rows-28]
	mov	edx, dword ptr [4*eax + mt_values+1044]
	mov	ecx, dword ptr [ecx + 12]
	xor	eax, eax
	cmp	esi, 1
	je	.Lmt_BB32_17
# %bb.2:                                # %if.then
	test	esi, esi
	jne	.Lmt_BB32_19
# %bb.3:                                # %cond.true.i.i
	cmp	edx, ecx
	setae	al
	jmp	.Lmt_BB32_49
.Lmt_BB32_4:                               # %if.end
	cmp	eax, 101
	jl	.Lmt_BB32_13
# %bb.5:                                # %if.then5
	cmp	eax, 102
	jle	.Lmt_BB32_28
# %bb.6:                                # %if.then5
	cmp	eax, 103
	je	.Lmt_BB32_35
# %bb.7:                                # %if.then5
	cmp	eax, 104
	je	.Lmt_BB32_36
# %bb.8:                                # %if.then5
	cmp	eax, 105
	jne	.Lmt_BB32_44
# %bb.9:                                # %if.then31.i
	mov	esi, ecx
	mov	eax, dword ptr [ecx + 4]
	cmp	eax, -2
	jne	.Lmt_BB32_11
# %bb.10:                               # %cond.true.i
	call	mt_host_human
.Lmt_BB32_11:                              # %cond.end.i
	mov	dword ptr [esp], eax
	call	mt_host_cash
	test	eax, eax
	js	.Lmt_BB32_43
# %bb.12:                               # %land.rhs40.i
	mov	edx, dword ptr [esi + 8]
	mov	ecx, dword ptr [esi + 12]
	cmp	edx, 1
	jne	.Lmt_BB32_39
	jmp	.Lmt_BB32_45
.Lmt_BB32_13:                              # %if.end7
	cmp	eax, 5
	jg	.Lmt_BB32_20
# %bb.14:                               # %if.end7
	cmp	eax, 1
	je	.Lmt_BB32_49
# %bb.15:                               # %if.end7
	cmp	eax, 2
	jne	.Lmt_BB32_31
# %bb.16:                               # %if.then100
	mov	edx, dword ptr [mt_state+20]
	xor	eax, eax
	cmp	edx, dword ptr [ecx + 4]
	setae	al
	jmp	.Lmt_BB32_49
.Lmt_BB32_17:                              # %cond.true4.i.i
	cmp	edx, ecx
.Lmt_BB32_18:                              # %return
	setbe	al
	jmp	.Lmt_BB32_49
.Lmt_BB32_19:                              # %cond.false7.i.i
	cmp	edx, ecx
	sete	al
	jmp	.Lmt_BB32_49
.Lmt_BB32_20:                              # %if.end7
	cmp	eax, 6
	je	.Lmt_BB32_32
# %bb.21:                               # %if.end7
	cmp	eax, 7
	jne	.Lmt_BB32_31
# %bb.22:                               # %if.then10
	xor	eax, eax
	cmp	byte ptr [mt_snapshot_ok], 1
	jne	.Lmt_BB32_49
# %bb.23:                               # %if.end12
	mov	edi, ecx
	mov	esi, dword ptr [ecx + 4]
	call	targets_ensure
	test	eax, eax
	je	.Lmt_BB32_48
# %bb.24:                               # %for.cond.preheader.i
	mov	edx, dword ptr [mt_group_count]
	test	edx, edx
	mov	eax, 0
	je	.Lmt_BB32_49
# %bb.25:                               # %for.body.i.preheader
	mov	ecx, offset mt_groups+8
.Lmt_BB32_26:                              # %for.body.i
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [ecx - 8], esi
	je	.Lmt_BB32_50
# %bb.27:                               # %for.cond.i
                                        #   in Loop: Header=BB32_26 Depth=1
	add	ecx, 16
	dec	edx
	jne	.Lmt_BB32_26
	jmp	.Lmt_BB32_49
.Lmt_BB32_28:                              # %if.then5
	cmp	eax, 101
	je	.Lmt_BB32_43
# %bb.29:                               # %if.then5
	cmp	eax, 102
	jne	.Lmt_BB32_44
# %bb.30:                               # %if.then3.i
	mov	eax, dword ptr [ecx + 4]
	mov	edx, dword ptr [ecx + 8]
	mov	eax, dword ptr [4*eax + mt_values+1044]
	jmp	.Lmt_BB32_38
.Lmt_BB32_31:                              # %if.end122
	mov	edx, eax
	add	esp, 28
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	jmp	count_matches                   # TAILCALL
.Lmt_BB32_32:                              # %if.then108
	mov	esi, ecx
	mov	eax, dword ptr [ecx + 4]
	cmp	eax, -2
	jne	.Lmt_BB32_34
# %bb.33:                               # %cond.true112
	call	mt_host_human
.Lmt_BB32_34:                              # %cond.end116
	mov	dword ptr [esp], eax
	call	mt_host_cash
	mov	ecx, eax
	xor	eax, eax
	cmp	ecx, dword ptr [esi + 8]
	setge	al
	jmp	.Lmt_BB32_49
.Lmt_BB32_35:                              # %if.then11.i
	mov	eax, dword ptr [ecx + 4]
	mov	eax, dword ptr [4*eax + mt_values+20]
	cmp	eax, dword ptr [ecx + 8]
	jmp	.Lmt_BB32_42
.Lmt_BB32_36:                              # %if.then20.i
	mov	eax, dword ptr [ecx + 4]
	lea	eax, [eax + 2*eax]
	cmp	dword ptr [4*eax + mt_values+2072], 0
	je	.Lmt_BB32_43
# %bb.37:                               # %land.rhs.i
	mov	eax, dword ptr [4*eax + mt_values+2068]
	mov	edx, dword ptr [ecx + 8]
.Lmt_BB32_38:                              # %if.then3.i
	mov	ecx, dword ptr [ecx + 12]
	cmp	edx, 1
	je	.Lmt_BB32_45
.Lmt_BB32_39:                              # %if.then3.i
	test	edx, edx
	jne	.Lmt_BB32_41
# %bb.40:                               # %cond.true.i.i184
	cmp	eax, ecx
	setae	al
	movzx	eax, al
	jmp	.Lmt_BB32_49
.Lmt_BB32_43:
	xor	eax, eax
	movzx	eax, al
	jmp	.Lmt_BB32_49
.Lmt_BB32_41:                              # %cond.false7.i96.i
	cmp	eax, ecx
.Lmt_BB32_42:                              # %state_matches.exit
	sete	al
	movzx	eax, al
	jmp	.Lmt_BB32_49
.Lmt_BB32_44:                              # %if.end47.i
	mov	eax, dword ptr [mt_state+20]
	mov	edx, dword ptr [ecx + 4]
	mov	ecx, dword ptr [ecx + 8]
	cmp	edx, 1
	jne	.Lmt_BB32_39
.Lmt_BB32_45:                              # %cond.true4.i.i182
	cmp	eax, ecx
	setbe	al
	movzx	eax, al
.Lmt_BB32_49:                              # %return
	add	esp, 28
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB32_48:
	xor	eax, eax
	jmp	.Lmt_BB32_49
.Lmt_BB32_50:                              # %if.end17
	mov	eax, dword ptr [edi + 16]
	mov	byte ptr [ebp - 13], 1          # 1-byte Folded Spill
	mov	dword ptr [ebp - 28], eax       # 4-byte Spill
	test	eax, eax
	jne	.Lmt_BB32_54
# %bb.51:                               # %lor.lhs.false20
	cmp	dword ptr [edi + 20], 0
	jne	.Lmt_BB32_54
# %bb.52:                               # %lor.lhs.false23
	cmp	dword ptr [edi + 24], 0
	jne	.Lmt_BB32_54
# %bb.53:                               # %lor.rhs
	cmp	dword ptr [edi + 28], 0
	setne	byte ptr [ebp - 13]             # 1-byte Folded Spill
.Lmt_BB32_54:                              # %lor.end.split
	mov	dword ptr [ebp - 24], edi       # 4-byte Spill
	mov	eax, dword ptr [ecx]
	mov	dword ptr [ebp - 36], eax       # 4-byte Spill
	test	eax, eax
	je	.Lmt_BB32_69
# %bb.55:                               # %for.body.lr.ph
	mov	eax, dword ptr [ecx - 4]
	mov	dword ptr [ebp - 32], eax       # 4-byte Spill
	xor	eax, eax
	mov	edi, dword ptr [mt_observed_count]
	xor	ecx, ecx
	mov	dword ptr [ebp - 20], 0         # 4-byte Folded Spill
	jmp	.Lmt_BB32_58
.Lmt_BB32_56:                              # %if.then60
                                        #   in Loop: Header=BB32_58 Depth=1
	inc	dword ptr [ebp - 20]            # 4-byte Folded Spill
.Lmt_BB32_57:                              # %cleanup64
                                        #   in Loop: Header=BB32_58 Depth=1
	inc	ecx
	cmp	ecx, dword ptr [ebp - 36]       # 4-byte Folded Reload
	je	.Lmt_BB32_70
.Lmt_BB32_58:                              # %for.body
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB32_61 Depth 2
	mov	edx, dword ptr [ebp - 32]       # 4-byte Reload
	add	edx, ecx
	mov	edx, dword ptr [4*edx + mt_members]
	mov	edx, dword ptr [4*edx + mt_ids]
	test	edx, edx
	je	.Lmt_BB32_49
# %bb.59:                               # %for.cond35.preheader
                                        #   in Loop: Header=BB32_58 Depth=1
	test	edi, edi
	je	.Lmt_BB32_57
# %bb.60:                               # %for.body38.preheader
                                        #   in Loop: Header=BB32_58 Depth=1
	mov	esi, offset mt_observed+20
	mov	ebx, edi
	.p2align	4, 0x90
.Lmt_BB32_61:                              # %for.body38
                                        #   Parent Loop BB32_58 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmp	dword ptr [esi], edx
	je	.Lmt_BB32_63
# %bb.62:                               # %for.inc
                                        #   in Loop: Header=BB32_61 Depth=2
	add	esi, 28
	dec	ebx
	jne	.Lmt_BB32_61
	jmp	.Lmt_BB32_57
.Lmt_BB32_63:                              # %if.end43
                                        #   in Loop: Header=BB32_58 Depth=1
	cmp	byte ptr [ebp - 13], 0          # 1-byte Folded Reload
	je	.Lmt_BB32_56
# %bb.64:                               # %lor.lhs.false45
                                        #   in Loop: Header=BB32_58 Depth=1
	cmp	dword ptr [esi - 4], 0
	je	.Lmt_BB32_57
# %bb.65:                               # %land.lhs.true
                                        #   in Loop: Header=BB32_58 Depth=1
	mov	edx, dword ptr [esi - 12]
	cmp	edx, dword ptr [ebp - 28]       # 4-byte Folded Reload
	jl	.Lmt_BB32_57
# %bb.66:                               # %land.lhs.true49
                                        #   in Loop: Header=BB32_58 Depth=1
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	cmp	edx, dword ptr [ebx + 24]
	jge	.Lmt_BB32_57
# %bb.67:                               # %land.lhs.true53
                                        #   in Loop: Header=BB32_58 Depth=1
	mov	edx, dword ptr [esi - 8]
	cmp	edx, dword ptr [ebx + 20]
	jl	.Lmt_BB32_57
# %bb.68:                               # %land.lhs.true56
                                        #   in Loop: Header=BB32_58 Depth=1
	cmp	edx, dword ptr [ebx + 28]
	jl	.Lmt_BB32_56
	jmp	.Lmt_BB32_57
.Lmt_BB32_69:
	mov	dword ptr [ebp - 20], 0         # 4-byte Folded Spill
.Lmt_BB32_70:                              # %for.end70
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
	mov	eax, dword ptr [ecx + 8]
	mov	ecx, dword ptr [ecx + 12]
	cmp	eax, 4
	je	.Lmt_BB32_73
# %bb.71:                               # %for.end70
	cmp	eax, 3
	jne	.Lmt_BB32_74
# %bb.72:                               # %cond.true
	xor	eax, eax
	cmp	dword ptr [ebp - 20], ecx       # 4-byte Folded Reload
	setae	al
	jmp	.Lmt_BB32_49
.Lmt_BB32_73:                              # %cond.true78
	xor	eax, eax
	cmp	dword ptr [ebp - 20], ecx       # 4-byte Folded Reload
	jmp	.Lmt_BB32_18
.Lmt_BB32_74:                              # %cond.false82
	xor	eax, eax
	cmp	dword ptr [ebp - 20], ecx       # 4-byte Folded Reload
	sete	al
	jmp	.Lmt_BB32_49
.Lmt_func_end32:
	.size	matches, .Lmt_func_end32-matches
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function count_matches
	.type	count_matches,@function
count_matches:                          # @count_matches
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 28
	mov	dword ptr [ebp - 24], edx       # 4-byte Spill
	xor	eax, eax
	cmp	byte ptr [mt_snapshot_ok], 1
	jne	.Lmt_BB33_31
# %bb.1:                                # %if.end
	mov	eax, dword ptr [ecx + 4]
	cmp	eax, -2
	jne	.Lmt_BB33_3
# %bb.2:                                # %cond.true
	mov	esi, ecx
	call	mt_host_human
	mov	ecx, esi
.Lmt_BB33_3:                               # %cond.end
	mov	edx, dword ptr [ecx + 16]
	mov	byte ptr [ebp - 13], 1          # 1-byte Folded Spill
	mov	dword ptr [ebp - 28], edx       # 4-byte Spill
	test	edx, edx
	jne	.Lmt_BB33_7
# %bb.4:                                # %lor.lhs.false
	cmp	dword ptr [ecx + 20], 0
	jne	.Lmt_BB33_7
# %bb.5:                                # %lor.lhs.false6
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB33_7
# %bb.6:                                # %lor.rhs
	cmp	dword ptr [ecx + 28], 0
	setne	byte ptr [ebp - 13]             # 1-byte Folded Spill
.Lmt_BB33_7:                               # %lor.end
	mov	esi, dword ptr [mt_observed_count]
	test	esi, esi
	je	.Lmt_BB33_8
# %bb.12:                               # %for.body.lr.ph
	mov	dword ptr [ebp - 20], 0         # 4-byte Folded Spill
	mov	edx, offset mt_observed
	mov	edi, dword ptr [mt_enemy_mask]
	mov	dword ptr [ebp - 32], edi       # 4-byte Spill
	jmp	.Lmt_BB33_13
	.p2align	4, 0x90
.Lmt_BB33_26:                              # %if.end55
                                        #   in Loop: Header=BB33_13 Depth=1
	inc	dword ptr [ebp - 20]            # 4-byte Folded Spill
.Lmt_BB33_27:                              # %cleanup
                                        #   in Loop: Header=BB33_13 Depth=1
	add	edx, 28
	dec	esi
	je	.Lmt_BB33_9
.Lmt_BB33_13:                              # %for.body
                                        # =>This Inner Loop Header: Depth=1
	cmp	eax, -1
	je	.Lmt_BB33_18
# %bb.14:                               # %for.body
                                        #   in Loop: Header=BB33_13 Depth=1
	cmp	eax, -3
	jne	.Lmt_BB33_17
# %bb.15:                               # %if.then14
                                        #   in Loop: Header=BB33_13 Depth=1
	mov	ebx, dword ptr [edx]
	lea	edi, [ebx - 7]
	cmp	edi, -6
	jb	.Lmt_BB33_27
# %bb.16:                               # %lor.lhs.false19
                                        #   in Loop: Header=BB33_13 Depth=1
	mov	edi, dword ptr [ebp - 32]       # 4-byte Reload
	bt	edi, ebx
	jb	.Lmt_BB33_18
	jmp	.Lmt_BB33_27
	.p2align	4, 0x90
.Lmt_BB33_17:                              # %land.lhs.true
                                        #   in Loop: Header=BB33_13 Depth=1
	cmp	dword ptr [edx], eax
	jne	.Lmt_BB33_27
.Lmt_BB33_18:                              # %if.end29
                                        #   in Loop: Header=BB33_13 Depth=1
	mov	ebx, dword ptr [ecx + 8]
	cmp	ebx, -1
	je	.Lmt_BB33_20
# %bb.19:                               # %land.lhs.true32
                                        #   in Loop: Header=BB33_13 Depth=1
	cmp	dword ptr [edx + 4], ebx
	jne	.Lmt_BB33_27
.Lmt_BB33_20:                              # %if.end36
                                        #   in Loop: Header=BB33_13 Depth=1
	cmp	byte ptr [ebp - 13], 0          # 1-byte Folded Reload
	je	.Lmt_BB33_26
# %bb.21:                               # %land.lhs.true38
                                        #   in Loop: Header=BB33_13 Depth=1
	cmp	dword ptr [edx + 16], 0
	je	.Lmt_BB33_27
# %bb.22:                               # %lor.lhs.false40
                                        #   in Loop: Header=BB33_13 Depth=1
	mov	ebx, dword ptr [edx + 8]
	cmp	ebx, dword ptr [ebp - 28]       # 4-byte Folded Reload
	jl	.Lmt_BB33_27
# %bb.23:                               # %lor.lhs.false43
                                        #   in Loop: Header=BB33_13 Depth=1
	cmp	ebx, dword ptr [ecx + 24]
	jge	.Lmt_BB33_27
# %bb.24:                               # %lor.lhs.false47
                                        #   in Loop: Header=BB33_13 Depth=1
	mov	ebx, dword ptr [edx + 12]
	cmp	ebx, dword ptr [ecx + 20]
	jl	.Lmt_BB33_27
# %bb.25:                               # %lor.lhs.false50
                                        #   in Loop: Header=BB33_13 Depth=1
	cmp	ebx, dword ptr [ecx + 28]
	jl	.Lmt_BB33_26
	jmp	.Lmt_BB33_27
.Lmt_BB33_8:
	mov	dword ptr [ebp - 20], 0         # 4-byte Folded Spill
.Lmt_BB33_9:                               # %for.cond.cleanup
	mov	eax, dword ptr [ecx + 12]
	cmp	dword ptr [ebp - 24], 3         # 4-byte Folded Reload
	je	.Lmt_BB33_28
# %bb.10:                               # %for.cond.cleanup
	cmp	dword ptr [ebp - 24], 4         # 4-byte Folded Reload
	jne	.Lmt_BB33_29
# %bb.11:                               # %cond.true65
	cmp	dword ptr [ebp - 20], eax       # 4-byte Folded Reload
	setbe	al
	jmp	.Lmt_BB33_30
.Lmt_BB33_28:                              # %cond.true59
	cmp	dword ptr [ebp - 20], eax       # 4-byte Folded Reload
	setae	al
	jmp	.Lmt_BB33_30
.Lmt_BB33_29:                              # %cond.false69
	cmp	dword ptr [ebp - 20], eax       # 4-byte Folded Reload
	sete	al
.Lmt_BB33_30:                              # %cond.end75
	movzx	eax, al
.Lmt_BB33_31:                              # %return
	add	esp, 28
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end33:
	.size	count_matches, .Lmt_func_end33-count_matches
                                        # -- End function
	.globl	mt_save                         # -- Begin function mt_save
	.p2align	4, 0x90
	.type	mt_save,@function
mt_save:                                # @mt_save
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	esi
	push	eax
	mov	esi, dword ptr [ebp + 8]
	call	ap_ensure
	test	eax, eax
	je	.Lmt_BB34_4
# %bb.1:                                # %for.body.i.i.preheader
	mov	eax, -2128831035
	mov	ecx, -128
	.p2align	4, 0x90
.Lmt_BB34_2:                               # %for.body.i.i
                                        # =>This Inner Loop Header: Depth=1
	movzx	edx, byte ptr [ecx + ap_state+128]
	xor	edx, eax
	imul	eax, edx, 16777619
	inc	ecx
	jne	.Lmt_BB34_2
# %bb.3:                                # %ap_save.exit
	mov	dword ptr [ap_state+128], eax
	sub	esp, 4
	push	esi
	push	132
push eax
mov eax, offset ap_state
xchg eax, [esp]
	call	mt_host_write
	add	esp, 16
	test	eax, eax
	je	.Lmt_BB34_25
.Lmt_BB34_4:                               # %lor.lhs.false
	call	ab_ensure
	test	eax, eax
	je	.Lmt_BB34_8
# %bb.5:                                # %for.body.i.i27.preheader
	mov	eax, -2128831035
	mov	ecx, -128
	.p2align	4, 0x90
.Lmt_BB34_6:                               # %for.body.i.i27
                                        # =>This Inner Loop Header: Depth=1
	movzx	edx, byte ptr [ecx + ab_state+128]
	xor	edx, eax
	imul	eax, edx, 16777619
	inc	ecx
	jne	.Lmt_BB34_6
# %bb.7:                                # %ab_save.exit
	mov	dword ptr [ab_state+128], eax
	sub	esp, 4
	push	esi
	push	132
push eax
mov eax, offset ab_state
xchg eax, [esp]
	call	mt_host_write
	add	esp, 16
	test	eax, eax
	je	.Lmt_BB34_25
.Lmt_BB34_8:                               # %if.end
	call	ensure
	test	eax, eax
	je	.Lmt_BB34_26
# %bb.9:                                # %for.body.i.preheader
	mov	eax, -2128831035
	mov	ecx, -2164
	.p2align	4, 0x90
.Lmt_BB34_10:                              # %for.body.i
                                        # =>This Inner Loop Header: Depth=1
	movzx	edx, byte ptr [ecx + mt_state+2164]
	xor	edx, eax
	imul	eax, edx, 16777619
	inc	ecx
	jne	.Lmt_BB34_10
# %bb.11:                               # %checksum.exit
	mov	dword ptr [mt_state+2164], eax
	sub	esp, 4
	push	esi
	push	2168
push eax
mov eax, offset mt_state
xchg eax, [esp]
	call	mt_host_write
	add	esp, 16
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	je	.Lmt_BB34_29
# %bb.12:                               # %if.end12
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB34_16
# %bb.13:                               # %for.body.i39.preheader
	mov	eax, -2128831035
	mov	ecx, -3348
	.p2align	4, 0x90
.Lmt_BB34_14:                              # %for.body.i39
                                        # =>This Inner Loop Header: Depth=1
	movzx	edx, byte ptr [ecx + mt_values+3348]
	xor	edx, eax
	imul	eax, edx, 16777619
	inc	ecx
	jne	.Lmt_BB34_14
# %bb.15:                               # %checksum.exit48
	mov	dword ptr [mt_values+3348], eax
	sub	esp, 4
	push	esi
	push	3352
push eax
mov eax, offset mt_values
xchg eax, [esp]
	call	mt_host_write
	add	esp, 16
	test	eax, eax
	mov	eax, 0
	je	.Lmt_BB34_29
.Lmt_BB34_16:                              # %if.end19
	cmp	dword ptr [mt_group_count], 0
	je	.Lmt_BB34_28
# %bb.17:                               # %for.body.i.i50.preheader
	mov	eax, -2420
	.p2align	4, 0x90
.Lmt_BB34_18:                              # %for.body.i.i50
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [eax + mt_target_save+2420], 0
	add	eax, 4
	jne	.Lmt_BB34_18
# %bb.19:                               # %clear_words.exit.i
	mov	dword ptr [mt_target_save], 1112813899
	mov	dword ptr [mt_target_save+4], 1
	mov	dword ptr [mt_target_save+8], 2420
	mov	eax, dword ptr [mt_target_hash]
	mov	dword ptr [mt_target_save+12], eax
	mov	eax, dword ptr [mt_ref_count]
	mov	dword ptr [mt_target_save+16], eax
	test	eax, eax
	je	.Lmt_BB34_22
# %bb.20:                               # %for.body.i54.preheader
	xor	ecx, ecx
	.p2align	4, 0x90
.Lmt_BB34_21:                              # %for.body.i54
                                        # =>This Inner Loop Header: Depth=1
	mov	edx, dword ptr [4*ecx + mt_ids]
	mov	dword ptr [4*ecx + mt_target_save+20], edx
	inc	ecx
	cmp	eax, ecx
	jne	.Lmt_BB34_21
.Lmt_BB34_22:                              # %for.body.i14.i.preheader
	mov	eax, -2128831035
	mov	ecx, -2416
	.p2align	4, 0x90
.Lmt_BB34_23:                              # %for.body.i14.i
                                        # =>This Inner Loop Header: Depth=1
	movzx	edx, byte ptr [ecx + mt_target_save+2416]
	xor	edx, eax
	imul	eax, edx, 16777619
	inc	ecx
	jne	.Lmt_BB34_23
# %bb.24:                               # %checksum.exit.i63
	mov	dword ptr [mt_target_save+2416], eax
	sub	esp, 4
	push	esi
	push	2420
push eax
mov eax, offset mt_target_save
xchg eax, [esp]
	call	mt_host_write
	add	esp, 20
	jmp	.Lmt_BB34_30
.Lmt_BB34_25:
	xor	eax, eax
	jmp	.Lmt_BB34_29
.Lmt_BB34_26:                              # %if.then5
	movzx	eax, byte ptr [mt_failed]
	xor	eax, 1
	jmp	.Lmt_BB34_29
.Lmt_BB34_28:
	mov	eax, 1
.Lmt_BB34_29:                              # %return
	add	esp, 4
.Lmt_BB34_30:                              # %return
	pop	esi
	pop	ebp
	ret
.Lmt_func_end34:
	.size	mt_save, .Lmt_func_end34-mt_save
                                        # -- End function
	.globl	mt_load                         # -- Begin function mt_load
	.p2align	4, 0x90
	.type	mt_load,@function
mt_load:                                # @mt_load
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 172
	mov	ebx, dword ptr [ebp + 8]
	call	ap_ensure
	test	eax, eax
	je	.Lmt_BB35_44
# %bb.1:                                # %if.end.i
	sub	esp, 4
	push	ebx
	push	132
push eax
mov eax, offset ap_staging
xchg eax, [esp]
	call	mt_host_read
	add	esp, 16
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	je	.Lmt_BB35_223
# %bb.2:                                # %lor.lhs.false.i
	mov	edx, dword ptr [ap_staging]
	cmp	edx, dword ptr [ap_state]
	jne	.Lmt_BB35_223
# %bb.3:                                # %lor.lhs.false.i
	cmp	dword ptr [ap_staging+4], 1
	jne	.Lmt_BB35_223
# %bb.4:                                # %lor.lhs.false.i
	cmp	dword ptr [ap_staging+8], 132
	jne	.Lmt_BB35_223
# %bb.5:                                # %lor.lhs.false7.i
	mov	esi, dword ptr [ap_staging+12]
	cmp	esi, dword ptr [ap_state+12]
	jne	.Lmt_BB35_223
# %bb.6:                                # %lor.lhs.false9.i
	mov	ebx, -2128831035
	mov	edi, -128
	mov	ecx, dword ptr [ap_staging+128]
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	.p2align	4, 0x90
.Lmt_BB35_7:                               # %for.body.i.i
                                        # =>This Inner Loop Header: Depth=1
	movzx	ecx, byte ptr [edi + ap_staging+128]
	xor	ecx, ebx
	imul	ebx, ecx, 16777619
	inc	edi
	jne	.Lmt_BB35_7
# %bb.8:                                # %checksum.exit.i
	cmp	dword ptr [ebp - 16], ebx       # 4-byte Folded Reload
	jne	.Lmt_BB35_223
# %bb.9:                                # %checksum.exit.i
	cmp	dword ptr [ap_staging+16], 0
	jne	.Lmt_BB35_223
# %bb.10:                               # %checksum.exit.i
	cmp	dword ptr [ap_staging+44], 0
	jne	.Lmt_BB35_223
# %bb.11:                               # %checksum.exit.i
	cmp	dword ptr [ap_staging+72], 0
	jne	.Lmt_BB35_223
# %bb.12:                               # %checksum.exit.i
	cmp	dword ptr [ap_staging+100], 0
	jne	.Lmt_BB35_223
# %bb.13:                               # %for.body.preheader.i
	mov	ebx, dword ptr [ap_staging+20]
	cmp	ebx, 5
	jae	.Lmt_BB35_14
.Lmt_BB35_15:                              # %lor.lhs.false26.i
	mov	ecx, dword ptr [ap_staging+48]
	cmp	ecx, 3
	ja	.Lmt_BB35_223
# %bb.16:                               # %lor.lhs.false29.i
	mov	edi, dword ptr [ap_staging+76]
	cmp	edi, 31
	ja	.Lmt_BB35_223
# %bb.17:                               # %lor.lhs.false32.i
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
	mov	ecx, dword ptr [ap_staging+104]
	cmp	ecx, 31
	ja	.Lmt_BB35_223
# %bb.18:                               # %for.cond.i
	mov	dword ptr [ebp - 28], edi       # 4-byte Spill
	mov	edi, dword ptr [ap_staging+24]
	mov	dword ptr [ebp - 32], edi       # 4-byte Spill
	cmp	edi, 5
	jae	.Lmt_BB35_19
.Lmt_BB35_20:                              # %lor.lhs.false26.1.i
	mov	edi, dword ptr [ap_staging+52]
	cmp	edi, 3
	ja	.Lmt_BB35_223
# %bb.21:                               # %lor.lhs.false29.1.i
	mov	dword ptr [ebp - 44], ecx       # 4-byte Spill
	mov	ecx, dword ptr [ap_staging+80]
	mov	dword ptr [ebp - 24], ecx       # 4-byte Spill
	cmp	ecx, 31
	ja	.Lmt_BB35_223
# %bb.22:                               # %lor.lhs.false32.1.i
	mov	ecx, dword ptr [ap_staging+108]
	mov	dword ptr [ebp - 40], ecx       # 4-byte Spill
	cmp	ecx, 31
	ja	.Lmt_BB35_223
# %bb.23:                               # %for.cond.1.i
	mov	ecx, dword ptr [ap_staging+28]
	cmp	ecx, 5
	jae	.Lmt_BB35_24
.Lmt_BB35_25:                              # %lor.lhs.false26.2.i
	mov	dword ptr [ebp - 36], ecx       # 4-byte Spill
	mov	ecx, dword ptr [ap_staging+56]
	mov	dword ptr [ebp - 100], ecx      # 4-byte Spill
	cmp	ecx, 3
	ja	.Lmt_BB35_223
# %bb.26:                               # %lor.lhs.false29.2.i
	mov	ecx, dword ptr [ap_staging+84]
	mov	dword ptr [ebp - 96], ecx       # 4-byte Spill
	cmp	ecx, 31
	ja	.Lmt_BB35_223
# %bb.27:                               # %lor.lhs.false32.2.i
	mov	ecx, dword ptr [ap_staging+112]
	cmp	ecx, 31
	ja	.Lmt_BB35_223
# %bb.28:                               # %for.cond.2.i
	mov	eax, dword ptr [ap_staging+32]
	mov	dword ptr [ebp - 56], eax       # 4-byte Spill
	cmp	eax, 5
	jae	.Lmt_BB35_29
.Lmt_BB35_30:                              # %lor.lhs.false26.3.i
	mov	eax, dword ptr [ap_staging+60]
	mov	dword ptr [ebp - 92], eax       # 4-byte Spill
	cmp	eax, 3
	ja	.Lmt_BB35_222
# %bb.31:                               # %lor.lhs.false29.3.i
	mov	eax, dword ptr [ap_staging+88]
	mov	dword ptr [ebp - 88], eax       # 4-byte Spill
	cmp	eax, 31
	ja	.Lmt_BB35_222
# %bb.32:                               # %lor.lhs.false32.3.i
	mov	eax, dword ptr [ap_staging+116]
	mov	dword ptr [ebp - 84], eax       # 4-byte Spill
	cmp	eax, 31
	ja	.Lmt_BB35_222
# %bb.33:                               # %for.cond.3.i
	mov	eax, dword ptr [ap_staging+36]
	mov	dword ptr [ebp - 52], eax       # 4-byte Spill
	cmp	eax, 5
	jae	.Lmt_BB35_34
.Lmt_BB35_35:                              # %lor.lhs.false26.4.i
	mov	eax, dword ptr [ap_staging+64]
	mov	dword ptr [ebp - 80], eax       # 4-byte Spill
	cmp	eax, 3
	ja	.Lmt_BB35_222
# %bb.36:                               # %lor.lhs.false29.4.i
	mov	eax, dword ptr [ap_staging+92]
	mov	dword ptr [ebp - 76], eax       # 4-byte Spill
	cmp	eax, 31
	ja	.Lmt_BB35_222
# %bb.37:                               # %lor.lhs.false32.4.i
	mov	eax, dword ptr [ap_staging+120]
	mov	dword ptr [ebp - 72], eax       # 4-byte Spill
	cmp	eax, 31
	ja	.Lmt_BB35_222
# %bb.38:                               # %for.cond.4.i
	mov	eax, dword ptr [ap_staging+40]
	mov	dword ptr [ebp - 48], eax       # 4-byte Spill
	cmp	eax, 5
	jae	.Lmt_BB35_39
.Lmt_BB35_40:                              # %lor.lhs.false26.5.i
	mov	eax, dword ptr [ap_staging+68]
	mov	dword ptr [ebp - 68], eax       # 4-byte Spill
	cmp	eax, 3
	ja	.Lmt_BB35_222
# %bb.41:                               # %lor.lhs.false29.5.i
	mov	eax, dword ptr [ap_staging+96]
	mov	dword ptr [ebp - 64], eax       # 4-byte Spill
	cmp	eax, 31
	ja	.Lmt_BB35_222
# %bb.42:                               # %lor.lhs.false32.5.i
	mov	eax, dword ptr [ap_staging+124]
	mov	dword ptr [ebp - 60], eax       # 4-byte Spill
	cmp	eax, 31
	mov	eax, 0
	ja	.Lmt_BB35_223
# %bb.43:                               # %for.cond.5.i
	mov	dword ptr [ap_state], edx
	mov	dword ptr [ap_state+4], 1
	mov	dword ptr [ap_state+8], 132
	mov	dword ptr [ap_state+12], esi
	mov	dword ptr [ap_state+16], 0
	mov	dword ptr [ap_state+20], ebx
	mov	eax, dword ptr [ebp - 32]       # 4-byte Reload
	mov	dword ptr [ap_state+24], eax
	mov	eax, dword ptr [ebp - 36]       # 4-byte Reload
	mov	dword ptr [ap_state+28], eax
	mov	eax, dword ptr [ebp - 56]       # 4-byte Reload
	mov	dword ptr [ap_state+32], eax
	mov	eax, dword ptr [ebp - 52]       # 4-byte Reload
	mov	dword ptr [ap_state+36], eax
	mov	eax, dword ptr [ebp - 48]       # 4-byte Reload
	mov	dword ptr [ap_state+40], eax
	mov	dword ptr [ap_state+44], 0
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	mov	dword ptr [ap_state+48], eax
	mov	dword ptr [ap_state+52], edi
	mov	eax, dword ptr [ebp - 100]      # 4-byte Reload
	mov	dword ptr [ap_state+56], eax
	mov	eax, dword ptr [ebp - 92]       # 4-byte Reload
	mov	dword ptr [ap_state+60], eax
	mov	eax, dword ptr [ebp - 80]       # 4-byte Reload
	mov	dword ptr [ap_state+64], eax
	mov	eax, dword ptr [ebp - 68]       # 4-byte Reload
	mov	dword ptr [ap_state+68], eax
	mov	dword ptr [ap_state+72], 0
	mov	eax, dword ptr [ebp - 28]       # 4-byte Reload
	mov	dword ptr [ap_state+76], eax
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
	mov	dword ptr [ap_state+80], eax
	mov	eax, dword ptr [ebp - 96]       # 4-byte Reload
	mov	dword ptr [ap_state+84], eax
	mov	eax, dword ptr [ebp - 88]       # 4-byte Reload
	mov	dword ptr [ap_state+88], eax
	mov	eax, dword ptr [ebp - 76]       # 4-byte Reload
	mov	dword ptr [ap_state+92], eax
	mov	eax, dword ptr [ebp - 64]       # 4-byte Reload
	mov	dword ptr [ap_state+96], eax
	mov	dword ptr [ap_state+100], 0
	mov	eax, dword ptr [ebp - 44]       # 4-byte Reload
	mov	dword ptr [ap_state+104], eax
	mov	eax, dword ptr [ebp - 40]       # 4-byte Reload
	mov	dword ptr [ap_state+108], eax
	mov	dword ptr [ap_state+112], ecx
	mov	eax, dword ptr [ebp - 84]       # 4-byte Reload
	mov	dword ptr [ap_state+116], eax
	mov	eax, dword ptr [ebp - 72]       # 4-byte Reload
	mov	dword ptr [ap_state+120], eax
	mov	eax, dword ptr [ebp - 60]       # 4-byte Reload
	mov	dword ptr [ap_state+124], eax
	mov	eax, dword ptr [ebp - 16]       # 4-byte Reload
	mov	dword ptr [ap_state+128], eax
	mov	ebx, dword ptr [ebp + 8]
.Lmt_BB35_44:                              # %lor.lhs.false
	call	ab_ensure
	test	eax, eax
	je	.Lmt_BB35_69
# %bb.45:                               # %if.end.i33
	sub	esp, 4
	push	ebx
	push	132
push eax
mov eax, offset ab_staging
xchg eax, [esp]
	call	mt_host_read
	add	esp, 16
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	je	.Lmt_BB35_223
# %bb.46:                               # %lor.lhs.false.i36
	mov	ecx, dword ptr [ab_staging]
	cmp	ecx, dword ptr [ab_state]
	jne	.Lmt_BB35_223
# %bb.47:                               # %lor.lhs.false3.i
	mov	ecx, dword ptr [ab_staging+4]
	add	ecx, -3
	cmp	ecx, -2
	jb	.Lmt_BB35_223
# %bb.48:                               # %lor.lhs.false3.i
	cmp	dword ptr [ab_staging+8], 132
	jne	.Lmt_BB35_223
# %bb.49:                               # %lor.lhs.false8.i
	mov	ecx, dword ptr [ab_staging+12]
	cmp	ecx, dword ptr [ab_state+12]
	jne	.Lmt_BB35_223
# %bb.50:                               # %lor.lhs.false10.i
	mov	ecx, -2128831035
	mov	esi, -128
	mov	edx, dword ptr [ab_staging+128]
	.p2align	4, 0x90
.Lmt_BB35_51:                              # %for.body.i.i38
                                        # =>This Inner Loop Header: Depth=1
	movzx	edi, byte ptr [esi + ab_staging+128]
	xor	edi, ecx
	imul	ecx, edi, 16777619
	inc	esi
	jne	.Lmt_BB35_51
# %bb.52:                               # %checksum.exit.i47
	cmp	edx, ecx
	jne	.Lmt_BB35_223
# %bb.53:                               # %if.end23.peel.i
	cmp	dword ptr [ab_staging+16], 0
	jne	.Lmt_BB35_223
# %bb.54:                               # %lor.lhs.false25.peel.i
	cmp	dword ptr [ab_staging+44], 0
	jne	.Lmt_BB35_223
# %bb.55:                               # %lor.lhs.false25.peel.i
	cmp	dword ptr [ab_staging+72], 0
	jne	.Lmt_BB35_223
# %bb.56:                               # %lor.lhs.false25.peel.i
	cmp	dword ptr [ab_staging+100], 0
	jne	.Lmt_BB35_223
# %bb.57:                               # %for.body.peel.next.i
	mov	edi, ebx
	mov	ebx, -6
	lea	esi, [ebp - 184]
	jmp	.Lmt_BB35_58
.Lmt_BB35_14:                              # %for.body.preheader.i
	cmp	ebx, 255
	je	.Lmt_BB35_15
	jmp	.Lmt_BB35_223
.Lmt_BB35_67:                              # %if.end58.i
                                        #   in Loop: Header=BB35_58 Depth=1
	inc	ebx
	je	.Lmt_BB35_68
.Lmt_BB35_58:                              # %if.then17.i
                                        # =>This Inner Loop Header: Depth=1
	lea	ecx, [ebx + 7]
	mov	edx, esi
	call	ab_policy
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	je	.Lmt_BB35_223
# %bb.59:                               # %if.end21.i
                                        #   in Loop: Header=BB35_58 Depth=1
	mov	ecx, 9
	cmp	dword ptr [ab_staging+4], 1
	je	.Lmt_BB35_61
# %bb.60:                               # %cond.false.i
                                        #   in Loop: Header=BB35_58 Depth=1
	mov	ecx, dword ptr [ebp - 160]
	add	ecx, dword ptr [ebp - 164]
	imul	ecx, dword ptr [ebp - 168]
	dec	ecx
.Lmt_BB35_61:                              # %if.end23.i
                                        #   in Loop: Header=BB35_58 Depth=1
	cmp	dword ptr [4*ebx + ab_staging+44], ecx
	ja	.Lmt_BB35_223
# %bb.62:                               # %lor.lhs.false25.i
                                        #   in Loop: Header=BB35_58 Depth=1
	cmp	dword ptr [4*ebx + ab_staging+72], 0
	mov	ecx, dword ptr [4*ebx + ab_staging+100]
	je	.Lmt_BB35_65
# %bb.63:                               # %lor.lhs.false28.i
                                        #   in Loop: Header=BB35_58 Depth=1
	test	ecx, ecx
	je	.Lmt_BB35_223
# %bb.64:                               # %land.lhs.true43.i
                                        #   in Loop: Header=BB35_58 Depth=1
	mov	ecx, dword ptr [4*ebx + ab_staging+128]
	add	ecx, -6
	cmp	ecx, -4
	jae	.Lmt_BB35_67
	jmp	.Lmt_BB35_223
.Lmt_BB35_65:                              # %lor.lhs.false34.i
                                        #   in Loop: Header=BB35_58 Depth=1
	test	ecx, ecx
	jne	.Lmt_BB35_223
# %bb.66:                               # %lor.lhs.false37.i
                                        #   in Loop: Header=BB35_58 Depth=1
	cmp	dword ptr [4*ebx + ab_staging+128], 0
	je	.Lmt_BB35_67
	jmp	.Lmt_BB35_223
.Lmt_BB35_19:                              # %for.cond.i
	cmp	dword ptr [ebp - 32], 255       # 4-byte Folded Reload
	je	.Lmt_BB35_20
	jmp	.Lmt_BB35_223
.Lmt_BB35_68:                              # %for.body.i81.preheader.i
	mov	eax, dword ptr [ab_staging]
	mov	dword ptr [ab_state], eax
	mov	eax, dword ptr [ab_staging+8]
	mov	dword ptr [ab_state+8], eax
	mov	eax, dword ptr [ab_staging+12]
	mov	dword ptr [ab_state+12], eax
	mov	eax, dword ptr [ab_staging+16]
	mov	dword ptr [ab_state+16], eax
	mov	eax, dword ptr [ab_staging+20]
	mov	dword ptr [ab_state+20], eax
	mov	eax, dword ptr [ab_staging+24]
	mov	dword ptr [ab_state+24], eax
	mov	eax, dword ptr [ab_staging+28]
	mov	dword ptr [ab_state+28], eax
	mov	eax, dword ptr [ab_staging+32]
	mov	dword ptr [ab_state+32], eax
	mov	eax, dword ptr [ab_staging+36]
	mov	dword ptr [ab_state+36], eax
	mov	eax, dword ptr [ab_staging+40]
	mov	dword ptr [ab_state+40], eax
	mov	eax, dword ptr [ab_staging+44]
	mov	dword ptr [ab_state+44], eax
	mov	eax, dword ptr [ab_staging+48]
	mov	dword ptr [ab_state+48], eax
	mov	eax, dword ptr [ab_staging+52]
	mov	dword ptr [ab_state+52], eax
	mov	eax, dword ptr [ab_staging+56]
	mov	dword ptr [ab_state+56], eax
	mov	eax, dword ptr [ab_staging+60]
	mov	dword ptr [ab_state+60], eax
	mov	eax, dword ptr [ab_staging+64]
	mov	dword ptr [ab_state+64], eax
	mov	eax, dword ptr [ab_staging+68]
	mov	dword ptr [ab_state+68], eax
	mov	eax, dword ptr [ab_staging+72]
	mov	dword ptr [ab_state+72], eax
	mov	eax, dword ptr [ab_staging+76]
	mov	dword ptr [ab_state+76], eax
	mov	eax, dword ptr [ab_staging+80]
	mov	dword ptr [ab_state+80], eax
	mov	eax, dword ptr [ab_staging+84]
	mov	dword ptr [ab_state+84], eax
	mov	eax, dword ptr [ab_staging+88]
	mov	dword ptr [ab_state+88], eax
	mov	eax, dword ptr [ab_staging+92]
	mov	dword ptr [ab_state+92], eax
	mov	eax, dword ptr [ab_staging+96]
	mov	dword ptr [ab_state+96], eax
	mov	eax, dword ptr [ab_staging+100]
	mov	dword ptr [ab_state+100], eax
	mov	eax, dword ptr [ab_staging+104]
	mov	dword ptr [ab_state+104], eax
	mov	eax, dword ptr [ab_staging+108]
	mov	dword ptr [ab_state+108], eax
	mov	eax, dword ptr [ab_staging+112]
	mov	dword ptr [ab_state+112], eax
	mov	eax, dword ptr [ab_staging+116]
	mov	dword ptr [ab_state+116], eax
	mov	eax, dword ptr [ab_staging+120]
	mov	dword ptr [ab_state+120], eax
	mov	eax, dword ptr [ab_staging+124]
	mov	dword ptr [ab_state+124], eax
	mov	eax, dword ptr [ab_staging+128]
	mov	dword ptr [ab_state+128], eax
	mov	dword ptr [ab_state+4], 2
	mov	ebx, edi
.Lmt_BB35_69:                              # %if.end
	call	ensure
	test	eax, eax
	je	.Lmt_BB35_70
# %bb.71:                               # %if.end7
	sub	esp, 4
	mov	esi, ebx
	push	ebx
	push	2168
push eax
mov eax, offset mt_staging
xchg eax, [esp]
	call	mt_host_read
	add	esp, 16
	test	eax, eax
	je	.Lmt_BB35_221
# %bb.72:                               # %lor.lhs.false10
	mov	eax, dword ptr [mt_staging]
	cmp	eax, dword ptr [mt_state]
	jne	.Lmt_BB35_221
# %bb.73:                               # %lor.lhs.false.i49
	mov	eax, dword ptr [mt_staging+4]
	cmp	eax, dword ptr [mt_version]
	jne	.Lmt_BB35_221
# %bb.74:                               # %lor.lhs.false.i49
	cmp	dword ptr [mt_staging+8], 2168
	jne	.Lmt_BB35_221
# %bb.75:                               # %lor.lhs.false4.i
	mov	ecx, dword ptr [mt_staging+12]
	cmp	ecx, dword ptr [mt_state+12]
	jne	.Lmt_BB35_221
# %bb.76:                               # %lor.lhs.false6.i
	mov	ecx, dword ptr [mt_staging+16]
	cmp	ecx, dword ptr [mt_state+16]
	jne	.Lmt_BB35_221
# %bb.77:                               # %lor.lhs.false6.i
	cmp	dword ptr [mt_staging+20], 0
	js	.Lmt_BB35_221
# %bb.78:                               # %lor.lhs.false10.i51
	mov	edx, dword ptr [mt_staging+24]
	cmp	edx, 2
	ja	.Lmt_BB35_221
# %bb.79:                               # %lor.lhs.false12.i
	mov	edi, dword ptr [mt_staging+28]
	cmp	edi, 1
	ja	.Lmt_BB35_221
# %bb.80:                               # %lor.lhs.false14.i
	test	edx, edx
	je	.Lmt_BB35_82
# %bb.81:                               # %lor.lhs.false14.i
	test	edi, edi
	je	.Lmt_BB35_221
.Lmt_BB35_82:                              # %lor.lhs.false18.i
	mov	dword ptr [ebp - 44], edi       # 4-byte Spill
	mov	edx, -2128831035
	mov	edi, -2164
	mov	ebx, dword ptr [mt_staging+2164]
	mov	dword ptr [ebp - 16], ebx       # 4-byte Spill
.Lmt_BB35_83:                              # %for.body.i.i54
                                        # =>This Inner Loop Header: Depth=1
	movzx	ebx, byte ptr [edi + mt_staging+2164]
	xor	ebx, edx
	imul	edx, ebx, 16777619
	inc	edi
	jne	.Lmt_BB35_83
# %bb.84:                               # %checksum.exit.i63
	cmp	dword ptr [ebp - 16], edx       # 4-byte Folded Reload
	jne	.Lmt_BB35_221
# %bb.85:                               # %for.cond.preheader.i
	xor	edx, edx
	mov	ebx, -256
	jmp	.Lmt_BB35_86
.Lmt_BB35_70:                              # %if.then5
	movzx	eax, byte ptr [mt_failed]
	xor	eax, 1
	jmp	.Lmt_BB35_223
.Lmt_BB35_116:                             # %for.inc116.i
                                        #   in Loop: Header=BB35_86 Depth=1
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	inc	edx
	add	ebx, 4
	je	.Lmt_BB35_117
.Lmt_BB35_86:                              # %for.body.i
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	cmp	edx, ecx
	jae	.Lmt_BB35_87
# %bb.95:                               # %if.end32.i
                                        #   in Loop: Header=BB35_86 Depth=1
	mov	edx, dword ptr [8*ebx + mt_staging+2080]
	test	edx, edx
	js	.Lmt_BB35_221
# %bb.96:                               # %lor.lhs.false35.i
                                        #   in Loop: Header=BB35_86 Depth=1
	mov	edi, dword ptr [ebx + mt_rules+256]
	mov	dword ptr [ebp - 20], edi       # 4-byte Spill
	cmp	edx, 2
	jb	.Lmt_BB35_98
# %bb.97:                               # %lor.lhs.false35.i
                                        #   in Loop: Header=BB35_86 Depth=1
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	mov	edx, dword ptr [edx + 4]
	and	edx, 2
	je	.Lmt_BB35_221
.Lmt_BB35_98:                              # %lor.lhs.false41.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2084], 0
	js	.Lmt_BB35_221
# %bb.99:                               # %lor.lhs.false43.i
                                        #   in Loop: Header=BB35_86 Depth=1
	mov	edx, dword ptr [8*ebx + mt_staging+2096]
	mov	dword ptr [ebp - 24], edx       # 4-byte Spill
	cmp	edx, 1
	ja	.Lmt_BB35_221
# %bb.100:                              # %lor.lhs.false45.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2100], 0
	jne	.Lmt_BB35_221
# %bb.101:                              # %lor.lhs.false48.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2104], 0
	jne	.Lmt_BB35_221
# %bb.102:                              # %lor.lhs.false52.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2108], 0
	jne	.Lmt_BB35_221
# %bb.103:                              # %lor.lhs.false56.i
                                        #   in Loop: Header=BB35_86 Depth=1
	mov	edx, dword ptr [8*ebx + mt_staging+2088]
	mov	dword ptr [ebp - 32], edx       # 4-byte Spill
	mov	edi, dword ptr [ebp - 20]       # 4-byte Reload
	mov	edx, dword ptr [edi + 16]
	mov	edi, dword ptr [ebp - 32]       # 4-byte Reload
	mov	dword ptr [ebp - 28], edx       # 4-byte Spill
	cmp	edi, edx
	ja	.Lmt_BB35_221
# %bb.104:                              # %lor.lhs.false59.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [ebp - 24], 0         # 4-byte Folded Reload
	je	.Lmt_BB35_105
# %bb.108:                              # %if.end68.i
                                        #   in Loop: Header=BB35_86 Depth=1
	mov	edx, dword ptr [8*ebx + mt_staging+2092]
	mov	dword ptr [ebp - 40], edx       # 4-byte Spill
	test	edx, edx
	je	.Lmt_BB35_112
# %bb.109:                              # %if.then71.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	edi, dword ptr [ebp - 28]       # 4-byte Folded Reload
	jae	.Lmt_BB35_221
# %bb.110:                              # %if.end76.i
                                        #   in Loop: Header=BB35_86 Depth=1
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	mov	edx, dword ptr [edx + 12]
	add	edx, edi
	mov	dword ptr [ebp - 24], edx       # 4-byte Spill
	mov	edi, edx
	shl	edi, 5
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	dword ptr [edx + edi + 32], 1
	jne	.Lmt_BB35_221
# %bb.111:                              # %lor.lhs.false82.i
                                        #   in Loop: Header=BB35_86 Depth=1
	shl	dword ptr [ebp - 24], 3         # 4-byte Folded Spill
	mov	edi, dword ptr [ebp - 20]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 40]       # 4-byte Reload
	mov	dword ptr [ebp - 36], ebx       # 4-byte Spill
	mov	ebx, dword ptr [ebp - 24]       # 4-byte Reload
	cmp	edx, dword ptr [edi + 4*ebx + 44]
	mov	ebx, dword ptr [ebp - 36]       # 4-byte Reload
	mov	edi, dword ptr [ebp - 32]       # 4-byte Reload
	jae	.Lmt_BB35_221
.Lmt_BB35_112:                             # %if.end90.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [ebp - 44], 0         # 4-byte Folded Reload
	jne	.Lmt_BB35_116
# %bb.113:                              # %if.end90.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	edi, dword ptr [ebp - 28]       # 4-byte Folded Reload
	jne	.Lmt_BB35_116
# %bb.114:                              # %land.lhs.true100.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	eax, 2
	jne	.Lmt_BB35_221
# %bb.115:                              # %land.lhs.true102.i
                                        #   in Loop: Header=BB35_86 Depth=1
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	add	edi, dword ptr [edx + 12]
	shl	edi, 5
	cmp	dword ptr [edx + edi], 105
	je	.Lmt_BB35_116
	jmp	.Lmt_BB35_221
.Lmt_BB35_87:                              # %for.body27.preheader.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2080], 0
	jne	.Lmt_BB35_221
# %bb.88:                               # %for.cond24.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2084], 0
	jne	.Lmt_BB35_221
# %bb.89:                               # %for.cond24.1.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2088], 0
	jne	.Lmt_BB35_221
# %bb.90:                               # %for.cond24.2.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2092], 0
	jne	.Lmt_BB35_221
# %bb.91:                               # %for.cond24.3.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2096], 0
	jne	.Lmt_BB35_221
# %bb.92:                               # %for.cond24.4.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2100], 0
	jne	.Lmt_BB35_221
# %bb.93:                               # %for.cond24.5.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2104], 0
	jne	.Lmt_BB35_221
# %bb.94:                               # %for.cond24.6.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2108], 0
	je	.Lmt_BB35_116
	jmp	.Lmt_BB35_221
.Lmt_BB35_105:                             # %land.lhs.true62.i
                                        #   in Loop: Header=BB35_86 Depth=1
	test	edi, edi
	jne	.Lmt_BB35_221
# %bb.106:                              # %lor.lhs.false65.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [ebp - 28], 0         # 4-byte Folded Reload
	je	.Lmt_BB35_221
# %bb.107:                              # %lor.lhs.false65.i
                                        #   in Loop: Header=BB35_86 Depth=1
	cmp	dword ptr [8*ebx + mt_staging+2092], 0
	je	.Lmt_BB35_116
	jmp	.Lmt_BB35_221
.Lmt_BB35_24:                              # %for.cond.1.i
	cmp	ecx, 255
	je	.Lmt_BB35_25
	jmp	.Lmt_BB35_223
.Lmt_BB35_117:                             # %for.body125.preheader.i
	cmp	dword ptr [mt_staging+2080], 0
	jne	.Lmt_BB35_221
# %bb.118:                              # %for.body125.preheader.i
	cmp	word ptr [mt_staging+2084], 0
	jne	.Lmt_BB35_221
# %bb.119:                              # %for.body125.preheader.i
	cmp	word ptr [mt_staging+2086], 0
	jne	.Lmt_BB35_221
# %bb.120:                              # %for.body125.preheader.i
	cmp	word ptr [mt_staging+2088], 0
	jne	.Lmt_BB35_221
# %bb.121:                              # %for.body125.preheader.i
	cmp	word ptr [mt_staging+2090], 0
	jne	.Lmt_BB35_221
# %bb.122:                              # %for.body125.preheader.i
	cmp	dword ptr [mt_staging+2092], 1
	ja	.Lmt_BB35_221
# %bb.123:                              # %lor.lhs.false130.i.preheader
	mov	edi, 1
	mov	ebx, -60
	mov	dword ptr [ebp - 16], 0         # 4-byte Folded Spill
.Lmt_BB35_125:                             # %lor.lhs.false130.i
                                        # =>This Inner Loop Header: Depth=1
	call	mt_host_human
	cmp	edi, eax
	mov	eax, dword ptr [ebx + mt_staging+2152]
	jne	.Lmt_BB35_127
# %bb.126:                              # %land.lhs.true133.i
                                        #   in Loop: Header=BB35_125 Depth=1
	test	eax, eax
	je	.Lmt_BB35_128
	jmp	.Lmt_BB35_133
.Lmt_BB35_127:                             # %if.end139.i
                                        #   in Loop: Header=BB35_125 Depth=1
	test	eax, eax
	jne	.Lmt_BB35_132
.Lmt_BB35_128:                             # %for.body148.preheader.i
                                        #   in Loop: Header=BB35_125 Depth=1
	cmp	word ptr [ebx + mt_staging+2156], 0
	jne	.Lmt_BB35_133
# %bb.129:                              # %for.cond145.i
                                        #   in Loop: Header=BB35_125 Depth=1
	cmp	word ptr [ebx + mt_staging+2158], 0
	jne	.Lmt_BB35_133
# %bb.130:                              # %for.cond145.1.i
                                        #   in Loop: Header=BB35_125 Depth=1
	cmp	word ptr [ebx + mt_staging+2160], 0
	jne	.Lmt_BB35_133
# %bb.131:                              # %for.cond145.2.i
                                        #   in Loop: Header=BB35_125 Depth=1
	cmp	word ptr [ebx + mt_staging+2162], 0
	jne	.Lmt_BB35_133
.Lmt_BB35_132:                             # %for.inc161.i
                                        #   in Loop: Header=BB35_125 Depth=1
	cmp	edi, 6
	setae	al
	mov	dword ptr [ebp - 16], eax       # 4-byte Spill
	test	ebx, ebx
	je	.Lmt_BB35_133
# %bb.124:                              # %for.body125.i
                                        #   in Loop: Header=BB35_125 Depth=1
	inc	edi
	cmp	dword ptr [ebx + mt_staging+2164], 1
	lea	ebx, [ebx + 12]
	jbe	.Lmt_BB35_125
.Lmt_BB35_133:                             # %saved_valid.exit
	test	byte ptr [ebp - 16], 1          # 1-byte Folded Reload
	je	.Lmt_BB35_221
# %bb.134:                              # %lor.lhs.false13
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB35_176
# %bb.135:                              # %land.lhs.true
	sub	esp, 4
	push	esi
	push	3352
push eax
mov eax, offset mt_values_staging
xchg eax, [esp]
	call	mt_host_read
	add	esp, 16
	test	eax, eax
	je	.Lmt_BB35_221
# %bb.136:                              # %lor.lhs.false16
	cmp	dword ptr [mt_values_staging], 1448358219
	jne	.Lmt_BB35_221
# %bb.137:                              # %lor.lhs.false16
	cmp	dword ptr [mt_values_staging+4], 1
	jne	.Lmt_BB35_221
# %bb.138:                              # %lor.lhs.false16
	cmp	dword ptr [mt_values_staging+8], 3352
	jne	.Lmt_BB35_221
# %bb.139:                              # %lor.lhs.false4.i75
	mov	eax, dword ptr [mt_values_staging+12]
	cmp	eax, dword ptr [mt_staging+12]
	jne	.Lmt_BB35_221
# %bb.140:                              # %lor.lhs.false7.i76
	mov	eax, dword ptr [mt_staging+16]
	test	eax, eax
	mov	ecx, dword ptr [mt_values_staging+16]
	je	.Lmt_BB35_142
# %bb.141:                              # %cond.true.i
	cmp	ecx, eax
	jb	.Lmt_BB35_143
	jmp	.Lmt_BB35_221
.Lmt_BB35_29:                              # %for.cond.2.i
	cmp	dword ptr [ebp - 56], 255       # 4-byte Folded Reload
	je	.Lmt_BB35_30
	jmp	.Lmt_BB35_222
.Lmt_BB35_34:                              # %for.cond.3.i
	cmp	dword ptr [ebp - 52], 255       # 4-byte Folded Reload
	je	.Lmt_BB35_35
	jmp	.Lmt_BB35_222
.Lmt_BB35_39:                              # %for.cond.4.i
	cmp	dword ptr [ebp - 48], 255       # 4-byte Folded Reload
	je	.Lmt_BB35_40
	jmp	.Lmt_BB35_222
.Lmt_BB35_142:                             # %cond.false.i107
	test	ecx, ecx
	jne	.Lmt_BB35_221
.Lmt_BB35_143:                             # %lor.lhs.false12.i79
	mov	ecx, -2128831035
	mov	ebx, -3348
	mov	edx, dword ptr [mt_values_staging+3348]
.Lmt_BB35_144:                             # %for.body.i.i80
                                        # =>This Inner Loop Header: Depth=1
	movzx	edi, byte ptr [ebx + mt_values_staging+3348]
	xor	edi, ecx
	imul	ecx, edi, 16777619
	inc	ebx
	jne	.Lmt_BB35_144
# %bb.145:                              # %checksum.exit.i89
	cmp	edx, ecx
	jne	.Lmt_BB35_221
# %bb.146:                              # %for.body.i90.preheader
	mov	ecx, -1024
.Lmt_BB35_147:                             # %for.body.i90
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [ecx + mt_values_staging+1044], 1
	ja	.Lmt_BB35_221
# %bb.148:                              # %for.cond.i92
                                        #   in Loop: Header=BB35_147 Depth=1
	add	ecx, 4
	jne	.Lmt_BB35_147
# %bb.149:                              # %for.body22.i.preheader
	mov	ecx, -1024
.Lmt_BB35_150:                             # %for.body22.i
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [ecx + mt_values_staging+2068], 0
	js	.Lmt_BB35_221
# %bb.151:                              # %for.cond19.i
                                        #   in Loop: Header=BB35_150 Depth=1
	add	ecx, 4
	jne	.Lmt_BB35_150
# %bb.152:                              # %for.body36.i.preheader
	mov	ecx, -768
	jmp	.Lmt_BB35_153
.Lmt_BB35_157:                             # %for.cond33.i
                                        #   in Loop: Header=BB35_153 Depth=1
	add	ecx, 12
	je	.Lmt_BB35_158
.Lmt_BB35_153:                             # %for.body36.i
                                        # =>This Inner Loop Header: Depth=1
	mov	edx, dword ptr [ecx + mt_values_staging+2836]
	test	edx, edx
	js	.Lmt_BB35_221
# %bb.154:                              # %lor.lhs.false39.i
                                        #   in Loop: Header=BB35_153 Depth=1
	mov	edi, dword ptr [ecx + mt_values_staging+2840]
	cmp	edi, 1
	ja	.Lmt_BB35_221
# %bb.155:                              # %lor.lhs.false41.i97
                                        #   in Loop: Header=BB35_153 Depth=1
	mov	ebx, dword ptr [ecx + mt_values_staging+2844]
	cmp	ebx, 1
	ja	.Lmt_BB35_221
# %bb.156:                              # %lor.lhs.false43.i99
                                        #   in Loop: Header=BB35_153 Depth=1
	test	edi, edi
	jne	.Lmt_BB35_157
# %bb.220:                              # %lor.lhs.false43.i99
                                        #   in Loop: Header=BB35_153 Depth=1
	or	ebx, edx
	je	.Lmt_BB35_157
	jmp	.Lmt_BB35_221
.Lmt_BB35_158:                             # %for.cond61.preheader.i
	mov	ecx, dword ptr [mt_values_staging+2836]
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	cmp	ecx, 1
	ja	.Lmt_BB35_221
# %bb.159:                              # %for.cond61.preheader.i
	mov	ecx, dword ptr [mt_values_staging+3092]
	test	ecx, ecx
	js	.Lmt_BB35_221
# %bb.160:                              # %lor.lhs.false70.i.preheader
	mov	edi, dword ptr [mt_staging+28]
	mov	dword ptr [ebp - 24], edi       # 4-byte Spill
	mov	dword ptr [ebp - 28], 0         # 4-byte Folded Spill
	mov	edi, -252
	xor	ebx, ebx
.Lmt_BB35_163:                             # %lor.lhs.false70.i
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [ebp - 16], 0         # 4-byte Folded Reload
	jne	.Lmt_BB35_165
# %bb.164:                              # %lor.lhs.false70.i
                                        #   in Loop: Header=BB35_163 Depth=1
	test	ecx, ecx
	jne	.Lmt_BB35_175
.Lmt_BB35_165:                             # %if.end79.i
                                        #   in Loop: Header=BB35_163 Depth=1
	cmp	ebx, eax
	jge	.Lmt_BB35_169
# %bb.166:                              # %land.lhs.true82.i
                                        #   in Loop: Header=BB35_163 Depth=1
	mov	ecx, dword ptr [8*edi + mt_staging+2056]
	mov	dword ptr [ebp - 20], ecx       # 4-byte Spill
	mov	ecx, dword ptr [edi + mt_rules+252]
	mov	dword ptr [ebp - 32], ecx       # 4-byte Spill
	mov	ecx, dword ptr [ebp - 32]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	edx, dword ptr [ecx + 16]
	jne	.Lmt_BB35_170
# %bb.167:                              # %land.lhs.true82.i
                                        #   in Loop: Header=BB35_163 Depth=1
	cmp	dword ptr [ebp - 24], 0         # 4-byte Folded Reload
	jne	.Lmt_BB35_170
# %bb.168:                              # %land.lhs.true89.i
                                        #   in Loop: Header=BB35_163 Depth=1
	cmp	dword ptr [ebp - 16], 0         # 4-byte Folded Reload
	jne	.Lmt_BB35_171
	jmp	.Lmt_BB35_175
.Lmt_BB35_169:                             # %if.end94.thread221.i
                                        #   in Loop: Header=BB35_163 Depth=1
	cmp	dword ptr [ebp - 16], 0         # 4-byte Folded Reload
	je	.Lmt_BB35_174
	jmp	.Lmt_BB35_175
.Lmt_BB35_170:                             # %if.end94.i
                                        #   in Loop: Header=BB35_163 Depth=1
	cmp	dword ptr [ebp - 16], 0         # 4-byte Folded Reload
	je	.Lmt_BB35_174
.Lmt_BB35_171:                             # %lor.lhs.false101.i
                                        #   in Loop: Header=BB35_163 Depth=1
	cmp	dword ptr [ebp - 20], 0         # 4-byte Folded Reload
	je	.Lmt_BB35_175
# %bb.172:                              # %lor.lhs.false101.i
                                        #   in Loop: Header=BB35_163 Depth=1
	cmp	dword ptr [8*edi + mt_staging+2064], 0
	je	.Lmt_BB35_175
# %bb.173:                              # %if.then115.i
                                        #   in Loop: Header=BB35_163 Depth=1
	mov	edx, dword ptr [ebp - 32]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	add	ecx, dword ptr [edx + 12]
	shl	ecx, 5
	cmp	dword ptr [edx + ecx], 105
	jne	.Lmt_BB35_175
.Lmt_BB35_174:                             # %for.inc130.i
                                        #   in Loop: Header=BB35_163 Depth=1
	cmp	ebx, 63
	setae	cl
	mov	dword ptr [ebp - 28], ecx       # 4-byte Spill
	test	edi, edi
	je	.Lmt_BB35_175
# %bb.161:                              # %for.body64.i
                                        #   in Loop: Header=BB35_163 Depth=1
	mov	ecx, dword ptr [edi + mt_values_staging+3092]
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	cmp	ecx, 1
	ja	.Lmt_BB35_175
# %bb.162:                              # %lor.lhs.false67.i
                                        #   in Loop: Header=BB35_163 Depth=1
	mov	ecx, dword ptr [edi + mt_values_staging+3348]
	add	edi, 4
	inc	ebx
	test	ecx, ecx
	jns	.Lmt_BB35_163
.Lmt_BB35_175:                             # %state_values_valid.exit
	test	byte ptr [ebp - 28], 1          # 1-byte Folded Reload
	je	.Lmt_BB35_221
.Lmt_BB35_176:                             # %lor.lhs.false19
	cmp	dword ptr [mt_group_count], 0
	je	.Lmt_BB35_177
# %bb.199:                              # %if.end.i109
	sub	esp, 4
	push	esi
	push	2420
push eax
mov eax, offset mt_target_load
xchg eax, [esp]
	call	mt_host_read
	add	esp, 16
	test	eax, eax
	je	.Lmt_BB35_221
# %bb.200:                              # %if.end.i109
	cmp	dword ptr [mt_target_load], 1112813899
	jne	.Lmt_BB35_221
# %bb.201:                              # %if.end.i109
	cmp	dword ptr [mt_target_load+4], 1
	jne	.Lmt_BB35_221
# %bb.202:                              # %if.end.i109
	cmp	dword ptr [mt_target_load+8], 2420
	jne	.Lmt_BB35_221
# %bb.203:                              # %lor.lhs.false6.i116
	mov	eax, dword ptr [mt_target_load+12]
	cmp	eax, dword ptr [mt_target_hash]
	jne	.Lmt_BB35_221
# %bb.204:                              # %lor.lhs.false8.i118
	mov	eax, dword ptr [mt_target_load+16]
	cmp	eax, dword ptr [mt_ref_count]
	jne	.Lmt_BB35_221
# %bb.205:                              # %lor.lhs.false10.i120
	mov	ecx, -2128831035
	mov	esi, -2416
	mov	edx, dword ptr [mt_target_load+2416]
.Lmt_BB35_206:                             # %for.body.i.i121
                                        # =>This Inner Loop Header: Depth=1
	movzx	edi, byte ptr [esi + mt_target_load+2416]
	xor	edi, ecx
	imul	ecx, edi, 16777619
	inc	esi
	jne	.Lmt_BB35_206
# %bb.207:                              # %checksum.exit.i130
	cmp	edx, ecx
	jne	.Lmt_BB35_221
# %bb.208:                              # %for.body.i132.preheader
	xor	ecx, ecx
	jmp	.Lmt_BB35_209
.Lmt_BB35_210:                             # %land.lhs.true.i
                                        #   in Loop: Header=BB35_209 Depth=1
	test	edx, edx
	jne	.Lmt_BB35_221
.Lmt_BB35_211:                             # %for.inc36.i
                                        #   in Loop: Header=BB35_209 Depth=1
	inc	ecx
	cmp	ecx, 599
	je	.Lmt_BB35_212
.Lmt_BB35_209:                             # %for.body.i132
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB35_219 Depth 2
	cmp	ecx, eax
	mov	edx, dword ptr [4*ecx + mt_target_load+20]
	jae	.Lmt_BB35_210
# %bb.215:                              # %if.end19.i
                                        #   in Loop: Header=BB35_209 Depth=1
	test	ecx, ecx
	je	.Lmt_BB35_211
# %bb.216:                              # %if.end19.i
                                        #   in Loop: Header=BB35_209 Depth=1
	test	edx, edx
	je	.Lmt_BB35_211
# %bb.217:                              # %for.body27.i.preheader
                                        #   in Loop: Header=BB35_209 Depth=1
	xor	esi, esi
.Lmt_BB35_219:                             # %for.body27.i
                                        #   Parent Loop BB35_209 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmp	dword ptr [4*esi + mt_target_load+20], edx
	je	.Lmt_BB35_221
# %bb.218:                              # %for.cond24.i135
                                        #   in Loop: Header=BB35_219 Depth=2
	inc	esi
	cmp	ecx, esi
	jne	.Lmt_BB35_219
	jmp	.Lmt_BB35_211
.Lmt_BB35_221:                             # %if.then22
	call	ensure
	mov	byte ptr [mt_failed], 1
	mov	dword ptr [mt_state+28], 1
	mov	dword ptr [mt_state+24], 0
.Lmt_BB35_222:                             # %return
	xor	eax, eax
.Lmt_BB35_223:                             # %return
	add	esp, 172
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB35_212:                             # %for.cond42.preheader.i
	test	eax, eax
	je	.Lmt_BB35_177
# %bb.213:                              # %for.body45.i.preheader
	xor	ecx, ecx
.Lmt_BB35_214:                             # %for.body45.i
                                        # =>This Inner Loop Header: Depth=1
	mov	edx, dword ptr [4*ecx + mt_target_load+20]
	mov	dword ptr [4*ecx + mt_ids], edx
	inc	ecx
	cmp	eax, ecx
	jne	.Lmt_BB35_214
.Lmt_BB35_177:                             # %for.body.i139.preheader
	mov	eax, -2168
.Lmt_BB35_178:                             # %for.body.i139
                                        # =>This Inner Loop Header: Depth=1
	mov	ecx, dword ptr [eax + mt_staging+2168]
	mov	dword ptr [eax + mt_state+2168], ecx
	add	eax, 4
	jne	.Lmt_BB35_178
# %bb.179:                              # %copy_words.exit
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB35_182
# %bb.180:                              # %for.body.i143.preheader
	mov	eax, -3352
.Lmt_BB35_181:                             # %for.body.i143
                                        # =>This Inner Loop Header: Depth=1
	mov	ecx, dword ptr [eax + mt_values_staging+3352]
	mov	dword ptr [eax + mt_values+3352], ecx
	add	eax, 4
	jne	.Lmt_BB35_181
.Lmt_BB35_182:                             # %for.body.i150.preheader
	mov	eax, -19168
.Lmt_BB35_183:                             # %for.body.i150
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [eax + mt_guard_units+19168], 0
	add	eax, 4
	jne	.Lmt_BB35_183
# %bb.184:                              # %for.body.i154.preheader
	mov	eax, -256
.Lmt_BB35_185:                             # %for.body.i154
                                        # =>This Inner Loop Header: Depth=1
	mov	dword ptr [eax + mt_guard_active+256], 0
	add	eax, 4
	jne	.Lmt_BB35_185
# %bb.186:                              # %clear_words.exit159
	mov	byte ptr [mt_convoy_started], 0
	mov	eax, dword ptr [mt_state+16]
	test	eax, eax
	je	.Lmt_BB35_198
# %bb.187:                              # %for.body.i160.preheader
	xor	ecx, ecx
	jmp	.Lmt_BB35_188
.Lmt_BB35_197:                             # %cleanup.i
                                        #   in Loop: Header=BB35_188 Depth=1
	inc	ecx
	cmp	ecx, eax
	je	.Lmt_BB35_198
.Lmt_BB35_188:                             # %for.body.i160
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB35_191 Depth 2
	mov	edi, dword ptr [4*ecx + mt_rules]
	test	byte ptr [edi + 4], 1
	je	.Lmt_BB35_197
# %bb.189:                              # %for.cond3.preheader.i
                                        #   in Loop: Header=BB35_188 Depth=1
	mov	edx, dword ptr [edi + 16]
	test	edx, edx
	je	.Lmt_BB35_197
# %bb.190:                              # %for.body7.lr.ph.i
                                        #   in Loop: Header=BB35_188 Depth=1
	mov	esi, ecx
	shl	esi, 5
	lea	esi, [esi + mt_state+32]
	mov	ebx, dword ptr [edi + 12]
	shl	ebx, 5
	lea	edi, [edi + ebx + 32]
	xor	ebx, ebx
	jmp	.Lmt_BB35_191
.Lmt_BB35_195:                             # %if.then16.i
                                        #   in Loop: Header=BB35_191 Depth=2
	mov	byte ptr [mt_convoy_started], 1
.Lmt_BB35_196:                             # %for.inc.i
                                        #   in Loop: Header=BB35_191 Depth=2
	inc	ebx
	add	edi, 32
	cmp	edx, ebx
	je	.Lmt_BB35_197
.Lmt_BB35_191:                             # %for.body7.i
                                        #   Parent Loop BB35_188 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmp	dword ptr [edi], 9
	jne	.Lmt_BB35_196
# %bb.192:                              # %land.lhs.true.i172
                                        #   in Loop: Header=BB35_191 Depth=2
	cmp	dword ptr [esi], 0
	jne	.Lmt_BB35_195
# %bb.193:                              # %lor.lhs.false.i173
                                        #   in Loop: Header=BB35_191 Depth=2
	cmp	dword ptr [esi + 16], 0
	je	.Lmt_BB35_196
# %bb.194:                              # %land.lhs.true14.i
                                        #   in Loop: Header=BB35_191 Depth=2
	cmp	dword ptr [esi + 8], ebx
	ja	.Lmt_BB35_195
	jmp	.Lmt_BB35_196
.Lmt_BB35_198:
	mov	eax, 1
	jmp	.Lmt_BB35_223
.Lmt_func_end35:
	.size	mt_load, .Lmt_func_end35-mt_load
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_config
	.type	ab_config,@function
ab_config:                              # @ab_config
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 28
	call	mt_host_offline
	test	eax, eax
	je	.Lmt_BB36_1
# %bb.2:                                # %if.end
	mov	dword ptr [ebp - 16], 0
	lea	eax, [ebp - 16]
	mov	dword ptr [esp], eax
	call	ab_host_asset
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	je	.Lmt_BB36_90
# %bb.3:                                # %if.end
	mov	edx, dword ptr [ebp - 16]
	cmp	edx, 72
	jb	.Lmt_BB36_90
# %bb.4:                                # %lor.lhs.false3
	cmp	dword ptr [ecx], 1111568715
	jne	.Lmt_BB36_90
# %bb.5:                                # %lor.lhs.false5
	cmp	dword ptr [ecx + 12], 0
	jne	.Lmt_BB36_90
# %bb.6:                                # %if.end9
	mov	esi, dword ptr [ecx + 4]
	cmp	esi, 2
	je	.Lmt_BB36_23
# %bb.7:                                # %if.end9
	cmp	esi, 1
	jne	.Lmt_BB36_90
# %bb.8:                                # %if.then12
	cmp	dword ptr [ecx + 8], 72
	jne	.Lmt_BB36_90
# %bb.9:                                # %lor.lhs.false15
	cmp	dword ptr [ecx + 16], 0
	jne	.Lmt_BB36_90
# %bb.10:                               # %lor.lhs.false18
	cmp	dword ptr [ecx + 20], 0
	jne	.Lmt_BB36_90
# %bb.11:                               # %for.body.preheader
	cmp	dword ptr [ecx + 24], 2
	ja	.Lmt_BB36_90
# %bb.12:                               # %lor.lhs.false26
	cmp	dword ptr [ecx + 28], 4
	ja	.Lmt_BB36_90
# %bb.13:                               # %for.cond
	cmp	dword ptr [ecx + 32], 2
	ja	.Lmt_BB36_90
# %bb.14:                               # %lor.lhs.false26.1
	cmp	dword ptr [ecx + 36], 4
	ja	.Lmt_BB36_90
# %bb.15:                               # %for.cond.1
	cmp	dword ptr [ecx + 40], 2
	ja	.Lmt_BB36_90
# %bb.16:                               # %lor.lhs.false26.2
	cmp	dword ptr [ecx + 44], 4
	ja	.Lmt_BB36_90
# %bb.17:                               # %for.cond.2
	cmp	dword ptr [ecx + 48], 2
	ja	.Lmt_BB36_90
# %bb.18:                               # %lor.lhs.false26.3
	cmp	dword ptr [ecx + 52], 4
	ja	.Lmt_BB36_90
# %bb.19:                               # %for.cond.3
	cmp	dword ptr [ecx + 56], 2
	ja	.Lmt_BB36_90
# %bb.20:                               # %lor.lhs.false26.4
	cmp	dword ptr [ecx + 60], 4
	ja	.Lmt_BB36_90
# %bb.21:                               # %for.cond.4
	cmp	dword ptr [ecx + 64], 2
	ja	.Lmt_BB36_90
# %bb.22:                               # %lor.lhs.false26.5
	xor	eax, eax
	cmp	dword ptr [ecx + 68], 5
	jae	.Lmt_BB36_90
.Lmt_BB36_89:
	mov	eax, ecx
	jmp	.Lmt_BB36_90
.Lmt_BB36_1:
	xor	eax, eax
.Lmt_BB36_90:                              # %return
	add	esp, 28
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB36_23:                              # %if.then35
	cmp	edx, 604
	jb	.Lmt_BB36_90
# %bb.24:                               # %lor.lhs.false37
	cmp	dword ptr [ecx + 8], 604
	jne	.Lmt_BB36_90
# %bb.25:                               # %for.cond43.preheader
	cmp	dword ptr [ecx + 16], 0
	jne	.Lmt_BB36_90
# %bb.26:                               # %for.cond43
	cmp	dword ptr [ecx + 20], 0
	jne	.Lmt_BB36_90
# %bb.27:                               # %for.cond43.1
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB36_90
# %bb.28:                               # %for.cond43.2
	cmp	dword ptr [ecx + 28], 0
	jne	.Lmt_BB36_90
# %bb.29:                               # %for.cond43.3
	cmp	dword ptr [ecx + 32], 0
	jne	.Lmt_BB36_90
# %bb.30:                               # %for.cond43.4
	cmp	dword ptr [ecx + 36], 0
	jne	.Lmt_BB36_90
# %bb.31:                               # %for.cond43.5
	cmp	dword ptr [ecx + 40], 0
	jne	.Lmt_BB36_90
# %bb.32:                               # %for.cond43.6
	cmp	dword ptr [ecx + 44], 0
	jne	.Lmt_BB36_90
# %bb.33:                               # %for.cond43.7
	cmp	dword ptr [ecx + 48], 0
	jne	.Lmt_BB36_90
# %bb.34:                               # %for.cond43.8
	cmp	dword ptr [ecx + 52], 0
	jne	.Lmt_BB36_90
# %bb.35:                               # %for.cond43.9
	cmp	dword ptr [ecx + 56], 0
	jne	.Lmt_BB36_90
# %bb.36:                               # %for.cond43.10
	cmp	dword ptr [ecx + 60], 0
	jne	.Lmt_BB36_90
# %bb.37:                               # %for.cond43.11
	cmp	dword ptr [ecx + 64], 0
	jne	.Lmt_BB36_90
# %bb.38:                               # %for.cond43.12
	cmp	dword ptr [ecx + 68], 0
	jne	.Lmt_BB36_90
# %bb.39:                               # %for.cond43.13
	cmp	dword ptr [ecx + 72], 0
	jne	.Lmt_BB36_90
# %bb.40:                               # %for.cond43.14
	cmp	dword ptr [ecx + 76], 0
	jne	.Lmt_BB36_90
# %bb.41:                               # %for.cond43.15
	cmp	dword ptr [ecx + 80], 0
	jne	.Lmt_BB36_90
# %bb.42:                               # %for.cond43.16
	cmp	dword ptr [ecx + 84], 0
	jne	.Lmt_BB36_90
# %bb.43:                               # %for.cond43.17
	cmp	dword ptr [ecx + 88], 0
	jne	.Lmt_BB36_90
# %bb.44:                               # %for.cond43.18
	cmp	dword ptr [ecx + 92], 0
	jne	.Lmt_BB36_90
# %bb.45:                               # %for.cond43.19
	cmp	dword ptr [ecx + 96], 0
	jne	.Lmt_BB36_90
# %bb.46:                               # %for.body61.preheader
	mov	edx, -504
.Lmt_BB36_47:                              # %for.body61
                                        # =>This Inner Loop Header: Depth=1
	mov	esi, dword ptr [ecx + edx + 604]
	cmp	esi, 65535
	ja	.Lmt_BB36_90
# %bb.48:                               # %lor.lhs.false.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	edi, dword ptr [ecx + edx + 608]
	mov	dword ptr [ebp - 28], edi       # 4-byte Spill
	cmp	edi, 65535
	ja	.Lmt_BB36_90
# %bb.49:                               # %lor.lhs.false3.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	edi, dword ptr [ecx + edx + 612]
	mov	dword ptr [ebp - 24], edi       # 4-byte Spill
	lea	ebx, [edi - 101]
	cmp	ebx, -100
	jb	.Lmt_BB36_90
# %bb.50:                               # %lor.lhs.false9.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	edi, dword ptr [ecx + edx + 616]
	mov	dword ptr [ebp - 20], edi       # 4-byte Spill
	lea	ebx, [edi - 101]
	cmp	ebx, -100
	jb	.Lmt_BB36_90
# %bb.51:                               # %lor.lhs.false15.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	ebx, dword ptr [ecx + edx + 620]
	mov	edi, -601
	add	ebx, edi
	cmp	ebx, -600
	jb	.Lmt_BB36_90
# %bb.52:                               # %lor.lhs.false21.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 624], 32
	ja	.Lmt_BB36_90
# %bb.53:                               # %lor.lhs.false24.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	ebx, dword ptr [ecx + edx + 628]
	add	ebx, -33
	cmp	ebx, -32
	jb	.Lmt_BB36_90
# %bb.54:                               # %lor.lhs.false30.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 632], 8388607
	ja	.Lmt_BB36_90
# %bb.55:                               # %lor.lhs.false33.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 636], 16
	ja	.Lmt_BB36_90
# %bb.56:                               # %lor.lhs.false36.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 640], 32
	ja	.Lmt_BB36_90
# %bb.57:                               # %lor.lhs.false39.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 644], 16
	ja	.Lmt_BB36_90
# %bb.58:                               # %lor.lhs.false42.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 648], 1
	ja	.Lmt_BB36_90
# %bb.59:                               # %lor.lhs.false45.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	edi, dword ptr [ecx + edx + 652]
	cmp	edi, 8
	ja	.Lmt_BB36_90
# %bb.60:                               # %lor.lhs.false48.i
                                        #   in Loop: Header=BB36_47 Depth=1
	test	esi, esi
	jne	.Lmt_BB36_63
# %bb.61:                               # %land.lhs.true.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ebp - 24], 1         # 4-byte Folded Reload
	jne	.Lmt_BB36_90
# %bb.62:                               # %land.lhs.true.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ebp - 20], 1         # 4-byte Folded Reload
	jne	.Lmt_BB36_90
.Lmt_BB36_63:                              # %lor.lhs.false55.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ebp - 28], 0         # 4-byte Folded Reload
	sete	bl
	test	edi, edi
	setne	bh
	cmp	bl, bh
	je	.Lmt_BB36_90
# %bb.64:                               # %for.cond.preheader.i
                                        #   in Loop: Header=BB36_47 Depth=1
	test	edi, edi
	mov	esi, dword ptr [ecx + edx + 656]
	je	.Lmt_BB36_80
# %bb.65:                               # %cond.true.i
                                        #   in Loop: Header=BB36_47 Depth=1
	add	esi, -5
	cmp	esi, -4
	jb	.Lmt_BB36_90
# %bb.66:                               # %for.inc.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	edi, 1
	je	.Lmt_BB36_81
# %bb.67:                               # %cond.true.1.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	esi, dword ptr [ecx + edx + 660]
	add	esi, -5
	cmp	esi, -4
	jb	.Lmt_BB36_90
# %bb.68:                               # %for.inc.1.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	edi, 2
	jbe	.Lmt_BB36_82
# %bb.69:                               # %cond.true.2.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	esi, dword ptr [ecx + edx + 664]
	add	esi, -5
	cmp	esi, -4
	jb	.Lmt_BB36_90
# %bb.70:                               # %for.inc.2.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	edi, 3
	je	.Lmt_BB36_83
# %bb.71:                               # %cond.true.3.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	esi, dword ptr [ecx + edx + 668]
	add	esi, -5
	cmp	esi, -4
	jb	.Lmt_BB36_90
# %bb.72:                               # %for.inc.3.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	edi, 4
	jbe	.Lmt_BB36_84
# %bb.73:                               # %cond.true.4.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	esi, dword ptr [ecx + edx + 672]
	add	esi, -5
	cmp	esi, -4
	jb	.Lmt_BB36_90
# %bb.74:                               # %for.inc.4.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	edi, 5
	je	.Lmt_BB36_85
# %bb.75:                               # %cond.true.5.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	esi, dword ptr [ecx + edx + 676]
	add	esi, -5
	cmp	esi, -4
	jb	.Lmt_BB36_90
# %bb.76:                               # %for.inc.5.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	edi, 6
	jbe	.Lmt_BB36_86
# %bb.77:                               # %cond.true.6.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	esi, dword ptr [ecx + edx + 680]
	add	esi, -5
	cmp	esi, -4
	jb	.Lmt_BB36_90
# %bb.78:                               # %for.inc.6.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	edi, 8
	jne	.Lmt_BB36_87
# %bb.79:                               # %cond.true.7.i
                                        #   in Loop: Header=BB36_47 Depth=1
	mov	esi, dword ptr [ecx + edx + 684]
	add	esi, -5
	cmp	esi, -4
	jae	.Lmt_BB36_88
	jmp	.Lmt_BB36_90
.Lmt_BB36_80:                              # %cond.false.i
                                        #   in Loop: Header=BB36_47 Depth=1
	test	esi, esi
	jne	.Lmt_BB36_90
.Lmt_BB36_81:                              # %cond.false.1.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 660], 0
	jne	.Lmt_BB36_90
.Lmt_BB36_82:                              # %cond.false.2.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 664], 0
	jne	.Lmt_BB36_90
.Lmt_BB36_83:                              # %cond.false.3.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 668], 0
	jne	.Lmt_BB36_90
.Lmt_BB36_84:                              # %cond.false.4.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 672], 0
	jne	.Lmt_BB36_90
.Lmt_BB36_85:                              # %cond.false.5.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 676], 0
	jne	.Lmt_BB36_90
.Lmt_BB36_86:                              # %cond.false.6.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 680], 0
	jne	.Lmt_BB36_90
.Lmt_BB36_87:                              # %cond.false.7.i
                                        #   in Loop: Header=BB36_47 Depth=1
	cmp	dword ptr [ecx + edx + 684], 0
	jne	.Lmt_BB36_90
.Lmt_BB36_88:                              # %for.inc68
                                        #   in Loop: Header=BB36_47 Depth=1
	add	edx, 84
	jne	.Lmt_BB36_47
	jmp	.Lmt_BB36_89
.Lmt_func_end36:
	.size	ab_config, .Lmt_func_end36-ab_config
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_producer
	.type	ab_producer,@function
ab_producer:                            # @ab_producer
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 28
	mov	edi, edx
	mov	esi, ecx
	sub	esp, 12
	push	edx
	call	ab_host_product
	add	esp, 16
	xor	ecx, ecx
	test	eax, eax
	je	.Lmt_BB37_21
# %bb.1:                                # %lor.lhs.false
	mov	ebx, eax
	shr	eax, 24
	sub	esp, 12
	push	eax
	call	ab_host_banned
	add	esp, 16
	test	eax, eax
	jne	.Lmt_BB37_2
# %bb.3:                                # %if.end
	mov	eax, ebx
	shr	eax, 16
	movzx	eax, al
	sub	esp, 4
	push	eax
	push	edi
	push	esi
	call	ab_host_required
	add	esp, 16
	lea	ecx, [eax - 6]
	cmp	ecx, -5
	jae	.Lmt_BB37_5
.Lmt_BB37_2:
	xor	ecx, ecx
.Lmt_BB37_21:                              # %cleanup37
	mov	eax, ecx
	add	esp, 28
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB37_5:                               # %if.end10
	mov	dword ptr [ebp - 28], eax       # 4-byte Spill
	mov	dword ptr [ebp - 20], esi       # 4-byte Spill
	call	mt_host_sentinel
	mov	dword ptr [ebp - 16], eax       # 4-byte Spill
	call	mt_host_head
	test	eax, eax
	mov	ecx, 0
	je	.Lmt_BB37_21
# %bb.6:                                # %land.lhs.true.preheader
	mov	esi, eax
	movzx	eax, bh
	mov	dword ptr [ebp - 24], eax       # 4-byte Spill
	xor	ecx, ecx
	xor	ebx, ebx
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB37_8
	.p2align	4, 0x90
.Lmt_BB37_7:                               # %for.inc
                                        #   in Loop: Header=BB37_8 Depth=1
	inc	ebx
	mov	esi, dword ptr [esi]
	test	esi, esi
	je	.Lmt_BB37_21
.Lmt_BB37_8:                               # %land.lhs.true
                                        # =>This Inner Loop Header: Depth=1
	cmp	esi, edx
	je	.Lmt_BB37_21
# %bb.9:                                # %land.lhs.true
                                        #   in Loop: Header=BB37_8 Depth=1
	cmp	ebx, 598
	ja	.Lmt_BB37_21
# %bb.10:                               # %for.body
                                        #   in Loop: Header=BB37_8 Depth=1
	cmp	dword ptr [esi + 140], 0
	jne	.Lmt_BB37_7
# %bb.11:                               # %land.lhs.true2.i
                                        #   in Loop: Header=BB37_8 Depth=1
	cmp	dword ptr [esi + 144], 0
	jle	.Lmt_BB37_7
# %bb.12:                               # %land.lhs.true4.i
                                        #   in Loop: Header=BB37_8 Depth=1
	cmp	dword ptr [esi + 304], 0
	je	.Lmt_BB37_7
# %bb.13:                               # %land.lhs.true7.i
                                        #   in Loop: Header=BB37_8 Depth=1
	mov	eax, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	dword ptr [esi + 20], eax
	jne	.Lmt_BB37_7
# %bb.14:                               # %land.lhs.true10.i
                                        #   in Loop: Header=BB37_8 Depth=1
	cmp	dword ptr [esi + 92], 0
	je	.Lmt_BB37_7
# %bb.15:                               # %ab_live.exit
                                        #   in Loop: Header=BB37_8 Depth=1
	cmp	dword ptr [esi + 12], 0
	je	.Lmt_BB37_7
# %bb.16:                               # %land.lhs.true18
                                        #   in Loop: Header=BB37_8 Depth=1
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
	cmp	dword ptr [esi + 16], eax
	jne	.Lmt_BB37_7
# %bb.17:                               # %land.lhs.true20
                                        #   in Loop: Header=BB37_8 Depth=1
	mov	eax, dword ptr [esi + 32]
	test	eax, eax
	je	.Lmt_BB37_7
# %bb.18:                               # %land.lhs.true23
                                        #   in Loop: Header=BB37_8 Depth=1
	mov	edx, dword ptr [ebp - 28]       # 4-byte Reload
	cmp	dword ptr [eax + 4], edx
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	jb	.Lmt_BB37_7
# %bb.19:                               # %land.lhs.true27
                                        #   in Loop: Header=BB37_8 Depth=1
	push	3
	push	esi
	push	edi
	push	dword ptr [ebp - 20]            # 4-byte Folded Reload
	call	ab_host_gate
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	xor	ecx, ecx
	add	esp, 16
	test	eax, eax
	je	.Lmt_BB37_7
# %bb.20:
	mov	ecx, esi
	jmp	.Lmt_BB37_21
.Lmt_func_end37:
	.size	ab_producer, .Lmt_func_end37-ab_producer
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_pending
	.type	ab_pending,@function
ab_pending:                             # @ab_pending
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 8
	mov	dword ptr [ebp - 20], edx       # 4-byte Spill
	mov	edi, dword ptr [ecx + 748]
	test	edi, edi
	je	.Lmt_BB38_9
# %bb.1:                                # %land.lhs.true.preheader
	lea	eax, [ecx + 748]
	mov	dword ptr [ebp - 16], eax       # 4-byte Spill
	xor	ebx, ebx
	mov	eax, 1
	.p2align	4, 0x90
.Lmt_BB38_3:                               # %land.lhs.true
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [ebp - 16], edi       # 4-byte Folded Reload
	je	.Lmt_BB38_9
# %bb.4:                                # %land.lhs.true
                                        #   in Loop: Header=BB38_3 Depth=1
	cmp	ebx, 63
	ja	.Lmt_BB38_9
# %bb.5:                                # %for.body6
                                        #   in Loop: Header=BB38_3 Depth=1
	mov	edx, dword ptr [ecx + 784]
	lea	esi, [edx - 1]
	cmp	esi, edi
	jae	.Lmt_BB38_21
# %bb.6:                                # %land.lhs.true1.i
                                        #   in Loop: Header=BB38_3 Depth=1
	mov	esi, edi
	sub	esi, edx
	cmp	esi, 2303
	ja	.Lmt_BB38_21
# %bb.7:                                # %land.lhs.true1.i
                                        #   in Loop: Header=BB38_3 Depth=1
	movzx	edx, si
	imul	edx, edx, 58255
	shr	edx, 19
	and	edx, -4
	lea	edx, [edx + 8*edx]
	sub	esi, edx
	test	si, si
	jne	.Lmt_BB38_21
# %bb.8:                                # %if.end
                                        #   in Loop: Header=BB38_3 Depth=1
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	dword ptr [edi + 12], edx
	je	.Lmt_BB38_21
# %bb.2:                                # %for.cond1
                                        #   in Loop: Header=BB38_3 Depth=1
	inc	ebx
	mov	edi, dword ptr [edi]
	test	edi, edi
	jne	.Lmt_BB38_3
.Lmt_BB38_9:                               # %for.inc16
	mov	esi, dword ptr [ecx + 792]
	test	esi, esi
	je	.Lmt_BB38_18
# %bb.10:                               # %land.lhs.true.1.preheader
	lea	eax, [ecx + 792]
	mov	dword ptr [ebp - 16], eax       # 4-byte Spill
	xor	ebx, ebx
	mov	eax, 1
	.p2align	4, 0x90
.Lmt_BB38_11:                              # %land.lhs.true.1
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [ebp - 16], esi       # 4-byte Folded Reload
	je	.Lmt_BB38_18
# %bb.12:                               # %land.lhs.true.1
                                        #   in Loop: Header=BB38_11 Depth=1
	cmp	ebx, 63
	ja	.Lmt_BB38_18
# %bb.13:                               # %for.body6.1
                                        #   in Loop: Header=BB38_11 Depth=1
	mov	edi, dword ptr [ecx + 784]
	lea	edx, [edi - 1]
	cmp	edx, esi
	jae	.Lmt_BB38_21
# %bb.14:                               # %land.lhs.true1.i.1
                                        #   in Loop: Header=BB38_11 Depth=1
	mov	edx, esi
	sub	edx, edi
	cmp	edx, 2303
	ja	.Lmt_BB38_21
# %bb.15:                               # %land.lhs.true1.i.1
                                        #   in Loop: Header=BB38_11 Depth=1
	movzx	edi, dx
	imul	edi, edi, 58255
	shr	edi, 19
	and	edi, -4
	lea	edi, [edi + 8*edi]
	sub	edx, edi
	test	dx, dx
	jne	.Lmt_BB38_21
# %bb.16:                               # %if.end.1
                                        #   in Loop: Header=BB38_11 Depth=1
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	dword ptr [esi + 12], edx
	je	.Lmt_BB38_21
# %bb.17:                               # %for.cond1.1
                                        #   in Loop: Header=BB38_11 Depth=1
	inc	ebx
	mov	esi, dword ptr [esi]
	test	esi, esi
	jne	.Lmt_BB38_11
.Lmt_BB38_18:                              # %for.inc16.1
	mov	ecx, dword ptr [ecx + 856]
	xor	eax, eax
	test	ecx, ecx
	je	.Lmt_BB38_21
# %bb.19:                               # %cond.end
	mov	ecx, dword ptr [ecx + 60]
	test	ecx, ecx
	je	.Lmt_BB38_21
# %bb.20:                               # %land.rhs26
	xor	eax, eax
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	cmp	dword ptr [ecx + 16], edx
	sete	al
.Lmt_BB38_21:                              # %return
	add	esp, 8
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end38:
	.size	ab_pending, .Lmt_func_end38-ab_pending
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_point
	.type	ab_point,@function
ab_point:                               # @ab_point
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	xor	ebx, ebx
	mov	eax, edx
	or	eax, ecx
	js	.Lmt_BB39_3
# %bb.1:                                # %land.lhs.true2
	mov	esi, edx
	shr	ecx, 8
	mov	edi, ecx
	call	mt_host_width
	cmp	edi, eax
	jge	.Lmt_BB39_3
# %bb.2:                                # %land.rhs
	shr	esi, 8
	call	mt_host_height
	xor	ebx, ebx
	cmp	esi, eax
	setl	bl
.Lmt_BB39_3:                               # %land.end
	mov	eax, ebx
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end39:
	.size	ab_point, .Lmt_func_end39-ab_point
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function ab_queue
	.type	ab_queue,@function
ab_queue:                               # @ab_queue
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 60
	mov	ebx, edx
	mov	esi, ecx
	mov	edi, dword ptr [ebp + 8]
	mov	dword ptr [esp + 4], edx
	mov	dword ptr [esp], edi
	call	ab_host_quote
	mov	ecx, eax
	lea	edx, [eax - 8388608]
	xor	eax, eax
	cmp	edx, -8388607
	jb	.Lmt_BB40_1
# %bb.2:                                # %lor.lhs.false2
	mov	edx, dword ptr [ebp + 16]
	or	edx, dword ptr [ebp + 12]
	js	.Lmt_BB40_1
# %bb.3:                                # %lor.lhs.false2
	mov	edx, dword ptr [ebp + 28]
	add	ecx, dword ptr [edx + 28]
	cmp	ecx, dword ptr [ebp + 24]
	jg	.Lmt_BB40_1
# %bb.4:                                # %land.lhs.true2.i
	mov	dword ptr [ebp - 16], esi       # 4-byte Spill
	mov	esi, dword ptr [ebp + 12]
	shr	esi, 8
	call	mt_host_width
	cmp	esi, eax
	jge	.Lmt_BB40_9
# %bb.5:                                # %ab_point.exit
	mov	esi, dword ptr [ebp + 16]
	shr	esi, 8
	call	mt_host_height
	cmp	esi, eax
	jge	.Lmt_BB40_9
# %bb.6:                                # %lor.lhs.false6
	mov	ecx, ebx
	mov	edx, edi
	call	ab_producer
	test	eax, eax
	je	.Lmt_BB40_9
# %bb.7:                                # %lor.lhs.false9
	mov	esi, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ecx, esi
	mov	edx, edi
	call	ab_pending
	test	eax, eax
	je	.Lmt_BB40_12
.Lmt_BB40_9:
	xor	eax, eax
.Lmt_BB40_1:                               # %cleanup64
	add	esp, 60
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB40_12:                              # %if.end
	cmp	dword ptr [esi + 856], 0
	mov	eax, 0
	jne	.Lmt_BB40_1
# %bb.13:                               # %lor.lhs.false13
	lea	ebx, [esi + 748]
	cmp	ebx, dword ptr [esi + 748]
	jne	.Lmt_BB40_1
# %bb.14:                               # %lor.lhs.false16
	lea	edx, [esi + 792]
	mov	ecx, dword ptr [esi + 792]
	cmp	edx, ecx
	jne	.Lmt_BB40_1
# %bb.15:                               # %if.end21
	mov	eax, dword ptr [ebp + 20]
	mov	dword ptr [ebp - 52], 0
	mov	dword ptr [ebp - 48], 0
	mov	dword ptr [ebp - 44], 0
	mov	dword ptr [ebp - 40], edi
	mov	edx, dword ptr [ebp + 12]
	mov	dword ptr [ebp - 36], edx
	mov	edx, dword ptr [ebp + 16]
	mov	dword ptr [ebp - 32], edx
	mov	dword ptr [ebp - 28], 0
	mov	dword ptr [ebp - 24], 0
	mov	dword ptr [ebp - 20], 0
	test	eax, eax
	je	.Lmt_BB40_26
# %bb.16:
	mov	edx, 198
.Lmt_BB40_17:                              # %if.end38
	mov	edi, dword ptr [esi + 784]
	mov	esi, dword ptr [esi + 788]
	lea	ebx, [edi - 1]
	xor	eax, eax
	cmp	ebx, esi
	jae	.Lmt_BB40_1
# %bb.18:                               # %land.lhs.true1.i
	mov	dword ptr [ebp - 56], edx       # 4-byte Spill
	mov	edx, esi
	sub	edx, edi
	cmp	edx, 2303
	ja	.Lmt_BB40_1
# %bb.19:                               # %ab_pool.exit
	imul	edx, edx, -29127
	ror	dx, 2
	movzx	edx, dx
	cmp	edx, 1820
	ja	.Lmt_BB40_1
# %bb.20:                               # %ab_pool.exit
	test	ecx, ecx
	je	.Lmt_BB40_1
# %bb.21:                               # %lor.lhs.false47
	mov	eax, dword ptr [ebp - 16]       # 4-byte Reload
	mov	edx, dword ptr [ebp - 56]       # 4-byte Reload
	lea	edx, [eax + 4*edx]
	cmp	edx, ecx
	je	.Lmt_BB40_25
# %bb.22:                               # %land.lhs.true49
	cmp	ebx, ecx
	jae	.Lmt_BB40_9
# %bb.23:                               # %land.lhs.true1.i103
	mov	eax, ecx
	sub	eax, edi
	cmp	eax, 2303
	ja	.Lmt_BB40_9
# %bb.24:                               # %land.lhs.true1.i103
	movzx	edi, ax
	imul	edi, edi, 58255
	shr	edi, 19
	and	edi, -4
	lea	edi, [edi + 8*edi]
	sub	eax, edi
	test	ax, ax
	mov	eax, 0
	jne	.Lmt_BB40_1
.Lmt_BB40_25:                              # %if.end53
	mov	eax, dword ptr [esi]
	mov	edi, dword ptr [ebp - 16]       # 4-byte Reload
	mov	dword ptr [edi + 788], eax
	mov	eax, dword ptr [ebp - 52]
	mov	dword ptr [esi], eax
	mov	eax, dword ptr [ebp - 48]
	mov	dword ptr [esi + 4], eax
	mov	eax, dword ptr [ebp - 44]
	mov	dword ptr [esi + 8], eax
	mov	eax, dword ptr [ebp - 40]
	mov	dword ptr [esi + 12], eax
	mov	eax, dword ptr [ebp - 36]
	mov	dword ptr [esi + 16], eax
	mov	eax, dword ptr [ebp - 32]
	mov	dword ptr [esi + 20], eax
	mov	eax, dword ptr [ebp - 28]
	mov	dword ptr [esi + 24], eax
	mov	eax, dword ptr [ebp - 24]
	mov	dword ptr [esi + 28], eax
	mov	eax, dword ptr [ebp - 20]
	mov	dword ptr [esi + 32], eax
	mov	dword ptr [esi], ecx
	mov	dword ptr [esi + 4], edx
	mov	dword ptr [ecx + 4], esi
	mov	dword ptr [edx], esi
	mov	eax, 1
	jmp	.Lmt_BB40_1
.Lmt_BB40_26:                              # %land.lhs.true
	lea	eax, [ebp - 52]
	mov	dword ptr [esp], eax
	call	ab_host_fit
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	je	.Lmt_BB40_1
# %bb.27:                               # %lor.lhs.false32
	mov	ecx, dword ptr [ebp - 36]
	mov	edx, dword ptr [ebp - 32]
	call	ab_point
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	je	.Lmt_BB40_1
# %bb.28:                               # %lor.lhs.false32.if.end38_crit_edge
	mov	ecx, dword ptr [ebx]
	mov	edx, 187
	mov	esi, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB40_17
.Lmt_func_end40:
	.size	ab_queue, .Lmt_func_end40-ab_queue
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function condition_valid
	.type	condition_valid,@function
condition_valid:                        # @condition_valid
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	mov	edx, dword ptr [ecx]
	mov	eax, edx
	and	eax, -2
	cmp	eax, 108
	jne	.Lmt_BB41_11
# %bb.1:                                # %if.then
	xor	eax, eax
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB41_69
# %bb.2:                                # %lor.lhs.false.i
	mov	edx, dword ptr [ecx + 4]
	add	edx, -7
	cmp	edx, -6
	jb	.Lmt_BB41_69
# %bb.3:                                # %lor.lhs.false5.i
	cmp	dword ptr [ecx + 8], 2
	ja	.Lmt_BB41_69
# %bb.4:                                # %lor.lhs.false11.i
	cmp	dword ptr [ecx + 12], 0
	js	.Lmt_BB41_69
# %bb.5:                                # %for.body.i.preheader.i
	cmp	dword ptr [ecx + 16], 0
	jne	.Lmt_BB41_69
# %bb.6:                                # %for.cond.i.preheader.i
	cmp	dword ptr [ecx + 20], 0
	jne	.Lmt_BB41_69
# %bb.7:                                # %for.cond.i.1.i
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB41_69
# %bb.8:                                # %for.cond.i.2.i
	cmp	dword ptr [ecx + 28], 0
	jne	.Lmt_BB41_69
# %bb.9:                                # %lor.lhs.false15.i
	call	mh_load
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	js	.Lmt_BB41_69
# %bb.10:                               # %if.end.i
	mov	byte ptr [mh_uses_bindings], 1
	mov	eax, 1
	jmp	.Lmt_BB41_69
.Lmt_BB41_11:                              # %if.end
	cmp	edx, 101
	jl	.Lmt_BB41_19
# %bb.12:                               # %if.then5
	xor	eax, eax
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB41_69
# %bb.13:                               # %if.end.i75
	cmp	edx, 103
	jg	.Lmt_BB41_26
# %bb.14:                               # %if.end.i75
	cmp	edx, 101
	je	.Lmt_BB41_23
# %bb.15:                               # %if.end.i75
	cmp	edx, 102
	je	.Lmt_BB41_37
# %bb.16:                               # %if.end.i75
	cmp	edx, 103
	jne	.Lmt_BB41_69
# %bb.17:                               # %if.then6.i
	cmp	dword ptr [ecx + 4], 255
	ja	.Lmt_BB41_69
# %bb.18:                               # %land.lhs.true11.i
	cmp	dword ptr [ecx + 8], 1
	jbe	.Lmt_BB41_44
	jmp	.Lmt_BB41_69
.Lmt_BB41_19:                              # %if.end7
	cmp	edx, 7
	je	.Lmt_BB41_30
# %bb.20:                               # %if.end7
	cmp	edx, 2
	je	.Lmt_BB41_24
# %bb.21:                               # %if.end7
	cmp	edx, 1
	jne	.Lmt_BB41_35
# %bb.22:                               # %for.body.i.preheader
	xor	eax, eax
.Lmt_BB41_23:                              # %for.body.i.preheader.i78
	cmp	dword ptr [ecx + 4], 0
	jne	.Lmt_BB41_69
	jmp	.Lmt_BB41_25
.Lmt_BB41_24:                              # %if.then20
	xor	eax, eax
	cmp	dword ptr [ecx + 4], 0
	js	.Lmt_BB41_69
.Lmt_BB41_25:                              # %for.cond.i.preheader.i79
	cmp	dword ptr [ecx + 8], 0
	jne	.Lmt_BB41_69
	jmp	.Lmt_BB41_44
.Lmt_BB41_26:                              # %if.end.i75
	cmp	edx, 104
	je	.Lmt_BB41_37
# %bb.27:                               # %if.end.i75
	cmp	edx, 105
	je	.Lmt_BB41_45
# %bb.28:                               # %if.end.i75
	cmp	edx, 107
	jne	.Lmt_BB41_69
# %bb.29:                               # %if.then74.i
	cmp	dword ptr [ecx + 4], 2
	jbe	.Lmt_BB41_43
	jmp	.Lmt_BB41_69
.Lmt_BB41_30:                              # %if.then10
	mov	esi, ecx
	mov	edi, dword ptr [ecx + 4]
	call	targets_ensure
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	je	.Lmt_BB41_69
# %bb.31:                               # %for.cond.preheader.i.i
	mov	edx, dword ptr [mt_group_count]
	test	edx, edx
	je	.Lmt_BB41_69
# %bb.32:                               # %for.body.i.i.preheader
	mov	ebx, offset mt_groups
	mov	ecx, esi
	.p2align	4, 0x90
.Lmt_BB41_33:                              # %for.body.i.i
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [ebx], edi
	je	.Lmt_BB41_52
# %bb.34:                               # %for.cond.i.i
                                        #   in Loop: Header=BB41_33 Depth=1
	add	ebx, 16
	dec	edx
	jne	.Lmt_BB41_33
	jmp	.Lmt_BB41_69
.Lmt_BB41_35:                              # %if.end24
	lea	eax, [edx - 3]
	cmp	eax, 2
	ja	.Lmt_BB41_41
# %bb.36:                               # %if.then29
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	jmp	count_valid                     # TAILCALL
.Lmt_BB41_37:                              # %if.then23.i
	mov	esi, dword ptr [ecx + 4]
	test	esi, esi
	js	.Lmt_BB41_69
# %bb.38:                               # %land.lhs.true26.i
	cmp	edx, 102
	mov	edx, 256
	je	.Lmt_BB41_40
# %bb.39:                               # %land.lhs.true26.i
	mov	edx, 64
.Lmt_BB41_40:                              # %land.lhs.true26.i
	cmp	esi, edx
	jb	.Lmt_BB41_46
	jmp	.Lmt_BB41_69
.Lmt_BB41_41:                              # %if.end31
	xor	eax, eax
	cmp	edx, 6
	jne	.Lmt_BB41_69
# %bb.42:                               # %if.then34
	mov	edx, dword ptr [ecx + 4]
	lea	esi, [edx - 1]
	cmp	esi, 6
	jae	.Lmt_BB41_67
.Lmt_BB41_43:                              # %land.lhs.true43
	cmp	dword ptr [ecx + 8], 0
	js	.Lmt_BB41_69
.Lmt_BB41_44:                              # %for.body.i113.preheader
	cmp	dword ptr [ecx + 12], 0
	jne	.Lmt_BB41_69
	jmp	.Lmt_BB41_48
.Lmt_BB41_45:                              # %if.then48.i
	mov	edx, dword ptr [ecx + 4]
	lea	esi, [edx - 1]
	cmp	esi, 6
	jae	.Lmt_BB41_66
.Lmt_BB41_46:                              # %land.lhs.true57.i
	cmp	dword ptr [ecx + 8], 2
	ja	.Lmt_BB41_69
# %bb.47:                               # %land.lhs.true63.i
	cmp	dword ptr [ecx + 12], 0
	js	.Lmt_BB41_69
.Lmt_BB41_48:                              # %for.cond.i119.preheader
	cmp	dword ptr [ecx + 16], 0
	jne	.Lmt_BB41_69
# %bb.49:                               # %for.cond.i119.1
	cmp	dword ptr [ecx + 20], 0
	jne	.Lmt_BB41_69
# %bb.50:                               # %for.cond.i119.2
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB41_69
# %bb.51:                               # %for.cond.i119.3
	xor	eax, eax
	cmp	dword ptr [ecx + 28], 0
	sete	al
	jmp	.Lmt_BB41_69
.Lmt_BB41_52:                              # %lor.lhs.false.i92
	mov	edx, dword ptr [ecx + 8]
	add	edx, -6
	cmp	edx, -3
	jb	.Lmt_BB41_69
# %bb.53:                               # %lor.lhs.false5.i94
	cmp	dword ptr [ecx + 12], 599
	ja	.Lmt_BB41_69
# %bb.54:                               # %if.end.i96
	mov	ebx, dword ptr [ecx + 16]
	mov	edi, dword ptr [ecx + 20]
	mov	edx, ebx
	or	edx, edi
	jne	.Lmt_BB41_57
# %bb.55:                               # %land.lhs.true15.i
	xor	edi, edi
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB41_57
# %bb.56:                               # %land.lhs.true18.i
	cmp	dword ptr [ecx + 28], 0
	je	.Lmt_BB41_71
.Lmt_BB41_57:                              # %if.end22.i
	mov	ecx, edi
	or	ecx, ebx
	js	.Lmt_BB41_69
# %bb.58:                               # %land.lhs.true2.i.i
	call	mt_host_width
	cmp	eax, ebx
	jle	.Lmt_BB41_68
# %bb.59:                               # %land.lhs.true4.i.i
	call	mt_host_height
	cmp	edi, 8388607
	jg	.Lmt_BB41_68
# %bb.60:                               # %land.lhs.true4.i.i
	mov	ecx, eax
	cmp	ebx, 8388607
	mov	eax, 0
	jg	.Lmt_BB41_69
# %bb.61:                               # %land.lhs.true4.i.i
	cmp	ecx, edi
	jle	.Lmt_BB41_69
# %bb.62:                               # %land.lhs.true27.i
	mov	ecx, esi
	mov	edi, dword ptr [esi + 24]
	cmp	edi, dword ptr [esi + 16]
	jle	.Lmt_BB41_69
# %bb.63:                               # %land.lhs.true31.i99
	mov	edx, dword ptr [ecx + 28]
	cmp	edx, dword ptr [ecx + 20]
	jle	.Lmt_BB41_69
# %bb.64:                               # %land.lhs.true35.i
	call	mt_host_width
	mov	ecx, eax
	xor	eax, eax
	cmp	edi, ecx
	jg	.Lmt_BB41_69
# %bb.65:                               # %land.rhs.i
	mov	esi, dword ptr [esi + 28]
	call	mt_host_height
	mov	ecx, eax
	xor	eax, eax
	cmp	esi, ecx
	setle	al
	jmp	.Lmt_BB41_69
.Lmt_BB41_66:                              # %if.then48.i
	cmp	edx, -2
	je	.Lmt_BB41_46
	jmp	.Lmt_BB41_69
.Lmt_BB41_67:                              # %if.then34
	cmp	edx, -2
	je	.Lmt_BB41_43
	jmp	.Lmt_BB41_69
.Lmt_BB41_68:
	xor	eax, eax
.Lmt_BB41_69:                              # %return
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB41_71:
	mov	eax, 1
	jmp	.Lmt_BB41_69
.Lmt_func_end41:
	.size	condition_valid, .Lmt_func_end41-condition_valid
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function action_valid
	.type	action_valid,@function
action_valid:                           # @action_valid
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	mov	edi, dword ptr [ecx]
	lea	eax, [edi - 109]
	cmp	eax, 2
	jae	.Lmt_BB42_11
# %bb.1:                                # %if.then5
	xor	eax, eax
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB42_112
# %bb.2:                                # %lor.lhs.false.i176
	mov	edx, dword ptr [ecx + 4]
	add	edx, -7
	cmp	edx, -6
	jb	.Lmt_BB42_112
# %bb.3:                                # %lor.lhs.false5.i179
	cmp	dword ptr [ecx + 8], 2
	ja	.Lmt_BB42_112
# %bb.4:                                # %lor.lhs.false11.i181
	cmp	dword ptr [ecx + 12], 0
	js	.Lmt_BB42_112
# %bb.5:                                # %for.body.i.preheader.i183
	cmp	dword ptr [ecx + 16], 0
	jne	.Lmt_BB42_112
# %bb.6:                                # %for.cond.i.preheader.i184
	cmp	dword ptr [ecx + 20], 0
	jne	.Lmt_BB42_112
# %bb.7:                                # %for.cond.i.1.i187
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB42_112
# %bb.8:                                # %for.cond.i.2.i
	cmp	dword ptr [ecx + 28], 0
	jne	.Lmt_BB42_112
# %bb.9:                                # %lor.lhs.false15.i
	call	mh_load
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	js	.Lmt_BB42_112
# %bb.10:                               # %if.end.i190
	mov	byte ptr [mh_uses_bindings], 1
	mov	eax, 1
	jmp	.Lmt_BB42_112
.Lmt_BB42_11:                              # %entry
	cmp	edi, 111
	jne	.Lmt_BB42_21
# %bb.12:                               # %if.then
	xor	eax, eax
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB42_112
# %bb.13:                               # %lor.lhs.false.i
	mov	edx, dword ptr [ecx + 4]
	add	edx, -7
	cmp	edx, -6
	jb	.Lmt_BB42_112
# %bb.14:                               # %lor.lhs.false5.i
	mov	edx, dword ptr [ecx + 12]
	add	edx, -33
	cmp	edx, -32
	jb	.Lmt_BB42_112
# %bb.15:                               # %lor.lhs.false11.i
	cmp	dword ptr [ecx + 16], 16
	ja	.Lmt_BB42_112
# %bb.16:                               # %for.body.i.preheader.i
	cmp	dword ptr [ecx + 20], 0
	jne	.Lmt_BB42_112
# %bb.17:                               # %for.cond.i.preheader.i
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB42_112
# %bb.18:                               # %for.cond.i.1.i
	cmp	dword ptr [ecx + 28], 0
	jne	.Lmt_BB42_112
# %bb.19:                               # %lor.lhs.false18.i
	mov	ecx, dword ptr [ecx + 8]
	call	engine_area
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	je	.Lmt_BB42_112
# %bb.20:                               # %if.end.i
	mov	byte ptr [mt_engine_uses_areas], 1
	mov	byte ptr [mt_guard_present], 1
	mov	eax, 1
	jmp	.Lmt_BB42_112
.Lmt_BB42_21:                              # %if.end7
	lea	eax, [edi - 106]
	cmp	eax, 2
	ja	.Lmt_BB42_32
# %bb.22:                               # %if.then12
	xor	eax, eax
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB42_112
# %bb.23:                               # %if.end.i193
	lea	edx, [edi - 107]
	cmp	edx, 2
	jae	.Lmt_BB42_54
# %bb.24:                               # %if.then24.i
	mov	edx, dword ptr [ecx + 4]
	cmp	edx, 7
	jae	.Lmt_BB42_86
.Lmt_BB42_25:                              # %lor.lhs.false28.i
	mov	edx, dword ptr [ecx + 8]
	add	edx, -79
	cmp	edx, -80
	jb	.Lmt_BB42_112
# %bb.26:                               # %lor.lhs.false34.i
	mov	esi, ecx
	mov	ecx, dword ptr [ecx + 12]
	call	engine_area
	test	eax, eax
	je	.Lmt_BB42_111
# %bb.27:                               # %lor.lhs.false38.i
	mov	ecx, dword ptr [esi + 16]
	call	engine_area
	test	eax, eax
	je	.Lmt_BB42_111
# %bb.28:                               # %for.body.i68.preheader.i
	cmp	dword ptr [esi + 20], 0
	mov	eax, 0
	jne	.Lmt_BB42_112
# %bb.29:                               # %for.cond.i74.preheader.i
	cmp	dword ptr [esi + 24], 0
	jne	.Lmt_BB42_112
# %bb.30:                               # %for.cond.i74.1.i
	cmp	dword ptr [esi + 28], 0
	jne	.Lmt_BB42_112
# %bb.31:                               # %if.end46.i
	mov	byte ptr [mt_engine_uses_areas], 1
	mov	eax, 1
	jmp	.Lmt_BB42_112
.Lmt_BB42_32:                              # %if.end14
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	cmp	edi, 101
	jl	.Lmt_BB42_40
# %bb.33:                               # %if.then17
	xor	eax, eax
	cmp	dword ptr [mt_version], 2
	jne	.Lmt_BB42_112
# %bb.34:                               # %if.end.i206
	cmp	edi, 102
	jle	.Lmt_BB42_70
# %bb.35:                               # %if.end.i206
	cmp	edi, 103
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	je	.Lmt_BB42_94
# %bb.36:                               # %if.end.i206
	cmp	edi, 104
	je	.Lmt_BB42_96
# %bb.37:                               # %if.end.i206
	cmp	edi, 105
	jne	.Lmt_BB42_112
# %bb.38:                               # %if.then75.i
	cmp	dword ptr [ecx + 4], 0
	js	.Lmt_BB42_112
# %bb.39:                               # %for.body.i155.preheader.i
	cmp	dword ptr [ecx + 8], 0
	jne	.Lmt_BB42_112
	jmp	.Lmt_BB42_100
.Lmt_BB42_40:                              # %if.end19
	mov	esi, edx
	mov	eax, dword ptr [ebp + 12]
	mov	dword ptr [ebp - 20], eax       # 4-byte Spill
	mov	edi, dword ptr [ebp + 8]
	call	mt_host_human
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ecx, dword ptr [edx]
	lea	ebx, [ecx - 3]
	cmp	ebx, 2
	jb	.Lmt_BB42_62
# %bb.41:                               # %if.end19
	cmp	ecx, 2
	je	.Lmt_BB42_75
# %bb.42:                               # %if.end19
	cmp	ecx, 1
	jne	.Lmt_BB42_82
# %bb.43:                               # %if.then23
	mov	edi, eax
	mov	ecx, dword ptr [edx + 4]
	xor	eax, eax
	lea	esi, [ecx - 1]
	cmp	esi, 6
	jae	.Lmt_BB42_110
.Lmt_BB42_44:                              # %lor.lhs.false29
	mov	ecx, dword ptr [edx + 8]
	cmp	ecx, 42
	setb	bl
	cmp	ecx, 25
	setne	bh
	test	bl, bh
	jne	.Lmt_BB42_47
# %bb.45:                               # %switch.early.test
	add	ecx, -74
	cmp	ecx, 4
	ja	.Lmt_BB42_112
# %bb.46:                               # %switch.early.test
	cmp	ecx, 1
	je	.Lmt_BB42_112
.Lmt_BB42_47:                              # %lor.lhs.false33
	mov	ecx, dword ptr [edx + 12]
	add	ecx, -33
	cmp	ecx, -32
	jb	.Lmt_BB42_112
# %bb.48:                               # %lor.lhs.false39
	mov	ecx, dword ptr [edx + 16]
	mov	edx, dword ptr [edx + 20]
	call	point
	test	eax, eax
	je	.Lmt_BB42_111
# %bb.49:                               # %for.body.i.preheader
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [ecx + 24], 0
	mov	eax, 0
	jne	.Lmt_BB42_112
# %bb.50:                               # %for.cond.i.preheader
	cmp	dword ptr [ecx + 28], 0
	jne	.Lmt_BB42_112
# %bb.51:                               # %if.end48
	mov	eax, 1
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [ecx + 8], 18
	jne	.Lmt_BB42_112
# %bb.52:                               # %lor.lhs.false51
	mov	ecx, dword ptr [ecx + 4]
	cmp	ecx, -2
	je	.Lmt_BB42_112
# %bb.53:                               # %lor.rhs
	xor	eax, eax
	cmp	ecx, edi
	jmp	.Lmt_BB42_106
.Lmt_BB42_54:                              # %if.end.i193
	cmp	edi, 106
	jne	.Lmt_BB42_112
# %bb.55:                               # %if.then2.i
	mov	edx, dword ptr [ecx + 4]
	lea	esi, [edx - 1]
	cmp	esi, 6
	jae	.Lmt_BB42_108
.Lmt_BB42_56:                              # %land.lhs.true9.i
	cmp	dword ptr [ecx + 8], 2
	ja	.Lmt_BB42_112
# %bb.57:                               # %land.lhs.true15.i
	cmp	dword ptr [ecx + 12], 0
	js	.Lmt_BB42_112
# %bb.58:                               # %for.body.i.preheader.i195
	cmp	dword ptr [ecx + 16], 0
	jne	.Lmt_BB42_112
# %bb.59:                               # %for.cond.i.preheader.i196
	cmp	dword ptr [ecx + 20], 0
	jne	.Lmt_BB42_112
# %bb.60:                               # %for.cond.i.1.i199
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB42_112
# %bb.61:                               # %for.cond.i.2.i202
	mov	edx, ecx
	xor	eax, eax
	jmp	.Lmt_BB42_105
.Lmt_BB42_62:                              # %if.then88
	inc	esi
	xor	eax, eax
	cmp	esi, edi
	jne	.Lmt_BB42_112
# %bb.63:                               # %if.then88
	and	dword ptr [ebp - 20], 2         # 4-byte Folded Spill
	jne	.Lmt_BB42_112
# %bb.64:                               # %for.body.i235.preheader
	cmp	dword ptr [edx + 4], 0
	jne	.Lmt_BB42_112
# %bb.65:                               # %for.cond.i241.preheader
	cmp	dword ptr [edx + 8], 0
	jne	.Lmt_BB42_112
# %bb.66:                               # %for.cond.i241.1
	cmp	dword ptr [edx + 12], 0
	jne	.Lmt_BB42_112
# %bb.67:                               # %for.cond.i241.2
	cmp	dword ptr [edx + 16], 0
	jne	.Lmt_BB42_112
# %bb.68:                               # %for.cond.i241.3
	cmp	dword ptr [edx + 20], 0
	jne	.Lmt_BB42_112
# %bb.69:                               # %for.cond.i241.4
	cmp	dword ptr [edx + 24], 0
	jne	.Lmt_BB42_112
	jmp	.Lmt_BB42_104
.Lmt_BB42_70:                              # %if.end.i206
	cmp	edi, 101
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	je	.Lmt_BB42_98
# %bb.71:                               # %if.end.i206
	cmp	edi, 102
	jne	.Lmt_BB42_112
# %bb.72:                               # %if.then16.i
	cmp	dword ptr [ecx + 4], 255
	ja	.Lmt_BB42_112
# %bb.73:                               # %land.lhs.true22.i
	cmp	dword ptr [ecx + 8], 2
	ja	.Lmt_BB42_112
# %bb.74:                               # %land.lhs.true28.i
	cmp	dword ptr [ecx + 12], 0
	jns	.Lmt_BB42_101
	jmp	.Lmt_BB42_112
.Lmt_BB42_75:                              # %if.then59
	mov	edx, dword ptr [edx + 4]
	cmp	edx, -1
	je	.Lmt_BB42_78
# %bb.76:                               # %land.lhs.true62
	mov	ecx, eax
	lea	esi, [edx - 7]
	xor	eax, eax
	cmp	esi, -6
	jb	.Lmt_BB42_112
# %bb.77:                               # %land.lhs.true62
	cmp	edx, ecx
	je	.Lmt_BB42_112
.Lmt_BB42_78:                              # %if.end72
	xor	eax, eax
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [ecx + 8], 65535
	ja	.Lmt_BB42_112
# %bb.79:                               # %for.cond
	cmp	dword ptr [ecx + 12], 65535
	ja	.Lmt_BB42_112
# %bb.80:                               # %for.cond.1
	cmp	dword ptr [ecx + 16], 65535
	ja	.Lmt_BB42_112
# %bb.81:                               # %for.cond.2
	cmp	dword ptr [ecx + 20], 65535
	jbe	.Lmt_BB42_103
	jmp	.Lmt_BB42_112
.Lmt_BB42_82:                              # %if.end94
	lea	eax, [ecx - 5]
	cmp	eax, 3
	ja	.Lmt_BB42_87
# %bb.83:                               # %if.then100
	inc	esi
	xor	eax, eax
	cmp	esi, edi
	jne	.Lmt_BB42_112
# %bb.84:                               # %if.then100
	and	dword ptr [ebp - 20], 2         # 4-byte Folded Spill
	jne	.Lmt_BB42_112
# %bb.85:                               # %land.rhs106
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	jmp	count_valid                     # TAILCALL
.Lmt_BB42_111:
	xor	eax, eax
	jmp	.Lmt_BB42_112
.Lmt_BB42_86:                              # %if.then24.i
	cmp	edx, -2
	je	.Lmt_BB42_25
	jmp	.Lmt_BB42_112
.Lmt_BB42_87:                              # %if.end111
	xor	eax, eax
	cmp	ecx, 9
	jne	.Lmt_BB42_112
# %bb.88:                               # %for.body.i246.preheader
	cmp	dword ptr [edx + 4], 0
	jne	.Lmt_BB42_112
# %bb.89:                               # %for.cond.i252.preheader
	cmp	dword ptr [edx + 8], 0
	jne	.Lmt_BB42_112
# %bb.90:                               # %for.cond.i252.1
	cmp	dword ptr [edx + 12], 0
	jne	.Lmt_BB42_112
# %bb.91:                               # %for.cond.i252.2
	cmp	dword ptr [edx + 16], 0
	jne	.Lmt_BB42_112
# %bb.92:                               # %for.cond.i252.3
	cmp	dword ptr [edx + 20], 0
	jne	.Lmt_BB42_112
# %bb.93:                               # %for.cond.i252.4
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	jmp	.Lmt_BB42_103
.Lmt_BB42_94:                              # %if.then39.i
	cmp	dword ptr [ecx + 4], 63
	ja	.Lmt_BB42_112
# %bb.95:                               # %land.lhs.true45.i
	cmp	dword ptr [ecx + 8], 0
	jns	.Lmt_BB42_100
	jmp	.Lmt_BB42_112
.Lmt_BB42_96:                              # %if.then56.i
	cmp	dword ptr [ecx + 4], 63
	ja	.Lmt_BB42_112
# %bb.97:                               # %land.lhs.true62.i
	cmp	dword ptr [ecx + 8], 1
	jbe	.Lmt_BB42_100
	jmp	.Lmt_BB42_112
.Lmt_BB42_98:                              # %if.then2.i208
	cmp	dword ptr [ecx + 4], 255
	ja	.Lmt_BB42_112
# %bb.99:                               # %land.lhs.true7.i
	cmp	dword ptr [ecx + 8], 2
	ja	.Lmt_BB42_112
.Lmt_BB42_100:                             # %for.body.i144.preheader.i
	cmp	dword ptr [ecx + 12], 0
	jne	.Lmt_BB42_112
.Lmt_BB42_101:                             # %for.cond.i150.preheader.i
	cmp	dword ptr [ecx + 16], 0
	jne	.Lmt_BB42_112
# %bb.102:                              # %for.cond.i150.1.i
	cmp	dword ptr [ecx + 20], 0
	jne	.Lmt_BB42_112
.Lmt_BB42_103:                             # %for.cond.i252.4
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB42_112
.Lmt_BB42_104:                             # %for.cond.i252.5
	xor	eax, eax
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
.Lmt_BB42_105:                             # %return
	cmp	dword ptr [ecx + 28], 0
.Lmt_BB42_106:                             # %return
	sete	al
	jmp	.Lmt_BB42_112
.Lmt_BB42_108:                             # %if.then2.i
	cmp	edx, -2
	je	.Lmt_BB42_56
	jmp	.Lmt_BB42_112
.Lmt_BB42_110:                             # %if.then23
	cmp	ecx, -2
	je	.Lmt_BB42_44
.Lmt_BB42_112:                             # %return
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end42:
	.size	action_valid, .Lmt_func_end42-action_valid
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function count_valid
	.type	count_valid,@function
count_valid:                            # @count_valid
# %bb.0:                                # %entry
	mov	edx, dword ptr [ecx + 4]
	cmp	edx, 7
	jae	.Lmt_BB43_15
.Lmt_BB43_1:                               # %lor.lhs.false
	mov	edx, dword ptr [ecx + 8]
	add	edx, -79
	xor	eax, eax
	cmp	edx, -80
	jb	.Lmt_BB43_17
# %bb.2:                                # %lor.lhs.false5
	cmp	dword ptr [ecx + 12], 599
	jbe	.Lmt_BB43_3
.Lmt_BB43_17:                              # %return
	ret
.Lmt_BB43_3:                               # %if.end
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	mov	ebx, dword ptr [ecx + 16]
	mov	edi, dword ptr [ecx + 20]
	mov	edx, ebx
	or	edx, edi
	jne	.Lmt_BB43_6
# %bb.4:                                # %land.lhs.true15
	xor	edi, edi
	cmp	dword ptr [ecx + 24], 0
	jne	.Lmt_BB43_6
# %bb.5:                                # %land.lhs.true18
	cmp	dword ptr [ecx + 28], 0
	je	.Lmt_BB43_21
.Lmt_BB43_6:                               # %if.end22
	mov	edx, edi
	or	edx, ebx
	js	.Lmt_BB43_19
# %bb.7:                                # %land.lhs.true2.i
	mov	esi, ecx
	call	mt_host_width
	cmp	eax, ebx
	jle	.Lmt_BB43_18
# %bb.8:                                # %land.lhs.true4.i
	call	mt_host_height
	cmp	edi, 8388607
	jg	.Lmt_BB43_18
# %bb.9:                                # %land.lhs.true4.i
	mov	ecx, eax
	cmp	ebx, 8388607
	mov	eax, 0
	jg	.Lmt_BB43_19
# %bb.10:                               # %land.lhs.true4.i
	cmp	ecx, edi
	jle	.Lmt_BB43_19
# %bb.11:                               # %land.lhs.true27
	mov	edi, dword ptr [esi + 24]
	cmp	edi, dword ptr [esi + 16]
	jle	.Lmt_BB43_19
# %bb.12:                               # %land.lhs.true31
	mov	ecx, esi
	mov	edx, dword ptr [esi + 28]
	cmp	edx, dword ptr [esi + 20]
	jle	.Lmt_BB43_19
# %bb.13:                               # %land.lhs.true35
	call	mt_host_width
	cmp	edi, eax
	jg	.Lmt_BB43_18
# %bb.22:                               # %land.lhs.true39
	mov	edi, dword ptr [esi + 28]
	call	mt_host_height
	cmp	edi, eax
	jle	.Lmt_BB43_24
.Lmt_BB43_18:
	xor	eax, eax
.Lmt_BB43_19:
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB43_15:                              # %entry
	cmp	edx, -2
	je	.Lmt_BB43_1
# %bb.16:                               # %owner.exit
	not	edx
	xor	eax, eax
	test	edx, -3
	je	.Lmt_BB43_1
	jmp	.Lmt_BB43_17
.Lmt_BB43_21:
	mov	eax, 1
	jmp	.Lmt_BB43_19
.Lmt_BB43_24:                              # %land.lhs.true43
	cmp	dword ptr [esi + 24], 8388607
	mov	eax, 0
	jg	.Lmt_BB43_19
# %bb.25:                               # %land.rhs
	xor	eax, eax
	cmp	dword ptr [esi + 28], 8388608
	setl	al
	jmp	.Lmt_BB43_19
.Lmt_func_end43:
	.size	count_valid, .Lmt_func_end43-count_valid
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function point
	.type	point,@function
point:                                  # @point
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 12
	xor	ebx, ebx
	mov	eax, edx
	or	eax, ecx
	js	.Lmt_BB44_5
# %bb.1:                                # %land.lhs.true2
	mov	esi, edx
	mov	edi, ecx
	call	mt_host_width
	cmp	eax, edi
	jle	.Lmt_BB44_5
# %bb.2:                                # %land.lhs.true4
	call	mt_host_height
	cmp	edi, 8388607
	jg	.Lmt_BB44_5
# %bb.3:                                # %land.lhs.true4
	cmp	eax, esi
	jle	.Lmt_BB44_5
# %bb.4:                                # %land.rhs
	xor	ebx, ebx
	cmp	esi, 8388608
	setl	bl
.Lmt_BB44_5:                               # %land.end
	mov	eax, ebx
	add	esp, 12
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end44:
	.size	point, .Lmt_func_end44-point
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function engine_area
	.type	engine_area,@function
engine_area:                            # @engine_area
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 60
	mov	esi, ecx
	cmp	byte ptr [mt_area_ready], 1
	jne	.Lmt_BB45_2
# %bb.1:                                # %if.then.i
	movzx	edi, byte ptr [mt_area_valid]
.Lmt_BB45_40:                              # %engine_areas.exit
	xor	eax, eax
	test	edi, edi
	je	.Lmt_BB45_46
# %bb.41:                               # %for.cond.preheader
	mov	ecx, dword ptr [mt_area_count]
	test	ecx, ecx
	je	.Lmt_BB45_46
# %bb.42:                               # %for.body.preheader
	mov	edx, offset mt_areas
	.p2align	4, 0x90
.Lmt_BB45_44:                              # %for.body
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [edx], esi
	je	.Lmt_BB45_45
# %bb.43:                               # %for.cond
                                        #   in Loop: Header=BB45_44 Depth=1
	add	edx, 20
	dec	ecx
	jne	.Lmt_BB45_44
	jmp	.Lmt_BB45_46
.Lmt_BB45_2:                               # %if.end.i
	mov	byte ptr [mt_area_ready], 1
	mov	dword ptr [ebp - 44], 0
	lea	eax, [ebp - 44]
	mov	dword ptr [esp], eax
	call	mt_host_marker_asset
	xor	edi, edi
	test	eax, eax
	je	.Lmt_BB45_40
# %bb.3:                                # %if.end.i
	mov	ecx, dword ptr [ebp - 44]
	cmp	ecx, 16
	jb	.Lmt_BB45_40
# %bb.4:                                # %lor.lhs.false2.i
	cmp	dword ptr [eax], 1263350091
	jne	.Lmt_BB45_40
# %bb.5:                                # %lor.lhs.false4.i
	mov	ebx, dword ptr [eax + 4]
	lea	edx, [ebx - 1]
	cmp	edx, 2
	ja	.Lmt_BB45_40
# %bb.6:                                # %lor.lhs.false12.i
	mov	edx, dword ptr [eax + 12]
	cmp	edx, 256
	ja	.Lmt_BB45_40
# %bb.7:                                # %if.end16.i
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	xor	edx, edx
	cmp	ebx, 1
	setne	dl
	lea	edx, [edx + edx + 8]
	mov	dword ptr [ebp - 60], edx       # 4-byte Spill
	imul	edx, dword ptr [ebp - 16]       # 4-byte Folded Reload
	lea	ebx, [4*edx + 16]
	cmp	dword ptr [eax + 8], ebx
	jne	.Lmt_BB45_40
# %bb.8:                                # %if.end16.i
	cmp	ebx, ecx
	ja	.Lmt_BB45_40
# %bb.9:                                # %for.cond.preheader.i
	cmp	dword ptr [ebp - 16], 0         # 4-byte Folded Reload
	je	.Lmt_BB45_10
# %bb.11:                               # %for.body.lr.ph.i
	mov	edx, eax
	add	edx, 16
	xor	edi, edi
	mov	dword ptr [ebp - 56], eax       # 4-byte Spill
	mov	dword ptr [ebp - 52], edx       # 4-byte Spill
	mov	dword ptr [ebp - 48], ebx       # 4-byte Spill
	jmp	.Lmt_BB45_12
.Lmt_BB45_45:
	mov	eax, edx
.Lmt_BB45_46:                              # %return
	add	esp, 60
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_BB45_36:                              # %for.inc132.i
                                        #   in Loop: Header=BB45_12 Depth=1
	mov	edi, dword ptr [ebp - 36]       # 4-byte Reload
	lea	edx, [4*edi]
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	dword ptr [edx + 4*edx + mt_areas], ecx
	mov	ecx, dword ptr [ebp - 20]       # 4-byte Reload
	shl	ecx, 5
	mov	dword ptr [edx + 4*edx + mt_areas+4], ecx
	mov	ebx, dword ptr [ebp - 28]       # 4-byte Reload
	mov	ecx, ebx
	shl	ecx, 5
	mov	dword ptr [edx + 4*edx + mt_areas+8], ecx
	mov	ecx, dword ptr [ebp - 40]       # 4-byte Reload
	add	ecx, dword ptr [ebp - 20]       # 4-byte Folded Reload
	shl	ecx, 5
	mov	dword ptr [edx + 4*edx + mt_areas+12], ecx
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
	add	ecx, ebx
	shl	ecx, 5
	mov	dword ptr [edx + 4*edx + mt_areas+16], ecx
	inc	edi
	mov	ecx, dword ptr [eax + 12]
	cmp	edi, ecx
	mov	edx, dword ptr [ebp - 52]       # 4-byte Reload
	mov	ebx, dword ptr [ebp - 48]       # 4-byte Reload
	jae	.Lmt_BB45_37
.Lmt_BB45_12:                              # %for.body.i
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB45_35 Depth 2
	mov	ecx, edi
	imul	ecx, dword ptr [ebp - 60]       # 4-byte Folded Reload
	lea	edx, [edx + 4*ecx]
	mov	dword ptr [ebp - 16], edx       # 4-byte Spill
	mov	edx, dword ptr [eax + 4*ecx + 20]
	mov	dword ptr [ebp - 20], edx       # 4-byte Spill
	mov	edx, dword ptr [eax + 4*ecx + 24]
	mov	dword ptr [ebp - 28], edx       # 4-byte Spill
	mov	edx, dword ptr [eax + 4*ecx + 28]
	cmp	dword ptr [eax + 4], 1
	mov	dword ptr [ebp - 36], edi       # 4-byte Spill
	jne	.Lmt_BB45_13
# %bb.14:                               # %if.then40.i
                                        #   in Loop: Header=BB45_12 Depth=1
	xor	edi, edi
	cmp	edx, 7
	ja	.Lmt_BB45_40
# %bb.15:                               # %if.then40.i
                                        #   in Loop: Header=BB45_12 Depth=1
	mov	ecx, 168
	bt	ecx, edx
	jae	.Lmt_BB45_40
# %bb.16:                               # %if.end47.i
                                        #   in Loop: Header=BB45_12 Depth=1
	mov	ecx, edx
	shr	ecx
	sub	dword ptr [ebp - 20], ecx       # 4-byte Folded Spill
	sub	dword ptr [ebp - 28], ecx       # 4-byte Folded Spill
	mov	dword ptr [ebp - 32], 4         # 4-byte Folded Spill
	mov	dword ptr [ebp - 24], edx       # 4-byte Spill
	jmp	.Lmt_BB45_17
.Lmt_BB45_13:                              # %cond.end.i
                                        #   in Loop: Header=BB45_12 Depth=1
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	ecx, dword ptr [ecx + 16]
	mov	dword ptr [ebp - 24], ecx       # 4-byte Spill
	mov	dword ptr [ebp - 32], 5         # 4-byte Folded Spill
.Lmt_BB45_17:                              # %if.end50.i
                                        #   in Loop: Header=BB45_12 Depth=1
	xor	edi, edi
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [ecx], 0
	jle	.Lmt_BB45_40
# %bb.18:                               # %if.end50.i
                                        #   in Loop: Header=BB45_12 Depth=1
	cmp	dword ptr [ebp - 20], 0         # 4-byte Folded Reload
	js	.Lmt_BB45_40
# %bb.19:                               # %if.end50.i
                                        #   in Loop: Header=BB45_12 Depth=1
	cmp	dword ptr [ebp - 28], 0         # 4-byte Folded Reload
	mov	ecx, dword ptr [ebp - 24]       # 4-byte Reload
	js	.Lmt_BB45_40
# %bb.20:                               # %if.end50.i
                                        #   in Loop: Header=BB45_12 Depth=1
	test	edx, edx
	jle	.Lmt_BB45_40
# %bb.21:                               # %if.end50.i
                                        #   in Loop: Header=BB45_12 Depth=1
	test	ecx, ecx
	jle	.Lmt_BB45_40
# %bb.22:                               # %lor.lhs.false64.i
                                        #   in Loop: Header=BB45_12 Depth=1
	mov	dword ptr [ebp - 40], edx       # 4-byte Spill
	call	mt_host_width
	mov	ecx, eax
	sar	ecx, 31
	shr	ecx, 27
	add	ecx, eax
	sar	ecx, 5
	sub	ecx, dword ptr [ebp - 40]       # 4-byte Folded Reload
	cmp	dword ptr [ebp - 20], ecx       # 4-byte Folded Reload
	jg	.Lmt_BB45_40
# %bb.23:                               # %lor.lhs.false69.i
                                        #   in Loop: Header=BB45_12 Depth=1
	call	mt_host_height
	mov	ecx, eax
	sar	ecx, 31
	shr	ecx, 27
	add	ecx, eax
	sar	ecx, 5
	sub	ecx, dword ptr [ebp - 24]       # 4-byte Folded Reload
	cmp	dword ptr [ebp - 28], ecx       # 4-byte Folded Reload
	jg	.Lmt_BB45_40
# %bb.24:                               # %lor.lhs.false74.i
                                        #   in Loop: Header=BB45_12 Depth=1
	mov	edx, dword ptr [ebp - 16]       # 4-byte Reload
	mov	eax, dword ptr [ebp - 32]       # 4-byte Reload
	cmp	dword ptr [edx + 4*eax], 6
	ja	.Lmt_BB45_40
# %bb.25:                               # %lor.lhs.false80.i
                                        #   in Loop: Header=BB45_12 Depth=1
	cmp	dword ptr [edx + 4*eax + 4], 1
	jne	.Lmt_BB45_40
# %bb.26:                               # %lor.lhs.false84.i
                                        #   in Loop: Header=BB45_12 Depth=1
	mov	ecx, dword ptr [edx + 4*eax + 8]
	cmp	ecx, 3
	mov	eax, dword ptr [ebp - 56]       # 4-byte Reload
	je	.Lmt_BB45_29
# %bb.27:                               # %land.lhs.true88.i
                                        #   in Loop: Header=BB45_12 Depth=1
	test	ecx, ecx
	jne	.Lmt_BB45_40
# %bb.28:                               # %land.lhs.true88.i
                                        #   in Loop: Header=BB45_12 Depth=1
	cmp	dword ptr [eax + 4], 3
	jne	.Lmt_BB45_40
.Lmt_BB45_29:                              # %lor.lhs.false95.i
                                        #   in Loop: Header=BB45_12 Depth=1
	mov	ecx, dword ptr [ebp - 32]       # 4-byte Reload
	cmp	dword ptr [edx + 4*ecx + 12], 0
	jne	.Lmt_BB45_40
# %bb.30:                               # %lor.lhs.false99.i
                                        #   in Loop: Header=BB45_12 Depth=1
	cmp	dword ptr [eax + 4], 1
	je	.Lmt_BB45_32
# %bb.31:                               # %land.lhs.true102.i
                                        #   in Loop: Header=BB45_12 Depth=1
	cmp	dword ptr [edx + 36], 0
	jne	.Lmt_BB45_40
.Lmt_BB45_32:                              # %if.end106.i
                                        #   in Loop: Header=BB45_12 Depth=1
	cmp	dword ptr [ebp - 36], 0         # 4-byte Folded Reload
	mov	ecx, dword ptr [edx]
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
	je	.Lmt_BB45_36
# %bb.33:                               # %for.body110.i.preheader
                                        #   in Loop: Header=BB45_12 Depth=1
	mov	edx, offset mt_areas
	mov	ecx, dword ptr [ebp - 36]       # 4-byte Reload
.Lmt_BB45_35:                              # %for.body110.i
                                        #   Parent Loop BB45_12 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	mov	ebx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	dword ptr [edx], ebx
	je	.Lmt_BB45_40
# %bb.34:                               # %for.cond107.i
                                        #   in Loop: Header=BB45_35 Depth=2
	add	edx, 20
	dec	ecx
	jne	.Lmt_BB45_35
	jmp	.Lmt_BB45_36
.Lmt_BB45_10:
	xor	ecx, ecx
.Lmt_BB45_37:                              # %for.end136.i
	mov	dword ptr [mt_area_count], ecx
	mov	ecx, -2128831035
.Lmt_BB45_38:                              # %for.body.i.i
                                        # =>This Inner Loop Header: Depth=1
	movzx	edx, byte ptr [eax]
	xor	edx, ecx
	imul	ecx, edx, 16777619
	inc	eax
	dec	ebx
	jne	.Lmt_BB45_38
# %bb.39:                               # %checksum.exit.i
	mov	dword ptr [mt_area_hash], ecx
	mov	byte ptr [mt_area_valid], 1
	mov	edi, 1
	jmp	.Lmt_BB45_40
.Lmt_func_end45:
	.size	engine_area, .Lmt_func_end45-engine_area
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function guard_order
	.type	guard_order,@function
guard_order:                            # @guard_order
# %bb.0:                                # %entry
	push	ebp
	mov	ebp, esp
	push	ebx
	push	edi
	push	esi
	sub	esp, 60
	mov	edi, edx
	mov	esi, ecx
	mov	eax, dword ptr [ebp + 8]
	mov	ecx, dword ptr [eax + 8]
	call	engine_area
	test	eax, eax
	je	.Lmt_BB46_78
# %bb.1:                                # %if.end
	mov	ebx, eax
	mov	dword ptr [ebp - 20], edi       # 4-byte Spill
	mov	dword ptr [ebp - 52], esi       # 4-byte Spill
	mov	eax, dword ptr [ebp + 8]
	mov	esi, dword ptr [eax + 16]
	shl	esi, 5
	mov	edi, dword ptr [ebx + 4]
	sub	edi, esi
	call	mt_host_width
	lea	ecx, [eax - 16]
	cmp	ecx, edi
	mov	ecx, edi
	jg	.Lmt_BB46_3
# %bb.2:                                # %if.end
	add	eax, -17
	mov	ecx, eax
.Lmt_BB46_3:                               # %if.end
	cmp	edi, 16
	mov	dword ptr [ebp - 16], 16        # 4-byte Folded Spill
	jl	.Lmt_BB46_5
# %bb.4:                                # %if.end
	mov	dword ptr [ebp - 16], ecx       # 4-byte Spill
.Lmt_BB46_5:                               # %if.end
	mov	edi, dword ptr [ebx + 8]
	sub	edi, esi
	call	mt_host_height
	lea	ecx, [eax - 16]
	cmp	ecx, edi
	mov	ecx, edi
	jg	.Lmt_BB46_7
# %bb.6:                                # %if.end
	add	eax, -17
	mov	ecx, eax
.Lmt_BB46_7:                               # %if.end
	cmp	edi, 16
	mov	dword ptr [ebp - 24], 16        # 4-byte Folded Spill
	jl	.Lmt_BB46_9
# %bb.8:                                # %if.end
	mov	dword ptr [ebp - 24], ecx       # 4-byte Spill
.Lmt_BB46_9:                               # %if.end
	mov	dword ptr [ebp - 56], ebx       # 4-byte Spill
	mov	ebx, dword ptr [ebx + 12]
	lea	edi, [ebx + esi]
	call	mt_host_width
	lea	ecx, [eax - 16]
	cmp	ecx, edi
	jl	.Lmt_BB46_11
# %bb.10:                               # %if.end
	lea	eax, [ebx + esi - 1]
	jmp	.Lmt_BB46_12
.Lmt_BB46_11:
	add	eax, -17
.Lmt_BB46_12:                              # %if.end
	cmp	edi, 17
	mov	ecx, dword ptr [ebp - 56]       # 4-byte Reload
	jge	.Lmt_BB46_14
# %bb.13:                               # %if.end
	mov	eax, 16
.Lmt_BB46_14:                              # %if.end
	mov	dword ptr [ebp - 28], eax       # 4-byte Spill
	mov	ebx, dword ptr [ecx + 16]
	lea	edi, [ebx + esi]
	call	mt_host_height
	mov	edx, eax
	add	eax, -16
	cmp	eax, edi
	jl	.Lmt_BB46_16
# %bb.15:                               # %if.end
	lea	edx, [ebx + esi - 1]
	jmp	.Lmt_BB46_17
.Lmt_BB46_16:
	add	edx, -17
.Lmt_BB46_17:                              # %if.end
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	cmp	edi, 17
	jge	.Lmt_BB46_19
# %bb.18:                               # %if.end
	mov	edx, 16
.Lmt_BB46_19:                              # %if.end
	mov	edi, dword ptr [ebp - 20]       # 4-byte Reload
	mov	eax, dword ptr [edi + 8]
	mov	dword ptr [ebp - 48], 0         # 4-byte Folded Spill
	cmp	eax, ecx
	jl	.Lmt_BB46_22
# %bb.20:                               # %if.end
	cmp	eax, dword ptr [ebp - 28]       # 4-byte Folded Reload
	jg	.Lmt_BB46_22
# %bb.21:                               # %land.lhs.true20
	mov	eax, dword ptr [edi + 12]
	cmp	eax, dword ptr [ebp - 24]       # 4-byte Folded Reload
	setge	cl
	cmp	eax, edx
	setle	al
	and	al, cl
	mov	dword ptr [ebp - 48], eax       # 4-byte Spill
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
.Lmt_BB46_22:                              # %land.end
	mov	eax, dword ptr [edi + 24]
	mov	dword ptr [ebp - 32], eax       # 4-byte Spill
	cmp	byte ptr [ebp - 48], 0          # 1-byte Folded Reload
	mov	dword ptr [ebp - 60], edx       # 4-byte Spill
	je	.Lmt_BB46_51
# %bb.23:                               # %land.end
	cmp	dword ptr [mt_observed_count], 0
	je	.Lmt_BB46_51
# %bb.24:                               # %for.body.lr.ph
	mov	eax, dword ptr [ebp - 32]       # 4-byte Reload
	mov	eax, dword ptr [eax + 24]
	mov	eax, dword ptr [eax + 32]
	xor	ebx, ebx
	test	eax, eax
	jg	.Lmt_BB46_26
# %bb.25:                               # %for.body.lr.ph
	xor	eax, eax
.Lmt_BB46_26:                              # %for.body.lr.ph
	cmp	eax, 2048
	jb	.Lmt_BB46_28
# %bb.27:                               # %for.body.lr.ph
	mov	eax, 2048
.Lmt_BB46_28:                              # %for.body.lr.ph
	mul	eax
	mov	dword ptr [ebp - 68], eax       # 4-byte Spill
	mov	dword ptr [ebp - 64], edx       # 4-byte Spill
	mov	dword ptr [ebp - 40], -1        # 4-byte Folded Spill
	mov	esi, offset mt_observed
	mov	dword ptr [ebp - 44], 0         # 4-byte Folded Spill
	mov	dword ptr [ebp - 36], -1        # 4-byte Folded Spill
	jmp	.Lmt_BB46_32
.Lmt_BB46_29:                              #   in Loop: Header=BB46_32 Depth=1
	mov	edi, dword ptr [ebp - 20]       # 4-byte Reload
.Lmt_BB46_30:                              # %cleanup89
                                        #   in Loop: Header=BB46_32 Depth=1
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	.p2align	4, 0x90
.Lmt_BB46_31:                              # %cleanup89
                                        #   in Loop: Header=BB46_32 Depth=1
	inc	ebx
	add	esi, 28
	cmp	ebx, dword ptr [mt_observed_count]
	jae	.Lmt_BB46_46
.Lmt_BB46_32:                              # %for.body
                                        # =>This Inner Loop Header: Depth=1
	cmp	dword ptr [esi + 16], 0
	je	.Lmt_BB46_31
# %bb.33:                               # %lor.lhs.false
                                        #   in Loop: Header=BB46_32 Depth=1
	mov	eax, dword ptr [esi + 4]
	add	eax, -42
	cmp	eax, 4
	jb	.Lmt_BB46_31
# %bb.34:                               # %lor.lhs.false47
                                        #   in Loop: Header=BB46_32 Depth=1
	mov	eax, dword ptr [esi + 8]
	cmp	eax, ecx
	jl	.Lmt_BB46_31
# %bb.35:                               # %lor.lhs.false47
                                        #   in Loop: Header=BB46_32 Depth=1
	cmp	eax, dword ptr [ebp - 28]       # 4-byte Folded Reload
	jg	.Lmt_BB46_31
# %bb.36:                               # %lor.lhs.false53
                                        #   in Loop: Header=BB46_32 Depth=1
	mov	eax, dword ptr [esi + 12]
	cmp	eax, dword ptr [ebp - 24]       # 4-byte Folded Reload
	jl	.Lmt_BB46_31
# %bb.37:                               # %lor.lhs.false53
                                        #   in Loop: Header=BB46_32 Depth=1
	cmp	eax, dword ptr [ebp - 60]       # 4-byte Folded Reload
	jg	.Lmt_BB46_31
# %bb.38:                               # %lor.lhs.false59
                                        #   in Loop: Header=BB46_32 Depth=1
	sub	esp, 8
	push	dword ptr [esi]
	push	dword ptr [edi]
	call	mt_host_hostile
	add	esp, 16
	test	eax, eax
	je	.Lmt_BB46_30
# %bb.39:                               # %if.end64
                                        #   in Loop: Header=BB46_32 Depth=1
	mov	eax, dword ptr [edi + 8]
	mov	edi, dword ptr [edi + 12]
	sub	eax, dword ptr [esi + 8]
	sub	edi, dword ptr [esi + 12]
	imul	eax
	mov	dword ptr [ebp - 32], edx       # 4-byte Spill
	mov	ecx, eax
	mov	eax, edi
	imul	edi
	add	eax, ecx
	adc	edx, dword ptr [ebp - 32]       # 4-byte Folded Reload
	cmp	dword ptr [ebp - 68], eax       # 4-byte Folded Reload
	mov	ecx, dword ptr [ebp - 64]       # 4-byte Reload
	sbb	ecx, edx
	jb	.Lmt_BB46_29
# %bb.40:                               # %if.end75
                                        #   in Loop: Header=BB46_32 Depth=1
	cmp	eax, dword ptr [ebp - 40]       # 4-byte Folded Reload
	mov	ecx, edx
	sbb	ecx, dword ptr [ebp - 36]       # 4-byte Folded Reload
	mov	edi, dword ptr [ebp - 20]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	jae	.Lmt_BB46_43
.Lmt_BB46_41:                              # %if.then87
                                        #   in Loop: Header=BB46_32 Depth=1
	mov	dword ptr [ebp - 40], eax       # 4-byte Spill
	mov	dword ptr [ebp - 36], edx       # 4-byte Spill
	mov	dword ptr [ebp - 44], esi       # 4-byte Spill
	jmp	.Lmt_BB46_31
.Lmt_BB46_43:                              # %lor.lhs.false78
                                        #   in Loop: Header=BB46_32 Depth=1
	mov	ecx, eax
	xor	ecx, dword ptr [ebp - 40]       # 4-byte Folded Reload
	mov	edi, edx
	xor	edi, dword ptr [ebp - 36]       # 4-byte Folded Reload
	or	edi, ecx
	jne	.Lmt_BB46_29
# %bb.44:                               # %lor.lhs.false78
                                        #   in Loop: Header=BB46_32 Depth=1
	mov	edi, dword ptr [ebp - 44]       # 4-byte Reload
	test	edi, edi
	je	.Lmt_BB46_29
# %bb.45:                               # %land.lhs.true83
                                        #   in Loop: Header=BB46_32 Depth=1
	mov	ecx, dword ptr [esi + 20]
	cmp	ecx, dword ptr [edi + 20]
	mov	edi, dword ptr [ebp - 20]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 16]       # 4-byte Reload
	jae	.Lmt_BB46_31
	jmp	.Lmt_BB46_41
.Lmt_BB46_46:                              # %if.end91
	mov	edx, dword ptr [edi + 24]
	mov	edi, dword ptr [ebp - 44]       # 4-byte Reload
	test	edi, edi
	je	.Lmt_BB46_50
# %bb.47:                               # %if.then94
	cmp	dword ptr [edx + 220], 2
	mov	esi, dword ptr [ebp - 52]       # 4-byte Reload
	jne	.Lmt_BB46_74
# %bb.48:                               # %lor.lhs.false98
	mov	eax, dword ptr [edi + 24]
	cmp	dword ptr [edx + 224], eax
	jne	.Lmt_BB46_75
# %bb.49:                               # %lor.lhs.false103
	mov	ecx, dword ptr [edx + 236]
	cmp	ecx, dword ptr [edi + 20]
	jne	.Lmt_BB46_75
	jmp	.Lmt_BB46_76
.Lmt_BB46_50:
	mov	dword ptr [ebp - 32], edx       # 4-byte Spill
.Lmt_BB46_51:                              # %if.end112
	mov	ebx, dword ptr [ebp + 12]
	mov	edx, ebx
	and	edx, 3
	mov	ecx, dword ptr [ebp - 56]       # 4-byte Reload
	mov	eax, dword ptr [ecx + 12]
	mov	esi, dword ptr [ecx + 4]
	sub	eax, esi
	add	eax, -32
	imul	eax, edx
	mov	edx, 1431655766
	imul	edx
	mov	eax, edx
	shr	eax, 31
	add	eax, edx
	lea	edi, [esi + eax + 16]
	mov	eax, dword ptr [ecx + 8]
	mov	edx, dword ptr [ecx + 16]
	sub	edx, eax
	mov	esi, edx
	shr	esi, 31
	add	esi, edx
	sar	esi
	add	esi, eax
	cmp	byte ptr [ebp - 48], 0          # 1-byte Folded Reload
	je	.Lmt_BB46_59
# %bb.52:                               # %land.lhs.true130
	test	bl, 1
	jne	.Lmt_BB46_54
# %bb.53:                               # %land.lhs.true130
	mov	eax, dword ptr [ebp + 8]
	cmp	dword ptr [eax + 12], 1
	jne	.Lmt_BB46_59
.Lmt_BB46_54:                              # %if.then136
	mov	eax, -2004318071
	mul	dword ptr [mt_state+20]
	shr	edx, 8
	add	edx, ebx
	and	edx, 3
	cmp	edx, 3
	mov	edi, dword ptr [ebp - 16]       # 4-byte Reload
	mov	eax, edi
	je	.Lmt_BB46_55
# %bb.79:                               # %if.then136
	mov	eax, dword ptr [ebp - 28]       # 4-byte Reload
	test	edx, edx
	jne	.Lmt_BB46_80
.Lmt_BB46_56:                              # %if.then136
	cmp	edx, 2
	jb	.Lmt_BB46_58
.Lmt_BB46_57:                              # %if.then136
	mov	eax, dword ptr [ebp - 60]       # 4-byte Reload
	mov	dword ptr [ebp - 24], eax       # 4-byte Spill
.Lmt_BB46_58:                              # %if.then136
	mov	esi, dword ptr [ebp - 24]       # 4-byte Reload
.Lmt_BB46_59:                              # %if.end151
	call	mt_host_width
	lea	ecx, [eax - 16]
	cmp	ecx, edi
	mov	ecx, edi
	jg	.Lmt_BB46_61
# %bb.60:                               # %if.end151
	add	eax, -17
	mov	ecx, eax
.Lmt_BB46_61:                              # %if.end151
	cmp	edi, 16
	mov	edi, 16
	mov	ebx, 16
	jl	.Lmt_BB46_63
# %bb.62:                               # %if.end151
	mov	ebx, ecx
.Lmt_BB46_63:                              # %if.end151
	call	mt_host_height
	lea	ecx, [eax - 16]
	cmp	ecx, esi
	mov	ecx, esi
	mov	edx, dword ptr [ebp - 20]       # 4-byte Reload
	jg	.Lmt_BB46_65
# %bb.64:                               # %if.end151
	add	eax, -17
	mov	ecx, eax
.Lmt_BB46_65:                              # %if.end151
	cmp	esi, 16
	jl	.Lmt_BB46_67
# %bb.66:                               # %if.end151
	mov	edi, ecx
.Lmt_BB46_67:                              # %if.end151
	mov	eax, dword ptr [edx + 8]
	mov	esi, dword ptr [edx + 12]
	sub	eax, ebx
	mov	dword ptr [ebp - 28], edi       # 4-byte Spill
	sub	esi, edi
	imul	eax
	mov	ecx, edx
	mov	edi, eax
	mov	eax, esi
	imul	esi
	add	eax, edi
	adc	edx, ecx
	xor	ecx, ecx
	mov	esi, 256
	cmp	esi, eax
	sbb	ecx, edx
	mov	eax, dword ptr [ebp - 52]       # 4-byte Reload
	mov	ecx, dword ptr [ebp - 32]       # 4-byte Reload
	jb	.Lmt_BB46_69
# %bb.68:                               # %land.lhs.true161
	cmp	dword ptr [ecx + 220], 2
	jne	.Lmt_BB46_78
.Lmt_BB46_69:                              # %if.end166
	cmp	dword ptr [eax + 28], 0
	je	.Lmt_BB46_73
# %bb.70:                               # %lor.lhs.false169
	cmp	dword ptr [ecx + 220], 1
	jne	.Lmt_BB46_73
# %bb.71:                               # %lor.lhs.false173
	cmp	dword ptr [eax + 20], ebx
	jne	.Lmt_BB46_73
# %bb.72:                               # %lor.lhs.false177
	mov	edx, dword ptr [ebp - 28]       # 4-byte Reload
	cmp	dword ptr [eax + 24], edx
	je	.Lmt_BB46_78
.Lmt_BB46_73:                              # %if.then181
	mov	edi, eax
	add	eax, 28
	mov	dword ptr [ebp - 24], eax       # 4-byte Spill
	sub	esp, 12
	mov	esi, dword ptr [ebp - 28]       # 4-byte Reload
	push	esi
	push	ebx
	push	0
	push	1524
	push	ecx
	call	mt_host_order
	mov	eax, dword ptr [ebp - 24]       # 4-byte Reload
	add	esp, 32
	mov	dword ptr [edi + 20], ebx
	mov	dword ptr [edi + 24], esi
	jmp	.Lmt_BB46_77
.Lmt_BB46_55:                              # %if.then136
	test	edx, edx
	je	.Lmt_BB46_56
.Lmt_BB46_80:                              # %if.then136
	mov	edi, eax
	cmp	edx, 2
	jae	.Lmt_BB46_57
	jmp	.Lmt_BB46_58
.Lmt_BB46_74:                              # %if.then94.if.then108_crit_edge
	mov	eax, dword ptr [edi + 24]
.Lmt_BB46_75:                              # %if.then108
	sub	esp, 12
	push	0
	push	0
	push	eax
	push	1523
	push	edx
	call	mt_host_order
	add	esp, 32
.Lmt_BB46_76:                              # %if.end111
	add	esi, 28
	mov	eax, esi
.Lmt_BB46_77:                              # %cleanup200.sink.split
	mov	dword ptr [eax], 1
.Lmt_BB46_78:                              # %cleanup200
	add	esp, 60
	pop	esi
	pop	edi
	pop	ebx
	pop	ebp
	ret
.Lmt_func_end46:
	.size	guard_order, .Lmt_func_end46-guard_order
                                        # -- End function
	.type	mh_flags,@object                # @mh_flags
.balign 4
mh_flags: .zero 4
	.type	mh_rows,@object                 # @mh_rows
.balign 4
mh_rows: .zero 192
	.type	mt_initialized,@object          # @mt_initialized
.balign 4
mt_initialized: .zero 1
	.type	mt_valid,@object                # @mt_valid
.balign 4
mt_valid: .zero 1
	.type	mt_failed,@object               # @mt_failed
.balign 4
mt_failed: .zero 1
	.type	mt_seen_toc,@object             # @mt_seen_toc
.balign 4
mt_seen_toc: .zero 4
	.type	mh_toc,@object                  # @mh_toc
.balign 4
mh_toc: .zero 4
	.type	mt_version,@object              # @mt_version
.balign 4
mt_version: .zero 4
	.type	mh_goals_ready,@object          # @mh_goals_ready
.balign 4
mh_goals_ready: .zero 1
	.type	mt_state,@object                # @mt_state
.balign 4
mt_state: .zero 2168
	.type	mt_rules,@object                # @mt_rules
.balign 4
mt_rules: .zero 256
	.type	mh_version,@object              # @mh_version
.balign 4
mh_version: .zero 4
	.type	mh_maxima,@object               # @mh_maxima
.balign 4
mh_maxima: .zero 24
	.type	mh_targets,@object              # @mh_targets
.balign 4
mh_targets: .zero 24
	.type	mh_known,@object                # @mh_known
.balign 4
mh_known: .zero 24
	.type	mt_values,@object               # @mt_values
.balign 4
mt_values: .zero 3352
	.type	ap_state,@object                # @ap_state
.balign 4
ap_state: .zero 132
	.type	ab_state,@object                # @ab_state
.balign 4
ab_state: .zero 132
	.type	mt_ref_count,@object            # @mt_ref_count
.balign 4
mt_ref_count: .zero 4
	.type	mt_refs,@object                 # @mt_refs
.balign 4
mt_refs: .zero 2396
	.type	mt_ids,@object                  # @mt_ids
.balign 4
mt_ids: .zero 2396
	.type	mt_group_count,@object          # @mt_group_count
.balign 4
mt_group_count: .zero 4
	.type	mt_groups,@object               # @mt_groups
.balign 4
mt_groups: .zero 1024
	.type	mt_members,@object              # @mt_members
.balign 4
mt_members: .zero 16384
	.type	mt_guard_present,@object        # @mt_guard_present
.balign 4
mt_guard_present: .zero 1
	.type	mt_guard_units,@object          # @mt_guard_units
.balign 4
mt_guard_units: .zero 19168
	.type	mt_guard_active,@object         # @mt_guard_active
.balign 4
mt_guard_active: .zero 256
	.type	mt_has_terminal,@object         # @mt_has_terminal
.balign 4
mt_has_terminal: .zero 4
	.type	mt_payload,@object              # @mt_payload
.balign 4
mt_payload: .zero 4
	.type	mt_convoy_started,@object       # @mt_convoy_started
.balign 4
mt_convoy_started: .zero 1
	.type	mt_has_convoy,@object           # @mt_has_convoy
.balign 4
mt_has_convoy: .zero 4
	.type	mt_engine_uses_areas,@object    # @mt_engine_uses_areas
.balign 4
mt_engine_uses_areas: .zero 1
	.type	mt_area_hash,@object            # @mt_area_hash
.balign 4
mt_area_hash: .zero 4
	.type	mt_area_valid,@object           # @mt_area_valid
.balign 4
mt_area_valid: .zero 1
	.type	mt_area_ready,@object           # @mt_area_ready
.balign 4
mt_area_ready: .zero 1
	.type	mt_area_count,@object           # @mt_area_count
.balign 4
mt_area_count: .zero 4
	.type	mt_snapshot_ok,@object          # @mt_snapshot_ok
.balign 4
mt_snapshot_ok: .zero 1
	.type	mt_nodes,@object                # @mt_nodes
.balign 4
mt_nodes: .zero 4
	.type	mt_staging,@object              # @mt_staging
.balign 4
mt_staging: .zero 2168
	.type	mt_values_staging,@object       # @mt_values_staging
.balign 4
mt_values_staging: .zero 3352
	.type	mh_checked,@object              # @mh_checked
.balign 4
mh_checked: .zero 1
	.type	mh_bad,@object                  # @mh_bad
.balign 4
mh_bad: .zero 1
	.type	mh_present,@object              # @mh_present
.balign 4
mh_present: .zero 1
	.type	mh_binding_hash,@object         # @mh_binding_hash
.balign 4
mh_binding_hash: .zero 4
	.type	ap_initialized,@object          # @ap_initialized
.balign 4
ap_initialized: .zero 1
	.type	ap_types,@object                # @ap_types
.text
ap_types:
	.ascii	"\001\021\003\007\017\005%'\033#\037!\035\"\002\016\006\020\004\000\034\036$\032& \377"
	.size	ap_types, 27

	.type	ap_tiers,@object                # @ap_tiers
ap_tiers:
	.ascii	"\001\001\002\002\001\001\003\003\000\000\003\003\001\001\004\004\005\005\000\000\000\001\001\003\003\000\001\001\001\001\001\002\002\001\003\002\004\003\005\004"
	.size	ap_tiers, 40

	.type	ab_policy.actions,@object       # @ab_policy.actions
	.p2align	2, 0x0
ab_policy.actions:
	.zero	16
	.long	1                               # 0x1
	.long	4                               # 0x4
	.long	2                               # 0x2
	.long	3                               # 0x3
	.long	2                               # 0x2
	.long	4                               # 0x4
	.long	1                               # 0x1
	.long	3                               # 0x3
	.long	3                               # 0x3
	.long	4                               # 0x4
	.long	1                               # 0x1
	.long	2                               # 0x2
	.long	4                               # 0x4
	.long	1                               # 0x1
	.long	2                               # 0x2
	.long	3                               # 0x3
	.size	ab_policy.actions, 80

	.type	ab_initialized,@object          # @ab_initialized
.balign 4
ab_initialized: .zero 1
	.type	ab_build.dx,@object             # @ab_build.dx
.text
	.p2align	2, 0x0
ab_build.dx:
	.long	1                               # 0x1
	.long	1                               # 0x1
	.long	0                               # 0x0
	.long	4294967295                      # 0xffffffff
	.long	4294967295                      # 0xffffffff
	.long	4294967295                      # 0xffffffff
	.long	0                               # 0x0
	.long	1                               # 0x1
	.size	ab_build.dx, 32

	.type	ab_build.dy,@object             # @ab_build.dy
	.p2align	2, 0x0
ab_build.dy:
	.long	0                               # 0x0
	.long	1                               # 0x1
	.long	1                               # 0x1
	.long	1                               # 0x1
	.long	0                               # 0x0
	.long	4294967295                      # 0xffffffff
	.long	4294967295                      # 0xffffffff
	.long	4294967295                      # 0xffffffff
	.size	ab_build.dy, 32

	.type	mt_target_ready,@object         # @mt_target_ready
.balign 4
mt_target_ready: .zero 1
	.type	mt_target_ok,@object            # @mt_target_ok
.balign 4
mt_target_ok: .zero 1
	.type	mt_target_toc,@object           # @mt_target_toc
.balign 4
mt_target_toc: .zero 4
	.type	mt_member_count,@object         # @mt_member_count
.balign 4
mt_member_count: .zero 4
	.type	mt_target_hash,@object          # @mt_target_hash
.balign 4
mt_target_hash: .zero 4
	.type	mt_guard_count,@object          # @mt_guard_count
.balign 4
mt_guard_count: .zero 256
	.type	mt_guard_recruit,@object        # @mt_guard_recruit
.balign 4
mt_guard_recruit: .zero 256
	.type	mh_uses_bindings,@object        # @mh_uses_bindings
.balign 4
mh_uses_bindings: .zero 1
	.type	mt_areas,@object                # @mt_areas
.balign 4
mt_areas: .zero 5120
	.type	mt_observed_count,@object       # @mt_observed_count
.balign 4
mt_observed_count: .zero 4
	.type	mt_enemy_mask,@object           # @mt_enemy_mask
.balign 4
mt_enemy_mask: .zero 4
	.type	mt_observed,@object             # @mt_observed
.balign 4
mt_observed: .zero 16772
	.type	mt_target_save,@object          # @mt_target_save
.balign 4
mt_target_save: .zero 2420
	.type	ap_staging,@object              # @ap_staging
.balign 4
ap_staging: .zero 132
	.type	ab_staging,@object              # @ab_staging
.balign 4
ab_staging: .zero 132
	.type	mt_target_load,@object          # @mt_target_load
.balign 4
mt_target_load: .zero 2420
