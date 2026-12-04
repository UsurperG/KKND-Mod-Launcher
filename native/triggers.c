/* Save map rules as fixed-size pointer-free state and execute them separately from original mission events. */
typedef unsigned int U32;
typedef int I32;
typedef unsigned short U16;
extern U32 *mt_host_asset(U32 *available);
extern U32 *mt_host_goal_asset(U32 *available);
extern U32 mt_host_toc(void);
extern int mt_host_active(void);
extern int mt_host_human(void);
extern int mt_host_width(void);
extern int mt_host_height(void);
extern int mt_host_offline(void);
extern int mt_host_enemy(int owner);
extern int mt_host_cash(int owner);
extern U32 *mt_host_head(void);
extern U32 *mt_host_sentinel(void);
extern int mt_host_is_ai(int owner);
extern int mt_host_spawn(int owner,int type,int x,int y);
extern void mt_host_airstrike(int owner,int count,int delay);
extern int mt_host_airstrike_pending(int owner);
extern int mt_host_write(void *data,U32 size,void *handle);
extern int mt_host_read(void *data,U32 size,void *handle);

#define MAX_RULES 64
#define MAX_ENTITIES 599
#define MAX_TIME 2147483647U
typedef struct {U32 runs,due,action,spawn,latched,reserved[3];} Progress;
typedef struct {U32 enabled;U16 values[4];} Air;
typedef struct {
    U32 magic,version,bytes,fingerprint,rules,clock,pending,halted;
    Progress rule[MAX_RULES];
    Air air[7];
    U32 checksum;
} Saved;
typedef struct {I32 owner,type,x,y,sprite;U32 serial;U32 *entity;} Observed;
static Saved mt_state,mt_staging;
static U32 *mt_rules[MAX_RULES];
static U32 *mt_payload;
static U32 mt_seen_toc,mt_initialized,mt_valid,mt_failed,mt_has_terminal;
static U32 mt_has_convoy,mt_convoy_started,mt_enemy_mask;
static Observed mt_observed[MAX_ENTITIES];
static U32 mt_observed_count,mt_nodes,mt_snapshot_ok;

static void clear_words(void *p,U32 bytes) {
    U32 *v=(U32 *)p;for(U32 i=0;i<bytes/4;i++)v[i]=0;
}
static void copy_words(void *to,const void *from,U32 bytes) {
    U32 *d=(U32 *)to;const U32 *s=(const U32 *)from;
    for(U32 i=0;i<bytes/4;i++)d[i]=s[i];
}
static U32 checksum(const void *p,U32 bytes) {
    const unsigned char *b=(const unsigned char *)p;U32 h=2166136261U;
    for(U32 i=0;i<bytes;i++)h=(h^b[i])*16777619U;
    return h;
}
static int owner(int value,int any) {
    return (value>=0 && value<=6) || value==-2 || (any && (value==-1 || value==-3));
}
static int zero_tail(const I32 *p,int first) {
    for(int i=first;i<8;i++)if(p[i])return 0;
    return 1;
}
#include "trigger-state.h"
#include "trigger-hud.h"
#include "ai-map-profile.h"
static int point(I32 x,I32 y) {
    return x>=0 && y>=0 && x<mt_host_width() && y<mt_host_height()
        && x<=8388607 && y<=8388607;
}
#include "trigger-targets.h"
static int count_valid(const I32 *p) {
    if(!owner(p[1],1) || p[2]<-1 || p[2]>78
        || p[3]<0 || p[3]>599)return 0;
    if(!p[4] && !p[5] && !p[6] && !p[7])return 1;
    return point(p[4],p[5]) && p[6]>p[4] && p[7]>p[5]
        && p[6]<=mt_host_width() && p[7]<=mt_host_height()
        && p[6]<=8388607 && p[7]<=8388607;
}
static int condition_valid(const I32 *p) {
    if(p[0]==108 || p[0]==109)return mh_clause_valid(p);
    if(p[0]>=101)return state_condition_valid(p);
    if(p[0]==7)return target_condition_valid(p);
    if(p[0]==1)return zero_tail(p,1);
    if(p[0]==2)return p[1]>=0 && zero_tail(p,2);
    if(p[0]>=3 && p[0]<=5)return count_valid(p);
    if(p[0]==6)return ((p[1]>=1 && p[1]<=6) || p[1]==-2)
        && p[2]>=0 && zero_tail(p,3);
    return 0;
}
static int spawn_type(int type) {
    return (type>=0 && type<=41 && type!=25) || type==74 || (type>=76 && type<=78);
}
#include "trigger-engine.h"
#include "trigger-guard.h"
static int action_valid(const I32 *p,U32 index,U32 count,U32 flags) {
    if(p[0]==111)return guard_valid(p);
    if(p[0]==109 || p[0]==110)return mh_clause_valid(p);
    if(p[0]>=106 && p[0]<=108)return engine_action_valid(p);
    if(p[0]>=101)return state_action_valid(p);
    int human=mt_host_human();
    if(p[0]==1) {
        if(!owner(p[1],0) || p[1]==0 || !spawn_type(p[2]) || p[3]<1 || p[3]>32
            || !point(p[4],p[5]) || !zero_tail(p,6))return 0;
        return p[2]!=18 || p[1]==-2 || p[1]==human;
    }
    if(p[0]==2) {
        if(p[1]!=-1 && (p[1]<1 || p[1]>6 || p[1]==human))return 0;
        for(int i=2;i<=5;i++)if(p[i]<0 || p[i]>65535)return 0;
        return zero_tail(p,6);
    }
    if(p[0]==3 || p[0]==4)return index+1==count && !(flags&2) && zero_tail(p,1);
    if(p[0]>=5 && p[0]<=8)return index+1==count && !(flags&2) && count_valid(p);
    if(p[0]==9)return zero_tail(p,1);
    return 0;
}

