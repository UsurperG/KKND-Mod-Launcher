/* Replace command cursors only during drawing; leave original input, save and synchronization state unchanged. */
static P cursor_sprite,cursor_job,cursor_applied;
static U cursor_saved[5],cursor_frame[6],cursor_flags[3];
static B cursor_bitmap[1300];
U flow_cursor_mode;
/* Read the combat-menu flag from the verified global region containing the Kaos flag. */
#define CURSOR_MENU V(&host_chaos,-20)

static I cursor_live(P sprite) {
 P head=&host_sprite_list;U limit=32768;
 for(P p=PTR(head,0);p && p!=head && limit--;p=PTR(p,0))if(p==sprite)return 1;
 return 0;
}
static void cursor_end(void) {
 if(cursor_sprite && cursor_live(cursor_sprite) && V(cursor_sprite,12)==17 && PTR(cursor_sprite,0x68)==cursor_job
  && cursor_job && PTR(cursor_job,12)==cursor_sprite && !(V(cursor_job,8)&0x80000000u)) {
  frame_trace_record(cursor_sprite,FRAME_CURSOR_RESTORE_BEFORE,0);
  if(PTR(cursor_sprite,0x54)==cursor_applied) {
   V(cursor_sprite,0x54)=cursor_saved[0];V(cursor_sprite,0x58)=cursor_saved[1];V(cursor_sprite,0x88)=1;
   /* If the frame already changed, do not overwrite another updater's result with stale addresses or coordinates. */
   if(PTR(cursor_job,0x18)==PTR(cursor_applied,12)) {
    V(cursor_job,0x18)=cursor_saved[2];V(cursor_job,0x24)=cursor_saved[3];V(cursor_job,0x28)=cursor_saved[4];
   }
  }
  frame_trace_record(cursor_sprite,FRAME_CURSOR_RESTORE_AFTER,0);
 }
 cursor_sprite=cursor_job=cursor_applied=0;flow_cursor_mode=0;
}
/* Use the red attack cursor only inside the battlefield with controllable friendly units selected. */
static U cursor_mode(P c) {
 if(!c || !flow_is_active() || host_pause || mc_modal_owner!=-1 || host_chat_active ||
    CURSOR_MENU || V(c,0x4c) || (host_mouse_held&32) ||
    ((P(S *)(void))host_foreground)()!=(P)host_window ||
    host_view_width<=32 || host_mouse_x>=(host_view_width-32)*256 || host_mouse_y>=host_view_height*256 ||
    flow_minimap_contains((I)host_mouse_x,(I)host_mouse_y))return 0;
 if(flow_recycle_armed)return 2;
 U modifiers=host_keyboard&0x30;
 if(!modifiers || (flow_patrol_armed && !(modifiers&0x20)))return 0;
 U limit=N;
 for(P n=PTR(c,0);n && n!=c && limit--;n=PTR(n,0)) {
  P script=PTR(n,8),e=script?PTR(script,0x3c):0;
  if(mc_entity_slot(e)<N && friendly(e) && PTR(e,12)==script && ground_unit(e))return 1;
 }
 return 0;
}
/* Reuse sequence 0x130 of cursor resource 17, as original force attack does. */
static P cursor_attack_frame(P sprite) {
 if(!host_resources || V(sprite,12)!=17)return 0;
 P bank=PTR((P)host_resources,17*4);if(!bank)return 0;
 P sequence=(B *)bank+0x130;U count=0;
 while(count<64 && V(sequence,4+count*4) && V(sequence,4+count*4)!=0xffffffffu)count++;
 if(!count || count==64)return 0;
 U time=((U(S *)(void))host_time)();return PTR(sequence,4+(time/50%count)*4);
}
/* Build the mask in the original transparent sprite format to retain default cursor depth and clipping. */
static P cursor_recycle_frame(P source) {
 P flags=PTR(source,12);if(!flags || !PTR(flags,8))return 0;
 U ink=1,best=0xffffffffu;B *pal=(B *)&host_palette;
 for(U i=1;i<256;i++){I r=pal[i*4+2]-160,g=pal[i*4+1]-136,b=pal[i*4]-24;U d=r*r+g*g+b*b;if(d<best){best=d;ink=i;}}
 V(cursor_bitmap,0)=24;V(cursor_bitmap,4)=25;cursor_bitmap[8]=2;B *out=cursor_bitmap+9;
 for(U y=0;y<25;y++) {
  B *length=out++;U x=0,skip=1;
  while(x<24) {
   U start=x;while(x<24 && ((recycle_arrows[y]>>x)&1u)==!skip)x++;
   *out++=(B)(x-start);if(!skip)for(U n=start;n<x;n++)*out++=(B)ink;skip=!skip;
  }
  *length=(B)(out-length);
 }
 for(U i=0;i<6;i++)cursor_frame[i]=V(source,i*4);
 for(U i=0;i<3;i++)cursor_flags[i]=V(flags,i*4);
 cursor_frame[0]=cursor_frame[1]=12;cursor_frame[3]=(U)cursor_flags;cursor_flags[2]=(U)cursor_bitmap;
 return cursor_frame;
}
static void cursor_begin(void) {
 U mode=cursor_mode(input_controller);if(!mode)return;
 P sprite=PTR(input_controller,0x70);
 if(!sprite || !cursor_live(sprite))return;
 P job=PTR(sprite,0x68);if(!job || (V(job,8)&0xc0000000u))return;
 P frame=cursor_attack_frame(sprite);if(!frame)return;
 if(mode==2)frame=cursor_recycle_frame(frame);
 if(!frame || !PTR(frame,12))return;
 cursor_saved[0]=V(sprite,0x54);cursor_saved[1]=V(sprite,0x58);
 cursor_saved[2]=V(job,0x18);cursor_saved[3]=V(job,0x24);cursor_saved[4]=V(job,0x28);
 cursor_sprite=sprite;cursor_job=job;cursor_applied=frame;flow_cursor_mode=mode;
 frame_trace_record(sprite,FRAME_CURSOR_BEFORE,0);
 V(sprite,0x54)=(U)frame;V(sprite,0x58)=V(frame,16);V(sprite,0x88)=1;
 frame_trace_record(sprite,FRAME_CURSOR_AFTER,0);
}
