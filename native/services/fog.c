/* Track current vision and last observations separately from original exploration grids and actual entity state. */
typedef unsigned int U;
typedef unsigned short H;
typedef unsigned char B;
typedef int I;
typedef void *P;
#define F __attribute__((fastcall))
#define S __attribute__((stdcall))
#define V(p,o) (*(U *)((B *)(p)+(o)))
#define SI(p,o) (*(I *)((B *)(p)+(o)))
#define PTR(p,o) ((P)V(p,o))
#define MAX_SIDE 512
#define TILES 32768
#define BUCKETS 65536
#define STAGES 16384
#define FADE 3000
#define MAGIC 0x4746314bu
#include "fog_edges.h"
extern U host_player,host_map_width,host_map_height,host_camera_x,host_camera_y;
extern U host_view_width,host_view_height,host_screen_width,host_screen_height;
extern U host_surface,host_pitch,host_depth,host_rmask,host_gmask,host_bmask;
extern U host_time,host_virtual_alloc,host_virtual_free,host_foreground,host_window;
extern U host_layer_head,host_sprite_head,host_menu,host_mission;
extern U host_singleplayer;
extern U host_map_database;
extern U host_building_sizes;
extern U host_minimap,host_minimap_width,host_minimap_height,host_minimap_black;
extern U host_explored,host_explored_stride,host_black_tile;
extern U host_jobs_a,host_jobs_b;
extern U host_file_create,host_file_read,host_file_write,host_file_flush,host_handle_close;
extern U host_module_handle,host_proc_address;
extern H host_pause;
extern B host_palette[];
extern I mc_is_active(void),mc_modal_owner;
extern P mc_entity_first(void),mc_entity_next(P);
extern U mc_entity_slot(P);
extern I mc_turret_clear_target(P);
extern I mc_write(P,U,U,P),mc_read(P,U,U,P);
extern void mc_draw_text(const char *,I,I);
extern U mcn_status(void),mcn_players(void),mcn_lobby_context(void);
extern I mcn_lobby_get(U),mcn_lobby_set(U,U);
extern void mcn_stop(U,U);
extern P F host_job_create(P,P);
extern B host_rect_ui_first[],host_rect_ui_next[];
extern void F fog_job_update(P,P);
extern void F fog_job_draw(P,P);