/* Execute assets only after full validation; length and reserved fields are part of the contract. */
static int ensure(void) {
    U32 toc=mt_host_toc(),available=0;
    if(mt_failed || !toc)return 0;
    if(mt_initialized) {
        if(mt_seen_toc!=toc){mt_failed=1;mt_state.halted=1;return 0;}
        return mt_valid;
    }
    mt_initialized=1;mt_seen_toc=toc;
    if(!targets_ensure()){mt_failed=1;return 0;}
    U32 *p=mt_host_asset(&available);
    if(!p || available<16 || p[0]!=0x4754314bU || (p[1]!=1 && p[1]!=2) || p[2]<16
        || p[2]>(p[1]==1?67600U:165920U) || p[2]>available || (p[2]&3) || p[3]>64)return 0;
    mt_version=p[1];
    U32 at=16,terminal=0,convoy=0;
    if(mt_version==2) {
        if(p[2]<32 || p[4]!=STATE_SWITCHES || p[5]!=STATE_VARIABLES || p[6]!=STATE_TIMERS || p[7])return 0;
        at=32;
    }
    for(U32 i=0;i<p[3];i++) {
        if(at>p[2] || p[2]-at<32)return 0;
        U32 *r=(U32 *)((unsigned char *)p+at);
        if(!r[0] || r[0]>65535 || r[1]>3 || r[3]>16 || !r[4] || r[4]>(mt_version==1?16U:64U)
            || r[5]!=32+32*(r[3]+r[4]) || r[5]>p[2]-at || r[6] || r[7])return 0;
        if((r[1]&2)?(!r[2] || r[2]>MAX_TIME):r[2]!=0)return 0;
        for(U32 j=0;j<i;j++)if(mt_rules[j][0]==r[0])return 0;
        for(U32 j=0;j<r[3];j++)if(!condition_valid((I32 *)(r+8+j*8)))return 0;
        for(U32 j=0;j<r[4];j++) {
            I32 *a=(I32 *)(r+8+(r[3]+j)*8);
            if(!action_valid(a,j,r[4],r[1]))return 0;
            if((r[1]&1) && a[0]>=3 && a[0]<=8)terminal=1;
            if((r[1]&1) && a[0]==9)convoy=1;
        }
        mt_rules[i]=r;at+=r[5];
    }
    if(at!=p[2])return 0;
    mt_payload=p;mt_valid=1;mt_has_terminal=terminal;
    mt_has_convoy=convoy;
    mt_state.magic=0x5354314bU;mt_state.version=mt_version;mt_state.bytes=sizeof(Saved);
    mt_state.fingerprint=checksum(p,p[2])^mt_target_hash^(mt_engine_uses_areas?mt_area_hash:0)^(mh_uses_bindings?mh_binding_hash:0);mt_state.rules=p[3];
    mt_values.magic=0x5654314bU;mt_values.version=1;mt_values.bytes=sizeof(StateValues);
    mt_values.fingerprint=mt_state.fingerprint;
    return 1;
}

static int target_group_enabled(U32 id) {
    if(!ensure())return 0;
    /* Completed one-shot rules still suppress duplicate original spawns; release suppression when only disabled rules remain. */
    for(U32 i=0;i<mt_state.rules;i++) {
        U32 *r=mt_rules[i];if(!(r[1]&1))continue;
        for(U32 j=0;j<r[3];j++)if(r[8+j*8]==7 && r[9+j*8]==id)return 1;
    }
    return 0;
}

