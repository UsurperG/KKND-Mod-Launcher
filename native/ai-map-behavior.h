/* Apply only explicit map AI settings; preserve existing production lists, payments and power fields. */
extern U32 *ab_host_asset(U32 *available),*ab_host_controller(U32 owner),*ab_host_oil(void);
extern int mt_host_guard_ai(int owner);
extern int ab_host_override(U32 owner,U32 channel),ab_host_quote(U32 type,U32 owner),ab_host_cap(U32 type);
extern int ab_host_fit(U32 *item),ab_host_gate(U32 owner,U32 type,U32 *producer,U32 path);
extern U32 ab_host_product(U32 type),ab_host_required(U32 owner,U32 type,U32 tier),ab_host_banned(U32 bit);
extern U32 ab_host_lab_handler(void);
extern int ab_host_research_ready(void);
extern void ab_host_event(U32 *source,U32 event,U32 param,U32 *target);
#define AB_V(p,o) ((p)[(o)/4])
#define AB_P(p,o) ((U32 *)AB_V(p,o))
typedef struct {U32 magic,version,bytes,fingerprint,phase[7],lab[7],target[7],stage[7],checksum;} AiBehaviorSave;
static AiBehaviorSave ab_state,ab_staging;
static U32 ab_initialized;
typedef struct {U32 attack,priority,numerator,denominator,interval,originalTurns,priorityTurns,cashBuffer,
    reserveCycles,maxRigs,maxProducers,reserveFirst,count,actions[8];} AiBehaviorPolicy;
