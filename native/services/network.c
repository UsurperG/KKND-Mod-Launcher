/* Apply mod commands only on shared ticks after they return through the original player command stream. */
typedef unsigned int U;
typedef unsigned short S;
typedef unsigned char B;
typedef int I;
typedef void *P;
#define STDCALL __attribute__((stdcall))
typedef void (*Ready)(U,U);
typedef void (*Tick)(U);
typedef void (*Command)(U,U,U,U,U);
typedef U (*Hash)(void);
typedef I (*Validate)(U,U,U,U);
typedef struct { Ready ready; Tick tick; Command command; Hash hash; Validate validate; Tick decide; } Module;
typedef struct { B data[13]; } Packet;
extern U host_singleplayer,host_active,host_human,host_clock,host_slot,host_is_server;
extern B host_roster[];
extern U host_free,host_queue;
extern U host_directplay,host_local_dpid,host_milliseconds;
extern B host_session_desc[];
extern I mc_modal_owner;
extern U mc_drawing;
extern U mc_dirty;
extern U mc_oil_rng[7],mc_refund_rng[7];
extern B mc_unit_tiers[],mc_faction_by_type[];
extern B mc_survivor_products[],mc_evolved_products[];
extern U mc_tier_enabled,mc_tier_overrides[],mc_product_ban_address;
extern U host_entities,host_production_groups,host_money;
extern I mc_eval(I,I,U,U,U),nx_research_cap(U);
extern void nx_tier_sync_original(void);
extern I mc_is_active(void);
extern void mc_refresh_entities(void),mc_draw_text(const char *,I,I);
U nx_digest[8],nx_modules,nx_enabled;
U nx_lobby_modules;
U nx_lobby_extended,nx_lobby_maximum[32];
Module nx_callbacks[32];
/* This internal adapter is connected only for registered buildings and does not reuse module slots or public APIs. */
void (*nx_building_reset)(void);
I (*nx_building_capture)(P,U,P);
I (*nx_building_tick)(U);
U (*nx_building_checksum)(void);
static U status,reason,mask,leader,elapsed,tick,phase,seed;
static U hello[6],peer_seed[6],received[6],last_hash[6],rng[32],host_rng[32];
static Packet staged[6],outbox[64],approved[64];
static U pending[6],out_read,out_write,hello_sent,tx_sequence;
static U history_tick[128],history_hash[128];
static U hash_due,hash_tick,hash_value,queue_turn;
static U approved_read,approved_write,approved_sequence,committed;
typedef struct {Packet packet;U sender;} Request;
static Request requests[64];
static U request_read,request_write,reply_pending,local_pending;
static U epoch,migration,migration_mask,migration_leader,migration_acks,migration_age,proposal_sent,ack_sent;
static U lobby_valid[6],lobby_values[6],locked_valid,locked_values;
static U lobby_extra[6],locked_extra;
static U lobby_cache[20],lobby_cache_time,lobby_cache_dpid,lobby_cache_object,lobby_cached;
#define LOBBY_MAGIC 0x4b4d0101U
#define LOBBY_CHOICES 0x4b4e0000U