void mt_reset(void) {
    guard_reset();
    mh_reset();
    ap_reset();
    targets_reset();
    clear_words(&mt_state,sizeof(mt_state));
    clear_words(&mt_values,sizeof(mt_values));mt_version=0;
    mt_initialized=mt_valid=mt_failed=mt_has_terminal=mt_seen_toc=0;mt_payload=0;
    mt_has_convoy=mt_convoy_started=0;
    mt_area_count=mt_area_ready=mt_area_valid=mt_area_hash=mt_engine_uses_areas=0;
}
void mt_load_failed(void) {
    /* Reread the map's convoy-hold policy even when a shared load failure passed through initialization. */
    ensure();mt_failed=1;mt_state.halted=1;mt_state.pending=0;
}
int mt_needs_outcome(void) {return ensure() && mt_has_terminal;}
U32 mt_goal_flags(U32 flags) {
    U32 available=0;U32 *p=mt_host_goal_asset(&available);
    if(p && available>=20 && p[0]==0x4f47314bU && p[1]==1 && p[2]==20 && p[3]==1 && !p[4])flags&=~255U;
    return flags;
}
int mt_take_outcome(void) {
    if(!mt_host_active() || !ensure())return 0;
    U32 result=mt_state.pending;mt_state.pending=0;
    return (int)result;
}
void mt_native_outcome(void) {mt_state.pending=0;mt_state.halted=1;}

/* Identify by original convoy script type rather than map pointers that may expire after restoration; allow death handling. */
int mt_convoy_allowed(U32 *entity) {
    if(!mt_host_offline() || !entity || entity[0x10/4]!=25 || entity[0x8c/4]
        || (I32)entity[0x90/4]<=0)return 1;
    U32 *script=(U32 *)entity[0x0c/4];
    if(!script || script[0x0c/4]!=0xca00000fU || !entity[0x5c/4])return 1;
    if(!ensure())return !(mt_failed && mt_has_convoy);
    return !mt_has_convoy || mt_convoy_started;
}
static void restore_convoy(void) {
    mt_convoy_started=0;
    for(U32 i=0;i<mt_state.rules;i++) {
        U32 *r=mt_rules[i];Progress *s=&mt_state.rule[i];
        if(!(r[1]&1))continue;
        for(U32 j=0;j<r[4];j++)if(r[8+(r[3]+j)*8]==9
            && (s->runs || (s->latched && s->action>j)))mt_convoy_started=1;
    }
}

/* Snapshot living entities once per tick so all conditions use the same observation. */
static void snapshot(void) {
    U32 *p=mt_host_head(),*sentinel=mt_host_sentinel();
    mt_observed_count=mt_nodes=mt_snapshot_ok=0;
    mt_enemy_mask=0;
    for(int who=1;who<=6;who++)if(mt_host_enemy(who))mt_enemy_mask|=1U<<who;
    while(p!=sentinel) {
        if(!p || mt_nodes>=MAX_ENTITIES)return;
        mt_nodes++;
        if(!p[0x8c/4] && (I32)p[0x90/4]>0) {
            Observed *o=&mt_observed[mt_observed_count++];
            o->type=p[0x10/4];o->owner=p[0x14/4];U32 *s=(U32 *)p[0x5c/4];
            o->serial=p[0x130/4];
            o->entity=p;
            if(s)mt_target_bind(o->serial,s[0x74/4]);
            o->sprite=s!=0;o->x=s?(I32)s[4]>>8:0;o->y=s?(I32)s[5]>>8:0;
        }
        p=(U32 *)p[0];
    }
    mt_snapshot_ok=1;
}
static int count_matches(const I32 *p,int comparison) {
    if(!mt_snapshot_ok)return 0;
    int who=p[1]==-2?mt_host_human():p[1];U32 count=0;
    int area=p[4] || p[5] || p[6] || p[7];
    for(U32 i=0;i<mt_observed_count;i++) {
        Observed *o=&mt_observed[i];
        if(who==-3) {if(o->owner<1 || o->owner>6 || !(mt_enemy_mask&(1U<<o->owner)))continue;}
        else if(who!=-1 && o->owner!=who)continue;
        if(p[2]!=-1 && o->type!=p[2])continue;
        if(area && (!o->sprite || o->x<p[4] || o->x>=p[6] || o->y<p[5] || o->y>=p[7]))continue;
        count++;
    }
    return comparison==3?count>=(U32)p[3]:comparison==4?count<=(U32)p[3]:count==(U32)p[3];
}
static int matches(const I32 *p) {
    if(p[0]==108 || p[0]==109)return mh_matches(p);
    if(p[0]>=101)return state_matches(p);
    if(p[0]==7) {
        if(!mt_snapshot_ok)return 0;
        TargetGroup *g=target_group(p[1]);if(!g)return 0;
        U32 count=0;int area=p[4] || p[5] || p[6] || p[7];
        for(U32 i=0;i<g->count;i++) {
            U32 serial=mt_ids[mt_members[g->start+i]];
            /* Do not mistake a target not yet spawned for a destroyed target. */
            if(!serial)return 0;
            for(U32 j=0;j<mt_observed_count;j++) {
                Observed *o=&mt_observed[j];if(o->serial!=serial)continue;
                if(!area || (o->sprite && o->x>=p[4] && o->x<p[6] && o->y>=p[5] && o->y<p[7]))count++;
                break;
            }
        }
        return p[2]==3?count>=(U32)p[3]:p[2]==4?count<=(U32)p[3]:count==(U32)p[3];
    }
    if(p[0]==1)return 1;
    if(p[0]==2)return mt_state.clock>=(U32)p[1];
    /* Resource conditions read only the current owner's available cash, excluding unpaid order balances. */
    if(p[0]==6)return mt_host_cash(p[1]==-2?mt_host_human():p[1])>=p[2];
    return count_matches(p,p[0]);
}

