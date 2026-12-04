/* Scores and gauges use existing variable state regardless of visibility; use default slots when map data is absent. */
extern U32 *mt_host_hud_asset(U32 *available);
static U32 mh_checked,mh_toc,mh_flags,mh_bad,mh_present,mh_version,mh_goals_ready,mh_uses_bindings,mh_binding_hash;
static U32 mh_rows[6][8],mh_targets[6],mh_maxima[6],mh_known[6];
static void mh_reset(void) {
    mh_checked=mh_toc=mh_flags=mh_bad=mh_present=mh_version=mh_goals_ready=mh_uses_bindings=mh_binding_hash=0;
}
static int mh_load(void) {
    U32 toc=mt_host_toc();if(mh_toc!=toc)mh_reset();
    if(!mh_checked) {
        mh_checked=1;mh_toc=toc;
        for(U32 i=0;i<6;i++) {
            U32 *r=mh_rows[i];clear_words(r,32);r[0]=i+1;r[1]=i;r[2]=i+6;r[6]=1;
            mh_targets[i]=mh_maxima[i]=mh_known[i]=0;
        }
        U32 available=0,*p=toc?mt_host_hud_asset(&available):0;
        if(p) {
            U32 *table=(U32 *)toc,found=0;
            for(U32 i=0;i<128 && table[i*2+1];i++)if(table[i*2]==0x4448314bU)found++;
            if(found!=1 || available<208 || p[0]!=0x4448314bU || (p[1]!=1 && p[1]!=2) || p[2]!=208 || p[3]>7){mh_bad=1;return -1;}
            mh_version=p[1];mh_present=1;
            for(U32 i=0;i<6;i++) {
                U32 *r=p+4+i*8;
                if(r[0]!=i+1 || r[1]>=256 || r[2]>=256 || r[3]>MAX_TIME || r[4]>MAX_TIME || r[5]>1 || r[7] ||
                   (mh_version==1?(!r[3] || !r[4] || r[6]):r[6]>1)){mh_bad=1;return -1;}
                copy_words(mh_rows[i],r,32);if(mh_version==1)mh_rows[i][6]=1;
                mh_targets[i]=r[3];mh_maxima[i]=r[4];mh_known[i]=(r[3]?1:0)|(r[4]?2:0);
            }
            mh_flags=p[3];
        }
        /* Display and color changes do not invalidate saves. Fingerprint only variable bindings that alter execution semantics. */
        U32 bindings[18];for(U32 i=0;i<6;i++)for(U32 j=0;j<3;j++)bindings[i*3+j]=mh_rows[i][j];
        mh_binding_hash=checksum(bindings,sizeof(bindings));
    }
    return mh_bad?-1:(int)mh_present;
}
static int mh_clause_valid(const I32 *p) {
    if(mt_version!=2 || p[1]<1 || p[1]>6 || p[2]<0 || p[2]>2 || p[3]<0 || !zero_tail(p,4) || mh_load()<0)return 0;
    mh_uses_bindings=1;return 1;
}
static int mh_matches(const I32 *p) {
    U32 slot=mh_rows[p[1]-1][p[0]==108?1:2];
    return compare_value(mt_values.variables[slot],p[2],p[3]);
}
static void mh_change(const I32 *p,U32 index) {
    I32 local[8]={102,(I32)mh_rows[p[1]-1][p[0]==109?1:2],p[2],p[3],0,0,0,0};
    state_action(local,index);
}
int mc_map_hud_snapshot(U32 *out,U32 bytes) {
    if(!out || bytes!=148 || !mt_host_active() || !mt_host_offline())return 0;
    int loaded=mh_load();if(loaded<0)return -1;if(!loaded || !(mh_flags&3))return 0;
    U32 visible=0;for(U32 i=0;i<6;i++)visible+=mh_rows[i][6];
    out[0]=visible?mh_flags:mh_flags&~2U;if(!(out[0]&3))return 0;
    int ready=mt_initialized && mt_valid && !mt_failed && mt_seen_toc==mh_toc && mt_version==2;
    /* Prefer new target conditions while preserving older maps' variable-based outcomes and saved display defaults. */
    if(ready && !mh_goals_ready) {
        U32 assigned=0;mh_goals_ready=1;
        for(U32 pass=0;pass<2;pass++)for(U32 n=0;n<mt_state.rules;n++) {
            U32 *rule=mt_rules[n];if(!(rule[1]&1) || !rule[4])continue;
            U32 last=rule[8+(rule[3]+rule[4]-1)*8];
            if(pass && last!=3 && last!=4)continue;
            for(U32 j=0;j<rule[3];j++) {
                U32 *c=rule+8+j*8;if(pass && c[2]!=0 && c[2]!=2)continue;
                if(pass?c[0]!=102:(c[0]!=108 && c[0]!=109))continue;
                for(U32 i=0;i<6;i++)for(U32 gauge=0;gauge<2;gauge++) {
                    U32 bit=1U<<(i*2+gauge);
                    if((assigned&bit) || (pass?(c[1]!=mh_rows[i][1+gauge] || (gauge && mh_version==1)):(c[0]!=108+gauge || c[1]!=i+1)))continue;
                    if(gauge)mh_maxima[i]=c[3];else mh_targets[i]=c[3];
                    mh_known[i]|=gauge?2:1;assigned|=bit;
                }
            }
        }
    }
    for(U32 i=0;i<6;i++) {
        U32 *r=mh_rows[i],*v=out+1+i*6;
        v[0]=ready?mt_values.variables[r[1]]:0;v[1]=ready?mt_values.variables[r[2]]:0;
        v[2]=mh_maxima[i];v[3]=r[5];v[4]=mh_targets[i];v[5]=mh_known[i]|(r[6]?4:0);
    }
    return 1;
}