static U get(const B *p){return (U)p[0]|(U)p[1]<<8|(U)p[2]<<16|(U)p[3]<<24;}
static void put(B *p,U n){for(U i=0;i<4;i++)p[i]=(B)(n>>(i*8));}
static void clear(void *p,U n){B *b=p;for(U i=0;i<n;i++)b[i]=0;}
static U peers(void){U m=0;for(U i=0;i<6;i++)if(host_roster[i*28]==1)m|=1U<<i;return m;}
static I online(void){return nx_enabled && host_singleplayer==0 && host_active && host_human>=1 && host_human<=6;}
static void fail(U n){if(status!=3){reason=n;status=3;}phase=0;mc_modal_owner=-2;}
static U mix(U h,U n){return (h^n)*16777619U;}
/* Shared randomness and economic probabilities use the same generator rules with separate state per module and owner. */
static U random_next(U *state,U bound){
    U n=*state;n^=n<<13;n^=n>>17;n^=n<<5;*state=n;
    return (U)(((unsigned long long)n*bound)>>32);
}
/* Adjust only the original payment hook's payout; create no extra command or duplicate payment path. */
U nx_oil_amount(U owner,U amount,U chance){
    if(owner>6 || !amount || amount>0x7fffffffU || (!mc_is_active() && !(online() && status==2)))return amount;
    U extra=0;if(chance>10000)chance=10000;
    for(U i=0;i<amount;i++)if(random_next(&mc_oil_rng[owner],10000)<chance)extra++;
    return extra>0x7fffffffU-amount?0x7fffffffU:amount+extra;
}
U nx_refund_roll(U owner){
    if(owner>6 || (!mc_is_active() && !(online() && status==2)))return 10000;
    return random_next(&mc_refund_rng[owner],10000);
}
/* Determine multiplayer refund eligibility from shared slots' original factions and purchase lists, not local human/AI distinctions. */
void nx_collect_refund(B *out,U count,U owner){
    if(!out || count>40)return;clear(out,count);
    if(!online() || status!=2 || owner<1 || owner>6)return;
    U faction=host_roster[(owner-1)*28+2]?2:1;
    for(U type=0;type<count;type++)if(mc_unit_tiers[type] && (mc_faction_by_type[type]&faction))out[type]=4;
}
/* Tier checks use the order owner and actual facility's shared state, not local faction or selection. */
static const B *tier_product(U type){
    const B *tables[2]={mc_survivor_products,mc_evolved_products};
    for(U table=0;table<2;table++)for(const B *row=tables[table];*row!=255;row+=4)if(row[0]==type)return row;
    return 0;
}
static U field(const void *p,U offset){return *(const U *)((const B *)p+offset);}
static I tier_facility(U address,U owner,U kind,U level){
    if(!address)return 0;const void *e=(const void *)address;
    if(field(e,20)!=owner || field(e,16)!=kind || field(e,0x8c) || (I)field(e,0x90)<=0)return 0;
    U data=field(e,32);return data && (I)field((const void *)data,4)>=(I)level;
}
I nx_tier_allowed(U owner,U type,U facility){
    if(!mc_tier_enabled || type>=79 || !mc_tier_overrides[type])return 1;
    if(!online() || status!=2 || owner>6)return 0;
    const B *row=tier_product(type);if(!row)return 1;
    if(mc_product_ban_address && (*(const U *)mc_product_ban_address&(1U<<row[3])))return 0;
    U required=(U)mc_eval(row[2],row[2],type,owner,18);
    if(required>1 && nx_research_cap(row[1])<(I)required)return 0;
    if(facility)return tier_facility(facility,owner,row[1],required);
    U e=host_entities;
    for(U count=0;e && e!=(U)&host_entities && count<4096;count++,e=field((const void *)e,0))
        if(tier_facility(e,owner,row[1],required))return 1;
    return 0;
}
/* Inspect payments only for verified original production products; pass repairs, research and other payments through unchanged. */
I nx_tier_payment(U money,U product){
    if(!mc_tier_enabled || !product)return 1;
    for(U category=0;category<7;category++){
        U head=(U)&host_production_groups+category*76,group=*(U *)head;
        for(U count=0;group && group!=head && count<512;count++,group=field((const void *)group,0)){
            U end=group+20,node=*(U *)end;
            for(U item=0;node && node!=end && item<256;item++,node=field((const void *)node,0))if(node==product){
                U type=field((const void *)node,12);if(type>=79 || !mc_tier_overrides[type])return 1;
                U factory=field((const void *)group,12);if(!factory)return 0;
                U owner=field((const void *)factory,20);
                if(owner>6 || money!=(U)&host_money+owner*4)return 0;
                return nx_tier_allowed(owner,type,factory);
            }
        }
    }
    return 1;
}
/* Exclude menus and pointers from checksums; aggregate shared facility IDs and levels independently of list order. */
static U tier_fingerprint(void){
    U sum=0,count=0,e=host_entities;
    for(U limit=0;e && e!=(U)&host_entities && limit<4096;limit++,e=field((const void *)e,0)){
        U type=field((const void *)e,16);if(type<58 || type>62)continue;
        U data=field((const void *)e,32),h=mix(field((const void *)e,0x130),type);
        h=mix(h,field((const void *)e,20));h=mix(h,field((const void *)e,0x8c));
        h=mix(h,(I)field((const void *)e,0x90)>0);h=mix(h,data?field((const void *)data,4):0);
        sum+=h;count++;
    }
    return mix(sum,count);
}
static U successor(U live,U previous){for(U n=1;n<=6;n++){U i=(previous+n)%6;if(live&(1U<<i))return i;}return 6;}
/* Assign extra bits in multi-choice module declaration order, preserving the existing 32 toggles. */
static U extra_bit(U module){U rank=0;for(U i=0;i<module;i++)if(nx_lobby_extended&(1U<<i))rank++;return (nx_lobby_extended&(1U<<module)) && rank<16?1U<<rank:0;}
static U extra_mask(U valid){U bits=0;for(U i=0;i<32;i++)if(valid&(1U<<i))bits|=extra_bit(i);return bits;}
static U maximum(U module){return nx_lobby_maximum[module]?nx_lobby_maximum[module]:1;}
static I lobby_format(const U *description){return description[17]==LOBBY_MAGIC || ((description[17]&0xffff0000U)==LOBBY_CHOICES && !(description[17]&0xffffU&~extra_mask(nx_lobby_modules)));}
static U extra_value(const U *description){return (description[17]&0xffff0000U)==LOBBY_CHOICES?description[17]&0xffffU:0;}
static U setting(U module,U low,U high){return ((low>>module)&1U)|((high&extra_bit(module))?2U:0U);}

