/* Track queued commands and rally points by generation ID; never save game pointers. */
typedef unsigned int U;
typedef unsigned char B;
typedef int I;
typedef void *P;
#define F __attribute__((fastcall))
#define S __attribute__((stdcall))
#define V(p,o) (*(U *)((B *)(p)+(o)))
#define SI(p,o) (*(I *)((B *)(p)+(o)))
#define PTR(p,o) ((P)V(p,o))
#define N 599
#define Q 9
#define MAGIC 0x32514600u
#include "frame_trace.h"
extern U host_player,host_keyboard,host_mouse_press,host_mouse_release,host_mouse_held;
extern U host_camera_x,host_camera_y,host_mouse_x,host_mouse_y,host_view_width,host_view_height;
extern U host_map_width,host_map_height,host_queue_free,host_queue_head,host_window;
extern U host_async_key,host_foreground,host_time,host_surface,host_pitch,host_depth;
extern U host_screen_width,host_screen_height,host_palette,host_sprite_list;
extern U host_frame_period,host_frame_deadline,host_mmtime,host_chat_active,host_chaos,host_mission_active;
extern U host_singleplayer,host_sim_tick;
extern U host_minimap_sprite,host_minimap_width,host_minimap_height,host_minimap_bounds;
extern void F host_minimap_position(I,I);
extern unsigned short host_pause;
extern B host_packet[];
extern U am_move_param,am_generation;
extern B am_states[];
extern I flow_is_active(void),am_combat_unit(P),am_issue(P,P,P);
extern I mc_is_active(void);
extern U mcn_status(void),mcn_coordinator(void);
extern I mcn_submit(U,U,U,U);
extern void mcn_stop(U,U);
/* Invalid slots return -1; exclude them with an unsigned bounds check. */
extern U mc_entity_slot(P);
extern I mc_turret_clear_target(P);
extern P mc_entity_first(void),mc_entity_next(P),mc_entity_canonical(P),am_state(P),am_nearest(P,P);
extern void am_tick(void),am_reset(void),am_arrived(P),am_loaded(void);
extern I am_save(P),am_load(P),mc_write(P,U,U,P),mc_read(P,U,U,P);
extern U mc_hash_bytes(P,U);
extern void mc_draw_text(const char *,I,I);
extern P mc_u32_text(U,char *);
extern I mc_modal_owner,mc_drawing;
extern B host_turret_idle[],host_turret_turn[],host_turret_aim[],host_turret_fire[];
extern I F host_enemy(U,P),host_turret_range(P,P,U);
extern void F host_rect(I,I,I,I);
extern P host_rect_next(void);
extern void F host_select_info(P,P);
extern I F flow_send_original(P,U,P,P);
extern P F flow_create_original(U,I,I,U);
extern I F flow_click_original(P);

