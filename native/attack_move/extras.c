/* Recycling and ground attack share the original command queue, entity removal and weapon handlers. */
extern U host_resources,host_money;
extern P host_alloc(U);
extern void host_schedule(P,U,U);
extern void F host_recycle_remove(P);
extern void F host_recycle_defense(P);
extern void F host_group_cancel(P);
extern B host_construct_wait[],host_defense_wait[];
extern B host_drill_install[];
extern I F host_body_range(P,P,U);
extern B flow_point_receiver[];
extern U host_sidebar_background;
extern U host_production_groups;

#define POINTS (N+201)
#define GROUND_SAVES 2000
#define POINT_MAGIC 0x33504641u
typedef struct { B entity[0x2b8],sprite[0x94],script[0x40];U used; } GroundPoint;
typedef struct { U ordinal,owner;I x,y; } GroundSave;
typedef struct { U magic,size,hash,count;GroundSave records[GROUND_SAVES]; } GroundImage;
static GroundPoint *ground_points;
static U point_generation;
static B ground_stats[100],recycle_gray[512];
static GroundImage ground_image;
U flow_recycle_armed;
static U recycle_mouse,ground_ready;
static U recycle_colors[N][3];
static U recycle_color_ids[N];
static U recycle_palette_hash,recycle_palette_ready;
/* The button and cursor use the same three-arrow mask. */
static const U recycle_arrows[25]={
 0,0,0x00007f00u,0x0003ff80u,0x0007ffc0u,0x0007ffc0u,0x000fcfc0u,0x000fc600u,
 0x003fe010u,0x001fc070u,0x000f83f0u,0x004703f8u,0x006201fcu,0x00f001fcu,0x00f801fcu,
 0x00f800fcu,0x00f8003cu,0x00f9803cu,0x0079f8f8u,0x007ff9f8u,0x003ff1f8u,
 0x001ff1f0u,0x000ff3f0u,0x0007f3e0u,0x00001000u};
static P gray_map(void) {return (P)(((U)recycle_gray+255)&~255u);}