typedef struct { H age;B seen,visible;U base,memory,stage,record; } Cell;
typedef struct { U hash,next,refs;B pixels[1024]; } Tile;
typedef struct { U cell;B pixels[1024]; } Stage;
typedef struct { P pointer;I z;U original; } Layer;
typedef struct { U magic,version,size,enabled,width,height,level_a,level_b,tiles,hash; } Header;
typedef struct { H age;B seen,visible;U base,memory; } WireCell;
typedef struct { P job,source,update;U flags,previous; } Hidden;
Cell *fog_cells;
static I *difference;
static Tile *bank;
static U *buckets,*free_ids;
static Stage *stages;
static B *decoded;
static B *opaque;
static const B *edge_tiles[16];
static WireCell *wire;
static U free_count,stage_count,width,height,count,ready,last_time,last_refresh,loaded,configured,map_id,fresh,new_visible,observing_new;
static U palette_hash,color16[256],dark[17][256],failure,notice_until;
static Layer layers[8];static U layer_count;
static Hidden hidden[2600];static U hidden_count;
static U hidden_slots[8192];
static P drawing_job;
static U draw_data[3];
U fog_enabled;
U fog_module;
static U defaults;
static U match_enabled,match_players,match_width,match_height;
static B *match_vision;
static I *match_difference;
static void read_default(void);
static void find_layers(void);
static void copy(P dst,const void *src,U n) {B *d=dst;const B *s=src;while(n--)*d++=*s++;}
static void zero(P dst,U n) {B *d=dst;while(n--)*d++=0;}
static I equal(const void *a,const void *b,U n) {const B *x=a,*y=b;while(n--)if(*x++!=*y++)return 0;return 1;}
static U hash_add(U h,const void *p,U n) {const B *b=p;while(n--)h=(h^*b++)*16777619u;return h;}
static U now(void) {return ((U(S *)(void))host_time)();}
static P allocate(U n) {return ((P(S *)(P,U,U,U))host_virtual_alloc)(0,n,0x3000,4);}
static void release(P p) {if(p)((I(S *)(P,U,U))host_virtual_free)(p,0,0x8000);}
/* Allocate multiplayer observation buffers for the actual map size and free them when the session ends. */
static void clear_match(void) {
 release(match_vision);release(match_difference);match_vision=0;match_difference=0;
 match_enabled=match_players=match_width=match_height=0;
}
static I alive(P e) {return e && mc_entity_slot(e)<599 && V(e,0x130) && !V(e,0x8c) && SI(e,0x90)>0 && V(e,0x5c);}
/* Restore the original default four-cell vision only for mobile forces and ordinary buildings, excluding radar and neutral facilities. */
static I sight_radius(P e) {
 I sight=SI(PTR(e,0x18),0x20);U type=V(e,0x10);
 if(!sight && ((type<=41 && SI(PTR(e,0x18),0x14)>0) || (type>=46 && type<=51) || (type>=58 && type<=66)))return 4;
 if(sight<=0)return 0;
 return sight>128?sight>>5:4;
}
typedef struct { I left,top,right,bottom; } SightBounds;
/* Use original occupancy tables and fixed placement metadata for buildings, not sprite, turret or construction-animation origins. */
static I sight_bounds(P e,U w,U h,SightBounds *out) {
 I radius=sight_radius(e);if(!radius)return 0;if(radius>MAX_SIDE)radius=MAX_SIDE;
 P sprite=PTR(e,0x5c);I x=SI(sprite,16)>>13,y=SI(sprite,20)>>13,cells_x=0,cells_y=0;
 for(U i=0;i<64;i++) {
  P row=(B *)&host_building_sizes+i*24;I type=SI(row,0);if(type<0)break;if((U)type!=V(e,0x10))continue;
  P anchor=PTR(e,0x6c);cells_x=SI(row,4);cells_y=SI(row,8);
  /* Do not create vision from an incorrect sprite position before original placement initialization. */
  if(!anchor || V(anchor,0)!=3 || cells_x<1 || cells_x>MAX_SIDE || cells_y<1 || cells_y>MAX_SIDE)return 0;
  x=(SI(sprite,16)+SI(anchor,4))>>13;y=(SI(sprite,20)+SI(anchor,8))>>13;break;
 }
 /* Add the radius on both sides of the occupied width and height: a 2-by-3 building with radius four covers 10 by 11 cells. */
 I l=x-radius,r=x+cells_x+radius,t=y-radius,b=y+cells_y+radius;
 if(l<0)l=0;if(t<0)t=0;if(r>(I)w)r=w;if(b>(I)h)b=h;if(l>=r || t>=b)return 0;
 out->left=l;out->top=t;out->right=r;out->bottom=b;return 1;
}
static I networked(void) {return !host_singleplayer && host_mission;}
I fog_available(void) {return (mc_is_active() || (networked() && mcn_status()==2)) && host_map_width && host_map_width<=MAX_SIDE && host_map_height && host_map_height<=MAX_SIDE;}
/* Save main-menu defaults locally; only the host publishes lobby values through the original session. */
void fog_option_refresh(void) {
 if(host_mission)return;read_default();U room=mcn_lobby_context();
 if(room&1) {
  I value=mcn_lobby_get(fog_module);
  if(value<0 && room&2 && mcn_lobby_set(fog_module,defaults))value=mcn_lobby_get(fog_module);
  fog_enabled=value>=0 && value<=2?(U)value:0;
 }else fog_enabled=defaults;
}
I fog_option_available(void) {U room=mcn_lobby_context();return !host_mission && (!(room&1) || (room&2));}
static I running(void) {return fog_enabled && ready && fog_available();}
static U hidden_slot(P job) {
 U at=(((U)job>>2)*2654435761u)&8191;
 for(U n=0;n<8192;n++,at=(at+1)&8191)
  if(!hidden_slots[at] || hidden[hidden_slots[at]-1].job==job)return at;
 return 8192;
}
static void restore_jobs(void) {
 if(!hidden_count)return;
 /* Find the same job in the current original job list instead of directly reading a freed job address. */
 P heads[2]={&host_jobs_a,&host_jobs_b};
 for(U h=0;h<2;h++) {
  P head=heads[h];U limit=32768;
  for(P p=PTR(head,0);p && p!=head && limit--;p=PTR(p,0)) {
   U at=hidden_slot(p);if(at==8192 || !hidden_slots[at])continue;
   Hidden *saved=&hidden[hidden_slots[at]-1];
   if(PTR(p,12)!=saved->source || PTR(p,16)!=saved->update)continue;
   /* Restore only visibility bits changed by fog, preserving original removal marks and other updates. */
   V(p,8)=(V(p,8)&~0x40000000u)|(saved->flags&0x40000000u);
   V(p,0x14)=(V(p,0x14)&~0x40000000u)|(saved->previous&0x40000000u);
  }
 }
 hidden_count=0;zero(hidden_slots,sizeof(hidden_slots));
}
static void clear_memory(void) {
 restore_jobs();release(fog_cells);release(difference);release(bank);release(buckets);release(free_ids);release(stages);release(decoded);release(wire);
 fog_cells=0;difference=0;bank=0;buckets=free_ids=0;stages=0;decoded=0;wire=0;ready=count=width=height=free_count=stage_count=fresh=new_visible=observing_new=0;
 opaque=0;zero(edge_tiles,sizeof(edge_tiles));
}
static void fail(void) {clear_memory();if(!networked())fog_enabled=0;failure=1;notice_until=now()+8000;}
/* Allocate working buffers only while enabled and free them when disabled; the image dictionary shares identical pixels. */
static I initialize(void) {
 if(ready)return 1;if(!fog_available())return 0;
 width=host_map_width;height=host_map_height;count=width*height;
 fog_cells=allocate(count*sizeof(Cell));difference=allocate((width+1)*(height+1)*4);
 bank=allocate(TILES*sizeof(Tile));buckets=allocate(BUCKETS*4);free_ids=allocate(TILES*4);
 stages=allocate(STAGES*sizeof(Stage));decoded=allocate(512*512*2);wire=allocate(count*sizeof(WireCell));
 if(!fog_cells || !difference || !bank || !buckets || !free_ids || !stages || !decoded || !wire) {clear_memory();return 0;}
 opaque=decoded+512*512;
 /* Use the four corner visibility states to select one of the map's sixteen original edge images. */
 if(host_map_database) {
  P group=PTR((P)host_map_database,4),layer=group && V(group,0) && V(group,0)<=32?PTR(group,4):0;
  if(layer && V(layer,4)==32 && V(layer,8)==32 && V(layer,12)*V(layer,16)>=16 && V(layer,12)<=MAX_SIDE+4 && V(layer,16)<=MAX_SIDE+4) {
   for(U i=0;i<16;i++) {
    const B *tile=PTR(layer,20+i*4);if(!tile)continue;tile+=4;
    U mask=(tile[0]!=0)|((tile[31]!=0)<<1)|((tile[992]!=0)<<2)|((tile[1023]!=0)<<3);edge_tiles[mask]=tile;
   }
  }
 }
 for(U i=0;i<count;i++) {
  fog_cells[i].age=FADE;
  if(host_explored && host_explored_stride==width+4) {
   U at=((i/width)+2)*host_explored_stride+i%width+2;
   fog_cells[i].seen=V((P)host_explored,at*4)!=host_black_tile;
  }
 }
 for(U i=TILES-1;i;i--)free_ids[free_count++]=i;
 find_layers();map_id=2166136261u;
 if(!layer_count || layer_count>8){clear_memory();return 0;}
 /* Check original layer geometry and palette rather than mutable cell images so restoration survives terrain destruction. */
 for(U i=0;i<layer_count;i++)if(layers[i].original)map_id=hash_add(map_id,(B *)layers[i].pointer+4,16);
 if(host_map_database) {
  P map=PTR((P)host_map_database,0);U n=map?V(map,0):0;
  if(n && n<=32) {U colors=V(map,4+n*4);if(colors && colors<=256)map_id=hash_add(map_id,(B *)map+8+n*4,colors*4);}
 }
 ready=fresh=1;last_time=now();last_refresh=last_time-100;return 1;
}
static void retain(U id) {if(id)bank[id].refs++;}
static void drop(U id) {
 if(!id || --bank[id].refs)return;
 U *at=&buckets[bank[id].hash&(BUCKETS-1)];while(*at && *at!=id)at=&bank[*at].next;
 if(*at==id)*at=bank[id].next;free_ids[free_count++]=id;
}
static void set_id(U *at,U id) {if(*at!=id){retain(id);drop(*at);*at=id;}}
static U intern(const B *pixels) {
 U h=hash_add(2166136261u,pixels,1024),bucket=h&(BUCKETS-1);
 for(U id=buckets[bucket];id;id=bank[id].next)if(bank[id].hash==h && equal(bank[id].pixels,pixels,1024))return id;
 if(!free_count)return 0;
 U id=free_ids[--free_count];bank[id].hash=h;bank[id].refs=0;bank[id].next=buckets[bucket];buckets[bucket]=id;copy(bank[id].pixels,pixels,1024);return id;
}
I fog_visible(I x,I y) {
 if(!running())return 1;x>>=13;y>>=13;
 return x>=0 && y>=0 && (U)x<width && (U)y<height && fog_cells[(U)y*width+(U)x].visible;
}
I fog_target(U observer,P e) {
 if(!e)return 1;
 if(networked()) {
  if(mcn_status()!=2 || !match_enabled || observer<1 || observer>6 || !(match_players&(1U<<(observer-1))))return 1;
  if(mc_entity_slot(e)>=599)return 1;
  if(!alive(e))return 0;
  if(V(e,0x14)==observer)return 1;
  P p=PTR(e,0x5c);if(!p)return 0;I x=SI(p,16)>>13,y=SI(p,20)>>13;
  return x>=0 && y>=0 && (U)x<match_width && (U)y<match_height && (match_vision[(U)y*match_width+(U)x]&(1U<<(observer-1)))!=0;
 }
 if(!running() || observer!=host_player)return 1;
 if(mc_entity_slot(e)>=599)return 1;
 /* Exclude dead entities before vision queries because their sprites may already be freed. */
 if(!alive(e))return 0;
 if(V(e,0x14)==host_player)return 1;
 P p=PTR(e,0x5c);return p && fog_visible(SI(p,16),SI(p,20));
}
/* Preserve the original range function's generation-ID check before reading sprites from potentially reused slots. */
I fog_range(P self,P target,U generation) {
 if(!target)return 0;
 if(mc_entity_slot(target)<599 && (V(target,0x130)!=generation || !alive(target)))return 0;
 return !self || fog_target(V(self,0x14),target);
}
static I sprite_visible(P sprite);
/* Display and inspection selection follow currently visible sprite fragments without changing shared combat targeting. */
static I inspect_visible(P e) {
 if(!e || fog_target(host_player,e))return 1;
 if(mc_entity_slot(e)<599 && !alive(e))return 0;
 P sprite=PTR(e,0x5c);return sprite && sprite_visible(sprite);
}
/* The original rectangle iterator returns scripts, not entities; evaluate only the dereferenced entity. */
I fog_select(P script) {P e=script?PTR(script,0x3c):0;return inspect_visible(e);}
/* Keep multiplayer iterators used by remote commands unchanged; filter only verified local selection calls. */
I fog_select_from(P script,U caller) {
 if(networked() && caller!=(U)host_rect_ui_first && caller!=(U)host_rect_ui_next)return 1;
 return fog_select(script);
}
static void forget_targets(U owners) {
 for(P e=mc_entity_first();e;e=mc_entity_next(e))if(alive(e)) {
  U owner=V(e,0x14);if(owner<1 || owner>6 || !(owners&(1U<<(owner-1))))continue;
  if(!fog_target(owner,PTR(e,0xe0)))V(e,0xe0)=V(e,0xe4)=V(e,0xec)=V(e,0xf0)=V(e,0xf4)=0;
  else if(!fog_target(owner,PTR(e,0xe4)))V(e,0xe4)=V(e,0xf0)=0;
  P t=PTR(e,0x1c);if(t) {
   extern B host_turret_idle[],host_turret_turn[],host_turret_aim[],host_turret_fire[];
   P mode=PTR(t,16);
   /* Losing a target through fog must not skip the original attack-ending frame transition. */
   if((mode==host_turret_idle || mode==host_turret_turn || mode==host_turret_aim || mode==host_turret_fire)
    && !fog_target(owner,PTR(t,12)))mc_turret_clear_target(t);
  }
 }
}
static void forget_hidden_targets(void) {if(!networked() && running() && host_player>=1 && host_player<=6)forget_targets(1U<<(host_player-1));}
/* Calculate combat visibility per human owner on each replica's shared tick, independent of local display and time. */
static void shared_vision(void) {
 U w=match_width,h=match_height,stride=w+1;zero(match_vision,w*h);
 for(U owner=1;owner<=6;owner++)if(match_players&(1U<<(owner-1))) {
  zero(match_difference,stride*(h+1)*4);
  for(P e=mc_entity_first();e;e=mc_entity_next(e))if(alive(e) && V(e,0x14)==owner && V(e,0x18)) {
   SightBounds area;if(!sight_bounds(e,w,h,&area))continue;
   I l=area.left,r=area.right,t=area.top,b=area.bottom;
   match_difference[t*stride+l]++;match_difference[t*stride+r]--;match_difference[b*stride+l]--;match_difference[b*stride+r]++;
  }
  for(U y=0;y<h;y++){I sum=0;for(U x=0;x<w;x++){
   U d=y*stride+x;sum+=match_difference[d];match_difference[d]=sum+(y?match_difference[d-stride]:0);
   if(match_difference[d]>0)match_vision[y*w+x]|=(B)(1U<<(owner-1));
  }}
 }
}
void fog_network_ready(U seed,U players) {
 (void)seed;clear_match();I value=mcn_lobby_get(fog_module);match_players=players;match_width=host_map_width;match_height=host_map_height;
 if(value<0 || value>2 || (value>0 && (!match_width || match_width>MAX_SIDE || !match_height || match_height>MAX_SIDE))){mcn_stop(fog_module,101);return;}
 match_enabled=(U)value;fog_enabled=match_enabled;failure=0;
 if(!match_enabled){match_width=match_height=0;return;}
 if(match_enabled) {
  match_vision=allocate(match_width*match_height);match_difference=allocate((match_width+1)*(match_height+1)*4);
  if(!match_vision || !match_difference){clear_match();fog_enabled=0;mcn_stop(fog_module,101);return;}
 }
}
void fog_network_tick(U tick) {
 (void)tick;if(failure==1 && match_enabled){mcn_stop(fog_module,102);return;}
 match_players=mcn_players();if(match_enabled){shared_vision();forget_targets(match_players);}
}
U fog_network_checksum(void) {
 U state[4]={match_enabled,match_players,match_width,match_height};U h=hash_add(2166136261u,state,sizeof(state));
 return match_enabled?hash_add(h,match_vision,match_width*match_height):h;
}
void fog_network_command(U sender,U command,U a,U b,U tick) {(void)sender;(void)command;(void)a;(void)b;(void)tick;}
I fog_network_validate(U sender,U command,U a,U b) {(void)sender;(void)command;(void)a;(void)b;return 0;}
void fog_network_decide(U tick) {(void)tick;}
/* Compute rectangular vision unions with a difference grid, retaining stationary units and overlapping providers. */
static void vision(U elapsed) {
 U stride=width+1;zero(difference,stride*(height+1)*4);
 if(!networked())for(P e=mc_entity_first();e;e=mc_entity_next(e))if(alive(e) && V(e,0x14)==host_player && V(e,0x18)) {
  SightBounds area;if(!sight_bounds(e,width,height,&area))continue;
  I l=area.left,r=area.right,t=area.top,b=area.bottom;
  difference[t*stride+l]++;difference[t*stride+r]--;difference[b*stride+l]--;difference[b*stride+r]++;
 }
 for(U y=0;y<height;y++) {I sum=0;for(U x=0;x<width;x++) {
  U d=y*stride+x;sum+=difference[d];if(y)difference[d]=sum+difference[d-stride];else difference[d]=sum;
  Cell *c=&fog_cells[y*width+x];I visible=networked()?(match_vision[y*width+x]&(1U<<(host_player-1)))!=0:difference[d]>0;
  if(visible) {if(!c->visible){c->record=1;new_visible=1;}c->age=0;c->seen=1;c->visible=1;}
  else {if(c->visible)c->age=0;else if(c->age<FADE)c->age=(H)(elapsed>=FADE-c->age?FADE:c->age+elapsed);c->visible=0;}
 }}
}
static void find_layers(void) {
 layer_count=0;P sentinel=&host_layer_head;U limit=32;
 for(P n=PTR(sentinel,0);n && n!=sentinel && limit--;n=PTR(n,0)) {
  P p=PTR(n,12),job=PTR(n,8);I z=SI(n,16);U original=z<0x10000000;
  extern B host_upper_layer[];
  /* The original updater places upper terrain below the bitmap's initial depth; preserve the previous save fingerprint. */
  if(!original){if(!job || PTR(job,16)!=host_upper_layer)continue;z=0xfffff;}
  if(!p || V(p,4)!=32 || V(p,8)!=32 || V(p,12)>MAX_SIDE+4 || V(p,16)>MAX_SIDE+4)continue;
  if(layer_count==8){layer_count=9;break;}U at=layer_count++;
  while(at && layers[at-1].z>z){layers[at]=layers[at-1];at--;}
  layers[at].pointer=p;layers[at].z=z;layers[at].original=original;
 }
}
static I terrain(void) {
 find_layers();if(!layer_count || layer_count>8)return 0;B pixels[1024];
 for(U y=0;y<height;y++)for(U x=0;x<width;x++) {
  Cell *c=&fog_cells[y*width+x];if((!c->visible && !(fresh && c->seen)) || (observing_new && !c->record))continue;zero(pixels,1024);
  for(U layer=0;layer<layer_count;layer++) {
   P p=layers[layer].pointer;U w=V(p,12),h=V(p,16);if(x>=w || y>=h)continue;
   B *tile=PTR(p,20+(y*w+x)*4);if(!tile)continue;tile+=4;
   if(!layer)copy(pixels,tile,1024);else for(U i=0;i<1024;i++)if(tile[i])pixels[i]=tile[i];
  }
  U id=intern(pixels);if(!id)return 0;set_id(&c->base,id);set_id(&c->memory,id);c->stage=0;
 }
 fresh=0;return 1;
}
static B *stage(U cell) {
 Cell *c=&fog_cells[cell];if(c->stage)return stages[c->stage-1].pixels;
 if(stage_count==STAGES)return 0;Stage *s=&stages[stage_count++];s->cell=cell;c->stage=stage_count;
 if(c->memory)copy(s->pixels,bank[c->memory].pixels,1024);else zero(s->pixels,1024);return s->pixels;
}
/* Decode compressed sprites into owned pixels and update only observed cell fragments. */
I fog_observe_sprite(P sprite) {
 P frame=PTR(sprite,0x54),job=PTR(sprite,0x68);if(!frame || !job || (V(job,8)&0xc0000000u))return 1;
 /* Do not capture cursors or HUD in world observations. */
 if(SI(job,0x2c)>=0x10000000)return 1;
 P flags=PTR(frame,12);
 I left=(SI(sprite,16)>>8)-SI(frame,0),top=(SI(sprite,20)>>8)-SI(frame,4);
 extern B host_world_sprite[],host_world_sprite_flat[],host_world_sprite_low[],host_oil_sprite[];
 P update=PTR(job,16);
 if(update==host_world_sprite)top-=SI(sprite,24)>>9;
 /* Read the actual mod-replaced drawing result from a separate job copy instead of remembering the wrong original image. */
 if(update==host_world_sprite || update==host_world_sprite_flat || update==host_world_sprite_low || update==host_oil_sprite){
  U packet[13];copy(packet,job,sizeof(packet));
  ((void(F *)(P,P))update)(sprite,packet);
  flags=PTR(packet,0x18);left=SI(packet,0x24)+(SI(&host_camera_x,0)>>8);top=SI(packet,0x28)+(SI(&host_camera_y,0)>>8);
 }
 if(!flags)return 1;P image=PTR(flags,8);if(!image)return 1;
 U w=V(image,0),h=V(image,4);if(!w || w>512 || !h || h>512)return 1;
 I right=left+(I)w,bottom=top+(I)h;if(right<=0 || bottom<=0 || left>=(I)width*32 || top>=(I)height*32)return 1;
 I l=left<0?0:left>>5,t=top<0?0:top>>5,r=right>(I)width*32?(I)width:(right+31)>>5,b=bottom>(I)height*32?(I)height:(bottom+31)>>5;
 I any=0;for(I y=t;y<b && !any;y++)for(I x=l;x<r;x++) {Cell *c=&fog_cells[(U)y*width+(U)x];if(c->visible && (!observing_new || c->record)){any=1;break;}}
 if(!any)return 1;
 zero(decoded,w*h);zero(opaque,w*h);B *src=(B *)image+9;U packed=*((B *)image+8)==2;
 if(packed) {
  for(U y=0;y<h;y++) {U size=*src++;if(!size)return 0;B *end=src+size-1;U x=0,skip=1;
   while(src<end) {U run=*src++;if(run>w-x || (!skip && run>(U)(end-src)))return 0;
    if(!skip) {copy(decoded+y*w+x,src,run);for(U i=0;i<run;i++)opaque[y*w+x+i]=1;src+=run;}x+=run;skip=!skip;
   }
  }
 } else {copy(decoded,src,w*h);for(U i=0;i<w*h;i++)opaque[i]=1;}
 /* Apply the same 256-byte alignment rule as original compressed drawing. */
 B *map=packed && (V(job,8)&0x10000000u) && V(job,0x30)?(B *)((V(job,0x30)+255)&~255u):0;U flip=V(flags,4)&1;
 for(U y=0;y<h;y++) {I wy=top+(I)y;if(wy<0 || wy>=(I)height*32)continue;
  for(U x=0;x<w;x++) {I wx=left+(I)x;if(wx<0 || wx>=(I)width*32)continue;
   U at=y*w+(flip?w-1-x:x);if(!opaque[at])continue;B pixel=decoded[at];
   U cell=((U)wy>>5)*width+((U)wx>>5);if(!fog_cells[cell].visible || (observing_new && !fog_cells[cell].record))continue;
   B *out=stage(cell);if(!out)return 0;out[((U)wy&31)*32+((U)wx&31)]=map?map[pixel]:pixel;
  }
 }
 return 1;
}
static I scenery(void) {
 /* Keep original oil and tech bunkers in last-seen static terrain regardless of the building-remnant option. */
 extern B host_oil_sprite[];P head=&host_sprite_head;U limit=4096;
 for(P p=PTR(head,0);p && p!=head && limit--;p=PTR(p,0)) {
  P job=PTR(p,0x68);if(job && PTR(job,16)==host_oil_sprite && !fog_observe_sprite(p))return 0;
 }
 for(P e=mc_entity_first();e;e=mc_entity_next(e))
  if(alive(e) && V(e,0x10)==67 && !fog_observe_sprite(PTR(e,0x5c)))return 0;
 for(U i=0;i<stage_count;i++) {
  Cell *c=&fog_cells[stages[i].cell];U id=intern(stages[i].pixels);if(!id)return 0;
  set_id(&c->base,id);set_id(&c->memory,id);c->stage=0;
 }
 stage_count=0;return 1;
}
static I buildings(void) {
 /* Composite building bodies and separate turrets by world coordinates and drawing depth. */
 P parts[1200];I depth[1200];U used=0;
 for(P e=mc_entity_first();e;e=mc_entity_next(e))if(alive(e) && V(e,0x18) && SI(PTR(e,0x18),0x14)==0) {
  P ps[2];ps[0]=PTR(e,0x5c);P t=PTR(e,0x1c);ps[1]=t?PTR(t,4):0;
  for(U p=0;p<2;p++)if(ps[p] && used<1200) {
   I z=(SI(ps[p],20)+SI(ps[p],24))>>8;U at=used++;
   while(at && depth[at-1]>z){depth[at]=depth[at-1];parts[at]=parts[at-1];at--;}
   depth[at]=z;parts[at]=ps[p];
  }
 }
 for(U i=0;i<used;i++)if(!fog_observe_sprite(parts[i]))return 0;
 for(U i=0;i<stage_count;i++) {U id=intern(stages[i].pixels);if(!id)return 0;set_id(&fog_cells[stages[i].cell].memory,id);}
 for(U i=0;i<count;i++)fog_cells[i].record=0;
 new_visible=0;stage_count=0;return 1;
}
static void hide(P job) {
 if(!job || hidden_count>=2600)return;
 U at=hidden_slot(job);if(at==8192 || hidden_slots[at])return;
 hidden[hidden_count].job=job;hidden[hidden_count].source=PTR(job,12);hidden[hidden_count].update=PTR(job,16);
 hidden[hidden_count].flags=V(job,8);hidden[hidden_count].previous=V(job,0x14);hidden_count++;
 hidden_slots[at]=hidden_count;
 V(job,8)|=0x40000000u;V(job,0x14)|=0x40000000u;
}
/* Keep fragments overlapping visible cells even when the center is hidden; mask the rest during world compositing. */
static I sprite_visible(P sprite) {
 if(fog_visible(SI(sprite,16),SI(sprite,20)))return 1;
 P frame=PTR(sprite,0x54);if(!frame)return 0;P flags=PTR(frame,12),image=flags?PTR(flags,8):0;if(!image)return 0;
 U w=V(image,0),h=V(image,4);if(!w || w>512 || !h || h>512)return 0;
 I left=(SI(sprite,16)>>8)-SI(frame,0),top=(SI(sprite,20)>>8)-SI(frame,4),right=left+(I)w;
 P job=PTR(sprite,0x68);extern B host_world_sprite[];
 if(job && PTR(job,16)==host_world_sprite)top-=SI(sprite,24)>>9;
 I bottom=top+(I)h;if(right<=0 || bottom<=0 || left>=(I)width*32 || top>=(I)height*32)return 0;
 I l=left<0?0:left>>5,t=top<0?0:top>>5,r=right>(I)width*32?(I)width:(right+31)>>5,b=bottom>(I)height*32?(I)height:(bottom+31)>>5;
 for(I y=t;y<b;y++)for(I x=l;x<r;x++)if(fog_cells[(U)y*width+(U)x].visible)return 1;
 return 0;
}
static void hide_sprites(void) {
 P sentinel=&host_sprite_head;U limit=4096;
 for(P p=PTR(sentinel,0);p && p!=sentinel && limit--;p=PTR(p,0)) {
  /* Cursors sharing the updater remain at UI depth and must not be hidden by fog. */
  P job=PTR(p,0x68);if(!job || SI(job,0x2c)>=0x10000000)continue;
  extern B host_world_sprite[],host_world_sprite_flat[];
  if((PTR(job,16)==host_world_sprite || PTR(job,16)==host_world_sprite_flat) && !sprite_visible(p))hide(job);
 }
 for(P e=mc_entity_first();e;e=mc_entity_next(e))if(alive(e) && !inspect_visible(e))hide(PTR(e,0x290));
}
static void palette(void) {
 U h=hash_add(2166136261u,host_palette,1024)^host_rmask^host_gmask^host_bmask;if(h==palette_hash)return;
 palette_hash=h;
 for(U i=0;i<256;i++) {
  U r=host_palette[i*4],g=host_palette[i*4+1],b=host_palette[i*4+2];
  color16[i]=host_gmask==0x3e0?((r>>3)<<10)|((g>>3)<<5)|(b>>3):((r>>3)<<11)|((g>>2)<<5)|(b>>3);
  for(U level=0;level<=16;level++) {
   I rr=(I)r*(40+(I)(16-level)*60/16)/100,gg=(I)g*(40+(I)(16-level)*60/16)/100,bb=(I)b*(40+(I)(16-level)*60/16)/100;
   U best=0,score=0xffffffff;for(U j=0;j<256;j++) {
    I dr=host_palette[j*4]-rr,dg=host_palette[j*4+1]-gg,db=host_palette[j*4+2]-bb;
    U d=(U)(dr*dr+dg*dg+db*db);if(d<score){score=d;best=j;}
   }dark[level][i]=(B)best;
  }
 }
}
/* Hide shared vertices when any adjacent cell is hidden, joining them with original curves and dither pixels. */
static const Cell *edge_cell(I x,I y) {
 if(x<0)x=0;else if(x>=(I)width)x=(I)width-1;
 if(y<0)y=0;else if(y>=(I)height)y=(I)height-1;return &fog_cells[(U)y*width+(U)x];
}
static U edge_corner(I x,I y,U explored,U *age) {
 U hidden=0;
 for(I j=-1;j<=0;j++)for(I i=-1;i<=0;i++) {
  const Cell *c=edge_cell(x+i,y+j);if(!(explored?c->seen:c->visible)) {hidden=1;if(c->seen && c->age>*age)*age=c->age;}
 }
 return hidden;
}
static U edge_mask(I x,I y,U explored,U *age) {
 U a=edge_corner(x,y,explored,age),b=edge_corner(x+1,y,explored,age);
 U c=edge_corner(x,y+1,explored,age),d=edge_corner(x+1,y+1,explored,age);return a|(b<<1)|(c<<2)|(d<<3);
}
static I edge_pixel(U mask,U x,U y) {return edge_tiles[mask]?edge_tiles[mask][y*32+x]!=0:(fog_native_edges[mask][y]>>x)&1u;}
typedef struct { B minimum,count,mask[3],weight[3]; } FadeEdge;
/* Join temporal fade stages through shared vertices too, avoiding square seams between cells hidden at different times. */
static void fade_edge(I x,I y,FadeEdge *out) {
 U ages[4]={0,0,0,0},levels[4],minimum=16,maximum=0;
 edge_corner(x,y,0,&ages[0]);edge_corner(x+1,y,0,&ages[1]);edge_corner(x,y+1,0,&ages[2]);edge_corner(x+1,y+1,0,&ages[3]);
 for(U i=0;i<4;i++){levels[i]=ages[i]>=FADE?16:ages[i]*16/FADE;if(levels[i]<minimum)minimum=levels[i];if(levels[i]>maximum)maximum=levels[i];}
 out->minimum=(B)minimum;out->count=0;
 /* Group distinct corner values to limit original-mask lookups to at most three per pixel. */
 for(U level=minimum+1;level<=maximum;level++) {
  U mask=0;for(U i=0;i<4;i++)if(levels[i]>=level)mask|=1u<<i;
  if(!out->count || out->mask[out->count-1]!=mask){out->mask[out->count]=(B)mask;out->weight[out->count]=0;out->count++;}
  out->weight[out->count-1]++;
 }
}
static U fade_pixel(const FadeEdge *edge,U x,U y) {
 U level=edge->minimum;for(U i=0;i<edge->count;i++)if(edge_pixel(edge->mask[i],x,y))level+=edge->weight[i];return level;
}
/* During synchronization setup or local observation failure, hide only the battlefield and preserve the interface. */
static I blackout(void) {return networked() && (mcn_status()!=2 || (match_enabled && !ready));}
/* Draw as a world job after original fog and before the interface, preserving menus and cursors. */
void F fog_job_draw(P context,P unused) {
 (void)context;(void)unused;
 if((!running() && !blackout()) || !host_surface || (host_depth!=8 && host_depth!=16))return;
 U bpp=host_depth/8,w=host_view_width>32?host_view_width-32:0,h=host_view_height;
 if(w>host_screen_width)w=host_screen_width;if(h>host_screen_height)h=host_screen_height;
 if(!w || !h || w>8192 || h>8192 || host_pitch<host_screen_width*bpp || host_pitch>65536)return;
 if(blackout()) {
  U black=0,best=766;for(U i=0;i<256;i++){U brightness=host_palette[i*4]+host_palette[i*4+1]+host_palette[i*4+2];if(brightness<best){black=i;best=brightness;}}
  for(U y=0;y<h;y++)for(U x=0;x<w;x++){P p=(B *)host_surface+y*host_pitch+x*bpp;if(bpp==1)*(B *)p=(B)black;else *(H *)p=0;}
  return;
 }
 palette();I camera_x=(I)host_camera_x>>8,camera_y=(I)host_camera_y>>8;
 U black=host_black_tile?*((B *)host_black_tile+4):0;
 I cached_y=-1;B shrouds[MAX_SIDE],veils[MAX_SIDE];FadeEdge fades[MAX_SIDE];
 I first=camera_x<0?0:camera_x>>5,last=(camera_x+(I)w-1)>>5;if(last>=(I)width)last=(I)width-1;
 for(U y=0;y<h;y++) {I wy=camera_y+(I)y;if(wy<0 || wy>=(I)height*32)continue;
  for(U x=0;x<w;x++) {I wx=camera_x+(I)x;if(wx<0 || wx>=(I)width*32)continue;
   I cx=wx>>5,cy=wy>>5;
   /* Compute edges once per map-cell row and reuse them for 32 screen rows. */
   if(cy!=cached_y) {
    for(I at=first;at<=last;at++) {U age=0;shrouds[at]=(B)edge_mask(at,cy,1,&age);veils[at]=(B)edge_mask(at,cy,0,&age);fade_edge(at,cy,&fades[at]);}
    cached_y=cy;
   }
   Cell *c=&fog_cells[(U)cy*width+(U)cx];U px=(U)wx&31,py=(U)wy&31;
   I uncharted=edge_pixel(shrouds[cx],px,py);if(c->visible && !uncharted && !edge_pixel(veils[cx],px,py))continue;
   /* When remnants are hidden, use observed terrain alone outside vision instead of last-seen building composites. */
   U memory=fog_enabled==2 && !c->visible?c->base:c->memory;
   U pixel=c->seen && memory?bank[memory].pixels[((U)wy&31)*32+((U)wx&31)]:0;
   U level=fade_pixel(&fades[cx],px,py);
   P out=(B *)host_surface+y*host_pitch+x*bpp;
   if(bpp==1)*(B *)out=uncharted?(B)black:dark[level][pixel];
   else {U v=color16[pixel];U fraction=40+(16-level)*60/16;
    U rmask=host_rmask?host_rmask:0xf800,gmask=host_gmask?host_gmask:0x7e0,bmask=host_bmask?host_bmask:31;
    U color=(((v&rmask)*fraction/100)&rmask)|(((v&gmask)*fraction/100)&gmask)|(((v&bmask)*fraction/100)&bmask);
    *(H *)out=uncharted?0:(H)color;
   }
  }
 }
}
void F fog_job_update(P source,P job) {
 (void)source;V(job,0x18)=running() || blackout()?(U)draw_data:0;V(job,0x2c)=0x10000001u;
}
/* Hook only preview-specific creation sites to preserve original artwork and placement checks while drawing above fog. */
void F fog_preview_update(P sprite,P job) {
 extern B host_world_sprite_low[];
 ((void(F *)(P,P))host_world_sprite_low)(sprite,job);
 if(running())V(job,0x2c)+=2;
}
static void install_job(void) {
 if(drawing_job)return;draw_data[0]=(U)fog_job_draw;
 P heads[2]={&host_jobs_a,&host_jobs_b};
 for(U h=0;h<2;h++) {U limit=4096;P head=heads[h];for(P p=PTR(head,0);p && p!=head && limit--;p=PTR(p,0))if(PTR(p,16)==(P)fog_job_update && !(V(p,8)&0x80000000u)){drawing_job=p;return;}}
 drawing_job=host_job_create(0,fog_job_update);
}
U fog_render_begin(const U *c) {
 restore_jobs();if(c[7] && running()) {
  vision(0);if(new_visible){observing_new=1;if(!terrain() || !scenery() || !buildings()){fail();return 1;}observing_new=0;}
  forget_hidden_targets();install_job();
 }
 return 1;
}
/* Apply hiding after original job updates so callbacks cannot overwrite temporary bits. */
U fog_filter(const U *c) {(void)c;if(running())hide_sprites();return 1;}
U fog_render_end(const U *c) {(void)c;restore_jobs();return 1;}
U fog_query(const U *c) {return (U)fog_visible((I)c[6],(I)c[5]);}
/* Discard current enemy minimap dots and rebuild using the same last static observation. */
U fog_minimap(const U *context) {
 (void)context;if(!running() || !host_minimap || host_minimap_width!=width*2 || host_minimap_height!=height*2)return 1;
 palette();U stride=host_minimap_width+4;B *out=(B *)host_minimap;
 for(U y=0;y<height;y++)for(U x=0;x<width;x++) {
  Cell *c=&fog_cells[y*width+x];if(c->visible)continue;
  for(U j=0;j<2;j++)for(U i=0;i<2;i++) {
   U memory=fog_enabled==2?c->base:c->memory;
   U pixel=c->seen && memory?bank[memory].pixels[(j*16+8)*32+i*16+8]:host_minimap_black;
   out[(y*2+j)*stride+x*2+i]=c->seen?dark[c->age>=FADE?16:(U)c->age*16/FADE][pixel]:(B)host_minimap_black;
  }
 }
 return 1;
}
static P file_open(const char *path,U access,U creation) {
 return ((P(S *)(const char *,U,U,P,U,U,P))host_file_create)(path,access,1,0,creation,0x80,0);
}
static I file_io(P f,P data,U size,I writing) {
 U bytes=0;I ok=((I(S *)(P,P,U,U *,P))(writing?host_file_write:host_file_read))(f,data,size,&bytes,0);return ok && bytes==size;
}
static void close_file(P f) {((I(S *)(P))host_handle_close)(f);}
/* Atomically replace a small defaults file, keeping it separate from save-game values. */
static I write_default(U enabled) {
 U record[4]={MAGIC,2,enabled,MAGIC^2^enabled};
 P f=file_open("Mods\\_loader\\fog-options.tmp",0x40000000u,2);if(f==(P)-1)return 0;
 I ok=file_io(f,record,sizeof(record),1);if(ok)ok=((I(S *)(P))host_file_flush)(f);close_file(f);if(!ok)return 0;
 P kernel=((P(S *)(const char *))host_module_handle)("kernel32.dll");
 P move=((P(S *)(P,const char *))host_proc_address)(kernel,"MoveFileExA");if(!move)return 0;
 return ((I(S *)(const char *,const char *,U))move)("Mods\\_loader\\fog-options.tmp","Mods\\_loader\\fog-options.dat",9);
}
static void read_default(void) {
 if(configured)return;configured=1;defaults=0;U record[5]={0,0,0,0,0},bytes=0;
 P f=file_open("Mods\\_loader\\fog-options.dat",0x80000000u,3);if(f==(P)-1)return;
 I ok=((I(S *)(P,P,U,U *,P))host_file_read)(f,record,sizeof(record),&bytes,0);close_file(f);
 /* Migrate only old ON values to hidden remnants; preserve an explicit first choice in the new format. */
 if(ok && bytes==16 && record[0]==MAGIC && (record[1]==1 || record[1]==2) && record[2]<=(record[1]==1?1U:2U) && record[3]==(MAGIC^record[1]^record[2]))defaults=record[1]==1 && record[2]?2:record[2];
 else {failure=2;notice_until=now()+8000;}
}
I fog_change(I enabled) {
 if(enabled<0 || enabled>2)return 0;
 read_default();
 if(!host_mission) {
  if(mcn_lobby_context()&1)return mcn_lobby_set(fog_module,(U)enabled);
  if(!write_default((U)enabled)){failure=3;notice_until=now()+8000;return 0;}
  defaults=(U)enabled;return 1;
 }
 return 0;
}
void fog_frame(U event,P context,P state) {
 (void)event;(void)context;(void)state;restore_jobs();read_default();
 if(!host_mission) {if(ready)clear_memory();if(match_vision || match_difference)clear_match();drawing_job=0;fog_option_refresh();last_time=now();return;}
 if(networked()) {
  if(mcn_status()!=2){if(ready)clear_memory();fog_enabled=0;last_time=now();install_job();return;}
  fog_enabled=match_enabled;if(failure==1 && match_enabled){install_job();last_time=now();return;}
 }
 if(!fog_enabled) {last_time=now();return;}
 if(!fog_available()) {last_time=now();return;}
 if(!initialize()){fail();return;}install_job();
 U time=now(),elapsed=time-last_time;last_time=time;
 I paused=host_pause || host_menu || mc_modal_owner!=-1 || ((P(S *)(void))host_foreground)()!=(P)host_window;
 if(paused)elapsed=0;vision(elapsed);forget_hidden_targets();
 if(((time-last_refresh>=100 || loaded) && (!paused || fresh)) || new_visible) {
  observing_new=!fresh && !loaded && time-last_refresh<100;loaded=0;if(!observing_new)last_refresh=time;
  if(!terrain() || !scenery() || !buildings())fail();observing_new=0;
 }
}
void fog_reset(U event,P context,P state) {
 (void)event;(void)context;(void)state;clear_memory();clear_match();drawing_job=0;read_default();fog_enabled=defaults;loaded=0;last_time=now();
}
void fog_loaded(U event,P context,P state) {(void)event;(void)context;(void)state;last_time=now();last_refresh=last_time-100;loaded=1;}
void fog_notice(U event,P context,P state) {
 (void)event;(void)context;(void)state;if(failure && (I)(notice_until-now())>0)mc_draw_text(failure==1?(networked()?"Fog cache unavailable: multiplayer stopped.":"Fog of War disabled: observation cache unavailable."):failure==2?"Fog settings invalid: using OFF.":"Fog setting could not be saved.",12,44);
}
/* Save pointer-free cells and owned images only, distinguishing truncated input from valid older end-of-file. */
I fog_save(P file) {
 Header h={MAGIC,2,sizeof(Header),ready?fog_enabled:0,0,0,map_id,0,0,2166136261u};
 h.hash=hash_add(h.hash,&h.enabled,4);
 if(fog_enabled && ready) {
  h.width=width;h.height=height;
  for(U i=1;i<TILES;i++)if(bank[i].refs)h.tiles++;
  for(U i=0;i<count;i++) {Cell *c=&fog_cells[i];wire[i].age=c->age;wire[i].seen=c->seen;wire[i].visible=c->visible;wire[i].base=c->base;wire[i].memory=c->memory;}
  h.size+=count*sizeof(WireCell)+h.tiles*(1024+4);h.hash=hash_add(h.hash,wire,count*sizeof(WireCell));
  for(U i=1;i<TILES;i++)if(bank[i].refs){h.hash=hash_add(h.hash,&i,4);h.hash=hash_add(h.hash,bank[i].pixels,1024);}
 }
 if(mc_write(&h,1,sizeof(h),file)!=sizeof(h))return 0;if(!h.width)return 1;
 if(mc_write(wire,1,count*sizeof(WireCell),file)!=(I)(count*sizeof(WireCell)))return 0;
 for(U i=1;i<TILES;i++)if(bank[i].refs)if(mc_write(&i,1,4,file)!=4 || mc_write(bank[i].pixels,1,1024,file)!=1024)return 0;
 return 1;
}
I fog_load(P file) {
 Header h;U size=(U)mc_read(&h,1,sizeof(h),file);fog_enabled=0;
 if(!size)return 1;
 /* Migrate old ON values to hidden building remnants; preserve explicit choices in the new format. */
 if(size!=sizeof(h) || h.magic!=MAGIC || (h.version!=1 && h.version!=2) || h.enabled>(h.version==1?1U:2U) || h.tiles>=TILES || h.level_b)return 0;
 if(!h.enabled)return h.size==sizeof(h) && !h.width && !h.height && !h.tiles;
 if(h.width!=host_map_width || h.height!=host_map_height || !initialize() || h.level_a!=map_id)return 0;
 if(h.size!=sizeof(h)+count*sizeof(WireCell)+h.tiles*(1024+4))return 0;
 if(mc_read(wire,1,count*sizeof(WireCell),file)!=(I)(count*sizeof(WireCell)))return 0;
 U hash=h.version==2?hash_add(2166136261u,&h.enabled,4):2166136261u;hash=hash_add(hash,wire,count*sizeof(WireCell));
 for(U n=0;n<h.tiles;n++) {
  U id;if(mc_read(&id,1,4,file)!=4 || !id || id>=TILES || bank[id].hash || mc_read(bank[id].pixels,1,1024,file)!=1024)return 0;
  hash=hash_add(hash,&id,4);hash=hash_add(hash,bank[id].pixels,1024);bank[id].hash=hash_add(2166136261u,bank[id].pixels,1024);if(!bank[id].hash)bank[id].hash=1;
 }
 if(hash!=h.hash)return 0;
 for(U i=0;i<count;i++) {
  WireCell *s=&wire[i];if(s->age>FADE || s->seen>1 || s->visible>1 || s->base>=TILES || s->memory>=TILES || (s->base && !bank[s->base].hash) || (s->memory && !bank[s->memory].hash) || (s->visible && !s->seen))return 0;
  Cell *c=&fog_cells[i];c->age=s->age;c->seen=s->seen;c->visible=s->visible;c->base=s->base;c->memory=s->memory;retain(c->base);retain(c->memory);
 }
 free_count=0;
 for(U id=TILES-1;id;id--)if(bank[id].refs){U b=bank[id].hash&(BUCKETS-1);bank[id].next=buckets[b];buckets[b]=id;}else free_ids[free_count++]=id;
 fresh=0;new_visible=0;observing_new=0;fog_enabled=h.version==1?2:h.enabled;loaded=1;return 1;
}
