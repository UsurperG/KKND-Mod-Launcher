/* Store shared-stream commands in one slot per player and apply them only on ticks independent of rendering. */
typedef struct { P controller;U pending;B packet[13]; } NetworkOrder;
static NetworkOrder network_orders[6];
static U network_last_tick,network_fault;
static void network_reset(void) {
 zero(network_orders,sizeof(network_orders));network_last_tick=network_fault=0;
}
static I network_capture(P c,B *p) {
 U op=p[0],tag=V(p,9);
 I marked=(op==1 && tag>= (MAGIC|4) && tag<= (MAGIC|7))
  || ((op==6 || op==7) && (tag&~3u)==MAGIC) || (op==6 && tag==0x4d41314b);
 if(!marked && (op<28 || op>35))return 0;
 U owner=V(c,0x18);NetworkOrder *order=&network_orders[owner-1];
 if(order->pending)network_fault=1;
 else {
  order->controller=c;order->pending=1;copy(order->packet,p,13);
  if(op==6 && tag==0x4d41314b)V(order->packet,9)=MAGIC|2;
 }
 p[0]=0;return 1;
}
void flow_network_ready(U seed,U players) {
 (void)seed;(void)players;flow_all_reset();flow_speed_set(100);speed_notice_live=0;
}
void flow_network_tick(U tick) {
 if(!flow_is_active() || host_singleplayer!=0 || network_last_tick==tick)return;
 network_last_tick=tick;
 if(network_fault) {mcn_stop(flow_module_index,101);return;}
 for(U i=0;i<6;i++) {
  NetworkOrder *order=&network_orders[i];if(!order->pending)continue;
  order->pending=0;
  if(!order->controller || V(order->controller,0x18)!=i+1) {mcn_stop(flow_module_index,102);return;}
  command_owner=i+1;flow_apply(order->controller,order->packet);command_owner=0;
 }
 if(!host_pause) {last_sim_tick=host_sim_tick;am_tick();flow_tick();}
}
/* Apply host speed changes after the host's own input returns through the committed stream; hotkeys step by ten. */
I flow_network_validate(U sender,U command,U a,U b) {
 return sender==mcn_coordinator() && command==1 && (a==1 || a==2) && b==0;
}
void flow_network_command(U sender,U command,U a,U b,U tick) {
 (void)tick;if(!flow_network_validate(sender,command,a,b))return;
 U previous=flow_speed_percent;flow_speed_set((I)previous+(a==1?10:-10));
 if(previous!=flow_speed_percent)speed_notice();
}
void flow_network_decide(U tick) {(void)tick;}
static U network_mix(U h,U value) {return (h^value)*16777619u;}
/* Exclude addresses, camera and colors from checksums; compare generation IDs and logical commands only. */
U flow_network_checksum(void) {
 U h=network_mix(2166136261u,flow_batch);
 h=network_mix(h,am_generation);h=network_mix(h,flow_speed_percent);
 h=network_mix(h,network_last_tick);h=network_mix(h,network_fault);
 h=network_mix(h,mc_hash_bytes(flow_states,sizeof(flow_states)));
 h=network_mix(h,mc_hash_bytes(am_states,N*64));
 h=network_mix(h,point_generation);
 for(U i=0;i<N;i++)if(spawns[i].sprite) {
  Spawn *s=&spawns[i];h=network_mix(h,i);h=network_mix(h,s->parent);h=network_mix(h,s->owner);
  h=network_mix(h,s->type);h=network_mix(h,s->x);h=network_mix(h,s->y);
  h=network_mix(h,s->rx);h=network_mix(h,s->ry);
 }
 if(ground_ready)for(U i=0;i<POINTS;i++)if(ground_points[i].used) {
  GroundPoint *g=&ground_points[i];h=network_mix(h,i);h=network_mix(h,V(g->entity,0x130));
  h=network_mix(h,V(g->entity,0x14));h=network_mix(h,V(g->sprite,16));h=network_mix(h,V(g->sprite,20));
 }
 for(U i=0;i<6;i++)if(network_orders[i].pending) {
  h=network_mix(h,i+1);h=network_mix(h,mc_hash_bytes(network_orders[i].packet,13));
 }
 return h;
}