/* Extend only unused user fields in original room descriptions; preserve room name, map and host identity. */
static I lobby_read(U *description){
    U size=4096;P object=(P)host_directplay;
    if(!nx_enabled || !object || !host_local_dpid)return 0;
    U *table=*(U **)object;
    return !((I(STDCALL *)(P,P,U *))table[22])(object,description,&size) && size>=80 && size<=4096 && description[0]==80;
}
static I lobby_cached_read(void){
    if(!nx_enabled || !host_directplay || !host_local_dpid){lobby_cached=0;return 0;}
    U time=((U(STDCALL *)(void))host_milliseconds)();
    if(lobby_cached && lobby_cache_dpid==host_local_dpid && lobby_cache_object==host_directplay && time-lobby_cache_time<200)return 1;
    U description[1024];lobby_cached=0;if(!lobby_read(description))return 0;
    for(U i=0;i<20;i++)lobby_cache[i]=description[i];
    lobby_cached=1;lobby_cache_time=time;lobby_cache_dpid=host_local_dpid;lobby_cache_object=host_directplay;return 1;
}
/* Show the lobby nonmodally and determine edit rights from the actual room creator's original player ID. */
U mcn_lobby_context(void){
    if(host_active || !lobby_cached_read() || (lobby_cache[1]&0x21U))return 0;
    return 1U|(lobby_cache[16]==host_local_dpid?2U:0U);
}
I mcn_lobby_get(U module){
    if(module>=32 || !(nx_lobby_modules&(1U<<module)))return -1;
    if(online() && status==2)return locked_valid&(1U<<module)?(I)setting(module,locked_values,locked_extra):-1;
    if(!lobby_cached_read() || !lobby_format(lobby_cache) || !(lobby_cache[18]&(1U<<module)))return -1;
    U value=setting(module,lobby_cache[19],extra_value(lobby_cache));return value<=maximum(module)?(I)value:-1;
}
I mcn_lobby_set(U module,U value){
    U description[1024];
    if(host_active || module>=32 || value>maximum(module) || value>3 || !(nx_lobby_modules&(1U<<module)) || !lobby_read(description) || description[16]!=host_local_dpid || (description[1]&0x21U))return 0;
    if(description[17] && !lobby_format(description))return 0;
    if(!description[17]){
        if(description[18] || description[19])return 0;
        description[17]=LOBBY_MAGIC;
    }
    U extra=extra_value(description),bit=extra_bit(module);if(value>1 && !bit)return 0;
    if(bit)extra=(extra&~bit)|(value&2?bit:0);
    description[17]=nx_lobby_extended?LOBBY_CHOICES|extra:LOBBY_MAGIC;
    description[18]|=1U<<module;description[19]=(description[19]&~(1U<<module))|((value&1U)<<module);
    P object=(P)host_directplay;U *table=*(U **)object;
    if(((I(STDCALL *)(P,P,U))table[31])(object,description,0))return 0;
    /* Preserve extension fields when the original game reuses descriptions for starting or renaming rooms. */
    for(U i=17;i<20;i++)((U *)host_session_desc)[i]=description[i];
    lobby_cached=0;return 1;
}

