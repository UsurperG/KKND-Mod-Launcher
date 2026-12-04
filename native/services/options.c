/* Mods register values and change callbacks; the shared options screen manages input and layout. */
typedef unsigned int U;
typedef int I;
typedef unsigned char B;
typedef void *P;
#define S __attribute__((stdcall))
#define F __attribute__((fastcall))
typedef struct { U *value; I (*changed)(I); I (*enabled)(void); I minimum,maximum,step; U toggle; char label[40],owner[32]; } Option;
Option opt_rows[64];
char opt_choices[64][8][40];
U opt_count,opt_owner;
U opt_korean;
U (*opt_context)(void);
void (*opt_refresh[64])(void);
extern U host_menu_flag,host_options_text,host_surface,host_pitch,host_depth,host_screen_width,host_screen_height;
extern U host_mouse_x,host_mouse_y,host_async_key,host_foreground,host_window;
extern U host_menu_mouse_x,host_menu_mouse_y;
extern U host_mission_active,host_main_background,host_map_database,host_map_groups;
extern U host_input_a,host_input_b,host_input_c,host_input_d,host_input_e;
extern U host_fade_active,host_canvas,host_sprite_head;
extern U host_menu_state,host_menu_controller,host_menu_buttons,host_sprite_banks,host_gmask;
extern U host_preference_create,host_preference_write,host_preference_flush,host_preference_close,host_module_handle,host_proc_address;
extern B host_palette[];
extern I mc_modal_owner,mc_drawing;
extern I mc_is_active(void);
extern void mc_release_modal(U),mc_draw_text(const char *,I,I);
static U parent,opened,panel,page,closing,mouse_previous,escape_previous,room_panel;
static U drop;
static P cursor_sprite,cursor_job;
static U cursor_flags,cursor_previous;
static void cursor_restore(void);
static I same(const char *a,const char *b) {while(*a && *a==*b){a++;b++;}return *a==*b;}
#include "options_ko.h"
#include "map_hud.h"

