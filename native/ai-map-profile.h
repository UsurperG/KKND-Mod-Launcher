/* Map production preferences change only the original list cursor. The game handles costs, facilities, research and production. */
extern U32 *ap_host_asset(U32 *available);
extern int ap_host_chaos(void);
extern U32 ap_host_random(void);
typedef struct {U32 magic,version,bytes,fingerprint,style[7],phase[7],preferred[7],other[7],checksum;} AiProfileSave;
static AiProfileSave ap_state,ap_staging;
static U32 ap_initialized;
static const unsigned char ap_types[27]={1,17,3,7,15,5,37,39,27,35,31,33,29,34,2,14,6,16,4,0,28,30,36,26,38,32,255};
static const U16 ap_kinds[27]={97,98,100,101,102,103,111,112,114,115,117,118,119,124,131,132,134,135,136,138,143,144,145,146,147,149,0};
static const unsigned char ap_tiers[40]={1,1,2,2,1,1,3,3,0,0,3,3,1,1,4,4,5,5,0,0,0,1,1,3,3,0,1,1,1,1,1,2,2,1,3,2,4,3,5,4};
static U32 ap_kind_mask(U32 kind) {
    for(U32 i=0;ap_types[i]!=255;i++)if(ap_kinds[i]==kind) {
        U32 type=ap_types[i],tier=ap_tiers[type],low=type<20?1:2,mask=1;
        /* Tier 3 belongs to both the low-tier 1-3 and high-tier 3-5 groups. */
        if(tier && tier<=3)mask|=1U<<low;
        if(tier>=3 && tier<=5)mask|=1U<<(low+2);
        return mask;
    }
    return 1;
}
static U32 *ap_config(void) {
    if(!mt_host_offline())return 0;
    U32 bytes=0,*p=ap_host_asset(&bytes);
    if(!p || bytes<44 || p[0]!=0x5041314bU || p[1]!=1 || p[2]!=44 || p[3]>1 || p[4])return 0;
    for(U32 i=1;i<=6;i++)if(p[4+i]>4)return 0;
    return p;
}
static int ap_ensure(void) {
    U32 *p=ap_config();if(!p)return 0;
    U32 fingerprint=checksum(p,44);
    if(!ap_initialized || ap_state.fingerprint!=fingerprint) {
        clear_words(&ap_state,sizeof(ap_state));ap_state.magic=0x5350314bU;ap_state.version=1;
        ap_state.bytes=sizeof(ap_state);ap_state.fingerprint=fingerprint;
        for(U32 i=1;i<=6;i++)ap_state.style[i]=ap_host_chaos()?255:p[4+i];
        ap_initialized=1;
    }
    return 1;
}
static void ap_reset(void) {ap_initialized=0;clear_words(&ap_state,sizeof(ap_state));}
/* Exclude empty preference groups; each CPU chooses independently once per new game. */
static U32 ap_style(U32 owner,U32 mask) {
    U32 style=ap_state.style[owner];
    if(style==255) {
        U32 choices[5],count=0;
        for(U32 i=0;i<5;i++)if(mask&(1U<<i))choices[count++]=i;
        style=count?choices[ap_host_random()%count]:0;ap_state.style[owner]=style;
    }
    return style<5 && (mask&(1U<<style))?style:0;
}
void ap_pick(U32 *ai) {
    if(!ai || !ap_ensure())return;
    U32 owner=ai[0x2a0/4];if(owner<1 || owner>6 || !mt_host_is_ai((int)owner))return;
    U32 *head=ai+0x260/4,*nodes[32],count=0,mask=1;
    for(U32 *p=(U32 *)head[0];p!=head;p=(U32 *)p[0]) {
        if(!p || count>=32)return;
        for(U32 j=0;j<count;j++)if(nodes[j]==p)return;
        nodes[count++]=p;mask|=ap_kind_mask(p[2]);
    }
    if(!count)return;
    U32 style=ap_style(owner,mask);if(!style)return;
    /* Prefer the selected group three times out of four. Preserve the original list and duplicate weighting. */
    U32 preferred=ap_state.phase[owner]!=3;
    U32 start=(preferred?ap_state.preferred[owner]:ap_state.other[owner])%count;
    for(U32 i=0;i<count;i++) {
        U32 *p=nodes[(start+i)%count];
        if(((ap_kind_mask(p[2])>>style)&1U)==preferred){ai[0x274/4]=(U32)p;return;}
    }
}
void ap_advance(U32 *ai) {
    if(!ai || !ap_ensure())return;
    U32 owner=ai[0x2a0/4];
    if(owner>=1 && owner<=6 && mt_host_is_ai((int)owner)) {
        U32 style=ap_state.style[owner],*head=ai+0x260/4,*p=(U32 *)head[0];
        /* Keep separate cursors so a small group does not repeatedly select only its first unit. */
        for(U32 i=0;style>=1 && style<=4 && p && p!=head && i<32;i++,p=(U32 *)p[0])
            if((U32)p==ai[0x274/4]) {
                U32 *cursor=(ap_kind_mask(p[2])&(1U<<style))?ap_state.preferred:ap_state.other;
                cursor[owner]=(i+1)&31;break;
            }
        ap_state.phase[owner]=(ap_state.phase[owner]+1)&3;
    }
}
/* Save preferences and cycle positions to avoid rerolling or changing production ratios after loading. */
static int ap_save(void *handle) {
    if(!ap_ensure())return 1;
    ap_state.checksum=checksum(&ap_state,sizeof(ap_state)-4);
    return mt_host_write(&ap_state,sizeof(ap_state),handle);
}
static int ap_load(void *handle) {
    if(!ap_ensure())return 1;
    if(!mt_host_read(&ap_staging,sizeof(ap_staging),handle) || ap_staging.magic!=ap_state.magic || ap_staging.version!=1
        || ap_staging.bytes!=sizeof(ap_state) || ap_staging.fingerprint!=ap_state.fingerprint
        || ap_staging.checksum!=checksum(&ap_staging,sizeof(ap_staging)-4) || ap_staging.style[0] || ap_staging.phase[0]
        || ap_staging.preferred[0] || ap_staging.other[0])return 0;
    for(U32 i=1;i<=6;i++)if((ap_staging.style[i]>4 && ap_staging.style[i]!=255) || ap_staging.phase[i]>3
        || ap_staging.preferred[i]>31 || ap_staging.other[i]>31)return 0;
    copy_words(&ap_state,&ap_staging,sizeof(ap_state));return 1;
}
