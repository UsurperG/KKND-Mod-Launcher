/* Connect only the declared building contract to original commands and shared ticks; exclude display pointers from checksums. */
extern U cb_singleplayer,cb_map_width,cb_map_height,cb_entities;
extern P cb_resources;
extern B cb_roster[],cb_commands[];
extern U cn_units[],cn_unit_end;
extern I mc_content_faction(U);
extern P mc_entity_first(void),mc_entity_next(P);
extern P F cb_sprite_spawn(U,I,I,U),cb_nearby(I,I);
extern I F cb_terrain(I,I),cb_research_cap(U);
extern void cb_original_command(P),cn_products(void);
extern B cb_hq_finish_address[];
U cb_network_enabled;
U (*cb_network_status)(void);
typedef struct {U pending,type,x,y;P script;B packet[13];} BuildingOrder;
static BuildingOrder cb_orders[6];
static U cb_fault,cb_last_tick,cb_spawn_type,cb_spawn_owner,cb_products_running;
static void cb_zero(P p,U n){while(n--)*p++=0;}
static void cb_copy(P to,P from,U n){while(n--)*to++=*from++;}
static U cb_mix(U h,U n){return (h^n)*16777619u;}
static U cb_word(P p){return (U)p[0]|(U)p[1]<<8|(U)p[2]<<16|(U)p[3]<<24;}
static I cb_online(void){return cb_network_enabled && cb_singleplayer==0 && cb_network_status && cb_network_status()==2;}
I cb_active(void){return mc_is_active() || cb_online();}
I cb_products_active(void){return mc_is_active() || (cb_online() && cb_products_running);}
I cb_spawn_allowed(P e){return cb_online() && cb_spawn_type>=79 && V(e,16)==cb_spawn_type && V(e,20)==cb_spawn_owner;}
static I cb_ctor_allowed(U type,U owner){return cb_singleplayer!=0 || (cb_online() && type==cb_spawn_type && owner==cb_spawn_owner);}
void cb_network_reset(void){cb_zero((P)cb_orders,sizeof(cb_orders));cb_fault=cb_last_tick=cb_spawn_type=cb_spawn_owner=cb_products_running=0;}

/* Check the remote owner's headquarters and terrain directly without using the local player or camera. */
I cb_network_place(U owner,U type,U x,U y){
 if(!cb_online() || owner<1 || owner>6 || type<79 || type>=cn_unit_end || type>=256 || !cb_definitions[type].count)return 0;
 U *record=cn_units+type*8;
 if((U)mc_content_faction(owner)!=record[6])return 0;
 if(record[2]>1 && cb_research_cap(record[1])<(I)record[2])return 0;
 I facility=0;
 for(P e=mc_entity_first();e;e=mc_entity_next(e)){
  P b=PTR(e,32);
  /* Headquarters menu pointers exist only for the local owner; determine completion from shared construction state. */
  if(V(e,16)==record[1] && V(e,20)==owner && !V(e,0x8c) && (I)V(e,0x90)>0 && b &&
     PTR(e,0x40) && PTR(e,0x40)!=cb_wait_address && PTR(e,0x48)!=cb_hq_finish_address && V(b,4)>=record[2]){facility=1;break;}
 }
 if(!facility || !cb_map_width || !cb_map_height || cb_map_width>4096 || cb_map_height>4096 ||
    x>=cb_map_width*8192 || y>=cb_map_height*8192 || !cb_resources)return 0;
 Definition *d=&cb_definitions[type];P resource=PTR(cb_resources,d->sprites[0]*4);
 if(!resource)return 0;P sequence=PTR(resource,d->construction);if(!sequence)return 0;
 P frame=PTR(sequence,4);if(!frame)return 0;P meta=PTR(frame,24);if(!meta)return 0;
 U n=0;while(n<32 && V(meta,0)!=3 && V(meta,0)!=0xffffffffu){meta+=16;n++;}
 if(n==32 || V(meta,0)!=3)return 0;
 I tx=((I)x+(I)V(meta,4))>>13,ty=((I)y+(I)V(meta,8))>>13;
 if(tx<0 || ty<1 || (U)(tx+2)>cb_map_width || (U)(ty+2)>cb_map_height)return 0;
 for(I cy=ty;cy<ty+2;cy++)for(I cx=tx;cx<tx+2;cx++)if(!cb_terrain(cx,cy))return 0;
 /* Preserve original horizontal and front margins, excluding refineries and turrets as before. */
 for(I cy=ty-4;cy<ty+5;cy++)for(I cx=tx-3;cx<tx+5;cx++){
  P e=cb_nearby(cx,cy);if(!e || V(e,20)!=owner)continue;
  U basis=V(e,16);if(basis==46 || basis==47 || (basis>=52 && basis<=57))continue;
  return 1;
 }
 return 0;
}