typedef struct { U kind; I x,y; U target,batch; } Order;
typedef struct {
 U id,owner,type; Order active; U count,head,done,issued;
 I origin_x,origin_y; U leg,rally; I rx,ry; U born;
 Order queue[Q];
} Flow;
typedef struct { P sprite; U parent,owner,type; I x,y; P script; I rx,ry; } Spawn;
typedef struct { U ordinal,parent,owner,type; I x,y,rx,ry; } SpawnSave;
typedef struct { U magic,version,size,hash,batch,reserved[3]; Flow records[N]; SpawnSave spawns[N]; } Image;
Flow flow_states[N];
static Spawn spawns[N];
static Image image;
U flow_mods,flow_patrol_armed,flow_batch,flow_select_add;
U flow_box_units;
/* Selection mode is a local input setting, excluded from saves and shared simulation checksums. */
U flow_selection_mode;
static U last_sim_tick;
static P input_controller;
U flow_speed_percent=100;
static U speed_keys,speed_remainder,speed_last_rate=100,speed_last_period;
static U speed_notice_at,speed_notice_live;
static U last_click,last_time,key_prev,producer_id,pending_load;
static U warning_ticks;
static U spawn_count;
U flow_module_index;
static U command_owner;
static I network_capture(P,B *);
static void network_reset(void),speed_notice(void);
I flow_ground_target(P),flow_ground_managed(P),flow_ground_body(P);
U flow_recycle_refund(U,U,U);
static I ground_turret(P),ground_unit(P),ground_issue(P,Flow *),ground_event(P,U,P,P),recycling(P);
static void ground_collect(void),ground_loaded(void),recycle_start(P),recycle_tick(P,Flow *),recycle_input(P,U),extras_reset(void),recycle_draw(void),recycle_render_end(void);
static I ground_save(P),ground_load(P,I);
static I recycle_world_left(P);
static U recycle_ui_event(P,U,P,P);
static void cursor_begin(void),cursor_end(void);
extern U flow_recycle_armed;
void flow_bind_spawn(P);
void flow_all_tick(void);
void flow_loaded(void);
static void zero(P,U);
static void prune_spawns(void) {
 P sentinel=&host_sprite_list;
 for(U i=0;i<N;i++)if(spawns[i].sprite) {
  P found=0;U limit=32768;
  for(P p=PTR(sentinel,0);p && p!=sentinel && limit--;p=PTR(p,0))if(p==spawns[i].sprite){found=p;break;}
  if(!found || PTR(found,0x6c)!=spawns[i].script) {zero(&spawns[i],sizeof(Spawn));spawn_count--;}
 }
}
static P flow_entity_by_id(U id) { if(!id)return 0;for(P e=mc_entity_first();e;e=mc_entity_next(e))if(V(e,0x130)==id)return e;return 0; }
static void zero(P p,U n) { B *b=p; while(n--) *b++=0; }
static void copy(P d,const void *s,U n) { B *a=d;const B *b=s;while(n--) *a++=*b++; }
/* Online, advance shared state for all owners only after verifying the participant configuration. */
I flow_is_active(void) {return host_mission_active && host_player>=1 && host_player<=6 && (host_singleplayer==1 || mcn_status()==2);}
I flow_owner_active(U owner) {return owner>=1 && owner<=6 && (host_singleplayer==1?owner==host_player:mcn_status()==2);}
/* Find the original minimap in the active sprite list to avoid freed pointers during mission transitions. */
static P minimap_layout(I *x,I *y) {
 if(!flow_is_active() || !host_minimap_sprite || !host_map_width || !host_map_height || host_map_width>4096 || host_map_height>4096)return 0;
 if(host_minimap_width!=host_map_width*2 || host_minimap_height!=host_map_height*2)return 0;
 if(host_view_width<=32 || host_view_width>65535 || !host_view_height || host_view_height>65535)return 0;
 P sentinel=&host_sprite_list;P found=0;U limit=32768;
 for(P p=PTR(sentinel,0);p && p!=sentinel && limit--;p=PTR(p,0))if(p==(P)host_minimap_sprite) {found=p;break;}
 if(!found || PTR(found,0x54)!=(P)&host_minimap_bounds)return 0;
 U w=host_minimap_width+4,h=host_minimap_height+4;
 *x=host_view_width-32>=w+8?8:0;
 *y=host_view_height>=h+8?(I)(host_view_height-h-8):0;
 return found;
}
/* Change only two arguments so drawing and click conversion use the same sprite coordinates. */
void flow_minimap_args(U *saved) {
 I x,y;if(!minimap_layout(&x,&y))return;
 saved[6]=(U)x+host_minimap_width+4;saved[5]=(U)y;
}
void flow_minimap_update(void) {
 I x,y;P p=minimap_layout(&x,&y);if(!p)return;
 if(SI(p,0x10)!=x*256 || SI(p,0x14)!=y*256)host_minimap_position(x+(I)host_minimap_width+4,y);
}
/* Check the visible minimap bounds to prevent rally commands from reaching terrain behind it. */
I flow_minimap_contains(I x,I y) {
 I mx,my;P p=minimap_layout(&mx,&my);if(!p || !V(p,0x58))return 0;
 mx=SI(p,0x10);my=SI(p,0x14);
 return x>=mx && y>=my && x<mx+(I)(host_minimap_width+4)*256 && y<my+(I)(host_minimap_height+4)*256;
}
/* Treat original speed as 100 percent and use the same increments of ten for input and saves. */
void flow_speed_set(I value) {
 if(value<10)value=10;if(value>300)value=300;
 U rate=(U)value/10*10;
 if(rate!=flow_speed_percent) {flow_speed_percent=rate;speed_remainder=0;}
}
static I speed_enabled(void) {
 return (input_controller || host_singleplayer==0) && flow_is_active() && !host_pause && mc_modal_owner==-1 && (host_singleplayer==0 || !host_chat_active);
}
static void speed_notice(void) {speed_notice_at=((U (S *)(void))host_mmtime)();speed_notice_live=1;}
static I speed_key(I key) {return ((short (S *)(I))host_async_key)(key)<0;}
/* Accept main-keyboard and numpad keys; keys pressed while inactive are not new input on return. */
void flow_speed_poll(void) {
 U keys=(speed_key(0x6b)||speed_key(0xbb)?1:0)|(speed_key(0x6d)||speed_key(0xbd)?2:0);
 U pressed=keys&~speed_keys;speed_keys=keys;
 if(!pressed || ((P (S *)(void))host_foreground)()!=(P)host_window)return;
 if(host_chat_active)return;
 if(speed_key(0x11)||speed_key(0x12)||speed_key(0x5b)||speed_key(0x5c))return;
 if(keys==3)return;
 /* Apply multiplayer speed changes only after the host request completes the original network round trip. */
 if(host_singleplayer!=1 && host_mission_active) {
  if(mcn_status()==2 && host_player==mcn_coordinator())mcn_submit(flow_module_index,1,(pressed&1)?1:2,0);
  return;
 }
 U previous=flow_speed_percent;
 if(pressed&1)flow_speed_set((I)flow_speed_percent+10);
 else if(pressed&2)flow_speed_set((I)flow_speed_percent-10);
 /* Show a notification only for an actual shortcut change; loading or clamped input does not extend it. */
 if(previous!=flow_speed_percent)speed_notice();
}
/* Use real time, independent of speed and pause: show for two seconds, then fade for one. */
U flow_speed_notice_level(void) {
 if(!speed_notice_live)return 0;
 U age=((U (S *)(void))host_mmtime)()-speed_notice_at;
 if(age>=3000) {speed_notice_live=0;return 0;}
 return age<=2000?64:(3000-age)*64/1000;
}
/* Carry fractional milliseconds into the next frame so small speed changes affect the average interval. */
U flow_speed_interval(U period) {
 /* Read input in the shared frame path so settings work in menus and while paused. */
 flow_speed_poll();
 if(!period || period>1000)return period;
 U rate=speed_enabled()?flow_speed_percent:100;
 if(rate<10 || rate>300 || rate%10)rate=100;
 if(rate!=speed_last_rate) {
  host_frame_deadline=((U (S *)(void))host_mmtime)();
  speed_remainder=0;speed_last_rate=rate;
 }
 if(period!=speed_last_period) {speed_last_period=period;speed_remainder=0;}
 if(rate==100)return period;
 U total=period*100+speed_remainder,interval=total/rate;
 speed_remainder=total%rate;
 return interval?interval:1;
}
static I valid_point(I x,I y) { return x>=0 && y>=0 && (U)x<(host_map_width<<13) && (U)y<(host_map_height<<13); }
static I alive(P e) { return e && mc_entity_slot(e)<N && V(e,0x130) && !V(e,0x8c) && SI(e,0x90)>0 && V(e,0x5c); }
static I turret_target_handler(P turret) {
 P handler=PTR(turret,0x10);
 return handler==(P)host_turret_turn || handler==(P)host_turret_aim || handler==(P)host_turret_fire;
}
/* Use the common original idle-animation initialization while preserving special attachments and reload values. */
void flow_turret_clear(P turret) {
 mc_turret_clear_target(turret);
}
/* Repair dead targets, reused slots and stale saved references before the original turret handler reads them. */
void flow_turret_guard(P turret) {
 if(!turret || !flow_is_active())return;
 if(recycling(PTR(turret,8))) {flow_turret_clear(turret);return;}
 if(!turret_target_handler(turret))return;
 P target=PTR(turret,12);
 if((!alive(target) && !flow_ground_target(target)) || V(target,0x130)!=V(turret,0x30))flow_turret_clear(turret);
}
static I friendly(P e) { return alive(e) && V(e,0x14)==host_player; }
static I controlled(P e) {return alive(e) && flow_owner_active(V(e,0x14));}
static I selected_owner(P e) {return alive(e) && V(e,0x14)==(command_owner?command_owner:host_player);}
static I mobile(P e) { return controlled(e) && V(e,0x18) && SI(PTR(e,0x18),0x14)>0; }
/* Separate selectability from mobility so zero-speed troops remain selectable. */
static I selection_unit(P e) {
 if(!alive(e) || !V(e,0x18))return 0;
 U type=V(e,0x10);return type<40 || (type>=74 && type<79) || SI(PTR(e,0x18),0x14)>0;
}
static I selection_combat(P e) {
 if(!selection_unit(e))return 0;
 /* Do not classify buildings as combat troops even if edited stats give them movement speed. */
 U type=V(e,0x10);if(type==40 || type==41 || (type>=46 && type<=72))return 0;
 P stats=PTR(e,0x18);if(SI(stats,0x24)<=0)return 0;
 P turret=PTR(stats,0x44),weapon=turret?PTR(turret,0x20):0;if(!weapon)weapon=PTR(stats,0x48);
 return weapon && (V(weapon,0x14) || V(weapon,0x18) || V(weapon,0x1c));
}
static I factory(P e) { return controlled(e) && V(e,0x10)>=58 && V(e,0x10)<=62; }
Flow *flow_get(P e,I create) {
 U slot=mc_entity_slot(e); if(slot>=N) return 0;
 Flow *s=&flow_states[slot];
 if(s->id!=V(e,0x130) || s->owner!=V(e,0x14) || s->type!=V(e,0x10)) {
  if(!create) return 0;
  zero(s,sizeof(*s)); s->id=V(e,0x130);s->owner=V(e,0x14);s->type=V(e,0x10);
 }
 return s;
}
static void am_clear(P e) { P s=am_state(e); if(s) V(s,20)=0; }
static P am_begin(P e,I x,I y) {
 if(!am_combat_unit(e)) return 0;
 P a=am_states+64*mc_entity_slot(e);zero(a,64);
 V(a,0)=V(e,0x130);V(a,4)=V(e,0x14);V(a,8)=V(e,0x10);
 SI(a,12)=x;SI(a,16)=y;V(a,20)=1;V(a,28)=++am_generation; return a;
}
static void cancel(Flow *s,P e) { if(s->active.kind==6)flow_turret_clear(PTR(e,0x1c));s->count=s->head=s->done=s->issued=s->born=s->leg=0;zero(&s->active,sizeof(Order));am_clear(e); }
static I issue(P e,Order *o) {
 U scratch[16];zero(scratch,sizeof(scratch));scratch[3]=(U)o->x;scratch[4]=(U)o->y;
 P target=0;
 if(o->kind==2) { target=flow_entity_by_id(o->target);if(!alive(target) || !host_enemy(V(e,0x14),target)) return -1; }
 return am_issue(e,scratch,target);
}
/* Allow moving fire only for types with independent turrets; keep the body's movement state. */
I flow_moving_fire(P e) {
 P st=PTR(e,0x18);P turret=PTR(e,0x1c);
 return st && turret && V(st,0x44) && V(PTR(st,0x44),0x20);
}
static I moving_patrol(P e,Flow *s) { return s && s->active.kind==4 && flow_moving_fire(e); }
static void start(P e,Flow *s,Order o) {
 s->active=o;s->done=s->issued=s->leg=0;s->born=0;
 P p=PTR(e,0x5c);s->origin_x=SI(p,16);s->origin_y=SI(p,20);am_clear(e);
}
static void enqueue(P e,Order o,I append) {
 if(!mobile(e)) return;
 Flow *s=flow_get(e,1);
 if(!append) { cancel(s,e);start(e,s,o);return; }
 if(!s->active.kind) {
  /* Finish original commands started before the mod before executing queued commands. */
  U command=V(e,0xdc);
  if(command==1) {
   s->active.kind=1;s->active.x=SI(e,0xfc);s->active.y=SI(e,0x100);s->issued=1;
   P a=am_state(e);if(a) { s->active.kind=3;s->active.x=SI(a,12);s->active.y=SI(a,16);s->leg|=2; }
   P pos=PTR(e,0x5c);
   if(!valid_point(s->active.x,s->active.y) || (!a && !((SI(pos,16)^s->active.x)&~8191) && !((SI(pos,20)^s->active.y)&~8191))) zero(&s->active,sizeof(Order));
  } else if(command==2 && alive(PTR(e,0xe0))) {
   s->active.kind=2;s->active.target=V(PTR(e,0xe0),0x130);s->issued=1;
  }
 }
 if(!s->active.kind) { start(e,s,o);return; }
 if(s->count+(s->active.batch!=0)>=Q) {if(V(e,0x14)==host_player)warning_ticks=90;return;}
 s->queue[(s->head+s->count)%Q]=o;s->count++;
}
void flow_arrived(P e) {
 Flow *s=flow_get(e,0);if(!s || !s->issued) return;
 if(s->active.kind!=1 && s->active.kind!=3 && s->active.kind!=4 && s->active.kind!=5) return;
 P a=am_state(e);if(a && V(a,20)==2) return;
 P p=PTR(e,0x5c);if(!p) return;
 if(((SI(p,16)^s->active.x)&~8191) || ((SI(p,20)^s->active.y)&~8191)) return;
 s->done=1;
}
static void next(P e,Flow *s) {
 am_clear(e);
 if(s->count) { Order o=s->queue[s->head];s->head=(s->head+1)%Q;s->count--;start(e,s,o); }
 else { zero(&s->active,sizeof(Order));s->issued=s->done=0; }
}
/* Process arrival on the tick after the original completion function finishes. */
void flow_tick(void) {
 if(!flow_is_active() || host_pause) return;
 if(warning_ticks) warning_ticks--;
 if(spawn_count) prune_spawns();
 ground_collect();
 for(P e=mc_entity_first();e;e=mc_entity_next(e)) {
  if(spawn_count) flow_bind_spawn(e);
  Flow *s=flow_get(e,0);if(!s) continue;
  if(!controlled(e)) { zero(s,sizeof(*s));continue; }
  if(s->active.kind==7) {recycle_tick(e,s);continue;}
  if(s->active.kind==6) {
   if(!ground_unit(e)) {cancel(s,e);continue;}
   P t=PTR(e,0xe0);
   if(!s->issued || !flow_ground_target(t) || SI(PTR(t,0x5c),16)!=s->active.x || SI(PTR(t,0x5c),20)!=s->active.y)ground_issue(e,s);
   continue;
  }
  if(!mobile(e) || !s->active.kind) continue;
  if(s->born) {
   P script=PTR(e,12);extern B host_order_handler[];
   if(!script || PTR(script,0x34)!=(P)host_order_handler) continue;
   s->born=0;
  }
  if(s->active.kind==2 && s->issued) {
   P t=flow_entity_by_id(s->active.target);
   if(!alive(t) || !host_enemy(V(e,0x14),t)) s->done=1;
  }
  if(s->active.kind==3 && s->issued && (s->leg&2) && !am_state(e)) s->done=1;
  if(s->active.kind==4 && s->issued && (s->leg&2) && !moving_patrol(e,s) && !am_state(e)) s->done=1;
  if(s->done) {
   if(s->active.kind==4 && !s->count) {
    I x=s->active.x,y=s->active.y;s->active.x=s->origin_x;s->active.y=s->origin_y;
    s->origin_x=x;s->origin_y=y;s->issued=s->done=0;s->leg^=1;am_clear(e);
   } else next(e,s);
  }
  if(!s->active.kind) continue;
  if(!s->issued) {
   I ok=issue(e,&s->active);
   if(ok<0) { s->done=1;continue; }
   if(!ok) continue;
   s->issued=1;
   if(s->active.kind==3 || (s->active.kind==4 && !moving_patrol(e,s))) if(am_begin(e,s->active.x,s->active.y))s->leg|=2;
   if(s->active.kind==5) {
    /* Stop through the original movement-cancel path without changing reload values. */
    V(e,8)=V(e,0xe0)=V(e,0xe4)=V(e,0xec)=V(e,0xf0)=V(e,0xf4)=0;
    P p=PTR(e,0x5c);V(p,0x1c)=V(p,0x20)=0;s->done=1;
   }
  }
  if(moving_patrol(e,s) && s->issued) {
   U scratch[16];zero(scratch,sizeof(scratch));
   P turret=PTR(e,0x1c);scratch[6]=V(turret,0x30);
   P t=am_nearest(e,scratch);
   if(t && host_turret_range(e,t,V(t,0x130))) { V(turret,12)=(U)t;V(turret,0x30)=V(t,0x130); }
   else flow_turret_clear(turret);
  }
 }
}
/* Reuse selection nodes and reject duplicates so additive selection cannot duplicate commands. */
static I contains(P c,P script) {
 U limit=N;for(P n=PTR(c,0);n && n!=c && limit--;n=PTR(n,0)) if(PTR(n,8)==script) return 1;return 0;
}
I flow_add_candidate(P c,P script) { return script && selected_owner(PTR(script,0x3c)) && selection_unit(PTR(script,0x3c)) && !contains(c,script); }
/* Use original handling for default mode and Ctrl-drag; smart mode keeps only combat candidates. */
static U selection_style(void) {return flow_selection_mode<=2 && !(flow_mods&0x10)?flow_selection_mode:0;}
I flow_selection_change(I mode) {
 if(mode<0 || mode>2)return 0;
 last_click=last_time=flow_box_units=0;return 1;
}
/* Combat-first mode checks combat troops, noncombat troops, then buildings. */
void F flow_box_rect(I top,I left,I right,I bottom) {
 flow_box_units=0;host_rect(top,left,right,bottom);
 if(!flow_is_active() || host_pause || !selection_style())return;
 if(selection_style()==1){flow_box_units=2;return;}
 U limit=N;P script;
 while(limit-- && (script=host_rect_next())) {
  P e=PTR(script,0x3c);
  if(friendly(e) && selection_unit(e) && PTR(e,12)==script) {
   flow_box_units=1;
   if(selection_combat(e)) {flow_box_units=2;break;}
  }
 }
 host_rect(top,left,right,bottom);
}
I flow_box_additive(void) {return flow_is_active() && selection_style() && (flow_mods&0x40);}
I flow_box_candidate(P c,P script) {
 if(!flow_is_active() || !selection_style())return 1;
 P e=script?PTR(script,0x3c):0;
 /* If a rectangle contains no friendly troops, preserve original enemy and building inspection selection. */
 if(!flow_box_units)return script && (!(flow_mods&0x40) || !contains(c,script));
 if(!friendly(e) || !selection_unit(e) || PTR(e,12)!=script)return 0;
 if(flow_box_units==2 && !selection_combat(e))return 0;
 return !(flow_mods&0x40) || !contains(c,script);
}
static I add(P c,P e,I ui) {
 P script=PTR(e,12);if(!flow_add_candidate(c,script)) return 0;
 P n=PTR(c,16);if(!n) return 0;V(c,16)=V(n,0);
 V(n,8)=(U)script;V(n,0)=V(c,0);V(n,4)=(U)c;V(PTR(c,0),4)=(U)n;V(c,0)=(U)n;
 if(ui) flow_send_original(0,0x5e7,0,script);return 1;
}
/* Normal double-click clears the previous list and markers, then selects the matching unit type. */
static void clear_selection(P c,I ui) {
 U limit=N;P n=PTR(c,0);
 while(n && n!=c && limit--) {
  P next=PTR(n,0);
  if(ui && V(n,8))flow_send_original(0,0x5e8,0,PTR(n,8));
  V(n,0)=V(c,16);V(c,16)=(U)n;n=next;
 }
 V(c,0)=V(c,4)=(U)c;
 if(!ui)V(c,0x1c)=0;
}
void flow_selection_info(P c) {
 P representative=0;U count=0,kind=0;
 V(c,0x38)=V(c,0x40)=V(c,0x44)=V(c,0x48)=0;
 U limit=N;for(P n=PTR(c,0);n && n!=c && limit--;n=PTR(n,0)) {
  P e=PTR(PTR(n,8),0x3c);if(!selected_owner(e) || !selection_unit(e)) continue;
  count++;representative=e;if(V(e,16)>kind) kind=V(e,16);
 }
 if(count==1) { V(c,0x38)=1;V(c,0x3c)=0;host_select_info(c,representative); }
 else if(count) {
  V(c,0x38)=V(c,0x40)=V(c,0x44)=1;V(c,0x48)=kind;V(c,0x68)=(U)representative;
  V(c,0x6c)=0;V(c,0x3c)=0;
 }
}
/* Encode the chosen combat-first policy in the packet so the consumer selects the same candidates. */
void flow_box_finish(P c) {
 V(host_packet,9)=0;
 if(!flow_is_active() || !selection_style())return;
 if(flow_mods&0x40) {flow_selection_info(c);V(host_packet,9)=MAGIC|(flow_box_units==2?6:4);}
 else if(flow_box_units)V(host_packet,9)=MAGIC|(flow_box_units==2?7:5);
}
typedef struct { U left,top,right,bottom; } SelectionView;
static U view_edge(I x) {return x<0?0:x>65535?65535:(U)x;}
/* Store the viewport at double-click time in the original selection command's pixel coordinates. */
static SelectionView selection_view(void) {
 I x=(I)host_camera_x>>8,y=(I)host_camera_y>>8;
 SelectionView v={view_edge(x),view_edge(y),view_edge(x),view_edge(y)};
 if(host_view_width>32 && host_view_width<=65535)v.right=view_edge(x+(I)host_view_width-32);
 if(host_view_height && host_view_height<=65535)v.bottom=view_edge(y+(I)host_view_height);
 return v;
}
static I in_selection_view(P e,const SelectionView *v) {
 P p=PTR(e,0x5c);I x=SI(p,16)>>8,y=SI(p,20)>>8;
 return x>=(I)v->left && x<(I)v->right && y>=(I)v->top && y<(I)v->bottom;
}
static void select_type(P c,P clicked,I ui,const SelectionView *view) {
 if(!selected_owner(clicked) || !selection_unit(clicked)) return;
 if(!view) add(c,clicked,ui);
 else {
  P canonical=mc_entity_canonical(clicked);
  for(P e=mc_entity_first();e;e=mc_entity_next(e)) if(selection_unit(e) && mc_entity_canonical(e)==canonical && in_selection_view(e,view)) add(c,e,ui);
 }
 if(ui) flow_selection_info(c);
 else if(PTR(c,0)!=c)V(c,0x1c)=1;
}
static I packet(B kind,U a,U b,U d) {
 P n=(P)host_queue_free;if(!n) return 0;
 host_queue_free=V(n,0);V(n,0)=0;*((B *)n+4)=kind;V(n,5)=a;V(n,9)=b;V(n,13)=d;
 if(!host_queue_head) host_queue_head=(U)n;
 else { P tail=(P)host_queue_head;U limit=4096;while(V(tail,0) && limit--) tail=PTR(tail,0);if(!limit) return 0;V(tail,0)=(U)n; }
 return 1;
}
I F flow_click_wrapper(P c) {
 /* Default mode keeps original click handling, including additive selection and double-clicks. */
 if(!c || flow_selection_mode==0 || flow_selection_mode>2){last_click=0;return flow_click_original(c);}
 P clicked=PTR(c,0x1c);P entity=clicked?PTR(clicked,0x3c):0;
 U id=friendly(entity) && selection_unit(entity) && PTR(entity,12)==clicked?V(entity,0x130):0;
 U mods=flow_mods,pressed=host_mouse_press&16;I result=flow_click_original(c);
 if(result && !(mods&0x20) && flow_is_active() && !host_pause) {
  P e=flow_entity_by_id(id);if(selection_unit(e)) {
   U now=((U (S *)(void))host_time)();I all=last_click==id && now-last_time<=400;
   I handled=0;
   if(all) {
    SelectionView view=selection_view();
    /* Include viewport bounds in the packet so scrolling before consumption cannot change the selected group. */
    if(packet((mods&0x40)?33:34,view.left|(view.top<<16),view.right|(view.bottom<<16),id)) {
     if(!(mods&0x40))clear_selection(c,1);
     select_type(c,e,1,&view);handled=1;
    }
   } else if((mods&0x40) && packet(32,id,0,0)) {select_type(c,e,1,0);handled=1;}
   last_click=all?0:id;last_time=now;
   if(handled || (mods&0x40))return 0;
   return result;
  }
 }
 /* A ground click or drag breaks the double-click sequence with the previous unit click. */
 if(pressed)last_click=0;
 return result;
}
void flow_tag(I attack) {
 if(attack) V(host_packet,9)=0;
 if(!flow_is_active() || host_pause) return;
 if(flow_mods&0x20) {if(!attack) {host_packet[0]=35;V(host_packet,9)=0;}return;}
 if(!attack && flow_patrol_armed) { host_packet[0]=31;V(host_packet,9)=(flow_mods&0x40)?1:0;flow_patrol_armed=0;return; }
 if(flow_mods&0x40) V(host_packet,9)=MAGIC|1|((!attack && (flow_mods&0x10))?2:0);
}
I flow_is_moving_patrol(P e) { return moving_patrol(e,flow_get(e,0)); }
I flow_turret_select(P turret) {
 if(flow_is_active() && recycling(PTR(turret,8))) {flow_turret_clear(turret);return 0;}
 I ground=ground_turret(turret);if(ground!=-1)return ground;
 P e=PTR(turret,8);if(!flow_is_active() || !flow_is_moving_patrol(e))return -1;
 U scratch[16];zero(scratch,sizeof(scratch));scratch[6]=V(turret,0x30);
 P t=am_nearest(e,scratch);
 if(t && host_turret_range(e,t,V(t,0x130))) {V(turret,12)=(U)t;V(turret,0x30)=V(t,0x130);return 1;}
 flow_turret_clear(turret);return 0;
}
/* Custom packets use the original command queue, preserving selection and command order. */
static void flow_apply(P c,B *p) {
 U op=p[0],tag=V(p,9);
 if(op==29) {P e=flow_entity_by_id(V(p,1));if(selected_owner(e))recycle_start(e);p[0]=0;return;}
 if(op==32) { select_type(c,flow_entity_by_id(V(p,1)),0,0);p[0]=0;return; }
 if(op==33 || op==34) {
  SelectionView view={*(unsigned short *)(p+1),*(unsigned short *)(p+3),*(unsigned short *)(p+5),*(unsigned short *)(p+7)};
  P clicked=flow_entity_by_id(V(p,9));
  if(selected_owner(clicked) && selection_unit(clicked)) {if(op==34)clear_selection(c,0);select_type(c,clicked,0,&view);}
  p[0]=0;return;
 }
 if(op==1 && (tag==(MAGIC|4) || tag==(MAGIC|5) || tag==(MAGIC|6) || tag==(MAGIC|7))) {
  if(tag==(MAGIC|5) || tag==(MAGIC|7))clear_selection(c,0);
  host_rect((I)*(short *)(p+3)<<8,(I)*(short *)(p+1)<<8,(I)*(short *)(p+5)<<8,(I)*(short *)(p+7)<<8);
  P script;while((script=host_rect_next())) {
   P e=PTR(script,0x3c);
   if(selection_unit(e) && PTR(e,12)==script && ((tag!=(MAGIC|6) && tag!=(MAGIC|7)) || selection_combat(e)))add(c,e,0);
  }
  p[0]=0;return;
 }
 if(op==28) {
  P e=flow_entity_by_id(V(p,1));if(selected_owner(e) && factory(e) && valid_point(SI(p,5),SI(p,9))) {
   Flow *s=flow_get(e,1);s->rally=1;s->rx=SI(p,5);s->ry=SI(p,9);
  }p[0]=0;return;
 }
 if(op!=30 && op!=31 && op!=35 && !((op==6 || op==7) && (tag&~3u)==MAGIC)) return;
 Order o;zero(&o,sizeof(o));o.batch=++flow_batch;if(!o.batch)o.batch=++flow_batch;
 I append=(op==31)?!!tag:((op==30 || op==35)?0:tag&1);
 o.kind=op==35?6:op==30?5:op==31?4:op==7?2:(tag&2)?3:1;
 if(o.kind==2) o.target=V(p,1);else { o.x=SI(p,1);o.y=SI(p,5);if(o.kind!=5 && !valid_point(o.x,o.y)) {p[0]=0;return;} }
 U limit=N;for(P n=PTR(c,0);n && n!=c && limit--;n=PTR(n,0)) {
  P script=PTR(n,8),e=script?PTR(script,0x3c):0;
  if(!selected_owner(e) || PTR(e,12)!=script)continue;
  /* X also clears rally points for selected production buildings, including mixed selections with unset rally points. */
  if(op==30 && factory(e)) {
   Flow *s=flow_get(e,0);
   if(s) {s->rally=0;s->rx=s->ry=0;}
  }
  if(!mobile(e))continue;
  if(o.kind==6 && !ground_unit(e))continue;
  if(o.kind==5) { P pos=PTR(e,0x5c);o.x=SI(pos,16);o.y=SI(pos,20); }
  enqueue(e,o,append);
 }
 p[0]=0;
}
/* Consume each sender's original-stream packets in player order on the shared tick, independent of local processing order. */
void flow_dispatch(P c,B *p) {
 flow_select_add=0;
 if(!c || !flow_is_active() || !flow_owner_active(V(c,0x18)))return;
 if(host_singleplayer==0 && network_capture(c,p))return;
 U previous=command_owner;command_owner=V(c,0x18);flow_apply(c,p);command_owner=previous;
}
void flow_observe(P script,U event,P param) {
 if(!flow_is_active() || !script) return;
 /* Briefing and menu event data are not unit pointers; observe action events only. */
 if(!((event>=0x5ed && event<=0x5f9) || (event>=0x605 && event<=0x60c)))return;
 P e=PTR(script,0x3c);if(!mobile(e) || PTR(e,12)!=script) return;
 if(event==0x5f4 && param && V(param,0)==V(e,0x14)) {
  Flow *s=flow_get(e,1);cancel(s,e);s->active.kind=param==(P)am_move_param?3:1;
  s->active.x=SI(param,4);s->active.y=SI(param,8);s->issued=1;
  /* Preserve state created by the existing attack-move observer alongside manual command tracking. */
  if(s->active.kind==3 && am_begin(e,s->active.x,s->active.y)) s->leg|=2;
 } else if(event==0x5f3 && param && V(param,0)==V(e,0x14)) {
  Flow *s=flow_get(e,1);cancel(s,e);s->active.kind=2;s->active.target=V(param,4)?V(PTR(param,4),0x130):0;s->issued=1;
 } else if((event>=0x5ed && event<=0x5f9) || (event>=0x605 && event<=0x60c)) {
  Flow *s=flow_get(e,0);if(s) cancel(s,e);
 }
}
I F flow_event_wrapper(P sender,U event,P param,P target) {
 event=recycle_ui_event(sender,event,param,target);
 if(ground_event(sender,event,param,target))return 1;
 if(event==0x5ff && target && recycling(PTR(target,0x3c)))return 0;
 U previous=producer_id;
 if(event==0x5ff && target && V(target,0x18)==1) {
  P e=PTR(target,0x3c);if(factory(e) && PTR(e,12)==target) producer_id=V(e,0x130);
 }
 flow_observe(target,event,param);
 I result=flow_send_original(sender,event,param,target);producer_id=previous;return result;
}
P F flow_create_wrapper(U type,I x,I y,U owner) {
 U parent=producer_id;P sprite=flow_create_original(type,x,y,owner);
 P building=flow_entity_by_id(parent);Flow *s=building?flow_get(building,0):0;
 if(sprite && parent && s && owner==s->owner && flow_owner_active(owner) && s->rally) {
  for(U i=0;i<N;i++) if(!spawns[i].sprite) {
   spawns[i].sprite=sprite;spawns[i].parent=parent;spawns[i].owner=owner;spawns[i].type=type;spawns[i].x=x;spawns[i].y=y;spawns[i].script=PTR(sprite,0x6c);spawns[i].rx=s->rx;spawns[i].ry=s->ry;spawn_count++;break;
  }
 }return sprite;
}
void flow_bind_spawn(P e) {
 if(!mobile(e)) return;
 for(U i=0;i<N;i++) if(spawns[i].sprite==PTR(e,0x5c) && spawns[i].script==PTR(e,12) && spawns[i].owner==V(e,0x14) && spawns[i].type==V(e,0x10)) {
  Order o={1,spawns[i].rx,spawns[i].ry,0,++flow_batch};enqueue(e,o,0);flow_get(e,0)->born=1;
  zero(&spawns[i],sizeof(Spawn));spawn_count--;break;
 }
}
/* Handle key-down transitions only while the game has focus and is not paused. */
void flow_input(P c) {
 input_controller=c;
 U keys=0;if(((short (S *)(I))host_async_key)('X')<0)keys|=1;if(((short (S *)(I))host_async_key)('Z')<0)keys|=2;
 if(((short (S *)(I))host_async_key)('R')<0)keys|=4;
 if(host_mouse_press&16) flow_mods=(host_keyboard&0x20)?host_keyboard&~0x40u:host_keyboard;
 /* Keys pressed in menus or chat must not become new commands on return. */
 if(!flow_is_active() || host_pause || mc_modal_owner!=-1 || host_chat_active || ((P (S *)(void))host_foreground)()!=(P)host_window) { key_prev=keys;flow_recycle_armed=flow_patrol_armed=0;flow_mods=0;return; }
 if(((short (S *)(I))host_async_key)(27)<0 || (host_mouse_press&32)) flow_patrol_armed=0;
 U press=keys&~key_prev;key_prev=keys;
 if((host_keyboard&0x30)==0) {
  recycle_input(c,press);
  if(press&1) {packet(30,0,0,0);flow_patrol_armed=0;}
  if((press&2) && V(c,0x38) && V(c,0x40)) flow_patrol_armed=1;
 }
}
I flow_right(P c) {
 if(flow_patrol_armed) {flow_patrol_armed=0;return 1;}
 return 0;
}
/* Set production rally points after the original click test distinguishes clicks from drag selection. */
I flow_world_left(P c) {
 if(recycle_world_left(c))return 1;
 if(!c || !flow_is_active() || host_pause || mc_modal_owner!=-1 || host_chat_active || flow_recycle_armed || flow_patrol_armed
  || !(host_mouse_press&16) || (flow_mods&0x30) || PTR(c,0x1c) || !PTR(c,0x70)
  || ((P (S *)(void))host_foreground)()!=(P)host_window)return 0;
 if(host_view_width<=32 || host_mouse_x>=(host_view_width-32)*256 || host_mouse_y>=host_view_height*256
  || flow_minimap_contains((I)host_mouse_x,(I)host_mouse_y))return 0;
 I has_factory=0;U limit=N;
 for(P n=PTR(c,0);n && n!=c && limit--;n=PTR(n,0)) {
  P script=PTR(n,8),e=script?PTR(script,0x3c):0;
  if(friendly(e) && factory(e) && PTR(e,12)==script && !recycling(e)){has_factory=1;break;}
 }
 if(!has_factory)return 0;
 I click=flow_click_original(c);
 if(click && flow_is_active() && !host_pause && mc_modal_owner==-1 && !host_chat_active && !flow_recycle_armed && !PTR(c,0x1c)
  && host_view_width>32 && host_mouse_x<(host_view_width-32)*256 && host_mouse_y<host_view_height*256
  && ((P (S *)(void))host_foreground)() == (P)host_window
  && !flow_minimap_contains((I)host_mouse_x,(I)host_mouse_y)) {
 I x=host_camera_x+host_mouse_x,y=host_camera_y+host_mouse_y;
 if(valid_point(x,y)) {
 /* Find buildings in the actual selection list even when representative metadata is absent, and set each rally point. */
 limit=N;
 for(P n=PTR(c,0);n && n!=c && limit--;n=PTR(n,0)) {
  P script=PTR(n,8);if(!script)continue;
  P e=PTR(script,0x3c);if(!friendly(e) || !factory(e) || PTR(e,12)!=script || recycling(e))continue;
  packet(28,V(e,0x130),(U)x,(U)y);
 }
 }}
 /* Clicks were consumed for rally points and drags by original selection; do not process the same input twice. */
 host_mouse_press&=~16u;host_mouse_release&=~16u;host_mouse_held&=~16u;last_click=0;return 1;
}
/* Save per-unit commands and pending production sprite ordinals, then recheck generation IDs after loading. */
void flow_reset(void) {
 network_reset();command_owner=0;
 recycle_render_end();extras_reset();
 zero(flow_states,sizeof(flow_states));zero(spawns,sizeof(spawns));
 flow_mods=flow_patrol_armed=flow_batch=flow_select_add=flow_box_units=last_click=last_time=key_prev=producer_id=pending_load=warning_ticks=spawn_count=0;input_controller=0;last_sim_tick=host_sim_tick;
}
void flow_all_reset(void) { am_reset();flow_reset(); }
/* When Kaos lacks shared ticks, advance commands once per change of the original clock. */
void flow_frame(void) {
 if(!flow_is_active()) {if(host_singleplayer==1 || !host_mission_active)flow_all_reset();return;}
 /* Finish file restoration on the first frame after original loading and shared stat rebinding. */
 if(pending_load)flow_loaded();
 flow_minimap_update();
 if(host_singleplayer==0)return;
 if(!host_chaos || mc_is_active() || host_pause || mc_modal_owner!=-1) {last_sim_tick=host_sim_tick;return;}
 if(last_sim_tick!=host_sim_tick)flow_all_tick();
}
void flow_all_tick(void) {if(host_singleplayer==0)return;last_sim_tick=host_sim_tick;am_tick();flow_tick();}
I flow_save(P file) {
 if(!am_save(file))return 0;zero(&image,sizeof(image));image.magic=MAGIC;image.version=2;image.size=sizeof(image);image.batch=flow_batch;
 image.reserved[0]=flow_speed_percent;
 image.reserved[1]=0x33504641u;
 copy(image.records,flow_states,sizeof(flow_states));
 P sentinel=&host_sprite_list;U ordinal=1;
 for(P p=PTR(sentinel,0);p && p!=sentinel && ordinal<32768;p=PTR(p,0),ordinal++)
  for(U i=0;i<N;i++)if(spawns[i].sprite==p) {
   SpawnSave *d=&image.spawns[i];d->ordinal=ordinal;d->parent=spawns[i].parent;d->owner=spawns[i].owner;d->type=spawns[i].type;d->x=spawns[i].x;d->y=spawns[i].y;d->rx=spawns[i].rx;d->ry=spawns[i].ry;
  }
 image.hash=mc_hash_bytes((B *)&image+16,sizeof(image)-16);
 return mc_write(&image,1,sizeof(image),file)==sizeof(image) && ground_save(file);
}
I flow_load(P file) {
 flow_reset();if(!am_load(file))return 0;
 if(mc_read(&image,1,sizeof(image),file)!=sizeof(image) || image.magic!=MAGIC || image.version!=2 || image.size!=sizeof(image) || image.hash!=mc_hash_bytes((B *)&image+16,sizeof(image)-16))return 0;
 if(image.reserved[0] && (image.reserved[0]<10 || image.reserved[0]>300 || image.reserved[0]%10))return 0;
 for(U i=0;i<N;i++) {
  Flow *s=&image.records[i];if(!s->id)continue;
  if(s->owner<1 || s->owner>6 || s->type>255 || s->active.kind>7 || s->count>Q || s->head>=Q || s->rally>1 || s->born>1 || s->issued>1 || s->done>1)return 0;
  if(s->active.kind==7 && (s->type<40 || s->type>73 || s->count || s->rally || s->origin_x<1 || s->origin_x>2047 || s->origin_y<1 || (!s->issued && s->origin_y!=s->origin_x*3) || s->leg>(U)s->origin_y || s->active.target>0x7fffffffu))return 0;
  if(s->rally && !valid_point(s->rx,s->ry))return 0;
  if(s->active.kind && s->active.kind!=2 && !valid_point(s->active.x,s->active.y))return 0;
  for(U j=0;j<Q;j++)if(s->queue[j].kind>5)return 0;
  for(U j=0;j<s->count;j++) {Order *o=&s->queue[(s->head+j)%Q];if(o->kind<1 || o->kind>4 || (o->kind!=2 && !valid_point(o->x,o->y)))return 0;}
  if(s->count+(s->active.batch!=0)>Q)return 0;
  for(U j=i+1;j<N;j++)if(image.records[j].id==s->id)return 0;
 }
 for(U i=0;i<N;i++) {SpawnSave *s=&image.spawns[i];if(s->ordinal && (s->ordinal>=32768 || !s->parent || s->owner<1 || s->owner>6 || s->type>255 || !valid_point(s->x,s->y) || !valid_point(s->rx,s->ry)))return 0;}
 if(image.reserved[1] && image.reserved[1]!=0x33504641u)return 0;
 if(!ground_load(file,image.reserved[1]==0x33504641u))return 0;
 pending_load=1;return 1;
}
void flow_loaded(void) {
 am_loaded();if(!pending_load)return;pending_load=0;flow_batch=image.batch;
 flow_speed_set(image.reserved[0]?image.reserved[0]:100);
 for(P e=mc_entity_first();e;e=mc_entity_next(e))if(friendly(e)) {
  for(U i=0;i<N;i++) {
   Flow *s=&image.records[i];if(s->id==V(e,0x130) && s->owner==V(e,0x14) && s->type==V(e,0x10)) {copy(flow_get(e,1),s,sizeof(*s));break;}
  }
 }
 P sentinel=&host_sprite_list;U ordinal=1;
 for(P p=PTR(sentinel,0);p && p!=sentinel && ordinal<32768;p=PTR(p,0),ordinal++)
  for(U i=0;i<N;i++) { SpawnSave *s=&image.spawns[i];
   if(s->ordinal==ordinal && V(p,0x7c)==(s->type|(s->owner<<16)) && SI(p,16)==s->x && SI(p,20)==s->y) {
    spawns[i].sprite=p;spawns[i].parent=s->parent;spawns[i].owner=s->owner;spawns[i].type=s->type;spawns[i].x=s->x;spawns[i].y=s->y;spawns[i].script=PTR(p,0x6c);spawns[i].rx=s->rx;spawns[i].ry=s->ry;spawn_count++;
   }
  }
 ground_loaded();
}