/* Freeze simulation on failure; do not continue a match with only some mods disabled. */
U mcn_status(void){return online()?status:0;}
U mcn_error(void){return reason;}
U mcn_tick(void){return status==2?tick:0;}
U mcn_players(void){return mask;}
U mcn_coordinator(void){return leader+1;}
U mcn_api_version(void){return 0x00010000;}
I nx_rules_active(void){return mc_is_active() || (online() && status==2);}
I nx_draw_active(void){return mc_is_active() || online();}
void nx_reset(void){
    if(nx_building_reset)nx_building_reset();
    status=reason=mask=leader=elapsed=tick=phase=seed=0;
    out_read=out_write=hello_sent=tx_sequence=hash_due=hash_tick=hash_value=queue_turn=0;
    clear(hello,sizeof(hello));clear(peer_seed,sizeof(peer_seed));clear(received,sizeof(received));
    clear(last_hash,sizeof(last_hash));clear(rng,sizeof(rng));clear(host_rng,sizeof(host_rng));clear(pending,sizeof(pending));
    clear(history_tick,sizeof(history_tick));clear(history_hash,sizeof(history_hash));
    approved_read=approved_write=approved_sequence=committed=0;
    request_read=request_write=reply_pending=local_pending=0;
    epoch=migration=migration_mask=migration_leader=migration_acks=migration_age=proposal_sent=ack_sent=0;
    clear(lobby_valid,sizeof(lobby_valid));clear(lobby_values,sizeof(lobby_values));clear(lobby_extra,sizeof(lobby_extra));locked_valid=locked_values=locked_extra=0;lobby_cached=0;
}

/* Put only automatically host-validated results into the committed stream, without user confirmation dialogs. */
static I approve(U module,U sender,U command,U a,U b){
    Packet *p;if(approved_write-approved_read>=64)return -2;
    p=&approved[approved_write++&63];clear(p,13);p->data[0]=254;p->data[1]=(B)(32+module);
    p->data[2]=(B)command;p->data[3]=(B)sender;p->data[4]=(B)approved_sequence++;
    put(p->data+5,a);put(p->data+9,b);return 1;
}
I mcn_broadcast(U module,U command,U a,U b){
    if(!online() || status!=2 || host_slot!=leader)return 0;
    if(module>=32 || phase!=module+65 || !(nx_modules&(1U<<module)) || !command || command>255)return -1;
    return approve(module,0,command,a,b);
}

/* Under congestion, alternate normal input and mod transmission while preserving existing input order. */
static I enqueue(const B *p){
    U node=host_free;if(!node)return 0;
    if(host_queue && !queue_turn){queue_turn=1;return 0;}
    queue_turn=0;host_free=*(U *)node;*(U *)node=host_queue;
    for(U i=0;i<13;i++)((B *)node)[4+i]=p[i];host_queue=node;return 1;
}
I mcn_submit(U module,U command,U a,U b){
    Packet *p;
    if(!online() || status!=2)return 0;
    if(module>=32 || !(nx_modules&(1U<<module)) || !command || command>255)return -1;
    if(phase)return -3;
    if(out_write-out_read>=64 || local_pending>=8)return -2;
    p=&outbox[out_write++&63];clear(p,13);p->data[0]=254;p->data[1]=(B)module;p->data[2]=(B)command;
    p->data[3]=(B)tx_sequence;p->data[4]=(B)(tx_sequence>>8);tx_sequence++;
    put(p->data+5,a);put(p->data+9,b);local_pending++;return 1;
}

/* Do not consume shared randomness from display or local input paths. */
I mcn_random(U module,U bound,U *value){
    if(module>=32 || phase!=module+1 || status!=2 || !bound || !value)return 0;
    *value=random_next(&rng[module],bound);return 1;
}
I mcn_host_random(U module,U bound,U *value){
    if(module>=32 || phase!=module+65 || status!=2 || host_slot!=leader || !bound || !value)return 0;
    *value=random_next(&host_rng[module],bound);return 1;
}
void mcn_stop(U module,U error){if(module<32 && phase==module+1)fail(error>=100?error:100);}

/* Obtain the sender from the original player controller, not the payload. */
I nx_receive(void *script){
    B *p;U owner,slot;
    if(!online() || !script || !*(U *)((B *)script+60))return 0;
    owner=*(U *)(*(U *)((B *)script+60)+24);if(owner<1 || owner>6)return 0;
    slot=owner-1;extern B host_commands[];p=host_commands+slot*13;
    if(nx_building_capture && nx_building_capture(script,owner,p))return 1;
    if(p[0]!=254)return 0;
    if(!status){mask=peers();leader=0;while(leader<6 && !(mask&(1U<<leader)))leader++;status=1;}
    if(!(mask&(1U<<slot)) || pending[slot]){p[0]=0;fail(4);return 1;}
    for(U i=0;i<13;i++)staged[slot].data[i]=p[i];pending[slot]=1;p[0]=0;return 1;
}