static int ab_policy_valid(U32 *r) {
    if(r[0]>65535 || r[1]>65535 || r[2]<1 || r[2]>100 || r[3]<1 || r[3]>100 ||
       r[4]<1 || r[4]>600 || r[5]>32 || r[6]<1 || r[6]>32 || r[7]>8388607 ||
       r[8]>16 || r[9]>32 || r[10]>16 || r[11]>1 || r[12]>8 ||
       (!r[0] && (r[2]!=1 || r[3]!=1)) || ((!r[1])!=(!r[12])))return 0;
    for(U32 i=0;i<8;i++)if(i<r[12]?(r[13+i]<1 || r[13+i]>4):r[13+i]!=0)return 0;
    return 1;
}
static U32 *ab_config(void) {
    if(!mt_host_offline())return 0;
    U32 bytes=0,*p=ab_host_asset(&bytes);
    if(!p || bytes<72 || p[0]!=0x4241314bU || p[3])return 0;
    if(p[1]==1) {
        if(p[2]!=72 || p[4] || p[5])return 0;
        for(U32 i=1;i<=6;i++)if(p[4+i*2]>2 || p[5+i*2]>4)return 0;
    } else if(p[1]==2) {
        if(bytes<604 || p[2]!=604)return 0;
        for(U32 i=0;i<21;i++)if(p[4+i])return 0;
        for(U32 i=1;i<=6;i++)if(!ab_policy_valid(p+4+i*21))return 0;
    } else return 0;
    return p;
}
/* Keep v1 behavior unchanged; v2 executes stored action order and values without branching on personality names. */
static int ab_policy(U32 owner,AiBehaviorPolicy *out) {
    U32 *p=ab_config();if(!p || owner<1 || owner>6)return 0;
    if(p[1]==2){copy_words(out,p+4+owner*21,sizeof(*out));return 1;}
    static const U32 actions[5][4]={{0,0,0,0},{1,4,2,3},{2,4,1,3},{3,4,1,2},{4,1,2,3}};
    clear_words(out,sizeof(*out));out->attack=p[4+owner*2];out->priority=p[5+owner*2];
    out->numerator=out->attack==2?2:1;out->denominator=out->attack==1?2:1;
    out->interval=10;out->priorityTurns=1;out->cashBuffer=1000;out->maxRigs=4;out->maxProducers=2;
    out->reserveFirst=out->priority==4;out->reserveCycles=out->reserveFirst?2:0;out->count=out->priority?4:0;
    for(U32 i=0;i<out->count;i++)out->actions[i]=actions[out->priority][i];return 1;
}
static void ab_reset(void) {ab_initialized=0;clear_words(&ab_state,sizeof(ab_state));}
static int ab_ensure(void) {
    U32 *p=ab_config();if(!p)return 0;U32 hash=checksum(p,p[2]);
    if(!ab_initialized || ab_state.fingerprint!=hash) {
        ab_reset();ab_state.magic=0x5342314bU;ab_state.version=2;ab_state.bytes=sizeof(ab_state);
        ab_state.fingerprint=hash;ab_initialized=1;
    }
    return 1;
}
static U32 ab_owner(U32 *ai) {
    if(!ai || !mt_host_active())return 0;U32 owner=AB_V(ai,0x2a0);
    return owner>=1 && owner<=6 && mt_host_guard_ai((int)owner) && ab_host_controller(owner)==ai?owner:0;
}
/* Adjust only the attack comparison operand; preserve original threat checks, retreat and defense orders. */
I32 ab_threshold(U32 *ai,I32 original) {
    AiBehaviorPolicy policy;
    U32 owner=ab_owner(ai);if(!owner || ab_host_override(owner,2))return original;
    if(!ab_policy(owner,&policy) || original<0 || !policy.attack)return original;
    /* A zero threshold still requires one positive power unit; keep small groups above that minimum. */
    if(!original)original=1;
    U32 major=(U32)original/policy.denominator,minor=(U32)original%policy.denominator;
    if(major>0x7fffffffU/policy.numerator)return 0x7fffffff;
    U32 result=major*policy.numerator,tail=(minor*policy.numerator+policy.denominator-1)/policy.denominator;
    return result>0x7fffffffU-tail?0x7fffffff:(I32)(result+tail);
}
static int ab_live(U32 *e,U32 owner) {
    return e && !AB_V(e,0x8c) && (I32)AB_V(e,0x90)>0 && AB_V(e,0x130) &&
        AB_V(e,0x14)==owner && AB_V(e,0x5c) && AB_V(e,0x0c);
}
static U32 *ab_find(U32 owner,U32 id) {
    U32 *end=mt_host_sentinel(),*e=mt_host_head();
    for(U32 i=0;e && e!=end && i<MAX_ENTITIES;i++,e=(U32 *)e[0])
        if(AB_V(e,0x130)==id && ab_live(e,owner))return e;
    return 0;
}
static U32 ab_count(U32 owner,U32 type,U32 **first) {
    U32 *end=mt_host_sentinel(),*e=mt_host_head(),count=0;
    for(U32 i=0;e && e!=end && i<MAX_ENTITIES;i++,e=(U32 *)e[0])
        if(ab_live(e,owner) && AB_V(e,0x10)==type && AB_V(e,0x20)) {
            if(first && !*first)*first=e;count++;
        }
    return count;
}
static int ab_pool(U32 *ai,U32 *node) {
    U32 base=AB_V(ai,0x310),value=(U32)node;
    return base && value>=base && value-base<36*64 && (value-base)%36==0;
}
static int ab_pending(U32 *ai,U32 type) {
    for(U32 j=0;j<2;j++) {
        U32 *head=ai+(j?0x318:0x2ec)/4,*p=(U32 *)head[0];
        for(U32 i=0;p && p!=head && i<64;i++,p=(U32 *)p[0]) {
            if(!ab_pool(ai,p))return 1;
            if(AB_V(p,0xc)==type)return 1;
        }
    }
    U32 *s=AB_P(ai,0x358),*e=s?AB_P(s,0x3c):0;
    return e && AB_V(e,0x10)==type;
}
/* Reserve ongoing original payments first; never deduct costs directly or create free entities. */
static I32 ab_free(U32 *ai,U32 owner) {
    I32 cash=mt_host_cash((int)owner),cost=(I32)AB_V(ai,0x34c);if(cash<=0)return 0;
    if(cost>0){if(cost>=cash)return 0;cash-=cost;}
    U32 *head=ai+0x78/4,*p=(U32 *)head[0];
    for(U32 i=0;p && p!=head && i<32;i++,p=(U32 *)p[0]) {
        cost=(I32)AB_V(p,0xc);if(cost>0){if(cost>=cash)return 0;cash-=cost;}
    }
    U32 *end=mt_host_sentinel(),*e=mt_host_head();
    for(U32 i=0;e && e!=end && i<MAX_ENTITIES;i++,e=(U32 *)e[0])
        if(ab_live(e,owner) && AB_V(e,0x10)>=65 && AB_V(e,0x10)<=66 && AB_V(e,0x20)) {
            cost=(I32)AB_V(AB_P(e,0x20),8);if(cost>0){if(cost>=cash)return 0;cash-=cost;}
        }
    return cash;
}
static int ab_point(I32 x,I32 y) {return x>=0 && y>=0 && (x>>8)<mt_host_width() && (y>>8)<mt_host_height();}
static U32 *ab_producer(U32 owner,U32 type) {
    U32 row=ab_host_product(type);if(!row || ab_host_banned(row>>24))return 0;
    U32 producer=(row>>8)&255,required=ab_host_required(owner,type,(row>>16)&255);
    if(required<1 || required>5)return 0;
    U32 *end=mt_host_sentinel(),*e=mt_host_head();
    for(U32 i=0;e && e!=end && i<MAX_ENTITIES;i++,e=(U32 *)e[0])
        if(ab_live(e,owner) && AB_V(e,0x10)==producer && AB_V(e,0x20) &&
            AB_V(AB_P(e,0x20),4)>=required && ab_host_gate(owner,type,e,3))return e;
    return 0;
}
/* Reserve the next two production costs using current lists and actual facilities. */
static I32 ab_army_reserve(U32 *ai,U32 owner,U32 cycles) {
    if(!cycles)return 0;
    U32 *head=ai+0x260/4,*p=(U32 *)head[0],maximum[5]={0,0,0,0,0};
    for(U32 n=0;p && p!=head && n<32;n++,p=(U32 *)p[0])for(U32 i=0;ap_types[i]!=255;i++)if(ap_kinds[i]==p[2]) {
        U32 type=ap_types[i],row=ab_host_product(type),producer=(row>>8)&255;
        if(producer<58 || producer>62 || !ab_producer(owner,type))break;
        I32 cost=ab_host_quote(type,owner);if(cost>0 && cost<=8388607 && (U32)cost>maximum[producer-58])maximum[producer-58]=(U32)cost;
        break;
    }
    U32 total=0;
    for(U32 i=0;i<5;i++) {
        U32 count=ab_count(owner,58+i,0),amount=maximum[i];
        if(count>32 || amount>8388607 || (amount && count>8388607/(amount*cycles)))return 8388607;
        total+=count*amount*cycles;if(total>8388607)return 8388607;
    }
    return (I32)total;
}
/* Add only plans to the original fixed pool; original AI handles placement, spawning and installment payments. */
static int ab_queue(U32 *ai,U32 owner,U32 type,I32 x,I32 y,int mobile,I32 free,const AiBehaviorPolicy *policy) {
    I32 cost=ab_host_quote(type,owner);
    if(cost<=0 || cost>8388607 || free<cost+(I32)policy->cashBuffer || !ab_point(x,y) || !ab_producer(owner,type) || ab_pending(ai,type))return 0;
    if(AB_V(ai,0x358) || AB_P(ai,0x2ec)!=ai+0x2ec/4 || AB_P(ai,0x318)!=ai+0x318/4)return 0;
    U32 item[9]={0,0,0,type,(U32)x,(U32)y,0,0,0};
    if(!mobile && (!ab_host_fit(item) || !ab_point((I32)item[4],(I32)item[5])))return 0;
    U32 *p=AB_P(ai,0x314),*head=ai+(mobile?0x318:0x2ec)/4,*first=(U32 *)head[0];
    if(!ab_pool(ai,p) || !first || (first!=head && !ab_pool(ai,first)))return 0;
    AB_V(ai,0x314)=p[0];copy_words(p,item,36);
    p[0]=(U32)first;p[1]=(U32)head;first[1]=(U32)p;head[0]=(U32)p;return 1;
}
static int ab_build(U32 *ai,U32 owner,U32 type,I32 x,I32 y,I32 free,const AiBehaviorPolicy *policy) {
    static const I32 dx[8]={1,1,0,-1,-1,-1,0,1},dy[8]={0,1,1,1,0,-1,-1,-1};
    for(U32 i=0;i<24;i++) {U32 side=(i+owner+type)&7;I32 radius=(3+i/8)*8192;
        if(ab_queue(ai,owner,type,x+dx[side]*radius,y+dy[side]*radius,0,free,policy))return 1;}
    return 0;
}
static void ab_forget(U32 owner) {ab_state.lab[owner]=ab_state.target[owner]=ab_state.stage[owner]=0;}
/* Use original research events and payments; check the actual laboratory, facility and map cap. */
static int ab_research(U32 owner,I32 free,const AiBehaviorPolicy *policy) {
    if(!ab_host_research_ready())return 0;
    U32 *old=ab_find(owner,ab_state.lab[owner]);
    if(old && AB_V(old,0x20) && (I32)AB_V(AB_P(old,0x20),8)>0)return 0;
    ab_forget(owner);if(free<(I32)policy->cashBuffer+300)return 0;
    U32 *lab=0,*target=0,*end=mt_host_sentinel(),*e=mt_host_head();
    for(U32 i=0;e && e!=end && i<MAX_ENTITIES;i++,e=(U32 *)e[0]) {
        if(!ab_live(e,owner) || !AB_V(e,0x20))continue;
        U32 type=AB_V(e,0x10),stage=AB_V(AB_P(e,0x20),4),*script=AB_P(e,0xc);
        if(type>=65 && type<=66 && AB_V(script,0x34)==ab_host_lab_handler() && !AB_V(AB_P(e,0x20),8))lab=e;
        if(type>=58 && type<=62 && stage>=1 && stage<5 && (I32)stage<ab_host_cap(type) &&
            (!target || stage<AB_V(AB_P(target,0x20),4)))target=e;
    }
    if(!lab || !target)return 0;
    ab_state.lab[owner]=AB_V(lab,0x130);ab_state.target[owner]=AB_V(target,0x130);ab_state.stage[owner]=AB_V(AB_P(target,0x20),4)+1;
    ab_host_event(0,0x608,(U32)target,AB_P(lab,0xc));
    if((I32)AB_V(AB_P(lab,0x20),8)<=0){ab_forget(owner);return 0;}return 1;
}
int ab_research_complete(U32 *script,U32 id) {
    if(!script || !ab_ensure())return 0;U32 *lab=AB_P(script,0x3c);if(!lab)return 0;
    U32 owner=AB_V(lab,0x14);
    if(owner<1 || owner>6 || ab_state.lab[owner]!=AB_V(lab,0x130) || !ab_state.target[owner])return 0;
    U32 *target=ab_find(owner,id);
    if(ab_live(lab,owner) && id==ab_state.target[owner] && target && AB_V(target,0x20) &&
        AB_V(AB_P(target,0x20),4)+1==ab_state.stage[owner] && (I32)ab_state.stage[owner]<=ab_host_cap(AB_V(target,0x10)))
        ab_host_event(script,0x607,0,AB_P(target,0xc));
    ab_forget(owner);return 1;
}
static int ab_expand(U32 *ai,U32 owner,U32 evolved,I32 x,I32 y,I32 free,const AiBehaviorPolicy *policy) {
    U32 type=21+evolved;if(ab_count(owner,46+evolved,0)>=policy->maxRigs || ab_count(owner,type,0) || ab_pending(ai,type))return 0;
    U32 *head=ab_host_oil(),*p=head?(U32 *)head[0]:0,*best=0;I32 bestDistance=0x7fffffff;
    for(U32 i=0;p && p!=head && i<256;i++,p=(U32 *)p[0]) {
        U32 *sprite=AB_P(p,8),*rig=AB_P(p,0x10);
        if(!sprite || (I32)AB_V(p,0xc)<=0 || (rig && !AB_V(rig,0x8c) && AB_V(rig,0x130)==AB_V(p,0x14)))continue;
        I32 px=(I32)sprite[4],py=(I32)sprite[5];if(!ab_point(px,py))continue;
        I32 dx=(px-x)>>13,dy=(py-y)>>13,distance=dx*dx+dy*dy;
        if(distance<bestDistance){best=p;bestDistance=distance;}
    }
    return best && ab_queue(ai,owner,type,(I32)AB_P(best,8)[4],(I32)AB_P(best,8)[5],1,free,policy);
}
static int ab_facilities(U32 *ai,U32 owner,U32 evolved,I32 x,I32 y,I32 free,const AiBehaviorPolicy *policy) {
    U32 kinds[3]={58+evolved,60+evolved,evolved?62:58};
    for(U32 i=0;i<(evolved?3U:2U);i++)if(ab_count(owner,kinds[i],0)<policy->maxProducers && ab_build(ai,owner,kinds[i],x,y,free,policy))return 1;
    return 0;
}
/* Timing and action order are data; original turns retain normal decisions and priority turns add at most one legal plan. */
void ab_tick(U32 *ai) {
    if(!ab_ensure())return;U32 owner=ab_owner(ai);AiBehaviorPolicy policy;
    if(!owner || !ab_policy(owner,&policy) || !policy.count)return;
    if(ab_host_override(owner,0) || ab_host_override(owner,1) || ab_host_override(owner,2))return;
    U32 phase=ab_state.phase[owner]+1,total=policy.interval*(policy.originalTurns+policy.priorityTurns);
    ab_state.phase[owner]=phase==total?0:phase;
    if(phase%policy.interval || phase<=policy.interval*policy.originalTurns)return;
    U32 evolved=AB_V(ai,0x2a4)==2;if(AB_V(ai,0x2a4)!=1 && !evolved)return;
    U32 *home=0;ab_count(owner,58+evolved,&home);if(!home)return;
    I32 x=(I32)AB_P(home,0x5c)[4],y=(I32)AB_P(home,0x5c)[5],free=ab_free(ai,owner);
    if(policy.reserveFirst) {I32 reserve=ab_army_reserve(ai,owner,policy.reserveCycles);if(free<=reserve)return;free-=reserve;}
    for(U32 i=0;i<policy.count;i++) {
        U32 action=policy.actions[i];
        if(action==1 && ab_research(owner,free,&policy))return;
        if(action==2 && ab_expand(ai,owner,evolved,x,y,free,&policy))return;
        if(action==3 && ab_facilities(ai,owner,evolved,x,y,free,&policy))return;
        if(action==4 && !ab_count(owner,65+evolved,0) && ab_build(ai,owner,65+evolved,x,y,free,&policy))return;
    }
}
static int ab_save(void *handle) {
    if(!ab_ensure())return 1;ab_state.checksum=checksum(&ab_state,sizeof(ab_state)-4);
    return mt_host_write(&ab_state,sizeof(ab_state),handle);
}
static int ab_load(void *handle) {
    if(!ab_ensure())return 1;
    if(!mt_host_read(&ab_staging,sizeof(ab_staging),handle) || ab_staging.magic!=ab_state.magic ||
        (ab_staging.version!=1 && ab_staging.version!=2) ||
        ab_staging.bytes!=sizeof(ab_staging) || ab_staging.fingerprint!=ab_state.fingerprint ||
        ab_staging.checksum!=checksum(&ab_staging,sizeof(ab_staging)-4))return 0;
    for(U32 i=0;i<=6;i++) {
        AiBehaviorPolicy policy;U32 maximum=0;
        if(i){if(!ab_policy(i,&policy))return 0;maximum=ab_staging.version==1?9:policy.interval*(policy.originalTurns+policy.priorityTurns)-1;}
        if(ab_staging.phase[i]>maximum ||
        ((!ab_staging.lab[i] || !ab_staging.target[i]) && (ab_staging.lab[i] || ab_staging.target[i] || ab_staging.stage[i])) ||
        (ab_staging.lab[i] && (ab_staging.stage[i]<2 || ab_staging.stage[i]>5)) || (!i && (ab_staging.phase[i] || ab_staging.lab[i])))return 0;
    }
    copy_words(&ab_state,&ab_staging,sizeof(ab_state));
    /* Preserve the original ten-step cycle for v1 maps and saved progress. */
    ab_state.version=2;return 1;
}