/* Clip dotted lines and small flags to the viewport first; use the same positions on 8-bit and 16-bit surfaces. */
static I width,height,bpp;static U light,dark;
static void pixel(I x,I y,U color) {
 if((U)x>=(U)width || (U)y>=(U)height)return;
 B *p=(B *)host_surface+y*host_pitch+x*bpp;
 if(bpp==1)*p=(B)color;else *(unsigned short *)p=(unsigned short)color;
}
static U clipcode(I x,I y) {return (x<0?1:x>=width?2:0)|(y<0?4:y>=height?8:0);}
static I interpolate(I a,I b,I c,I d) {return a+(I)((long long)b*c/d);}
void flow_line(I x,I y,I xx,I yy) {
 for(U i=0;i<8;i++) {
  U a=clipcode(x,y),b=clipcode(xx,yy);if(a&b)return;if(!(a|b))break;
  U o=a?a:b;I nx,ny;
  if(o&12) {ny=(o&4)?0:height-1;nx=interpolate(x,xx-x,ny-y,yy-y);}
  else {nx=(o&1)?0:width-1;ny=interpolate(y,yy-y,nx-x,xx-x);}
  if(a){x=nx;y=ny;}else{xx=nx;yy=ny;}
 }
 I dx=xx-x,dy=yy-y,sx=dx<0?-1:1,sy=dy<0?-1:1;if(dx<0)dx=-dx;if(dy<0)dy=-dy;
 I err=dx-dy;U step=0;
 for(;;) {
  if((step++&7)<4) {pixel(x+1,y,dark);pixel(x,y+1,dark);pixel(x,y,light);}
  if(x==xx && y==yy)break;I e=err*2;if(e>-dy){err-=dy;x+=sx;}if(e<dx){err+=dx;y+=sy;}
 }
}
static void marker(I x,I y) {
 for(I j=-12;j<=2;j++)for(I i=-2;i<=2;i++)pixel(x+i,y+j,dark);
 for(I j=-11;j<=0;j++)pixel(x,y+j,light);
 for(I j=0;j<5;j++)for(I i=1;i<=7-j;i++) {pixel(x+i+1,y-11+j,dark);pixel(x+i,y-12+j,dark);pixel(x+i,y-11+j,light);}
 for(I i=-4;i<=4;i++) {pixel(x+i,y+2,dark);if(i>-4&&i<4)pixel(x+i,y+1,light);}
}
void flow_draw(void) {
 if(!flow_is_active() || !host_surface || (host_depth!=8 && host_depth!=16))return;
 bpp=host_depth/8;width=host_view_width>32?host_view_width-32:0;height=host_view_height;
 if(width>(I)host_screen_width)width=host_screen_width;if(height>(I)host_screen_height)height=host_screen_height;
 if(width<=0 || height<=0 || host_pitch<host_screen_width*(U)bpp)return;
 light=65535;dark=0;
 if(bpp==1) { I hi=-1,lo=766;B *pal=(B *)&host_palette;for(U i=0;i<256;i++){I v=pal[i*4]+pal[i*4+1]+pal[i*4+2];if(v>hi){hi=v;light=i;}if(v<lo){lo=v;dark=i;}} }
 P c=input_controller;if(!c)return;
 U shown[9*N];U shown_count=0,limit=N;
 for(P n=PTR(c,0);n && n!=c && limit--;n=PTR(n,0)) {
  P script=PTR(n,8);if(!script)continue;P e=PTR(script,0x3c);if(!friendly(e))continue;
  Flow *s=flow_get(e,0);if(!s)continue;P pos=PTR(e,0x5c);
  I x=(SI(pos,16)-(I)host_camera_x)>>8,y=(SI(pos,20)-(I)host_camera_y)>>8;
  if(factory(e) && s->rally) {I xx=(s->rx-(I)host_camera_x)>>8,yy=(s->ry-(I)host_camera_y)>>8;flow_line(x,y,xx,yy);marker(xx,yy);}
  U active=s->active.batch!=0;
  for(U j=0;j<s->count+active;j++) {
   Order *o=(active && !j)?&s->active:&s->queue[(s->head+j-active)%Q];
   I wx=o->x,wy=o->y;
   if(o->kind==2) {P target=flow_entity_by_id(o->target);if(!alive(target) || !host_enemy(host_player,target))continue;P p=PTR(target,0x5c);wx=SI(p,16);wy=SI(p,20);}
   I xx=(wx-(I)host_camera_x)>>8,yy=(wy-(I)host_camera_y)>>8;
   I found=0;for(U k=0;k<shown_count;k++)if(shown[k]==o->batch)found=1;
   if(!found) {flow_line(x,y,xx,yy);marker(xx,yy);if(shown_count<9*N)shown[shown_count++]=o->batch;}
   x=xx;y=yy;
  }
 }
 if(flow_patrol_armed)mc_draw_text("PATROL: click ground",8,28);
 if(warning_ticks)mc_draw_text("Command queue full (9)",8,44);
}
/* Fade text and background together with dithered transparency that preserves the original pixel format. */
void flow_speed_draw(void) {
 if(host_singleplayer!=1 && host_mission_active && mcn_status()!=2)return;
 U level=flow_speed_notice_level();
 if(!level || !host_surface || (host_depth!=8 && host_depth!=16) || host_screen_height<20 || host_screen_width<16)return;
 U bytes=host_depth/8;
 if((I)host_pitch<=0 || host_screen_width>host_pitch/bytes)return;
 char speed_text[20]="Speed: ";B *end=mc_u32_text(flow_speed_percent,speed_text+7);end[0]='%';end[1]=0;
 U columns=(end-(B *)speed_text+1)*8;
 if(columns>88)return;
 if(columns>host_screen_width-8)columns=(host_screen_width-8)/8*8;
 if(!columns)return;
 B behind[88*12*2];B *surface=(B *)host_surface+host_pitch*8+8*bytes;
 if(level<64)for(U y=0;y<12;y++)copy(behind+y*columns*bytes,surface+y*host_pitch,columns*bytes);
 I drawing=mc_drawing;mc_drawing=1;
 mc_draw_text(speed_text,8,8);
 mc_drawing=drawing;
 /* Restore the current frame's pixels to avoid black rectangles or trails during fading. */
 static const B order[64]={
  0,48,12,60,3,51,15,63,32,16,44,28,35,19,47,31,
  8,56,4,52,11,59,7,55,40,24,36,20,43,27,39,23,
  2,50,14,62,1,49,13,61,34,18,46,30,33,17,45,29,
  10,58,6,54,9,57,5,53,42,26,38,22,41,25,37,21};
 if(level<64)for(U y=0;y<12;y++)for(U x=0;x<columns;x++)
  if(order[(y&7)*8+(x&7)]>=level)copy(surface+y*host_pitch+x*bytes,behind+(y*columns+x)*bytes,bytes);
}
/* Supply only the shared draw event missing in Kaos, and draw menu speed notices under the same surface lock. */
void flow_present(void) {
 recycle_render_end();
 I drawing=mc_drawing;mc_drawing=1;
 if(host_singleplayer==1 && host_chaos && flow_is_active() && !mc_is_active())flow_draw();
 flow_speed_draw();recycle_draw();mc_drawing=drawing;
}
#include "extras.c"
#include "cursor.c"
#include "network.c"
#ifdef FLOW_FRAME_TRACE
#include "frame_trace.c"
#endif