static I point_index(P e) {
 if(!ground_points || (U)e<(U)ground_points || (U)e>=(U)(ground_points+POINTS))return -1;
 U d=(U)e-(U)ground_points;if(d%sizeof(GroundPoint))return -1;
 return (I)(d/sizeof(GroundPoint));
}
I flow_ground_target(P e) {return point_index(e)>=0 && V(e,0x130)!=0;}
static P point_from_script(P s) {
 if(!s || !ground_points)return 0;
 U a=(U)s-(U)ground_points-0x2b8-0x94;
 if(a>=sizeof(GroundPoint)*POINTS || a%sizeof(GroundPoint))return 0;
 P e=ground_points[a/sizeof(GroundPoint)].entity;
 return PTR(e,12)==s && flow_ground_target(e)?e:0;
}
static I ground_init(void) {
 if(!ground_points)ground_points=host_alloc(sizeof(GroundPoint)*POINTS);
 if(!ground_points)return 0;
 if(!ground_ready) {
  zero(ground_points,sizeof(GroundPoint)*POINTS);zero(ground_stats,sizeof(ground_stats));
  /* Keep virtual aim points outside map and entity lists, alive only while projectiles reference them. */
  V(ground_stats,0x10)=0x3fffffff;V(ground_stats,0x14)=1;
  ground_ready=1;
 }
 return 1;
}
static P point_get(U owner,I x,I y) {
 if(!ground_init())return 0;
 for(U i=0;i<POINTS;i++) {
  GroundPoint *g=&ground_points[i];
  if(g->used && V(g->entity,0x14)==owner && SI(g->sprite,16)==x && SI(g->sprite,20)==y)return g->entity;
 }
 for(U i=0;i<POINTS;i++)if(!ground_points[i].used) {
  GroundPoint *g=&ground_points[i];zero(g,sizeof(*g));g->used=1;
  V(g->entity,12)=(U)g->script;V(g->entity,0x18)=(U)ground_stats;V(g->entity,0x5c)=(U)g->sprite;
  V(g->entity,0x14)=owner;V(g->entity,0x90)=0x3fffffff;
  V(g->entity,0x130)=0x60000000u+(++point_generation&0x1fffffff);
  V(g->script,0x18)=1;V(g->script,0x34)=(U)flow_point_receiver;V(g->script,0x3c)=(U)g->entity;
  SI(g->sprite,16)=x;SI(g->sprite,20)=y;return g->entity;
 }
 return 0;
}
static void point_mark(P p) {I i=point_index(p);if(i>=0)ground_points[i].used=1;}
/* Recount references when orders change so launched guided missiles retain stable aim points. */
static void ground_collect(void) {
 if(!ground_ready)return;
 for(U i=0;i<POINTS;i++)ground_points[i].used=0;
 for(P e=mc_entity_first();e;e=mc_entity_next(e)) {
  point_mark(PTR(e,0xe0));point_mark(PTR(e,0xe4));
  P t=PTR(e,0x1c);if(t)point_mark(PTR(t,12));
 }
 P sentinel=&host_sprite_list;U limit=32768;
 for(P p=PTR(sentinel,0);p && p!=sentinel && limit--;p=PTR(p,0)) {P s=PTR(p,0x6c);if(s)point_mark(PTR(s,0x3c));}
}
static I ground_unit(P e) {return mobile(e) && am_combat_unit(e);}
I flow_ground_managed(P e) {Flow *s=flow_get(e,0);return s && s->active.kind==6;}
I flow_ground_body(P e) {
 if(!flow_is_active() || !flow_ground_managed(e))return -1;
 P t=PTR(e,0xe0);
 if(flow_ground_target(t) && host_body_range(e,t,V(t,0x130))) {V(e,0xe4)=(U)t;V(e,0xf0)=V(t,0x130);return 1;}
 V(e,0xe4)=V(e,0xf0)=0;return 0;
}
static I ground_turret(P turret) {
 P e=PTR(turret,8);if(!flow_is_active() || !flow_ground_managed(e))return -1;
 P t=PTR(e,0xe0);
 if(flow_ground_target(t) && host_turret_range(e,t,V(t,0x130))) {V(turret,12)=(U)t;V(turret,0x30)=V(t,0x130);return 1;}
 flow_turret_clear(turret);return 0;
}
static I ground_issue(P e,Flow *s) {
 P t=point_get(V(e,0x14),s->active.x,s->active.y);if(!t)return 0;
 U scratch[16];zero(scratch,sizeof(scratch));
 I result=am_issue(e,scratch,t);if(result)s->issued=1;return result;
}
/* Direct-hit weapons send the original damage event to the nearest real entity around the aim point. */
static I ground_event(P sender,U event,P param,P script) {
 P p=point_from_script(script);if(!p)return 0;
 if(event==0x5df && param) {
  I x=SI(param,16),y=SI(param,20);P closest=0;U best=17*17+1;
  for(P e=mc_entity_first();e;e=mc_entity_next(e))if(alive(e)) {
   P pos=PTR(e,0x5c);I dx=(SI(pos,16)-x)>>8,dy=(SI(pos,20)-y)>>8;
   if(dx<-17 || dx>17 || dy<-17 || dy>17)continue;
   U distance=(U)(dx*dx+dy*dy);if(distance<best) {best=distance;closest=e;}
  }
  if(closest)flow_send_original(sender,event,param,PTR(closest,12));
 }
 return 1;
}