static I key(I code) {return ((short (S *)(I))host_async_key)(code)<0;}
static I contains(I x,I y,I left,I top,I width,I height) {return x>=left && y>=top && x<left+width && y<top+height;}
/* Check the main screen's background resource so buttons do not appear on load or mission-selection screens. */
static U *menu_cursor(void) {
 U *controller=(U *)host_menu_controller,*p=controller?(U *)controller[0x38/4]:0;
 return p && p[3]==79 && p[0x54/4] && p[0x68/4]?p:0;
}
static I main_menu(void) {
 if(host_mission_active || !host_main_background || !host_map_database || !host_map_groups || host_map_groups>256)return 0;
 /* The intro shares that background; require the actual menu controller and registered original buttons. */
 if(host_menu_state || !menu_cursor())return 0;
 U *group=((U **)host_map_database)[0];
 if(!group || !group[0] || group[0]>32)return 0;
 if(((U *)host_main_background)[3]!=group[1])return 0;
 U *head=&host_menu_buttons,*p=(U *)head[0];U limit=64;
 for(;p && p!=head && limit--;p=(U *)p[0]) {
  U *sprite=(U *)p[2],*job=sprite?(U *)sprite[0x68/4]:0;
  if(!(p[3]&1) && sprite && sprite[0x54/4] && job && !(job[2]&0xc0000000u))return 1;
 }
 return 0;
}
static I active(void) {
 /* Hide both button and click area until the original screen finishes fading in. */
 if(!host_mission_active && (host_fade_active || !host_canvas || ((U *)host_canvas)[3]!=0x80000000u))return 0;
 /* Stale combat-options parent pointers must not bypass main-menu readiness checks during the intro. */
 return (opt_context && opt_context()&1) || main_menu() || (host_mission_active && opened && host_menu_flag && parent && host_options_text==parent && mc_is_active());
}
/* The main-menu cursor is confined to the background image; anchor the button to its actual drawing position. */
static I entry_position(I *x,I *y,I *width,I *height) {
 *x=(I)host_screen_width-168;*y=8;*width=160;*height=34;
 if(main_menu()) {
  U *job=(U *)((U *)host_main_background)[2];if(!job)return 0;
  *x=(I)job[9]+8;*y=(I)job[10]+432;*width=opt_korean?128:160;*height=34;
 }
 /* During background transitions, neither draw offscreen nor accept clicks on invisible buttons. */
 return *x>=0 && *y>=0 && *x<=(I)host_screen_width-*width && *y<=(I)host_screen_height-*height;
}
static void close_panel(void) {if(panel && !room_panel)mc_release_modal(opt_owner);panel=closing=room_panel=drop=0;}
/* Mission transitions and save restoration clear only menu pointers, preserving mod-owned option values. */
void opt_reset(void) {cursor_restore();close_panel();parent=opened=page=mouse_previous=escape_previous=0;}
void opt_created(const U *context) {
 (void)context;close_panel();parent=host_options_text;opened=parent!=0;page=0;
 mouse_previous=(U)key(1);escape_previous=(U)key(27);
}
static I available(Option *row) {return !row->enabled || row->enabled();}
/* Apply display scope per entry so main-menu-only settings do not remain in combat menus. */
static I shown(Option *row) {
 if(opt_context && opt_context()&1)return (row->toggle&8)!=0;
 if(row->toggle&2)return !host_mission_active;
 if(row->toggle&4)return host_mission_active!=0;
 return !(row->toggle&8);
}
static U row_count(void) {U n=0;for(U i=0;i<opt_count && i<64;i++)if(shown(&opt_rows[i]))n++;return n;}
static U row_index(U display) {for(U i=0;i<opt_count && i<64;i++)if(shown(&opt_rows[i])){if(!display)return i;display--;}return 64;}
/* Temporarily hide the original cursor job behind the popup, then draw the same image once in the final composite. */
static void cursor_restore(void) {
 if(cursor_job) {
  U *job=cursor_job;
  job[2]=(job[2]&~0x40000000u)|(cursor_flags&0x40000000u);
  job[5]=(job[5]&~0x40000000u)|(cursor_previous&0x40000000u);
 }
 cursor_sprite=cursor_job=0;
}
U opt_cursor_hide(const U *context) {
 (void)context;cursor_restore();
 I hud=host_mission_active && mc_modal_owner==-1 && hud_read();
 if((!hud && (!active() || !row_count())) || ((P(S *)(void))host_foreground)()!=(P)host_window)return 1;
 P head=&host_sprite_head;U limit=4096,best=0;
 for(U *p=(U *)*(U *)head;p && (P)p!=head && limit--;p=(U *)p[0]) {
  U *job=(U *)p[0x68/4],*frame=(U *)p[0x54/4];
  if((host_mission_active?p[3]!=17:p!=menu_cursor()) || !job || !frame || !frame[3] || (job[2]&0xc0000000u) || (I)job[11]<0x20000000 || job[11]<best)continue;
  U *image=(U *)((U *)frame[3])[2];if(!image || !image[0] || image[0]>64 || !image[1] || image[1]>64)continue;
  cursor_sprite=p;cursor_job=job;best=job[11];
 }
 if(cursor_job) {
  U *job=cursor_job;cursor_flags=job[2];cursor_previous=job[5];job[2]|=0x40000000u;job[5]|=0x40000000u;
 }
 return 1;
}
U opt_cursor_end(const U *context) {(void)context;cursor_restore();return 1;}
static void cursor_draw(void) {
 if(!cursor_sprite || !cursor_job)return;
 U *sprite=cursor_sprite,*frame=(U *)sprite[0x54/4],local[16];if(!frame)return;
 for(U i=0;i<16;i++)local[i]=((U *)cursor_job)[i];
 local[2]=cursor_flags;local[5]=cursor_previous;
 /* Even while the menu scheduler is stopped, follow current original mouse coordinates without changing saved jobs. */
 if(!host_mission_active || active()) {
  local[9]=(U)((I)host_menu_mouse_x/256-(I)frame[0]);local[10]=(U)((I)host_menu_mouse_y/256-(I)frame[1]);
 }
 /* Combat scoreboards use the original cursor job position, avoiding mixed camera and menu coordinates. */
 U *data=(U *)local[6];if(data && data[0])((I(F *)(P,P))data[0])(local+5,0);
}
/* Replace personal selection settings only with a complete file; retain the current choice on failure. */
static I selection_store(U value) {
 U record[4]={0x4c53314bu,1,value,0x4c53314bu^1^value},written=0;
 P file=((P(S *)(const char *,U,U,P,U,U,P))host_preference_create)("Mods\\_loader\\selection-options.tmp",0x40000000u,0,0,2,0,0);
 if(file==(P)-1)return 0;
 I ok=((I(S *)(P,P,U,U *,P))host_preference_write)(file,record,sizeof(record),&written,0) && written==sizeof(record);
 if(ok)ok=((I(S *)(P))host_preference_flush)(file);
 ((I(S *)(P))host_preference_close)(file);if(!ok)return 0;
 P kernel=((P(S *)(const char *))host_module_handle)("kernel32.dll");if(!kernel)return 0;
 P move=((P(S *)(P,const char *))host_proc_address)(kernel,"MoveFileExA");if(!move)return 0;
 return ((I(S *)(const char *,const char *,U))move)("Mods\\_loader\\selection-options.tmp","Mods\\_loader\\selection-options.dat",9);
}
/* Distinguish rejected and accepted changes so multiple mods cannot consume the same input. */
static I set_value(U index,I next) {
 if(index>=opt_count || index>=64)return 0;Option *row=&opt_rows[index];if(!shown(row) || !available(row))return 0;
 if(next<row->minimum || next>row->maximum)return 0;
 if(next==(I)*row->value)return 1;
 if(row->changed && !row->changed(next))return 0;
 if((row->toggle&32) && !selection_store((U)next))return 0;
 *row->value=(U)next;return 1;
}
I opt_select(U index,I value) {return index<64 && index<opt_count && (opt_rows[index].toggle&16)?set_value(index,value):0;}
I opt_change(U index,I direction) {
 if(index>=opt_count || index>=64)return 0;Option *row=&opt_rows[index];
 I value=(I)*row->value;if(value<row->minimum)value=row->minimum;if(value>row->maximum)value=row->maximum;
 I next=row->toggle&1?!value:value+(direction<0?-row->step:row->step);
 if(next<row->minimum)next=row->minimum;if(next>row->maximum)next=row->maximum;return set_value(index,next);
}
/* Open lists upward when space below is insufficient and process them before overlapping row clicks. */
static I drop_position(I top,I *y) {
 if(!drop || drop>opt_count || drop>64 || !(opt_rows[drop-1].toggle&16) || !shown(&opt_rows[drop-1]))return 0;
 for(U i=0;i<4 && page*4+i<row_count();i++)if(row_index(page*4+i)==drop-1) {
  U count=(U)opt_rows[drop-1].maximum+1;*y=top+318+(I)i*35;if(*y+(I)count*34>top+428)*y=top+284+(I)i*35-(I)count*34;return (I)count;
 }
 return 0;
}
void opt_frame(void) {
 U mouse=(U)key(1),escape=(U)key(27);
 if(active())for(U i=0;i<opt_count && i<64;i++)if(shown(&opt_rows[i]) && opt_refresh[i])opt_refresh[i]();
 U total=row_count();
 if(!active() || !total || ((P (S *)(void))host_foreground)()!=(P)host_window) {
  close_panel();if(!active())opened=0;mouse_previous=mouse;escape_previous=escape;return;
 }
 if(page*4>=total)page=0;
 /* Read original menu cursor coordinates in the main menu and lobby, where the combat controller is stopped. */
 I x=(I)(host_mission_active?host_mouse_x:host_menu_mouse_x)/256,y=(I)(host_mission_active?host_mouse_y:host_menu_mouse_y)/256;
 I entry_x,entry_y,entry_width,entry_height;
 I entry_visible=entry_position(&entry_x,&entry_y,&entry_width,&entry_height);
 I left=((I)host_screen_width-640)/2,top=((I)host_screen_height-480)/2;
 I drop_y,drop_count=drop_position(top,&drop_y);if(drop && (!drop_count || !available(&opt_rows[drop-1])))drop=0;
 if(panel && (room_panel?mc_modal_owner!=-1:mc_modal_owner!=(I)opt_owner)) {panel=closing=room_panel=drop=0;}
 if(closing) {if(!mouse && !escape)close_panel();}
 else if(panel) {
  if(escape && !escape_previous){if(drop)drop=0;else closing=1;}
  if(mouse && !mouse_previous) {
   if(drop) {
    if(contains(x,y,left+256,drop_y,264,drop_count*34))opt_select(drop-1,(y-drop_y)/34);
    drop=0;
   }else if(contains(x,y,left+416,top+432,104,34))closing=1;
   else if(contains(x,y,left+120,top+432,104,34) && page)page--;
   else if(contains(x,y,left+268,top+432,104,34) && (page+1)*4<total)page++;
   else for(U row=0;row<4 && page*4+row<total;row++)
    if(contains(x,y,left+120,top+284+(I)row*35,400,34)) {
     U index=row_index(page*4+row);if(opt_rows[index].toggle&16){if(x>=left+256 && available(&opt_rows[index]))drop=index+1;}
     else opt_change(index,x<left+320?-1:1);
    }
  }
 } else if(mouse && !mouse_previous && mc_modal_owner==-1 && entry_visible &&
           contains(x,y,entry_x,entry_y,entry_width,entry_height) && host_screen_width>=640 && host_screen_height>=480) {
  /* Use a dedicated service owner to separate input from other modals belonging to the first provider. */
  room_panel=opt_context && (opt_context()&1);if(!room_panel)mc_modal_owner=(I)opt_owner;panel=1;
 }
 mouse_previous=mouse;escape_previous=escape;
}
/* Do not execute background menu-script clicks on the frame when the main mod screen opens or closes. */
U opt_menu_guard(const U *context) {
 (void)context;U occupied=panel && !room_panel;opt_frame();
 /* Keep the original lobby scheduler running for communication and participant updates. */
 return !(!host_mission_active && !(opt_context && opt_context()&1) && ((panel && !room_panel) || occupied));
}
/* Continue lobby communication and updates, but prevent input to the open mod screen from reaching the original menu. */
void opt_input(void) {
 if(panel && room_panel)host_input_a=host_input_b=host_input_c=host_input_d=host_input_e=0;
}
static void box(I x,I y,I width,I height,U color) {
 I bpp=host_depth==8?1:2;
 for(I row=0;row<height;row++) {
  B *p=(B *)host_surface+(y+row)*host_pitch+x*bpp;
  for(I col=0;col<width;col++) {if(bpp==1)*p=(B)color;else *(unsigned short *)p=(unsigned short)color;p+=bpp;}
 }
}
typedef struct { U hash;B index[256];unsigned short rgb[256]; } Palette;
static Palette art_palette,ui_palette;
static B button_pixels[256*40],button_opaque[256*40];
static U button_frame;
static U palette_hash(const B *p,U seed) {for(U i=0;i<1024;i++)seed=(seed^p[i])*16777619u;return seed;}
/* Convert to the current screen palette even when original options and main-menu palettes differ. */
static void convert_palette(Palette *out,const B *source) {
 if(!source)source=host_palette;
 U hash=palette_hash(host_palette,palette_hash(source,2166136261u))^host_gmask;
 if(out->hash==hash)return;out->hash=hash;
 for(U i=0;i<256;i++) {
  U r=source[i*4],g=source[i*4+1],b=source[i*4+2],best=i,score=0xffffffffu;
  out->rgb[i]=(unsigned short)(host_gmask==0x3e0?((r>>3)<<10)|((g>>3)<<5)|(b>>3):((r>>3)<<11)|((g>>2)<<5)|(b>>3));
  if(r==host_palette[i*4] && g==host_palette[i*4+1] && b==host_palette[i*4+2]){out->index[i]=(B)i;continue;}
  for(U j=0;j<256;j++) {I dr=(I)r-host_palette[j*4],dg=(I)g-host_palette[j*4+1],db=(I)b-host_palette[j*4+2];U distance=(U)(dr*dr+dg*dg+db*db);if(distance<score){best=j;score=distance;}}
  out->index[i]=(B)best;
 }
}
static const B *group_palette(U *group) {return group && group[0] && group[0]<=32 && group[group[0]+1]==256?(B *)(group+group[0]+2):0;}
static void put(I x,I y,B color,const Palette *palette) {
 if(x<0 || y<0 || x>=(I)host_screen_width || y>=(I)host_screen_height)return;
 B *p=(B *)host_surface+y*host_pitch+x*(host_depth/8);
 if(host_depth==8)*p=palette->index[color];else *(unsigned short *)p=palette->rgb[color];
}
static U *asset(U bank,U offset) {
 U *table=(U *)host_sprite_banks,*data=table?(U *)table[bank]:0;return data?(U *)data[offset/4]:0;
}
static U *image(U *frame) {U *flags=frame?(U *)frame[3]:0;return flags?(U *)flags[2]:0;}
/* Preserve both ends of original brown buttons and stretch only the middle for different widths. */
static void button(I x,I y,I width,U state) {
 U *frame=asset(79,state==1?16:state==2?28:4),*im=image(frame);if(!im)return;
 U w=im[0],h=im[1];if(w<32 || w>256 || !h || h>40)return;
 if(button_frame!=(U)frame) {
  button_frame=(U)frame;for(U i=0;i<w*h;i++){button_pixels[i]=0;button_opaque[i]=0;}
  const B *p=(B *)im+9;
  if(((B *)im)[8]==2) {
   for(U row=0;row<h;row++) {const B *end=p+*p;p++;U col=0,skip=1;
    while(p<end) {U n=*p++;if(n>w-col){button_frame=0;return;}
     if(!skip){if(n>(U)(end-p)){button_frame=0;return;}for(U i=0;i<n;i++){button_pixels[row*w+col+i]=*p++;button_opaque[row*w+col+i]=1;}}
     col+=n;skip=!skip;
    }
   }
  } else if(((B *)im)[8]==0)for(U i=0;i<w*h;i++){button_pixels[i]=p[i];button_opaque[i]=1;}
  else {button_frame=0;return;}
 }
 for(I row=0;row<34;row++)for(I col=0;col<width;col++) {
  U sx=(U)(col<16?col:col>=width-16?(I)w-width+col:16+(col-16)*((I)w-32)/(width-32));
  U at=(U)row*h/34*w+sx;if(button_opaque[at])put(x+col,y+row,button_pixels[at],&ui_palette);
 }
}
static I advance(U *frame) {U *metric=frame?(U *)frame[6]:0;I n=metric?(I)metric[1]/256:14;return n>0 && n<32?n:14;}
/* Interpret only built-in Korean text as UTF-8; preserve the English contract registered by mod authors. */
static U next_char(const char **source) {
 const B *p=(const B *)*source;U code=*p;(*source)++;
 if(code>=0xe0 && code<=0xef && p[1] && p[2] && (p[1]&0xc0)==0x80 && (p[2]&0xc0)==0x80) {
  code=((code&15)<<12)|((p[1]&63)<<6)|(p[2]&63);*source+=2;return code>=0x800 && (code<0xd800 || code>0xdfff)?code:'?';
 }
 return code<128?code:'?';
}
static const KoreanGlyph *korean_glyph(U code) {for(U i=0;i<sizeof(korean_glyphs)/sizeof(korean_glyphs[0]);i++)if(korean_glyphs[i].code==code)return &korean_glyphs[i];return 0;}
static I text_width(const char *s) {I width=0;s=local_text(s);while(*s){U code=next_char(&s);width+=code>=128?12:advance(asset(80,(code+1)*4));}return width;}
/* Use the game's proportional font and spacing without painting black margins over buttons. */
static void text(const char *s,I x,I y,I max_width) {
 I origin=x;s=local_text(s);
 while(*s) {
  U code=next_char(&s);const KoreanGlyph *ko=code>=128?korean_glyph(code):0;
  U *frame=ko?0:asset(80,((code>=128?'?':code)+1)*4),*im=image(frame);I step=ko?12:advance(frame);if(x+step>origin+max_width)break;
  if(ko)for(U row=0;row<13;row++)for(U col=0;col<12;col++)if(ko->pixels[row*12+col])put(x+(I)col,y+(I)row,ko->pixels[row*12+col],&ui_palette);
  if(im && im[0]<=32 && im[1]<=24 && ((B *)im)[8]==0) {
   const B *p=(B *)im+9;
   for(U row=0;row<im[1];row++)for(U col=0;col<im[0];col++)if(p[row*im[0]+col])put(x+(I)col-(I)frame[0],y+(I)row-(I)frame[1],p[row*im[0]+col],&ui_palette);
  }
  x+=step;
 }
}
static void centered(const char *s,I x,I y,I width) {I w=text_width(s);text(s,x+(w<width?(width-w)/2:0),y,width);}
static void label(const char *s,I x,I y,I maximum) {
 char lines[2][40];U at=0;s=local_text(s);
 for(U row=0;row<2;row++) {
  U n=0,last=0;I width=0;while(s[at+n] && n<39) {
   const char *next=s+at+n;U code=next_char(&next),bytes=(U)(next-(s+at+n));I step=code>=128?12:advance(asset(80,(code+1)*4));
   if(width+step>maximum || n+bytes>39)break;width+=step;if(code==' ')last=n;n+=bytes;
  }
  if(s[at+n] && last)n=last;for(U i=0;i<n;i++)lines[row][i]=s[at+i];lines[row][n]=0;at+=n;while(s[at]==' ')at++;
  if(!s[at]){if(!row)text(lines[0],x,y+10,maximum);else {text(lines[0],x,y+3,maximum);text(lines[1],x,y+17,maximum);}return;}
 }
 text(lines[0],x,y+3,maximum);text(lines[1],x,y+17,maximum);
}
static void background(I x,I y) {
 /* Cover battlefield and lobby with separate pages too, without misreading map assets as menu backgrounds. */
 U *group=!host_mission_active && host_map_database && host_map_groups?((U **)host_map_database)[0]:0;
 U *layer=group && group[0] && group[0]<=32?(U *)group[1]:0;
 box(0,0,(I)host_screen_width,(I)host_screen_height,host_depth==8?ui_palette.index[0]:ui_palette.rgb[0]);
 if(!layer || layer[1]!=32 || layer[2]!=32 || layer[3]!=20 || layer[4]!=15)return;
 convert_palette(&art_palette,group_palette(group));
 for(U row=0;row<480;row++)for(U col=0;col<640;col++) {
  B *tile=(B *)layer[5+(row/32)*20+col/32];if(tile)put(x+(I)col,y+(I)row,tile[4+(row&31)*32+(col&31)],&art_palette);
 }
 /* Preserve the original blank metal panel's edges and widen its middle to fit labels and selectors on one row. */
 for(U row=0;row<224;row++)for(U col=0;col<448;col++) {
  U sx=214+(col<24?col:col>=424?220-448+col:24+(col-24)*172/400);
  U sy=244+(row<16?row:row>=208?218-224+row:16+(row-16)*186/192);
  B *tile=(B *)layer[5+(sy/32)*20+sx/32];if(tile)put(x+96+(I)col,y+246+(I)row,tile[4+(sy&31)*32+(sx&31)],&art_palette);
 }
}
static void number(I value,char *out) {
 char reverse[12];U n=0;if(value<0){*out++='-';value=-value;}U v=(U)value;
 do {reverse[n++]=(char)('0'+v%10);v/=10;}while(v);while(n)*out++=reverse[--n];*out=0;
}
/* Draw a separate settings screen on the locked surface using original options backgrounds and buttons. */
void opt_draw(const U *context) {
 (void)context;
 /* Use the same original-cursor preservation path so the pointer is drawn last above the scoreboard too. */
 if(host_mission_active && mc_modal_owner==-1) {hud_draw();cursor_draw();}
 /* Handle click transitions in the separate main-menu update path, using press history to prevent duplicates. */
 if(!host_mission_active)opt_frame();
 U total=row_count();
 if(!active() || !total || !host_surface || (host_depth!=8 && host_depth!=16) ||
    host_screen_width<640 || host_screen_width>8192 || host_screen_height<480 || host_screen_height>8192 ||
    host_pitch<host_screen_width*(host_depth/8) || host_pitch>65536)return;
 U *group=!host_mission_active && host_map_database?((U **)host_map_database)[0]:0;
 convert_palette(&ui_palette,group_palette(group));
 I mouse_x=(I)host_menu_mouse_x/256,mouse_y=(I)host_menu_mouse_y/256;
 I old=mc_drawing;mc_drawing=1;
 if(!panel) {
  I x,y,width,height;if(entry_position(&x,&y,&width,&height)) {
   button(x,y,width,contains(mouse_x,mouse_y,x,y,width,height));centered("MOD OPTIONS",x,y+10,width);
  }
 }
 else {
  I x=((I)host_screen_width-640)/2,y=((I)host_screen_height-480)/2;background(x,y);
  centered(room_panel?(opt_context()&2?"HOST SETTINGS":"HOST CONTROLS SETTINGS"):"MOD OPTIONS",x+112,y+259,416);
  for(U i=0;i<4 && page*4+i<total;i++) {
   Option *row=&opt_rows[row_index(page*4+i)];I at=y+284+(I)i*35;char value[16];
   if(row->toggle&16) {
    U selected=*row->value;if(selected>(U)row->maximum)selected=0;
    label(row->label,x+120,at,124);button(x+256,at,264,!available(row)?2:contains(mouse_x,mouse_y,x+256,at,264,34));
    label(opt_choices[row_index(page*4+i)][selected],x+280,at,200);text("V",x+496,at+10,16);
   } else if(row->toggle&1) {
    button(x+120,at,400,!available(row)?2:contains(mouse_x,mouse_y,x+120,at,400,34));
    label(row->label,x+144,at,260);centered(!available(row) && !room_panel?"N/A":*row->value?"ON":"OFF",x+444,at+10,52);
   } else {
    button(x+120,at,400,!available(row)?2:contains(mouse_x,mouse_y,x+120,at,400,34));
    /* Give range values a separate row so negative and large numbers are not clipped. */
    text(row->label,x+144,at+3,352);I shown=(I)*row->value;if(shown<row->minimum)shown=row->minimum;if(shown>row->maximum)shown=row->maximum;
    number(shown,value);text("-",x+148,at+18,20);centered(available(row)?value:"N/A",x+180,at+18,290);text("+",x+480,at+18,20);
   }
  }
  const char *names[3]={"PREV","NEXT","BACK"};
  for(U i=0;i<3;i++)if(i==2 || (i==0?page!=0:(page+1)*4<total)) {
   I at=x+120+(I)i*148;button(at,y+432,104,contains(mouse_x,mouse_y,at,y+432,104,34));centered(names[i],at,y+442,104);
  }
  I drop_y,count=drop_position(y,&drop_y);
  if(count)for(I i=0;i<count;i++) {
   button(x+256,drop_y+i*34,264,contains(mouse_x,mouse_y,x+256,drop_y+i*34,264,34));
   label(opt_choices[drop-1][i],x+280,drop_y+i*34,216);
  }
 }
 cursor_draw();
 mc_drawing=old;
}