/* Retain only received original construction commands; apply new construction only after room agreement. */
I cb_network_capture(P script,U owner,P packet){
 if(!cb_network_enabled || cb_singleplayer!=0 || packet[0]!=9)return 0;
 if(owner<1 || owner>6 || cb_roster[(owner-1)*28]!=1){packet[0]=0;return 1;}
 if(!cb_online()){packet[0]=0;return 1;}
 BuildingOrder *o=&cb_orders[owner-1];
 if(o->pending)cb_fault=1;
 else {o->pending=1;o->script=script;o->type=(U)packet[1]|(U)packet[2]<<8;o->x=cb_word(packet+3);o->y=cb_word(packet+7);cb_copy(o->packet,packet,13);}
 packet[0]=0;return 1;
}

I cb_network_tick(U tick){
 if(!cb_online() || cb_last_tick==tick)return 1;
 if(cb_fault)return 0;cb_last_tick=tick;
 for(U i=0;i<6;i++){
  BuildingOrder *o=&cb_orders[i];if(!o->pending)continue;o->pending=0;
  if(!o->script || !PTR(o->script,60) || V(PTR(o->script,60),24)!=i+1)return 0;
  if(o->type>=79){
   if(!cb_network_place(i+1,o->type,o->x,o->y))continue;
   cb_spawn_type=o->type;cb_spawn_owner=i+1;
   P sprite=cb_sprite_spawn(o->type,(I)o->x,(I)o->y,i+1);
   /* Commit the spawn ID and policy reservation on the same tick, then let the original coroutine handle construction. */
   if(sprite && PTR(sprite,0x6c))cb_ctor(PTR(sprite,0x6c));
   cb_spawn_type=cb_spawn_owner=0;
  }else{
   B saved[13];P packet=cb_commands+i*13;cb_copy(saved,packet,13);cb_copy(packet,o->packet,13);
   cb_original_command(o->script);cb_copy(packet,saved,13);
  }
 }
 cb_products_running=1;cn_products();cb_products_running=0;return 1;
}

U cb_network_checksum(void){
 U h=cb_mix(cb_mix(2166136261u,cb_last_tick),cb_fault),sum=0,count=0;
 for(U i=0;i<6;i++)if(cb_orders[i].pending){
  BuildingOrder *o=&cb_orders[i];h=cb_mix(h,i+1);h=cb_mix(h,o->type);h=cb_mix(h,o->x);h=cb_mix(h,o->y);
 }
 for(P e=mc_entity_first();e;e=mc_entity_next(e)){
  U type=(U)cb_type(e);if(!type)continue;
  U v=cb_mix(V(e,0x130),type);v=cb_mix(v,V(e,20));v=cb_mix(v,V(e,0x90));v=cb_mix(v,V(e,0x8c));
  v=cb_mix(v,(U)mc_building_phase(e));v=cb_mix(v,V(e,0x7c));P sprite=PTR(e,0x5c);
  if(sprite){v=cb_mix(v,V(sprite,12));v=cb_mix(v,V(sprite,16));v=cb_mix(v,V(sprite,20));}
  sum+=v;count++;
 }
 /* The original payment ledger exists only on the owner PC and must not enter shared checksums. */
 return cb_mix(cb_mix(h,sum),count);
}
