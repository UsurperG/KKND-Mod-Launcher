/* Use the same pointer-free map-global state layout for both editions. */
#define STATE_SWITCHES 256
#define STATE_VARIABLES 256
#define STATE_TIMERS 64
typedef struct { U32 remaining,started,paused; } Timer;
typedef struct {
    U32 magic,version,bytes,fingerprint,next;
    U32 switches[STATE_SWITCHES],variables[STATE_VARIABLES];
    Timer timers[STATE_TIMERS];
    U32 waiting[MAX_RULES],wake[MAX_RULES];
    U32 checksum;
} StateValues;
static StateValues mt_values,mt_values_staging;
static U32 mt_version;
static int compare_value(U32 actual,I32 comparison,U32 expected) {
    return comparison==0?actual>=expected:comparison==1?actual<=expected:actual==expected;
}
static int state_condition_valid(const I32 *p) {
    if(mt_version!=2)return 0;
    if(p[0]==101)return zero_tail(p,1);
    if(p[0]==103)return p[1]>=0 && p[1]<STATE_SWITCHES && (p[2]==0 || p[2]==1) && zero_tail(p,3);
    if(p[0]==102 || p[0]==104)return p[1]>=0 && p[1]<(p[0]==102?STATE_VARIABLES:STATE_TIMERS)
        && p[2]>=0 && p[2]<=2 && p[3]>=0 && zero_tail(p,4);
    if(p[0]==105)return ((p[1]>=1 && p[1]<=6) || p[1]==-2) && p[2]>=0 && p[2]<=2 && p[3]>=0 && zero_tail(p,4);
    if(p[0]==107)return p[1]>=0 && p[1]<=2 && p[2]>=0 && zero_tail(p,3);
    return 0;
}
static int state_action_valid(const I32 *p) {
    if(mt_version!=2)return 0;
    if(p[0]==101)return p[1]>=0 && p[1]<STATE_SWITCHES && p[2]>=0 && p[2]<=2 && zero_tail(p,3);
    if(p[0]==102)return p[1]>=0 && p[1]<STATE_VARIABLES && p[2]>=0 && p[2]<=2 && p[3]>=0 && zero_tail(p,4);
    if(p[0]==103)return p[1]>=0 && p[1]<STATE_TIMERS && p[2]>=0 && zero_tail(p,3);
    if(p[0]==104)return p[1]>=0 && p[1]<STATE_TIMERS && (p[2]==0 || p[2]==1) && zero_tail(p,3);
    if(p[0]==105)return p[1]>=0 && zero_tail(p,2);
    return 0;
}
static int state_matches(const I32 *p) {
    if(p[0]==101)return 0;
    if(p[0]==102)return compare_value(mt_values.variables[p[1]],p[2],p[3]);
    if(p[0]==103)return mt_values.switches[p[1]]==(U32)p[2];
    if(p[0]==104) {
        Timer *t=&mt_values.timers[p[1]];
        return t->started && compare_value(t->remaining,p[2],p[3]);
    }
    if(p[0]==105) {
        int cash=mt_host_cash(p[1]==-2?mt_host_human():p[1]);
        return cash>=0 && compare_value(cash,p[2],p[3]);
    }
    return compare_value(mt_state.clock,p[1],p[2]);
}
static void state_action(const I32 *p,U32 index) {
    if(p[0]==101)mt_values.switches[p[1]]=p[2]==2?!mt_values.switches[p[1]]:(U32)p[2];
    else if(p[0]==102) {
        U32 old=mt_values.variables[p[1]],value=p[3];
        /* Saturate at both limits to prevent sign reversal when adding or subtracting large values. */
        mt_values.variables[p[1]]=p[2]==0?value:p[2]==1?(value>MAX_TIME-old?MAX_TIME:old+value):(value>old?0:old-value);
    } else if(p[0]==103) {
        Timer *t=&mt_values.timers[p[1]];t->started=1;t->paused=0;t->remaining=p[2];
    } else if(p[0]==104) {
        Timer *t=&mt_values.timers[p[1]];if(t->started)t->paused=p[2];
    } else if(p[1]) {
        /* Waiting pauses only the current rule; other rules and the map clock continue. */
        mt_values.waiting[index]=1;
        mt_values.wake[index]=(U32)p[1]>MAX_TIME-mt_state.clock?MAX_TIME:mt_state.clock+(U32)p[1];
    }
}
static int state_values_valid(const StateValues *v,const Saved *saved) {
    if(v->magic!=0x5654314bU || v->version!=1 || v->bytes!=sizeof(StateValues)
        || v->fingerprint!=saved->fingerprint || (saved->rules?v->next>=saved->rules:v->next!=0)
        || v->checksum!=checksum(v,sizeof(StateValues)-4))return 0;
    for(int i=0;i<STATE_SWITCHES;i++)if(v->switches[i]>1)return 0;
    for(int i=0;i<STATE_VARIABLES;i++)if(v->variables[i]>MAX_TIME)return 0;
    for(int i=0;i<STATE_TIMERS;i++) {
        const Timer *t=&v->timers[i];
        if(t->remaining>MAX_TIME || t->started>1 || t->paused>1 || (!t->started && (t->remaining || t->paused)))return 0;
    }
    for(int i=0;i<MAX_RULES;i++) {
        if(v->waiting[i]>1 || v->wake[i]>MAX_TIME || (!v->waiting[i] && v->wake[i]))return 0;
        if(i<(int)saved->rules && saved->rule[i].action==mt_rules[i][4] && !saved->halted && !v->waiting[i])return 0;
        if(v->waiting[i] && (i>=(int)saved->rules || !saved->rule[i].latched || !saved->rule[i].action))return 0;
        if(v->waiting[i]) {
            U32 *r=mt_rules[i];
            if(r[8+(r[3]+saved->rule[i].action-1)*8]!=105)return 0;
        }
    }
    return 1;
}
