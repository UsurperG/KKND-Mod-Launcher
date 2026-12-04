/* Extend only new action IDs. Use original resource and command handlers without adding shared map state. */
extern U32 *mt_host_marker_asset(U32 *available);
extern void mt_host_set_cash(int owner,int value);
extern int mt_host_order(U32 *entity,int event,U32 *target,int x,int y);
extern int mt_host_order_eligible(U32 *entity);
extern int mt_host_hostile(int owner,int other);
typedef struct {I32 id,left,top,right,bottom;} TriggerArea;
static TriggerArea mt_areas[256];
static U32 mt_area_count,mt_area_ready,mt_area_valid,mt_area_hash,mt_engine_uses_areas;
static int engine_areas(void) {
    if(mt_area_ready)return mt_area_valid;
    mt_area_ready=1;U32 n=0,*p=mt_host_marker_asset(&n);
    if(!p || n<16 || p[0]!=0x4b4d314bU || (p[1]!=1 && p[1]!=2 && p[1]!=3) || p[3]>256)return 0;
    U32 stride=p[1]==1?8:10,bytes=16+p[3]*stride*4;
    if(p[2]!=bytes || bytes>n)return 0;
    for(U32 i=0;i<p[3];i++) {
        I32 *v=(I32 *)(p+4+i*stride);I32 x=v[1],y=v[2],w=v[3],h=p[1]==1?w:v[4];
        if(p[1]==1){if(w!=3 && w!=5 && w!=7)return 0;x-=w/2;y-=h/2;}
        int c=p[1]==1?4:5;
        if(v[0]<1 || x<0 || y<0 || w<1 || h<1 || x>mt_host_width()/32-w || y>mt_host_height()/32-h
            || v[c]<0 || v[c]>6 || v[c+1]!=1 || (v[c+2]!=3 && !(p[1]==3 && v[c+2]==0)) || v[c+3] || (p[1]!=1 && v[9]))return 0;
        for(U32 j=0;j<i;j++)if(mt_areas[j].id==v[0])return 0;
        TriggerArea *a=&mt_areas[i];a->id=v[0];a->left=x*32;a->top=y*32;a->right=(x+w)*32;a->bottom=(y+h)*32;
    }
    mt_area_count=p[3];mt_area_hash=checksum(p,bytes);mt_area_valid=1;return 1;
}
static TriggerArea *engine_area(int id) {
    if(!engine_areas())return 0;
    for(U32 i=0;i<mt_area_count;i++)if(mt_areas[i].id==id)return &mt_areas[i];
    return 0;
}
static int engine_action_valid(const I32 *p) {
    if(mt_version!=2)return 0;
    if(p[0]==106)return (p[1]==-2 || (p[1]>=1 && p[1]<=6)) && p[2]>=0 && p[2]<=2 && p[3]>=0 && zero_tail(p,4);
    if(p[0]==107 || p[0]==108) {
        if(!owner(p[1],0) || p[2]<-1 || p[2]>78 || !engine_area(p[3]) || !engine_area(p[4]) || !zero_tail(p,5))return 0;
        mt_engine_uses_areas=1;return 1;
    }
    return 0;
}
static int engine_inside(Observed *o,TriggerArea *a) {
    return o->sprite && o->x>=a->left && o->x<a->right && o->y>=a->top && o->y<a->bottom;
}
static int engine_action(const I32 *p) {
    int who=p[1]==-2?mt_host_human():p[1];
    if(p[0]==106) {
        I32 cash=mt_host_cash(who);U32 old=cash<0?0:(U32)cash,value=p[3];
        U32 next=p[2]==0?value:p[2]==1?(value>MAX_TIME-old?MAX_TIME:old+value):(value>old?0:old-value);
        mt_host_set_cash(who,(I32)next);return 1;
    }
    if(!mt_snapshot_ok)return 0;
    TriggerArea *source=engine_area(p[3]),*destination=engine_area(p[4]);
    if(!source || !destination)return 0;
    int x=destination->left+(destination->right-destination->left)/2,y=destination->top+(destination->bottom-destination->top)/2;
    Observed *target=0;unsigned long long nearest=~0ULL;
    if(p[0]==108) {
        for(U32 i=0;i<mt_observed_count;i++) {
            Observed *o=&mt_observed[i];if(!engine_inside(o,destination) || !mt_host_hostile(who,o->owner))continue;
            long long dx=o->x-x,dy=o->y-y;unsigned long long d=dx*dx+dy*dy;
            if(d<nearest || (d==nearest && target && o->serial<target->serial)){target=o;nearest=d;}
        }
        /* If no enemy exists yet, wait only on this action while other rules continue. */
        if(!target)return 0;
    }
    for(U32 i=0;i<mt_observed_count;i++) {
        Observed *o=&mt_observed[i];if(o->owner!=who || (p[2]!=-1 && p[2]!=o->type) || !engine_inside(o,source))continue;
        if(!mt_host_order_eligible(o->entity))continue;
        mt_host_order(o->entity,p[0]==107?0x5f4:0x5f3,target?target->entity:0,x,y);
    }
    return 1;
}
