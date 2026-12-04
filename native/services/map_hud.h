/* Fix digit height at 12 pixels and use the actual player palette's cloth colors for both squares and gauges. */
extern I mc_map_hud_snapshot(U *,U);
extern U host_player_colors[],host_player_palettes[],host_view_width,host_view_height;
static U hud_values[37];
static I hud_status;
/* Set only display anchors declared by external mods during preparation; undeclared combinations retain the original eight-pixel offset. */
U hud_top=8;
static const B hud_digits[10][7]={{14,17,19,21,25,17,14},{4,12,4,4,4,4,14},{14,17,1,2,4,8,31},{30,1,1,14,1,1,30},{2,6,10,18,31,2,2},{31,16,16,30,1,1,30},{6,8,16,30,17,17,14},{31,1,2,4,8,8,8},{14,17,17,14,17,17,14},{14,17,17,15,1,2,12}};
static I hud_read(void) {hud_status=mc_map_hud_snapshot(hud_values,sizeof(hud_values));return hud_status>0;}
static U hud_color(U index) {
    if(host_depth==8)return index;
    U b=host_palette[index*4],g=host_palette[index*4+1],r=host_palette[index*4+2];
    return host_gmask==0x3e0?((r>>3)<<10)|((g>>3)<<5)|(b>>3):((r>>3)<<11)|((g>>2)<<5)|(b>>3);
}
/* On indexed surfaces, choose the nearest palette entries to brighter and darker shades of the same player color. */
static U hud_rgb(U r,U g,U b) {
    if(host_depth!=8)return host_gmask==0x3e0?((r>>3)<<10)|((g>>3)<<5)|(b>>3):((r>>3)<<11)|((g>>2)<<5)|(b>>3);
    U best=0,distance=0xffffffffU;
    for(U i=0;i<256;i++) {
        I dr=(I)r-host_palette[i*4+2],dg=(I)g-host_palette[i*4+1],db=(I)b-host_palette[i*4];U d=(U)(dr*dr+dg*dg+db*db);
        if(d<distance){distance=d;best=i;}
    }
    return best;
}
static void hud_box(I x,I y,I w,I h,U color) {
    for(I j=0;j<h;j++)for(I i=0;i<w;i++) {
        I px=x+i,py=y+j;if(px<0 || py<0 || px>=(I)host_screen_width || py>=(I)host_screen_height)continue;
        B *p=(B *)host_surface+py*host_pitch+px*(host_depth/8);
        if(host_depth==8)*p=(B)color;else *(unsigned short *)p=(unsigned short)color;
    }
}
static I hud_number(U value,I x,I y,U light,U dark) {
    B reversed[10];U n=0;do{reversed[n++]=(B)(value%10);value/=10;}while(value && n<10);
    /* Draw a one-pixel outline in eight directions, then white digits, without a background panel. */
    for(U pass=0;pass<2;pass++)for(U k=0;k<n;k++)for(U row=0;row<12;row++)for(U col=0;col<5;col++)
        if(hud_digits[reversed[n-1-k]][row*7/12]&(16>>col)) {
            I px=x+(I)k*7+(I)col,py=y+(I)row;
            if(pass)hud_box(px,py,1,1,light);else hud_box(px-1,py-1,3,3,dark);
        }
    return x+(I)n*7;
}
static void hud_slash(I x,I y,U light,U dark) {
    for(U pass=0;pass<2;pass++)for(I row=0;row<12;row++) {
        I px=x+4-row*5/12;
        if(pass)hud_box(px,y+row,1,1,light);else hud_box(px-1,y+row-1,3,3,dark);
    }
}
/* The six gauges occupy one top row in player order. Sort only scores descending, breaking ties by owner ID. */
static void hud_draw(void) {
    if(!hud_read() || !host_surface || (host_depth!=8 && host_depth!=16) || host_screen_width<160 || host_screen_width>8192 || host_screen_height<128 || host_screen_height>8192 ||
       host_pitch<host_screen_width*(host_depth/8) || host_pitch>65536)return;
    U side_colors[6],side_background[6],side_fill[6],light=0,dark=0,highest=0,lowest=766;
    for(U i=0;i<256;i++) {
        U l=host_palette[i*4]+host_palette[i*4+1]+host_palette[i*4+2];if(l>=highest){highest=l;light=i;}if(l<lowest){lowest=l;dark=i;}
    }
    for(U i=0;i<6;i++) {
        U color=host_player_colors[i+1],p=color<7?host_player_palettes[color]:0;
        /* Do not hide other players' displays because one slot lacks an assigned color. */
        U index=p?((B *)((p+255)&~255U))[11]:light;
        side_colors[i]=hud_color(index);
        U b=host_palette[index*4],g=host_palette[index*4+1],r=host_palette[index*4+2];
        side_background[i]=hud_rgb(r*3/8,g*3/8,b*3/8);
        side_fill[i]=hud_rgb(r+(255-r)/4,g+(255-g)/4,b+(255-b)/4);
    }
    light=hud_rgb(255,255,255);dark=hud_rgb(0,0,0);
    I vw=(I)host_view_width-32;if(vw>(I)host_screen_width)vw=(I)host_screen_width;
    if(vw<160 || host_view_height<128)return;
    if(hud_values[0]&1) {
        U order[6]={0,1,2,3,4,5};
        for(U i=1;i<6;i++) {U side=order[i],j=i;while(j && hud_values[1+order[j-1]*6]<hud_values[1+side*6]){order[j]=order[j-1];j--;}order[j]=side;}
        for(U i=0;i<6;i++) {
            I y=(I)hud_top+(I)i*18;U side=order[i];hud_box(7,y-1,14,14,dark);hud_box(8,y,12,12,side_colors[side]);
            I end=hud_number(hud_values[1+side*6],26,y,light,dark);
            if(!i && (hud_values[0]&4) && (hud_values[6+side*6]&1)){hud_slash(end+3,y,light,dark);hud_number(hud_values[5+side*6],end+13,y,light,dark);}
        }
    }
    if(hud_values[0]&2) {
        U count=0;for(U i=0;i<6;i++)if(hud_values[6+i*6]&4)count++;
        if(!count)return;
        I width=(I)count*26-6,left=(hud_values[0]&1)?((hud_values[0]&4)?200:112):8,space=vw-left-8;if(space<width+2)return;
        left+=(space-width)/2;U position=0;
        for(U i=0;i<6;i++) {
            U *v=hud_values+1+i*6,value=v[1]>v[2]?v[2]:v[1];if(!(v[5]&4))continue;
            /* Compare twenty progress thresholds without overflow; light the final segment only when the target is reached. */
            if(v[3])value=v[2]-value;
            U full=0,q=v[2]/20,r=v[2]%20;
            if(v[5]&2) {
                if(!v[2])full=v[3]?0:20;
                else for(U j=1;j<=20;j++)if(value>=q*j+(r*j+19)/20)full=j;
            }
            /* Each segment is one pixel column. Draw twenty segments with dark backgrounds and bright fills, without separate player icons. */
            I x=left+(I)position++*26;hud_box(x-1,(I)hud_top-1,22,12,dark);
            for(U j=0;j<20;j++)hud_box(x+(I)j,(I)hud_top,1,10,j<full?side_fill[i]:side_background[i]);
        }
    }
}