static void accept(U slot,const B *p){
    U kind=p[1],a=get(p+5),b=get(p+9),seq=(U)p[3]|(U)p[4]<<8;
    if(kind==240){
        U part=p[2];if(status!=1 || seq!=1 || part>3 || (hello[slot]&(1U<<part)) ||
            a!=nx_digest[part*2] || b!=nx_digest[part*2+1]){fail(1);return;}
        hello[slot]|=1U<<part;return;
    }
    if(kind==241){
        if(status!=1 || seq!=1 || p[2] || hello[slot]!=15 || a!=mask) {fail(1);return;}
        hello[slot]=31;peer_seed[slot]=b;return;
    }
    /* Expose final host lobby values to preparation callbacks only after they return through the existing input stream. */
    if(kind==245){
        if(!nx_lobby_modules || status!=1 || seq!=1 || p[2] || hello[slot]!=31 || (a&~nx_lobby_modules) || (b&~a)){fail(1);return;}
        lobby_valid[slot]=a;lobby_values[slot]=b;hello[slot]=63;return;
    }
    /* Lock extension values for all participants after they pass through the host's original command stream. */
    if(kind==246){
        if(!nx_lobby_extended || status!=1 || seq!=1 || p[2] || hello[slot]!=63 || b!=nx_lobby_extended || (a&~extra_mask(lobby_valid[slot]))){fail(1);return;}
        lobby_extra[slot]=a;hello[slot]=127;return;
    }
    if(status!=2){fail(4);return;}
    /* Send succession proposals and acknowledgments through the original shared stream so everyone commits them in the same order. */
    if(kind==243){
        U next=(a&(1U<<leader))?leader:successor(a,leader);
        if(p[2] || seq!=((epoch+1)&65535) || !a || (a&~mask) || a==mask || b!=next || slot!=next || migration){fail(3);return;}
        migration=1;migration_mask=a;migration_leader=b;migration_acks=migration_age=ack_sent=0;return;
    }
    if(kind==244){
        if(!migration || p[2] || seq!=((epoch+1)&65535) || a!=migration_mask || b!=migration_leader ||
            !(a&(1U<<slot)) || (migration_acks&(1U<<slot))){fail(3);return;}
        migration_acks|=1U<<slot;return;
    }
    if(kind==242){
        if(p[2] || seq!=1 || !a || a%60 || a<=last_hash[slot] || a>tick || tick-a>=7680 ||
            history_tick[(a/60)&127]!=a || history_hash[(a/60)&127]!=b){fail(5);return;}
        last_hash[slot]=a;return;
    }
    if(kind>=32 && kind<64){
        U module=kind-32;
        if(slot!=leader || !(nx_modules&(1U<<module)) || p[3]>6 || (!p[2] && !p[3]) ||
            (p[3] && !(mask&(1U<<(p[3]-1)))) || p[4]!=(committed&255)){fail(4);return;}
        if(p[3]){
            Request *r=&requests[request_read&63];const B *q=r->packet.data;
            if(request_read==request_write || r->sender!=p[3] || q[1]!=module || (p[2] && q[2]!=p[2]) || get(q+5)!=a || get(q+9)!=b){fail(4);return;}
            request_read++;if(p[3]==host_slot+1 && local_pending)local_pending--;reply_pending=0;
        }
        committed++;if(p[2]){phase=module+1;nx_callbacks[module].command(p[3],p[2],a,b,tick+1);phase=0;}return;
    }
    if(kind>=32 || !(nx_modules&(1U<<kind)) || !p[2] || seq!=(received[slot]&65535)){fail(4);return;}
    received[slot]++;
    if(request_write-request_read>=64){fail(6);return;}
    Request *r=&requests[request_write++&63];r->sender=slot+1;for(U i=0;i<13;i++)r->packet.data[i]=p[i];
}