static I defense(P e) {return V(e,0x10)>=52 && V(e,0x10)<=57;}
static I drill(P e) {return V(e,0x10)==46 || V(e,0x10)==47;}
static I recyclable(P e) {
 if(!controlled(e) || V(e,0x10)<40 || V(e,0x10)>73 || !V(e,0x18) || SI(PTR(e,0x18),12)<=0
  || !PTR(e,12) || PTR(PTR(e,12),0x3c)!=e)return 0;
 /* Defensive buildings lack production management data; use their separate original demolition path. */
 if(defense(e))return PTR(e,0x40)!=(P)host_defense_wait;
 /* Do not recycle drilling facilities during deployment preparation, animation or completion. */
 if(drill(e) && (PTR(e,0x40)==host_drill_install || PTR(e,0x40)==host_drill_install+0x80
  || PTR(e,0x40)==host_drill_install+0xa0))return 0;
 return V(e,0x20) && PTR(e,0x40)!=(P)host_construct_wait;
}
/* Map each original palette color to the nearest grayscale brightness, changing only the sprite. */
static void recycle_palette(void) {
 B *pal=(B *)&host_palette,*map=gray_map();
 /* Reuse the grayscale table until the actual game palette changes. */
 U hash=mc_hash_bytes(pal,1024);if(recycle_palette_ready && hash==recycle_palette_hash)return;
 recycle_palette_ready=1;recycle_palette_hash=hash;
 for(U i=0;i<256;i++) {
  I v=(pal[4*i]*11+pal[4*i+1]*59+pal[4*i+2]*30)/100;U score=0xffffffff,best=0;
  for(U j=0;j<256;j++) {
   I r=pal[4*j+2],g=pal[4*j+1],b=pal[4*j];
   U d=(r-v)*(r-v)+(g-v)*(g-v)+(b-v)*(b-v)+3*((r-g)*(r-g)+(g-b)*(g-b)+(b-r)*(b-r));
   if(d<score){score=d;best=j;}
  }
  map[i]=(B)best;
 }
}
static P recycle_sequence_slot(P e,U slot,U *count) {
 P sprite=PTR(e,0x5c),st=PTR(e,0x18);if(!host_resources || !sprite || !st || V(sprite,12)>255)return 0;
 P resource=PTR((P)host_resources,V(sprite,12)*4);if(!resource)return 0;
 U offset=V(st,0x34);if(offset==0xffffffffu || offset>0x1000000)return 0;
 offset+=slot*4;
 P sequence=PTR(resource,offset);if(!sequence)return 0;
 U n=0;while(n<2048 && V(sequence,4+n*4) && V(sequence,4+n*4)!=0xffffffffu)n++;
 if(!n || n==2048)return 0;*count=n;return sequence;
}
/* Combine the three construction sequences for ordinary buildings; drilling facilities use deployment direction slot 8 only. */
static P recycle_sequence(P e,U *count) {
 U first_count=0;P first=recycle_sequence_slot(e,drill(e)?8:0,&first_count);if(!first)return 0;
 U total=first_count;
 if(!drill(e))for(U slot=1;slot<3;slot++){U n=0;if(recycle_sequence_slot(e,slot,&n))total+=n;}
 if(total>=2048)return 0;*count=total;return first;
}
/* Count the completed appearance as a stage to avoid immediately switching to a construction frame. */
static U recycle_stage(Flow *s,U count) {
 U step=(U)(((long long)s->leg*(count+1))/s->origin_y);return step>count?count:step;
}
static void recycle_frame(P e,Flow *s) {
 U count;P sequence=recycle_sequence(e,&count);P p=PTR(e,0x5c);
 frame_trace_record(p,FRAME_RECYCLE_BEFORE,0);
 if(sequence) {
  s->origin_x=(I)count;
  U step=recycle_stage(s,count);
  if(step) {
   U index=count-step;
   for(U slot=0;slot<(drill(e)?1u:3u);slot++) {
    U n=0;P current=recycle_sequence_slot(e,drill(e)?8:slot,&n);if(!current)continue;
    if(index<n){sequence=current;break;}index-=n;
   }
   P frame=PTR(sequence,4+index*4);
   V(p,0x4c)=(U)sequence;V(p,0x50)=(U)sequence+4+index*4;
   V(p,0x54)=(U)frame;V(p,0x58)=V(frame,16);
  }
  V(p,0x64)=0x3fffffff;
 }
 V(p,0x88)=1;
 frame_trace_record(p,FRAME_RECYCLE_AFTER,0);
}
/* Prevent the original frame updater from advancing a frame assigned in reverse order. */
I flow_animation_suspended(P sprite) {
 if(!flow_is_active())return 0;P e=PTR(sprite,0x7c);
 return mc_entity_slot(e)<N && PTR(e,0x5c)==sprite && recycling(e);
}
/* Prefer the actual construction time in the production list, including edited times. */
static U recycle_build_ticks(P e,U frames) {
 /* Use per-owner shared production times instead of another PC's local production list. */
 if(host_singleplayer==0) {
  I seconds=SI(PTR(e,0x18),0x60);
  if(seconds>0 && (U)seconds<=0x7fffffffu/60)return (U)seconds*60;
  goto animation_time;
 }
 for(U kind=0;kind<5;kind++) {
  P head=(B *)&host_production_groups+kind*0x4c;U groups=N;
  for(P group=PTR(head,0);group && group!=head && groups--;group=PTR(group,0)) {
   P producer=PTR(group,12);if(!alive(producer) || V(producer,0x14)!=V(e,0x14))continue;
   P items=(B *)group+0x14;U products=256;
   for(P item=PTR(items,0);item && item!=items && products--;item=PTR(item,0))
    if(V(item,12)==V(e,0x10) && SI(item,0x28)>0)return V(item,0x28);
  }
 }
 U seconds=V(PTR(e,0x18),0x60);if(seconds && seconds<=0x7fffffffu/60)return seconds*60;
 /* Directly deployed facilities without a production time follow the original construction animation period. */
animation_time:;
 U count=0;P sequence=recycle_sequence(e,&count);U rate=sequence?V(sequence,0):0;
 if(!rate)rate=V(PTR(e,0x5c),0x60);
 U period=rate && rate<=0x7fffffffu?0x7fffffffu/rate+1:8;
 return period<=0x7fffffffu/frames?period*frames:0x7fffffffu;
}
/* Fix dismantling time at 80 percent of construction time multiplied by the initial remaining-health ratio. */
U flow_recycle_duration(P e,U frames) {
 U ticks=recycle_build_ticks(e,frames);
 U duration=flow_recycle_refund(ticks,V(e,0x90),V(PTR(e,0x18),0x10));
 return duration?duration:1;
}
/* Apply grayscale only during drawing so original saves contain no mod palette addresses. */
static void recycle_render_end(void) {
 cursor_end();
 for(U i=0;i<N;i++)if(recycle_color_ids[i]) {
  P e=mc_entity_first();while(e && mc_entity_slot(e)!=i)e=mc_entity_next(e);
  /* Do not reuse temporary drawing state when an entity slot has been reassigned. */
  if(e && alive(e) && V(e,0x130)==recycle_color_ids[i]) {
   P p=PTR(e,0x5c),g=p?PTR(p,0x68):0;
   if(g && PTR(g,0x30)==gray_map())V(g,0x30)=recycle_colors[i][0];
   P t=PTR(e,0x1c);p=t?PTR(t,4):0;g=p?PTR(p,0x68):0;
   if(g && PTR(g,0x30)==gray_map())V(g,0x30)=recycle_colors[i][1];
   /* Restore pump visibility bits before drawing ends so saves and ownership changes do not retain them. */
   if(g && recycle_colors[i][2])V(g,8)=(V(g,8)&~0x40000000u)|(recycle_colors[i][2]==2?0x40000000u:0);
  }
  recycle_colors[i][0]=recycle_colors[i][1]=recycle_colors[i][2]=0;
  recycle_color_ids[i]=0;
 }
}
void flow_render_begin(void) {
 frame_trace_all(FRAME_RENDER_BEFORE);
 recycle_render_end();if(!flow_is_active())return;
 cursor_begin();
 I palette=0;
 for(P e=mc_entity_first();e;e=mc_entity_next(e))if(recycling(e)) {
  if(!palette) {recycle_palette();palette=1;}
  U slot=mc_entity_slot(e);P p=PTR(e,0x5c),g=PTR(p,0x68);
  recycle_color_ids[slot]=V(e,0x130);
  if(g && V(g,0x30)) {recycle_colors[slot][0]=V(g,0x30);V(g,0x30)=(U)gray_map();V(p,0x88)=1;}
  P t=PTR(e,0x1c);p=t?PTR(t,4):0;g=p?PTR(p,0x68):0;
  /* Keep attachments in the completed stage; hide pumps and turrets once dismantling begins. */
  Flow *s=flow_get(e,0);
  if(g && s && recycle_stage(s,(U)s->origin_x)) {recycle_colors[slot][2]=(V(g,8)&0x40000000u)?2:1;V(g,8)|=0x40000000u;V(p,0x88)=1;}
  if(g && V(g,0x30)) {recycle_colors[slot][1]=V(g,0x30);V(g,0x30)=(U)gray_map();V(p,0x88)=1;}
 }
 frame_trace_all(FRAME_RENDER_AFTER);
}
static void recycle_start(P e) {
 if(!recyclable(e))return;Flow *s=flow_get(e,1);if(s->active.kind==7)return;
 U n=0;recycle_sequence(e,&n);if(!n)return;
 cancel(s,e);s->rally=0;s->active.kind=7;
 P p=PTR(e,0x5c);s->active.x=SI(p,16);s->active.y=SI(p,20);
 s->active.target=V(PTR(e,0x18),12);
 s->origin_x=(I)n;s->origin_y=(I)flow_recycle_duration(e,n);s->leg=0;s->issued=1;
 /* Close production with the original cancellation function to prevent completion during demolition or lost reserved payments. */
 P data=PTR(e,0x20),group=data?PTR(data,0x10):0;if(group) {host_group_cancel(group);V(data,0x10)=0;}
 recycle_frame(e,s);flow_turret_clear(PTR(e,0x1c));
}
static I recycling(P e) {Flow *s=flow_get(e,0);return s && s->active.kind==7 && controlled(e);}
/* Block dismantling behavior at original state-call sites without saving mod function pointers. */
I flow_mode_suspended(P e) {
 if(flow_is_active() && recycling(e)) {host_schedule(PTR(e,12),0x80000000u,1);return 1;}
 return 0;
}
/* Preserve the pump's original function pointer and skip its state calls only while recycling. */
I flow_drill_aux_suspended(P auxiliary) {
 if(!auxiliary || !flow_is_active())return 0;
 P e=PTR(auxiliary,8);if(!recycling(e) || !drill(e))return 0;
 host_schedule(PTR(auxiliary,0),0x80000000u,1);return 1;
}
/* Refund 80 percent of construction cost times the completion-time health ratio, rounding down only at the end. */
U flow_recycle_refund(U cost,U health,U maximum) {
 if(!maximum || !health || cost>0x7fffffffu)return 0;if(health>maximum)health=maximum;
 unsigned long long amount=(unsigned long long)cost*4*health,divisor=(unsigned long long)maximum*5;
 unsigned long long remainder=0;U result=0;
 /* Divide without an external runtime and avoid overflow for large costs and health values. */
 for(I bit=63;bit>=0;bit--) {remainder=(remainder<<1)|((amount>>bit)&1);if(remainder>=divisor){remainder-=divisor;if(bit<32)result|=1u<<bit;}}
 return result;
}
static void recycle_tick(P e,Flow *s) {
 if(s->leg<(U)s->origin_y) {s->leg++;if(s->leg<(U)s->origin_y) {recycle_frame(e,s);return;}}
 U refund=flow_recycle_refund(s->active.target,V(e,0x90),V(PTR(e,0x18),0x10)),owner=s->owner;
 /* Clear the record first so reentry or duplicate commands in the same frame cannot refund twice. */
 zero(s,sizeof(*s));
 P turret=PTR(e,0x1c),gun=turret?PTR(turret,4):0;
 if(gun) {V(gun,0x4c)=V(gun,0x50)=V(gun,0x54)=V(gun,0x58)=0;V(gun,0x88)=1;}
 if(defense(e))host_recycle_defense(e);
 else {
  /* A one-shot marker skips only the later explosions, debris and destruction notification in the original destruction path. */
  V(e,0xdc)=0x52454359u;
  if(PTR(e,0x54))((void (F *)(P))PTR(e,0x54))(e);
  host_recycle_remove(e);
 }
 P p=PTR(e,0x5c);V(p,0x4c)=V(p,0x50)=V(p,0x54)=V(p,0x58)=0;V(p,0x88)=1;
 host_schedule(PTR(e,12),0x80000000u,1);
 U funds=V(&host_money,owner*4);V(&host_money,owner*4)=funds>0x7fffffffu-refund?0x7fffffffu:funds+refund;
}
/* Find the last empty slot in the original bottom panel without changing aircraft or research buttons. */
static I recycle_bounds(I *x,I *y) {
 if(!host_sidebar_background || !flow_is_active())return 0;
 P sentinel=&host_sprite_list;U limit=32768;
 for(P p=PTR(sentinel,0);p && p!=sentinel && limit--;p=PTR(p,0))if(V(p,12)==30 && (U)p==host_sidebar_background) {
  P frame=PTR(p,0x54),header=frame?PTR(frame,12):0,image=header?PTR(header,8):0;
  if(!image || SI(image,0)!=32 || SI(image,4)<96 || SI(image,4)>4096 || (V(image,4)&31))return 0;
  *x=(SI(p,16)>>8)-SI(frame,0);*y=(SI(p,20)>>8)-SI(frame,4)+SI(image,4)-32;
  return *x>=0 && *y>=0 && *x+32<=(I)host_view_width && *y+32<=(I)host_view_height;
 }
 return 0;
}
static U recycle_ui_event(P sender,U event,P param,P target) {
 if(flow_is_active() && target && event==0x5e7 && (V(target,12)==0xbaba || V(target,12)==0xbbbb))flow_recycle_armed=0;
 return event;
}
static I recycle_button(I x,I y) {
 I bx,by;return recycle_bounds(&bx,&by) && x>=bx*256 && x<(bx+32)*256 && y>=by*256 && y<(by+32)*256;
}
/* Keyboard input only arms the mode; check the target after original mouse hit testing. */
static void recycle_input(P c,U pressed) {
 if(pressed&4) {flow_recycle_armed=1;flow_patrol_armed=0;}
 if((host_mouse_press&32) || speed_key(27)) {flow_recycle_armed=0;if(recycle_mouse==2)recycle_mouse=1;}
}
/* Consume presses and releases in the empty slot without conflicting with disabled production-button events. */
static I recycle_world_left(P c) {
 if(!c || !flow_is_active() || host_pause || mc_modal_owner!=-1 || host_chat_active
  || ((P (S *)(void))host_foreground)()!=(P)host_window) {recycle_mouse=0;return 0;}
 I over=recycle_button(host_mouse_x,host_mouse_y);
 if(!recycle_mouse && (host_mouse_press&16) && over)recycle_mouse=2;
 if(recycle_mouse) {
  if(!(host_mouse_held&16) || (host_mouse_release&16)) {
   if(recycle_mouse==2 && over && !(host_mouse_press&32) && !speed_key(27)) {flow_recycle_armed=1;flow_patrol_armed=0;}
   recycle_mouse=0;
  }
  host_mouse_press&=~16u;host_mouse_release&=~16u;host_mouse_held&=~16u;return 1;
 }
 if(!flow_recycle_armed)return 0;
 if(host_mouse_press&16) {
  if(host_view_width<=32 || host_mouse_x>=(host_view_width-32)*256 || host_mouse_y>=host_view_height*256
   || flow_minimap_contains((I)host_mouse_x,(I)host_mouse_y))return 0;
  P script=PTR(c,0x1c);P e=script?PTR(script,0x3c):0;
  if(mc_entity_slot(e)<N && friendly(e) && recyclable(e) && packet(29,V(e,0x130),0,0))flow_recycle_armed=0;
  recycle_mouse=1;host_mouse_press&=~16u;host_mouse_release&=~16u;host_mouse_held&=~16u;
  return 1;
 }
 return 0;
}
static void extras_reset(void) {
 flow_recycle_armed=recycle_mouse=point_generation=0;ground_ready=0;zero(&ground_image,sizeof(ground_image));
}
/* Save projectile list ordinals and coordinates, then reconnect virtual aim-point addresses after loading. */
static I ground_save(P file) {
 zero(&ground_image,sizeof(ground_image));ground_image.magic=POINT_MAGIC;ground_image.size=sizeof(ground_image);
 P sentinel=&host_sprite_list;U ordinal=1;
 for(P p=PTR(sentinel,0);p && p!=sentinel && ordinal<32768;p=PTR(p,0),ordinal++) {
  P s=PTR(p,0x6c),e=s?PTR(s,0x3c):0;if(!flow_ground_target(e))continue;
  if(ground_image.count>=GROUND_SAVES)return 0;
  GroundSave *d=&ground_image.records[ground_image.count++];d->ordinal=ordinal;d->owner=V(e,0x14);
  d->x=SI(PTR(e,0x5c),16);d->y=SI(PTR(e,0x5c),20);
 }
 ground_image.hash=mc_hash_bytes((B *)&ground_image+12,sizeof(ground_image)-12);
 return mc_write(&ground_image,1,sizeof(ground_image),file)==sizeof(ground_image);
}
static I ground_load(P file,I present) {
 zero(&ground_image,sizeof(ground_image));if(!present)return 1;
 if(mc_read(&ground_image,1,sizeof(ground_image),file)!=sizeof(ground_image) || ground_image.magic!=POINT_MAGIC
  || ground_image.size!=sizeof(ground_image) || ground_image.count>GROUND_SAVES
  || ground_image.hash!=mc_hash_bytes((B *)&ground_image+12,sizeof(ground_image)-12))return 0;
 for(U i=0;i<ground_image.count;i++) {GroundSave *s=&ground_image.records[i];
  if(!s->ordinal || s->ordinal>=32768 || s->owner<1 || s->owner>6 || !valid_point(s->x,s->y))return 0;
  for(U j=0;j<i;j++)if(ground_image.records[j].ordinal==s->ordinal)return 0;
 }
 return 1;
}
static void ground_loaded(void) {
 P sentinel=&host_sprite_list;U ordinal=1;
 for(P p=PTR(sentinel,0);p && p!=sentinel && ordinal<32768;p=PTR(p,0),ordinal++)
  for(U i=0;i<ground_image.count;i++) {GroundSave *s=&ground_image.records[i];
   if(s->ordinal==ordinal && V(p,0x6c)) {P target=point_get(s->owner,s->x,s->y);if(target)V(PTR(p,0x6c),0x3c)=(U)target;}
  }
 for(P e=mc_entity_first();e;e=mc_entity_next(e))if(friendly(e)) {
  Flow *s=flow_get(e,0);if(!s)continue;
  if(s->active.kind==6) {s->issued=0;V(e,0xe0)=V(e,0xe4)=V(e,0xec)=V(e,0xf0)=0;flow_turret_clear(PTR(e,0x1c));ground_issue(e,s);}
  if(s->active.kind==7) {
   /* Convert older saves' short fixed periods to construction-based timing while preserving progress. */
   if(!s->issued) {
    U duration=flow_recycle_duration(e,(U)s->origin_x);
    s->leg=(U)(((long long)s->leg*duration)/s->origin_y);s->origin_y=(I)duration;s->issued=1;
   }
   recycle_palette();recycle_frame(e,s);
  }
 }
}