/* While the same airstrike batch is active, repeated rules must not reset initial delay or target sequence. */
static void airstrikes(const I32 *a) {
    for(int who=1;who<=6;who++) {
        if(who==mt_host_human() || (a[1]!=-1 && who!=a[1]))continue;
        if(a[1]==-1 && !mt_host_is_ai(who))continue;
        Air *row=&mt_state.air[who];int same=row->enabled!=0;
        for(int j=0;j<4;j++)if(row->values[j]!=(U16)a[j+2])same=0;
        if(same && a[2]>0 && mt_host_airstrike_pending(who))continue;
        row->enabled=1;
        for(int j=0;j<4;j++)row->values[j]=(U16)a[j+2];
        mt_host_airstrike(who,a[2],a[3]);
    }
}
void *mt_airstrike_override(int who) {
    if(mt_failed || !mt_valid || who<1 || who>6 || who==mt_host_human()
        || !mt_state.air[who].enabled)return 0;
    return mt_state.air[who].values;
}

/* Record completed action prefixes immediately; resume next tick after allocation failure or budget exhaustion. */
void mt_tick(void) {
    if(!mt_host_active() || !ensure() || mt_state.halted)return;
    if(mt_state.clock<MAX_TIME)mt_state.clock++;
    if(mt_version==2)for(int i=0;i<STATE_TIMERS;i++) {
        Timer *t=&mt_values.timers[i];if(t->started && !t->paused && t->remaining)t->remaining--;
    }
    snapshot();guard_tick();U32 attempts=32,actions=32,queued=0;
    U32 start=mt_version==2?mt_values.next:0;
    for(U32 step=0;step<mt_state.rules;step++) {
        U32 i=start+step;if(i>=mt_state.rules)i-=mt_state.rules;
        U32 *r=mt_rules[i];Progress *s=&mt_state.rule[i];
        if(!(r[1]&1) || (!(r[1]&2) && s->runs) || mt_state.clock<s->due)continue;
        if(mt_version==2 && mt_values.waiting[i]) {
            if(mt_state.clock<mt_values.wake[i])continue;
            mt_values.waiting[i]=mt_values.wake[i]=0;
        }
        if(!s->latched) {
            U32 j=0;for(;j<r[3];j++)if(!matches((I32 *)(r+8+j*8)))break;
            if(j!=r[3])continue;
            s->latched=1;
        }
        while(s->action<r[4]) {
            if(!actions){if(mt_version==2)mt_values.next=(i+1)%mt_state.rules;return;}
            I32 *a=(I32 *)(r+8+(r[3]+s->action)*8);
            if(a[0]==1) {
                while(s->spawn<(U32)a[3]) {
                    if(!attempts){if(mt_version==1)return;break;}
                    if(!mt_snapshot_ok || mt_nodes+queued>=MAX_ENTITIES)break;
                    attempts--;
                    if(!mt_host_spawn(a[1]==-2?mt_host_human():a[1],a[2],a[4],a[5]))break;
                    s->spawn++;queued++;
                }
                if(s->spawn!=(U32)a[3])break;
            } else if(a[0]==2)airstrikes(a);
            else if(a[0]==111) {
                /* Only this action checks its condition every tick; advance when the condition is released. */
                if(!mt_snapshot_ok || guard_conditions(i))break;
            }
            else if(a[0]==9)mt_convoy_started=1;
            else if(a[0]>=106 && a[0]<=108) {if(!engine_action(a))break;}
            else if(a[0]==109 || a[0]==110)mh_change(a,i);
            else if(a[0]>=101)state_action(a,i);
            else {
                /* Remain at the same action until its target is reached, without repeating successful spawns. */
                if(a[0]>=5 && !count_matches(a,(a[0]==5 || a[0]==7)?3:4))break;
                mt_state.pending=(a[0]==3 || a[0]==5 || a[0]==6)?1:2;mt_state.halted=1;
            }
            s->spawn=0;s->action++;actions--;
            if(mt_state.halted)return;
            if(mt_version==2 && mt_values.waiting[i])break;
        }
        if(s->action==r[4] && !(mt_version==2 && mt_values.waiting[i])) {
            if(s->runs<MAX_TIME)s->runs++;
            s->action=s->spawn=s->latched=0;
            s->due=r[2]>MAX_TIME-mt_state.clock?MAX_TIME:mt_state.clock+r[2];
            if((r[1]&2) && s->due==mt_state.clock)s->due=MAX_TIME;
        }
        if(mt_version==2 && (!actions || !attempts))mt_values.next=(i+1)%mt_state.rules;
    }
}

