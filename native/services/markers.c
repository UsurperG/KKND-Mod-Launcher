/* Keep map markers separate from combat data and manage their lifetime only through original world jobs. */
typedef unsigned int U;
typedef int I;
typedef unsigned char B;
typedef unsigned short H;
typedef void *P;
#define F __attribute__((fastcall))
#define V(p,o) (*(U *)((B *)(p)+(o)))
#define SI(p,o) (*(I *)((B *)(p)+(o)))
#define PTR(p,o) ((P)V(p,o))
#define TAG 0x4b4d314bu
extern U host_active,host_toc,host_level_base,host_map_width,host_map_height,host_camera_x,host_camera_y;
extern U host_view_width,host_view_height,host_screen_width,host_screen_height,host_surface,host_pitch,host_depth;
extern U host_rmask,host_gmask,host_bmask,host_layer_head,host_jobs_a,host_jobs_b;
extern U host_player_colors[],host_player_palettes[];
extern B host_palette[];
extern I mc_loading,mc_drawing;
extern P F host_job_create(P,P);
extern U *F host_asset_find(const char *);
extern void mc_draw_text(const char *,I,I);
/* Embed the integer formulas and indexed artwork shared with the editor. */
#include "marker-art.h"
typedef struct {I id,x,y,size,color,style;U flags,reserved;} Marker;
Marker mk_rows[256];
U mk_count,mk_error,mk_epoch,mk_jobs;
static U seen_toc,checked,palette_hash,color16[256],visible_count;
static B colors[7][21];
static U draw_data[3];
static I ground_depth;
static void F mk_ground_update(P,P);
static void F mk_flag_update(P,P);
static void F mk_draw(P,P);
static U hash(U h,const B *p,U n){while(n--)h=(h^*p++)*16777619u;return h;}
static I active(void){return host_active && !mc_loading && host_toc && host_map_width && host_map_width<=512 && host_map_height && host_map_height<=512;}
/* The original game also reads previous-frame flags. Discard both flags and traverse only the current list. */
static void discard_jobs(void){
 P heads[2]={&host_jobs_a,&host_jobs_b};
 for(U h=0;h<2;h++){P head=heads[h];U limit=16384;for(P p=PTR(head,0);p && p!=head && limit--;p=PTR(p,0))
  if(PTR(p,16)==(P)mk_ground_update || PTR(p,16)==(P)mk_flag_update){V(p,8)|=0x80000000u;V(p,20)|=0x80000000u;V(p,24)=0;}}
 mk_jobs=0;
}
void mk_reset(void){discard_jobs();mk_count=mk_error=checked=seen_toc=palette_hash=0;mk_epoch++;}
/* Silently accept original maps without markers regardless of other asset placement. */
I mk_load(void){
 U *toc=(U *)host_toc,*slot=0,*first=0;U found=0;
 mk_count=visible_count=0;if(!active())return 0;
 for(U i=0;i<128 && toc[i*2+1];i++)if(toc[i*2]==TAG)found++;
 if(!found)return 0;
 found=0;
 if(!host_level_base || host_toc<host_level_base || host_toc-host_level_base>67108864u)return -1;
 for(U i=0;i<=128;i++){
  U start=toc[i*2+1];if(!start)break;
  if(i==128)return -1;
  if(start<host_level_base || start>=host_toc || (i && start<=toc[(i-1)*2+1]))return -1;
  if(!first)first=(U *)start;
  if(toc[i*2]==TAG){slot=(U *)start;found++;U next=toc[i*2+3];if((next?next:host_toc)-start!=4)return -1;}
 }
 if(!found)return 0;if(found!=1 || !first || host_asset_find("K1MK")!=slot)return -1;
 /* Original LVL bodies may be unaligned; constrain only relative field offsets. */
 U *p=(U *)slot[0];if((U)p<host_level_base || (U)p>=(U)first || (U)first-(U)p<16)return -1;
 U count=p[3],version=p[1],stride=version==1?32:40,bytes=16+count*stride;
 if(count>256 || p[0]!=TAG || (version!=1 && version!=2 && version!=3) || p[2]!=bytes || bytes>(U)first-(U)p)return -1;
 for(U i=0;i<count;i++){
  I *v=(I *)((B *)p+16+i*stride);Marker r;
  if(version==1){
   r=*(Marker *)v;I half=r.size/2;
   if((r.size!=3 && r.size!=5 && r.size!=7) || r.reserved || r.x<half || r.y<half ||
     r.x>(I)host_map_width-1-half || r.y>(I)host_map_height-1-half)return -1;
  }else{
   I w=v[3],h=v[4];
   if(w<1 || w>(I)host_map_width || h<1 || h>(I)host_map_height || v[1]<0 || v[2]<0 ||
     v[1]>(I)host_map_width-w || v[2]>(I)host_map_height-h || v[8] || v[9])return -1;
   r.id=v[0];r.x=v[1]+w/2;r.y=v[2]+h/2;r.size=w;r.color=v[5];r.style=v[6];r.flags=v[7];r.reserved=h;
  }
  if(r.id<=0 || r.color<0 || r.color>6 || r.style!=1 || (r.flags!=3 && !(version==3 && r.flags==0)))return -1;
  for(U j=0;j<i;j++)if(mk_rows[j].id==r.id)return -1;
  mk_rows[i]=r;
  if(r.flags==3)visible_count++;
 }
 mk_count=count;return 1;
}
static I mh(Marker *r){return r->reserved?(I)r->reserved:r->size;}
static I ml(Marker *r){return (r->x-r->size/2)*32;}
static I mt(Marker *r){return (r->y-mh(r)/2)*32;}

