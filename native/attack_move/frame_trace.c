/* Trace changes to autocannon resource 11 and original turret attachments without dereferencing invalid frames. */
extern U host_trace_file_create,host_trace_file_write,host_trace_file_flush,host_trace_file_close;
extern B host_trace_turret_update[];
#define FRAME_TRACE_CAPACITY 128u
typedef struct {
 U serial,tick,stage,caller,sprite,job,resource,userdata;
 U sequence,entry,frame,bounds,frame_x,frame_y,frame_flags,frame_pixels;
 U job_update,job_data,job_x,job_y,job_z,job_flags,job_palette;
 U bank_begin,bank_end,entry_value,anomaly,sprite_next,sprite_previous,sprite_dirty,delay,reserved;
} FrameTraceRecord;
typedef char FrameTraceRecordSize[(sizeof(FrameTraceRecord)==128)?1:-1];
static FrameTraceRecord frame_trace_records[FRAME_TRACE_CAPACITY];
static U frame_trace_serial,frame_trace_frozen;

static I frame_trace_contains(P p,P begin,P end,U bytes) {
 return (U)begin<(U)end && (U)p>=(U)begin && (U)p<=(U)end && bytes<=(U)end-(U)p;
}
static I frame_trace_write(P file,const void *source,U bytes) {
 const B *p=source;
 while(bytes) {
  U written=0;
  if(!((I(S *)(P,const void *,U,U *,P))host_trace_file_write)(file,p,bytes,&written,0)
   || !written || written>bytes)return 0;
  p+=written;bytes-=written;
 }
 return 1;
}
/* Create a file only for the first invalid state and preserve existing records; do not repair or hide game state. */
static void frame_trace_flush(void) {
 char path[]="Mods\\_loader\\logs\\frame-writer-00000000.bin";
 const char hex[]="0123456789abcdef";U stamp=((U(S *)(void))host_time)();
 B *digits=(B *)path+sizeof(path)-13;
 for(U i=0;i<8;i++)digits[i]=(B)hex[(stamp>>(28-i*4))&15];
 P file=((P(S *)(const char *,U,U,P,U,U,P))host_trace_file_create)(path,0x40000000u,1,0,1,0x80,0);
 if(file==(P)-1)return;
 U header[8]={0x5446314bu,1,32,sizeof(FrameTraceRecord),FRAME_TRACE_CAPACITY,
  frame_trace_serial,frame_trace_frozen,frame_trace_serial>FRAME_TRACE_CAPACITY?frame_trace_serial-FRAME_TRACE_CAPACITY:0};
 if(frame_trace_write(file,header,sizeof(header)) && frame_trace_write(file,frame_trace_records,sizeof(frame_trace_records)))
  ((I(S *)(P))host_trace_file_flush)(file);
 ((I(S *)(P))host_trace_file_close)(file);
}
/* Record addresses and original fields first; never read frame headers or sequence entries outside the resource bounds. */
void __attribute__((noinline)) flow_frame_trace_record(P sprite,U stage,U caller) {
 if(frame_trace_frozen || host_singleplayer!=1 || !sprite || !host_resources)return;
 U resource=V(sprite,12);P job=PTR(sprite,0x68);
 /* The last resource used by original turrets is 83; the following entry was also checked against actual data. */
 if(resource>83 || (resource!=11 && (!job || PTR(job,16)!=host_trace_turret_update)))return;
 P begin=PTR((P)host_resources,resource*4),end=PTR((P)host_resources,(resource+1)*4);
 if(!begin || (U)end<=(U)begin || (U)end-(U)begin>0x1000000u)return;
 U serial=++frame_trace_serial;FrameTraceRecord *r=&frame_trace_records[(serial-1)%FRAME_TRACE_CAPACITY];
 zero(r,sizeof(*r));r->serial=serial;r->tick=host_sim_tick;r->stage=stage;r->caller=caller;
 r->sprite=(U)sprite;r->job=V(sprite,0x68);r->resource=V(sprite,12);r->userdata=V(sprite,0x7c);
 r->sequence=V(sprite,0x4c);r->entry=V(sprite,0x50);r->frame=V(sprite,0x54);r->bounds=V(sprite,0x58);
 r->bank_begin=(U)begin;r->bank_end=(U)end;r->sprite_next=V(sprite,0);r->sprite_previous=V(sprite,4);
 r->sprite_dirty=V(sprite,0x88);r->delay=V(sprite,0x64);
 if(r->sequence && !frame_trace_contains((P)r->sequence,begin,end,4))r->anomaly|=1;
 if(r->entry) {
  if(frame_trace_contains((P)r->entry,begin,end,4))r->entry_value=V((P)r->entry,0);
  else r->anomaly|=2;
 }
 if(r->frame) {
  if(frame_trace_contains((P)r->frame,begin,end,24)) {
   P frame=(P)r->frame;r->frame_x=V(frame,0);r->frame_y=V(frame,4);r->frame_flags=V(frame,12);
   if(r->frame_flags) {
    if(frame_trace_contains((P)r->frame_flags,begin,end,12))r->frame_pixels=V((P)r->frame_flags,8);
    else r->anomaly|=8;
   }
  }else r->anomaly|=4;
 }
 if(job) {
  r->job_update=V(job,16);r->job_data=V(job,0x18);r->job_x=V(job,0x24);r->job_y=V(job,0x28);
  r->job_z=V(job,0x2c);r->job_flags=V(job,8);r->job_palette=V(job,0x30);
  if(PTR(job,12)!=sprite)r->anomaly|=16;
  /* Pending updates may retain old frames, so inspect results only just after updating and immediately before drawing. */
  if((stage==FRAME_DRAW_BEFORE || stage==FRAME_TURRET_UPDATE_AFTER) && !(r->job_flags&0xc0000000u)) {
   if(r->job_data && !frame_trace_contains((P)r->job_data,begin,end,12))r->anomaly|=32;
   if(SI(job,0x24)<-1048576 || SI(job,0x24)>1048576 || SI(job,0x28)<-1048576 || SI(job,0x28)>1048576)r->anomaly|=64;
  }
 }
 if(r->anomaly){frame_trace_frozen=serial;frame_trace_flush();}
}
static void frame_trace_all(U stage) {
 if(frame_trace_frozen || !flow_is_active())return;
 P head=&host_sprite_list;U limit=32768;
 for(P p=PTR(head,0);p && p!=head && limit--;p=PTR(p,0))frame_trace_record(p,stage,0);
}
/* Register as a shared draw observer, preserving other callbacks and the original call. */
U flow_frame_trace_before_draw(const U *context) {(void)context;frame_trace_all(FRAME_DRAW_BEFORE);return 1;}
U flow_frame_trace_after_draw(const U *context) {(void)context;frame_trace_all(FRAME_DRAW_AFTER);return 1;}
