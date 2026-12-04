/* Restore flag guarding from the current action and conditions; do not save entity pointers or temporary assignments. */
extern int mt_host_guard_ai(int who);
static int matches(const I32 *p);
typedef struct {U32 *entity,serial,rule,type;I32 owner,x,y;U32 sent;} GuardUnit;
static GuardUnit mt_guard_units[MAX_ENTITIES];
static U32 mt_guard_active[MAX_RULES],mt_guard_count[MAX_RULES],mt_guard_recruit[MAX_RULES],mt_guard_present;
static const I32 *guard_clause(U32 i) {
    U32 *r=mt_rules[i];Progress *s=&mt_state.rule[i];
    if(!(r[1]&1) || !s->latched || s->action>=r[4])return 0;
    const I32 *a=(I32 *)(r+8+(r[3]+s->action)*8);
    return a[0]==111?a:0;
}
static int guard_conditions(U32 i) {
    U32 *r=mt_rules[i];
    for(U32 j=0;j<r[3];j++)if(!matches((I32 *)(r+8+j*8)))return 0;
    return 1;
}
static void guard_reset(void) {
    clear_words(mt_guard_units,sizeof(mt_guard_units));
    clear_words(mt_guard_active,sizeof(mt_guard_active));
    clear_words(mt_guard_count,sizeof(mt_guard_count));mt_guard_present=0;
    clear_words(mt_guard_recruit,sizeof(mt_guard_recruit));
}
static int guard_valid(const I32 *p) {
    if(mt_version!=2 || p[1]<1 || p[1]>6 || p[3]<1 || p[3]>32 || p[4]<0 || p[4]>16
        || !zero_tail(p,5) || !engine_area(p[2]))return 0;
    mt_engine_uses_areas=1;mt_guard_present=1;return 1;
}
static int guard_eligible(Observed *o) {
    if(!o->sprite || !o->serial || o->type<0 || o->type>78 || !mt_host_order_eligible(o->entity))return 0;
    /* Preserve reservations left by the original generator even after the wait counter reaches zero. */
    if((o->entity[0x124/4]&0x80) || o->entity[0x12c/4])return 0;
    U32 *stats=(U32 *)o->entity[0x18/4];
    if((I32)stats[0x24/4]<=0)return 0;
    U32 *turret=(U32 *)stats[0x44/4],*weapon=turret?(U32 *)turret[0x20/4]:0;
    if(!weapon)weapon=(U32 *)stats[0x48/4];
    /* Exclude unarmed transports and mobile headquarters from troop counts. */
    return weapon && (weapon[0x14/4] || weapon[0x18/4] || weapon[0x1c/4]);
}
static Observed *guard_observed(GuardUnit *g) {
    for(U32 j=0;j<mt_observed_count;j++) {
        Observed *o=&mt_observed[j];
        if(o->entity==g->entity && o->serial==g->serial && o->owner==g->owner && (U32)o->type==g->type)return o;
    }
    return 0;
}
static int guard_taken(Observed *o) {
    for(U32 j=0;j<MAX_ENTITIES;j++)if(mt_guard_units[j].entity==o->entity && mt_guard_units[j].serial==o->serial)return 1;
    return 0;
}
static unsigned long long guard_distance(int x,int y,int a,int b) {
    long long dx=x-a,dy=y-b;return dx*dx+dy*dy;
}
static int guard_clip(int n,int limit){return n<16?16:n>=limit-16?limit-17:n;}
static void guard_order(GuardUnit *g,Observed *o,const I32 *a,U32 ordinal) {
    TriggerArea *area=engine_area(a[2]);if(!area)return;
    int margin=a[4]*32,left=guard_clip(area->left-margin,mt_host_width()),top=guard_clip(area->top-margin,mt_host_height());
    int right=guard_clip(area->right+margin-1,mt_host_width()),bottom=guard_clip(area->bottom+margin-1,mt_host_height());
    int inside=o->x>=left && o->x<=right && o->y>=top && o->y<=bottom;
    Observed *target=0;unsigned long long nearest=~0ULL;
    U32 *stats=(U32 *)o->entity[0x18/4];I32 sight=(I32)stats[0x20/4];
    if(sight<0)sight=0;if(sight>2048)sight=2048;
    /* Target only ground enemies within the guards' own visible area; do not use map-wide observation for attacks. */
    if(inside)for(U32 j=0;j<mt_observed_count;j++) {
        Observed *t=&mt_observed[j];
        if(!t->sprite || t->type==42 || t->type==43 || t->type==44 || t->type==45
            || t->x<left || t->x>right || t->y<top || t->y>bottom || !mt_host_hostile(o->owner,t->owner))continue;
        unsigned long long d=guard_distance(o->x,o->y,t->x,t->y);
        if(d>(unsigned long long)sight*sight)continue;
        if(d<nearest || (d==nearest && target && t->serial<target->serial)){target=t;nearest=d;}
    }
    U32 *e=o->entity;
    if(target) {
        if(e[0xdc/4]!=2 || e[0xe0/4]!=(U32)target->entity || e[0xec/4]!=target->serial)
            mt_host_order(e,0x5f3,target->entity,0,0);
        g->sent=1;return;
    }
    int x=area->left+16+(int)(ordinal%4)*(area->right-area->left-32)/3;
    int y=area->top+(area->bottom-area->top)/2;
    /* Half the force guards inside the region while the rest patrol its four corners; a single unit patrols. */
    if(inside && (a[3]==1 || (ordinal&1))) {
        U32 phase=(mt_state.clock/480+ordinal)%4;
        x=(phase==0 || phase==3)?left:right;y=phase<2?top:bottom;
    }
    x=guard_clip(x,mt_host_width());y=guard_clip(y,mt_host_height());
    if(guard_distance(o->x,o->y,x,y)<=256 && e[0xdc/4]!=2)return;
    if(!g->sent || e[0xdc/4]!=1 || g->x!=x || g->y!=y) {
        mt_host_order(e,0x5f4,0,x,y);g->x=x;g->y=y;g->sent=1;
    }
}
static void guard_tick(void) {
    if(!mt_guard_present)return;
    /* Apply condition release and ownership changes independently of command intervals or other rules' execution budgets. */
    for(U32 i=0;i<mt_state.rules;i++) {
        const I32 *a=guard_clause(i);mt_guard_count[i]=0;
        mt_guard_recruit[i]=!mt_guard_active[i] || (mt_state.clock+i)%30==0;
        mt_guard_active[i]=mt_snapshot_ok && a && guard_conditions(i) && mt_host_guard_ai(a[1]);
    }
    for(U32 j=0;j<MAX_ENTITIES;j++) {
        GuardUnit *g=&mt_guard_units[j];if(!g->entity)continue;
        Observed *o=guard_observed(g);
        if(!mt_guard_active[g->rule] || !o || !guard_eligible(o)){mt_guard_recruit[g->rule]=1;clear_words(g,sizeof(*g));continue;}
        mt_guard_count[g->rule]++;
    }
    if(!mt_snapshot_ok)return;
    U32 budget=32;
    /* Limit new troop assignments and commands, rotating rule order so many AIs all receive turns. */
    for(U32 step=0;step<mt_state.rules && budget;step++) {
        U32 i=(mt_state.clock+step)%mt_state.rules;if(!mt_guard_active[i])continue;
        const I32 *a=guard_clause(i);TriggerArea *area=engine_area(a[2]);
        while(mt_guard_recruit[i] && mt_guard_count[i]<(U32)a[3] && budget) {
            Observed *best=0;unsigned long long distance=~0ULL;
            for(U32 j=0;j<mt_observed_count;j++) {
                Observed *o=&mt_observed[j];if(o->owner!=a[1] || !guard_eligible(o) || guard_taken(o))continue;
                unsigned long long d=guard_distance(o->x,o->y,(area->left+area->right)/2,(area->top+area->bottom)/2);
                if(d<distance || (d==distance && best && o->serial<best->serial)){best=o;distance=d;}
            }
            if(!best)break;
            for(U32 j=0;j<MAX_ENTITIES;j++)if(!mt_guard_units[j].entity) {
                GuardUnit *g=&mt_guard_units[j];g->entity=best->entity;g->serial=best->serial;g->rule=i;g->type=best->type;g->owner=best->owner;
                guard_order(g,best,a,mt_guard_count[i]++);budget--;break;
            }
        }
        U32 ordinal=0;
        for(U32 j=0;j<MAX_ENTITIES && budget;j++) {
            GuardUnit *g=&mt_guard_units[j];if(!g->entity || g->rule!=i)continue;
            if((mt_state.clock+j)%30==0){guard_order(g,guard_observed(g),a,ordinal);budget--;}
            ordinal++;
        }
    }
}
/* Hold only verified original AI strategy calls; forward firing, damage and other receiver events unchanged. */
int mt_guard_stock_block(U32 *receiver,U32 event) {
    if(!mt_guard_present || !mt_valid || mt_failed || mt_state.halted || !mt_host_active()
        || (event!=0x5f3 && event!=0x5f4) || !receiver)return 0;
    U32 *e=(U32 *)receiver[0x3c/4];if(!e || e[0xc/4]!=(U32)receiver)return 0;
    for(U32 j=0;j<MAX_ENTITIES;j++) {
        GuardUnit *g=&mt_guard_units[j];
        if(g->entity==e && g->serial==e[0x130/4] && g->owner==(I32)e[0x14/4] && g->type==e[0x10/4]
            && mt_guard_active[g->rule] && mt_host_guard_ai(g->owner) && mt_host_order_eligible(e))return 1;
    }
    return 0;
}