static void transmit(void){
    B p[13];clear(p,13);p[0]=254;
    if(hello_sent<(nx_lobby_extended?7U:nx_lobby_modules?6U:5U)){
        p[1]=(B)(hello_sent==6?246:hello_sent==5?245:hello_sent==4?241:240);p[2]=(B)(hello_sent>=4?0:hello_sent);p[3]=1;
        if(hello_sent==5){
            U valid=0,values=0;
            if(host_is_server && lobby_cached_read() && lobby_format(lobby_cache)){valid=lobby_cache[18]&nx_lobby_modules;values=lobby_cache[19]&valid;}
            put(p+5,valid);put(p+9,values);
        }else if(hello_sent==6){
            U extra=0;if(host_is_server && lobby_cached_read() && lobby_format(lobby_cache))extra=extra_value(lobby_cache)&extra_mask(lobby_cache[18]&nx_lobby_modules);
            put(p+5,extra);put(p+9,nx_lobby_extended);
        }else{
            put(p+5,hello_sent==4?mask:nx_digest[hello_sent*2]);
            put(p+9,hello_sent==4?(host_is_server?seed:0):nx_digest[hello_sent*2+1]);
        }
        if(enqueue(p))hello_sent++;return;
    }
    if(status==2 && !migration && peers()!=mask){
        U live=peers(),next=(live&(1U<<leader))?leader:successor(live,leader);
        if(!live || (live&~mask)){fail(3);return;}
        if(host_slot==next && !proposal_sent){
            p[1]=243;p[3]=(B)(epoch+1);p[4]=(B)((epoch+1)>>8);put(p+5,live);put(p+9,next);
            if(enqueue(p))proposal_sent=1;return;
        }
    }
    if(migration && peers()==migration_mask && !ack_sent){
        p[1]=244;p[3]=(B)(epoch+1);p[4]=(B)((epoch+1)>>8);put(p+5,migration_mask);put(p+9,migration_leader);
        if(enqueue(p))ack_sent=1;return;
    }
    if(hash_due){p[1]=242;p[3]=1;put(p+5,hash_tick);put(p+9,hash_value);if(enqueue(p))hash_due=0;return;}
    if(status==2 && !migration && peers()==mask && approved_read!=approved_write && enqueue(approved[approved_read&63].data)){approved_read++;return;}
    if(status==2 && out_read!=out_write && enqueue(outbox[out_read&63].data))out_read++;
}