/* Restore save blocks atomically after checking the full map fingerprint and execution cursors. */
static int saved_valid(const Saved *v) {
    if(v->magic!=mt_state.magic || v->version!=mt_version || v->bytes!=sizeof(Saved)
        || v->fingerprint!=mt_state.fingerprint || v->rules!=mt_state.rules
        || v->clock>MAX_TIME || v->pending>2 || v->halted>1 || (v->pending && !v->halted)
        || v->checksum!=checksum(v,sizeof(Saved)-4))return 0;
    for(U32 i=0;i<64;i++) {
        const Progress *s=&v->rule[i];
        if(i>=v->rules) {for(int k=0;k<8;k++)if(((const U32 *)s)[k])return 0;continue;}
        U32 *r=mt_rules[i];
        if(s->runs>MAX_TIME || (!(r[1]&2) && s->runs>1) || s->due>MAX_TIME
            || s->latched>1 || s->reserved[0] || s->reserved[1] || s->reserved[2]
            || s->action>r[4] || (!s->latched && (s->action || s->spawn)))return 0;
        if(s->spawn) {
            if(s->action>=r[4])return 0;
            I32 *a=(I32 *)(r+8+(r[3]+s->action)*8);
            if(a[0]!=1 || s->spawn>=(U32)a[3])return 0;
        }
        if(s->action==r[4] && (!s->latched || (!v->halted && !(mt_version==2 && r[8+(r[3]+s->action-1)*8]==105))))return 0;
    }
    for(int i=0;i<7;i++) {
        if(v->air[i].enabled>1 || ((i==0 || i==mt_host_human()) && v->air[i].enabled))return 0;
        if(!v->air[i].enabled)for(int j=0;j<4;j++)if(v->air[i].values[j])return 0;
    }
    return 1;
}
int mt_save(void *handle) {
    if(!ap_save(handle))return 0;
    if(!ensure())return mt_failed?0:1;
    mt_state.checksum=checksum(&mt_state,sizeof(Saved)-4);
    if(!mt_host_write(&mt_state,sizeof(Saved),handle))return 0;
    if(mt_version==2) {
        mt_values.checksum=checksum(&mt_values,sizeof(StateValues)-4);
        if(!mt_host_write(&mt_values,sizeof(StateValues),handle))return 0;
    }
    return targets_write(handle);
}
int mt_load(void *handle) {
    if(!ap_load(handle))return 0;
    if(!ensure())return mt_failed?0:1;
    if(!mt_host_read(&mt_staging,sizeof(Saved),handle) || !saved_valid(&mt_staging)
        || (mt_version==2 && (!mt_host_read(&mt_values_staging,sizeof(StateValues),handle) || !state_values_valid(&mt_values_staging,&mt_staging)))
        || !targets_read(handle)) {
        mt_load_failed();return 0;
    }
    copy_words(&mt_state,&mt_staging,sizeof(Saved));
    if(mt_version==2)copy_words(&mt_values,&mt_values_staging,sizeof(StateValues));
    clear_words(mt_guard_units,sizeof(mt_guard_units));
    clear_words(mt_guard_active,sizeof(mt_guard_active));
    restore_convoy();return 1;
}