/* Draw arrows in the last empty background slot, preserving borders and other button artwork. */
static void recycle_draw(void) {
 if(!flow_is_active() || !input_controller || !host_surface || (host_depth!=8 && host_depth!=16)
  || host_view_width<64 || host_view_width>host_screen_width || host_view_height>host_screen_height)return;
 I x,y;if(!recycle_bounds(&x,&y))return;
 bpp=host_depth/8;width=host_view_width;height=host_view_height;
 if(host_pitch<host_screen_width*(U)bpp)return;
 U ink=0xa443;
 if(bpp==1) {
  B *pal=(B *)&host_palette;U best=0xffffffff;
  for(U i=0;i<256;i++) {I r=pal[4*i+2]-160,g=pal[4*i+1]-136,b=pal[4*i]-24;U d=r*r+g*g+b*b;if(d<best){best=d;ink=i;}}
 }
 I over=recycle_button(host_mouse_x,host_mouse_y);
 I down=recycle_mouse==2 && over;
 /* Center the fixed mask so all three arrows and the central gap remain legible in the small original button. */
 for(U j=0;j<25;j++)for(U i=0;i<24;i++)if(recycle_arrows[j]&(1u<<i))pixel(x+(I)i+3+down,y+(I)j+2+down,ink);
 if(over || flow_recycle_armed) {
  const char *t=flow_recycle_armed?"Select building to recycle":"Recycle (R) - 80% x HP";
  mc_draw_text(t,x-(flow_recycle_armed?216:192)-4,y-14);
 }
}
