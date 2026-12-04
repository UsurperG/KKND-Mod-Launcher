/* Bind map entity references to creation serial numbers, never using position, type or owner as identity. */
extern U32 *mt_host_target_asset(U32 *available);
extern U32 mt_host_data(void);
typedef struct {U32 id,start,count,flags;} TargetGroup;
typedef struct {U32 magic,version,bytes,fingerprint,count,ids[599],checksum;} TargetSaved;
static TargetGroup mt_groups[64];
static U32 mt_refs[599],mt_ids[599],mt_members[4096];
static U32 mt_group_count,mt_ref_count,mt_member_count,mt_target_toc,mt_target_ready,mt_target_ok,mt_target_hash;
static TargetSaved mt_target_save,mt_target_load;
static int target_group_enabled(U32 id);
static void targets_reset(void) {
    mt_group_count=mt_ref_count=mt_member_count=mt_target_toc=mt_target_ready=mt_target_ok=mt_target_hash=0;
    clear_words(mt_ids,sizeof(mt_ids));
}
static int targets_ensure(void) {
    U32 toc=mt_host_toc(),available=0,base=mt_host_data();
    if(!toc)return 0;
    if(mt_target_ready)return mt_target_ok && mt_target_toc==toc;
    mt_target_ready=1;mt_target_toc=toc;
    U32 *p=mt_host_target_asset(&available);
    if(!p){mt_target_ok=1;return 1;}
    if(!base || available<16 || p[0]!=0x544f314bU || p[1]!=1 || p[2]<16 || p[2]>17168 || p[2]>available || (p[2]&3) || !p[3] || p[3]>64)return 0;
    U32 at=4,words=p[2]/4,h=2166136261U;
    for(U32 i=0;i<4;i++)h=(h^p[i])*16777619U;
    for(U32 i=0;i<p[3];i++) {
        if(words-at<3)return 0;
        U32 id=p[at++],count=p[at++],flags=p[at++];
        if(!id || !count || count>599 || flags>1 || words-at<count || mt_member_count+count>4096)return 0;
        for(U32 j=0;j<i;j++)if(mt_groups[j].id==id)return 0;
        TargetGroup *g=&mt_groups[i];g->id=id;g->start=mt_member_count;g->count=count;g->flags=flags;
        h=(h^id)*16777619U;h=(h^count)*16777619U;h=(h^flags)*16777619U;
        for(U32 j=0;j<count;j++) {
            U32 ref=p[at++];
            if(ref<base+4 || ref>toc-60 || (flags && *(U32 *)ref!=2 && *(U32 *)ref!=3))return 0;
            U32 k=0;for(;k<mt_ref_count;k++)if(mt_refs[k]==ref)break;
            if(k==mt_ref_count){if(k>=599)return 0;mt_refs[mt_ref_count++]=ref;}
            for(U32 n=g->start;n<mt_member_count;n++)if(mt_members[n]==k)return 0;
            mt_members[mt_member_count++]=k;h=(h^(ref-base))*16777619U;
        }
    }
    if(at!=words)return 0;
    mt_group_count=p[3];mt_target_hash=h;mt_target_ok=1;return 1;
}
void mt_target_bind(U32 serial,U32 reference) {
    if(!serial || !reference || !targets_ensure())return;
    for(U32 i=0;i<mt_ref_count;i++)if(mt_refs[i]==reference) {
        /* A newly created entity from the same prototype must not overwrite a dead original target's serial number. */
        if(!mt_ids[i])mt_ids[i]=serial;
        return;
    }
}
int mt_target_suppresses(U32 serial) {
    if(!serial || !targets_ensure())return 0;
    for(U32 i=0;i<mt_group_count;i++) {
        /* Disabled rules do not block original prisoner release; retain their settings for reactivation. */
        TargetGroup *g=&mt_groups[i];if(!(g->flags&1) || !target_group_enabled(g->id))continue;
        for(U32 j=0;j<g->count;j++)if(mt_ids[mt_members[g->start+j]]==serial)return 1;
    }
    return 0;
}
static TargetGroup *target_group(U32 id) {
    if(!targets_ensure())return 0;
    for(U32 i=0;i<mt_group_count;i++)if(mt_groups[i].id==id)return &mt_groups[i];
    return 0;
}
static int target_condition_valid(const I32 *p) {
    if(!target_group(p[1]) || p[2]<3 || p[2]>5 || p[3]<0 || p[3]>599)return 0;
    if(!p[4] && !p[5] && !p[6] && !p[7])return 1;
    return point(p[4],p[5]) && p[6]>p[4] && p[7]>p[5] && p[6]<=mt_host_width() && p[7]<=mt_host_height();
}
static int targets_write(void *handle) {
    if(!mt_group_count)return 1;
    clear_words(&mt_target_save,sizeof(mt_target_save));
    TargetSaved *v=&mt_target_save;v->magic=0x4254314bU;v->version=1;v->bytes=sizeof(TargetSaved);
    v->fingerprint=mt_target_hash;v->count=mt_ref_count;
    for(U32 i=0;i<mt_ref_count;i++)v->ids[i]=mt_ids[i];
    v->checksum=checksum(v,sizeof(TargetSaved)-4);
    return mt_host_write(v,sizeof(TargetSaved),handle);
}
static int targets_read(void *handle) {
    if(!mt_group_count)return 1;
    TargetSaved *v=&mt_target_load;
    if(!mt_host_read(v,sizeof(TargetSaved),handle) || v->magic!=0x4254314bU || v->version!=1 || v->bytes!=sizeof(TargetSaved) ||
        v->fingerprint!=mt_target_hash || v->count!=mt_ref_count || v->checksum!=checksum(v,sizeof(TargetSaved)-4))return 0;
    for(U32 i=0;i<599;i++) {
        if(i>=mt_ref_count && v->ids[i])return 0;
        if(v->ids[i])for(U32 j=0;j<i;j++)if(v->ids[j]==v->ids[i])return 0;
    }
    for(U32 i=0;i<mt_ref_count;i++)mt_ids[i]=v->ids[i];
    return 1;
}