static B nearest(I r,I g,I b){
 U best=0,score=0xffffffffu;for(U i=0;i<256;i++){I dr=(I)host_palette[i*4+2]-r,dg=(I)host_palette[i*4+1]-g,db=(I)host_palette[i*4]-b;U d=(U)(dr*dr+dg*dg+db*db);if(d<score){score=d;best=i;}}
 return (B)best;
}
/* The original color-conversion table starts at the allocation pointer rounded up to a 256-byte boundary. */
static void palette(void){
 U h=hash(2166136261u,host_palette,1024)^host_gmask;
 for(U side=1;side<=6;side++){U c=host_player_colors[side],p=c<7?host_player_palettes[c]:0;h=hash(h,(B *)&c,4);if(p)h=hash(h,(B *)((p+255)&~255u),16);}
 if(h==palette_hash)return;palette_hash=h;
 for(U i=0;i<256;i++){
  U r=host_palette[i*4+2],g=host_palette[i*4+1],b=host_palette[i*4];
  color16[i]=host_gmask==0x3e0?((r>>3)<<10)|((g>>3)<<5)|(b>>3):((r>>3)<<11)|((g>>2)<<5)|(b>>3);
  if(i>20)continue;
  U rgb=i<5?mk_earth_rgb[i]:0;I white=45+(I)(i-5)*14;
  colors[0][i]=i>=5?nearest(white,white,white-6):nearest((rgb>>16)&255,(rgb>>8)&255,rgb&255);
  for(U side=1;side<=6;side++){
   U c=host_player_colors[side],p=c<7?host_player_palettes[c]:0;
   colors[side][i]=i>=5 && p?((B *)((p+255)&~255u))[i-5]:colors[0][i];
  }
 }
}
static I viewport(I *w,I *h){
 if(!active() || !host_surface || (host_depth!=8 && host_depth!=16))return 0;
 *w=host_view_width>32?(I)host_view_width-32:0;*h=(I)host_view_height;
 if(*w>(I)host_screen_width)*w=(I)host_screen_width;if(*h>(I)host_screen_height)*h=(I)host_screen_height;
 return *w>0 && *h>0 && *w<=8192 && *h<=8192 && host_pitch>=host_screen_width*(host_depth/8) && host_pitch<=65536;
}
/* Preserve transparent pixels and clip to screen and map bounds to avoid drawing over the HUD. */
static void blit(Marker *marker,I is_flag){
 I vw,vh;if(!viewport(&vw,&vh))return;
 I left=ml(marker)+marker->size*16-MK_ANCHOR_X,top=mt(marker)+mh(marker)*16-MK_ANCHOR_Y;
 I width=MK_FLAG_W,height=MK_FLAG_H;
 if(!is_flag){left=ml(marker);top=mt(marker);width=marker->size*32;height=mh(marker)*32;}
 I cx=(I)host_camera_x>>8,cy=(I)host_camera_y>>8;
 I x0=left<cx?cx-left:0,y0=top<cy?cy-top:0,x1=width,y1=height;
 if(left+x1>cx+vw)x1=cx+vw-left;if(top+y1>cy+vh)y1=cy+vh-top;
 if(left+x0<0)x0=-left;if(top+y0<0)y0=-top;
 if(left+x1>(I)host_map_width*32)x1=(I)host_map_width*32-left;
 if(top+y1>(I)host_map_height*32)y1=(I)host_map_height*32-top;
 U bpp=host_depth/8;
 for(I y=y0;y<y1;y++)for(I x=x0;x<x1;x++){
  /* Skip the empty interior so even large markers require work proportional only to their perimeter. */
  if(!is_flag && y>=4 && y<height-4 && x>=4 && x<width-4){x=width-5;continue;}
  B pixel=is_flag?mk_flag_pixels[y*width+x]:(marker->reserved?mk_ground_rect(marker->size,mh(marker),marker->id%3,x,y):mk_ground_pixel(marker->size,marker->id%3,x,y));if(!pixel)continue;B c=colors[marker->color][pixel];
  B *out=(B *)host_surface+(top+y-cy)*host_pitch+(left+x-cx)*bpp;
  if(bpp==1)*out=c;else *(H *)out=(H)color16[c];
 }
}
static I visible_rect(I l,I t,I r,I b){I w,h;if(!viewport(&w,&h))return 0;I x=(I)host_camera_x>>8,y=(I)host_camera_y>>8;return r>x && b>y && l<x+w && t<y+h;}
static void F mk_draw(P context,P unused){
 (void)unused;if(!mk_count || mk_error || !active())return;palette();
 /* Job context is at DrawJob+20; the source ID is at DrawJob+12. */
 U source=V(context,-8);
 if(source){U i=source-1;if(i<mk_count && mk_rows[i].flags==3)blit(mk_rows+i,1);return;}
 for(U i=0;i<mk_count;i++){
  Marker *r=mk_rows+i;if(r->flags!=3)continue;I s=r->size,l=ml(r),t=mt(r);
  if(!visible_rect(l,t,l+s*32,t+mh(r)*32))continue;
  blit(r,0);
 }
}
static void F mk_ground_update(P source,P job){(void)source;V(job,24)=visible_count && !mk_error && active()?(U)draw_data:0;V(job,44)=(U)ground_depth;}
static void F mk_flag_update(P source,P job){
 U i=(U)source-1;V(job,24)=0;if(i>=mk_count || mk_rows[i].flags!=3 || mk_error || !active())return;
 Marker *r=mk_rows+i;I x=ml(r)+r->size*16,y=mt(r)+mh(r)*16;
 V(job,44)=(U)y;if(visible_rect(x-MK_ANCHOR_X,y-MK_ANCHOR_Y,x-MK_ANCHOR_X+MK_FLAG_W,y-MK_ANCHOR_Y+MK_FLAG_H))V(job,24)=(U)draw_data;
}
/* Locate the ground layer, then place borders above it and below entities with positive base depth. */
static I ground(void){
 P head=&host_layer_head;U limit=64,found=0;I highest=-2147483647;
 for(P n=PTR(head,0);n && n!=head && limit--;n=PTR(n,0)){
  P p=PTR(n,12);I z=SI(n,16);if(!p || z>=0x10000000 || V(p,4)!=32 || V(p,8)!=32)continue;
  if(z>highest)highest=z;found=1;
 }
 if(!found || highest>0)return 0;ground_depth=highest+1;return 1;
}
static void install(void){
 B exists[257];for(U i=0;i<257;i++)exists[i]=0;mk_jobs=0;
 P heads[2]={&host_jobs_a,&host_jobs_b};
 for(U h=0;h<2;h++){P head=heads[h];U limit=16384;for(P p=PTR(head,0);p && p!=head && limit--;p=PTR(p,0)){
  P fn=PTR(p,16);if((fn==(P)mk_ground_update || fn==(P)mk_flag_update) && !(V(p,8)&0x80000000u)){
   U i=V(p,12);if(i<=mk_count && !exists[i]){exists[i]=1;mk_jobs++;}else {V(p,8)|=0x80000000u;V(p,20)|=0x80000000u;V(p,24)=0;}
  }
 }}
 /* Hidden flags retain region data but create no draw jobs. */
 for(U i=0;i<=mk_count;i++)if(!exists[i] && (i?mk_rows[i-1].flags==3:visible_count>0)){if(!host_job_create((P)i,i?(P)mk_flag_update:(P)mk_ground_update)){mk_error=3;discard_jobs();return;}mk_jobs++;}
}
U mk_render_begin(const U *context){
 if(!context[7])return 1;
 if(!active()){if(checked || mk_count){discard_jobs();mk_count=checked=seen_toc=0;}return 1;}
 if(!checked || seen_toc!=host_toc){discard_jobs();checked=1;seen_toc=host_toc;mk_error=0;I result=mk_load();if(result<0)mk_error=1;}
 if(visible_count && mk_count && !mk_error){if(!ground()){mk_error=2;discard_jobs();}else {draw_data[0]=(U)mk_draw;install();}}
 return 1;
}
U mk_notice(const U *context){(void)context;if(mk_error && active()){I previous=mc_drawing;mc_drawing=1;mc_draw_text(mk_error==1?"Map markers disabled: invalid K1MK data.":mk_error==2?"Map markers disabled: unsupported ground layers.":"Map markers disabled: drawing jobs unavailable.",12,62);mc_drawing=previous;}return 1;}