/* Apply in player-ID order regardless of arrival order, then execute the shared tick once. */
void nx_step(void){
    U all=1,h=2166136261U;
    if(!online())return;
    if(status==3){mc_modal_owner=-2;return;}
    if(!status){mask=peers();leader=0;while(leader<6 && !(mask&(1U<<leader)))leader++;status=1;}
    if(host_slot>5 || host_human!=host_slot+1 || !(mask&(1U<<host_slot)) || (status==1 && mask!=peers())){fail(3);return;}
    if(!seed){U lo,hi;__asm__ volatile("rdtsc":"=a"(lo),"=d"(hi));seed=(lo^hi)|1U;}
    for(U i=0;i<6 && status!=3;i++)if(pending[i]){pending[i]=0;accept(i,staged[i].data);}
    if(status==3)return;
    if(migration && migration_acks==migration_mask){
        U write=request_read;
        for(U i=request_read;i<request_write;i++)if(migration_mask&(1U<<(requests[i&63].sender-1)))requests[write++&63]=requests[i&63];
        request_write=write;mask=migration_mask;leader=migration_leader;epoch++;
        approved_read=approved_write=reply_pending=0;approved_sequence=committed;
        migration=migration_age=proposal_sent=ack_sent=0;
    }
    if(status==2 && (migration || peers()!=mask)){
        if(++migration_age>1800){fail(3);return;}
    }
    if(status==1){
        for(U i=0;i<6;i++)if((mask&(1U<<i)) && hello[i]!=(nx_lobby_extended?127U:nx_lobby_modules?63U:31U))all=0;
        if(!all){if(++elapsed>1800){fail(2);return;}transmit();return;}
        U hosts=0;for(U i=0;i<6;i++)if((mask&(1U<<i)) && peer_seed[i]){leader=i;hosts++;}
        if(hosts!=1 || (!!host_is_server)!=(host_slot==leader)){fail(1);return;}
        for(U i=0;i<6;i++)if(i!=leader && (lobby_valid[i] || lobby_values[i] || lobby_extra[i])){fail(1);return;}
        locked_valid=nx_lobby_modules;locked_values=lobby_values[leader]&locked_valid;locked_extra=lobby_extra[leader];
        for(U i=0;i<32;i++)if((locked_valid&(1U<<i)) && setting(i,locked_values,locked_extra)>maximum(i)){fail(1);return;}
        seed=peer_seed[leader];
        status=2;tick=0;
        /* Discard local time-based randomness before agreement; initialize both economic streams for neutral and all six owners together. */
        for(U i=0;i<7;i++){
            mc_oil_rng[i]=mix(seed^0x6f696c31U,i+1)|1U;
            mc_refund_rng[i]=mix(seed^0x72656631U,i+1)|1U;
        }
        for(U i=0;i<32 && status==2;i++)if(nx_modules&(1U<<i)){
            rng[i]=mix(seed,i+1)|1U;host_rng[i]=mix(seed^0x91e10da5U,i+1)|1U;
            phase=i+1;nx_callbacks[i].ready(seed,mask);phase=0;
        }
        if(status!=2)return;mc_refresh_entities();mc_dirty=0;
    }
    tick++;
    if(nx_building_tick && !nx_building_tick(tick)){fail(104);return;}
    for(U i=0;i<32 && status==2;i++)if(nx_modules&(1U<<i)){phase=i+1;nx_callbacks[i].tick(tick);phase=0;}
    if(status!=2)return;
    if(mc_dirty){mc_refresh_entities();mc_dirty=0;}
    /* Update menu registration and paid production cancellations only on original shared ticks, not display calls. */
    if(mc_tier_enabled)nx_tier_sync_original();
    if(host_slot==leader && !migration && peers()==mask){
        if(!reply_pending && request_read!=request_write){
            Request *r=&requests[request_read&63];const B *p=r->packet.data;U a=get(p+5),b=get(p+9);
            /* Prevent local requests from being resubmitted through reentry, even during read-only validation. */
            phase=p[1]+129;I valid=nx_callbacks[p[1]].validate(r->sender,p[2],a,b);phase=0;
            if(approve(p[1],r->sender,valid>0?p[2]:0,a,b)>0)reply_pending=1;
        }
        for(U i=0;i<32 && status==2;i++)if(nx_modules&(1U<<i)){
            /* Reconstruct host-only randomness from the shared seed and tick so the next human host continues consistently. */
            host_rng[i]=mix(mix(seed^0x91e10da5U,i+1),tick)|1U;
            phase=i+65;nx_callbacks[i].decide(tick);phase=0;
        }
    }
    if(status!=2)return;
    if(!(tick%60)){
        if(nx_building_checksum)h=mix(h,nx_building_checksum());
        if(mc_tier_enabled)h=mix(h,tier_fingerprint());
        /* Include draws with no payout so differences in random consumption trigger the existing synchronization error. */
        for(U i=0;i<7;i++){h=mix(h,mc_oil_rng[i]);h=mix(h,mc_refund_rng[i]);}
        for(U i=0;i<32;i++)if(nx_modules&(1U<<i)){h=mix(h,rng[i]);phase=i+161;h=mix(h,nx_callbacks[i].hash());phase=0;}
        for(U i=0;i<6;i++)h=mix(h,received[i]);
        h=mix(h,committed);h=mix(h,seed);h=mix(h,tick);h=mix(h,mask);h=mix(h,leader);h=mix(h,epoch);
        if(nx_lobby_modules){h=mix(h,locked_valid);h=mix(h,locked_values);if(nx_lobby_extended)h=mix(h,locked_extra);}
        history_tick[(tick/60)&127]=tick;history_hash[(tick/60)&127]=h;
        /* Retain all received comparison history and never overwrite checksums not yet sent. */
        if(!hash_due){hash_due=1;hash_tick=tick;hash_value=h;}
    }
    for(U i=0;i<6;i++)if((mask&(1U<<i)) && (peers()&(1U<<i)) && tick-last_hash[i]>600){fail(6);return;}
    transmit();
}

void nx_draw(void){
    if(!online() || !mc_drawing)return;
    if(status<2)mc_draw_text("MOD SYNC: Checking players and configuration...",12,12);
    else if(status==3){
        const char *why="Invalid synchronized command.";
        if(reason==1)why="Game, mods, settings or maps do not match.";
        if(reason==2)why="A player is missing the mod sync runtime.";
        if(reason==3)why="The player roster changed.";
        if(reason==5)why="Mod state differs between players.";
        if(reason==6)why="A mod sync checkpoint timed out.";
        mc_draw_text("MOD SYNC STOPPED",12,12);mc_draw_text(why,12,26);
        mc_draw_text("Close the game and restart with the same configuration.",12,40);
    }
}
