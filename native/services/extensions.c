/* Shared extension services manage provider connections and lifetimes without deciding game rules. */
typedef unsigned int U;
typedef int I;
typedef unsigned char B;
typedef void (*Listener)(I,I,const void *,U);
typedef void (*AssetCallback)(I,U,const void *,U);
typedef I (*FileCallback)(void *);
extern I mc_is_active(void);
extern I mt_host_active(void),mt_host_width(void),mt_host_height(void),mt_host_human(void);
extern U mt_host_toc(void);
extern I mt_host_spawn(I,I,I,I);
extern I mt_host_read(void *,U,void *),mt_host_write(void *,U,void *);
extern U *xp_host_asset(U,U *);

typedef struct {I owner;U limit;} Topic;
typedef struct {I topic,owner;Listener call;} Subscription;
typedef struct {B *data;U bytes,reset;} Buffer;
typedef struct {I owner;B *data;U bytes,version;B *staging;} State;
typedef struct {I owner;U tag,version,minimum,maximum;AssetCallback call;} Asset;
U xp_topic_count,xp_subscription_count,xp_buffer_count,xp_state_count,xp_asset_count;
Topic xp_topics[128];
Subscription xp_subscriptions[256];
Buffer xp_buffers[256];
State xp_states[32];
Asset xp_assets[256];
B *xp_asset_buffer;
FileCallback xp_previous_save,xp_previous_load;
static U depth,asset_busy,epoch;
static U asset_seen[32],asset_ready[32];

static void copy(void *to,const void *from,U bytes){B *d=to;const B *s=from;for(U i=0;i<bytes;i++)d[i]=s[i];}
static void zero(void *to,U bytes){B *d=to;for(U i=0;i<bytes;i++)d[i]=0;}
static U checksum(const void *data,U bytes){const B *s=data;U h=2166136261U;for(U i=0;i<bytes;i++)h=(h^s[i])*16777619U;return h;}
U mcx_api_version(void){return 0x00010000;}

/* Give each subscriber a separate notification copy; stop recursive publication at eight levels. */
I mcx_publish(I module,I topic,const void *data,U bytes){
    B original[1024],snapshot[1024];I called=0;U previous;
    if(topic<1 || (U)topic>xp_topic_count || xp_topics[topic-1].owner!=module ||
        bytes>xp_topics[topic-1].limit || (bytes && !data))return -1;
    if(depth>=8)return -2;
    if(bytes)copy(original,data,bytes);
    previous=depth;depth=previous+1;
    for(U i=0;i<xp_subscription_count;i++)if(xp_subscriptions[i].topic==topic){
        if(bytes)copy(snapshot,original,bytes);
        xp_subscriptions[i].call(module,topic,bytes?snapshot:0,bytes);called++;
    }
    depth=previous;return called;
}

/* Copy only self-sized map assets, leaving the caller's buffer unchanged on failure. */
I mcx_map_copy(U tag,U version,void *out,U capacity){
    U available=0;U *p;
    for(U i=0;i<4;i++){U c=(tag>>(i*8))&255;if(!((c>='A'&&c<='Z')||(c>='0'&&c<='9')||c=='_'))return -1;}
    if(!version || capacity>1048576 || (!out && capacity))return -1;
    if(!mc_is_active())return -4;
    p=xp_host_asset(tag,&available);if(!p)return 0;
    if(available<16 || p[0]!=tag || p[1]!=version || p[2]<16 || p[2]>1048576 || p[2]>available)return -2;
    if(!out && !capacity)return (I)p[2];
    if(capacity<p[2])return -3;
    copy(out,p,p[2]);return (I)p[2];
}

I mcx_map_info(U *out,U bytes){
    U value[8];if(!out || bytes<32)return -1;
    if(!mc_is_active())return -4;
    value[0]=32;value[1]=1;value[2]=(U)mt_host_width();value[3]=(U)mt_host_height();
    value[4]=(U)mt_host_human();value[5]=(U)!!mt_host_active();value[6]=epoch;value[7]=0;
    copy(out,value,32);return 1;
}

/* Spawn requests use the same original script-registration path as map triggers. */
I mcx_spawn(I owner,I type,I x,I y){
    I human=mt_host_human();if(owner==-2)owner=human;
    if(owner<1 || owner>6 || !((type>=0&&type<=41&&type!=25)||type==74||(type>=76&&type<=78)) ||
        (type==18&&owner!=human) || x<0 || y<0 || x>8388607 || y>8388607 || x>=mt_host_width() || y>=mt_host_height())return -1;
    if(!mt_host_active())return -4;
    return mt_host_spawn(owner,type,x,y)?1:0;
}

/* Clear mission memory on new-mission and load entry; restore saved state later from validated data. */
void xp_reset(void){
    depth=asset_busy=0;epoch++;if(!epoch)epoch=1;
    zero(asset_seen,sizeof(asset_seen));zero(asset_ready,sizeof(asset_ready));
    for(U i=0;i<xp_buffer_count;i++)if(xp_buffers[i].reset)zero(xp_buffers[i].data,xp_buffers[i].bytes);
    for(U i=0;i<xp_state_count;i++){zero(xp_states[i].data,xp_states[i].bytes);zero(xp_states[i].staging,xp_states[i].bytes);}
}

/* The original game sets the active flag after initialization notification; announce actual map readiness on the first tick. */
void xp_notify_assets(I module,I reason){
    U toc=mt_host_toc();
    if(module<0 || module>=32 || asset_busy)return;
    if(reason==1 && (!mc_is_active() || !toc || (asset_ready[module] && asset_seen[module]==toc)))return;
    asset_ready[module]=(reason!=0 && mc_is_active() && toc);
    asset_seen[module]=reason==0?0:toc;
    asset_busy=1;
    for(U i=0;i<xp_asset_count;i++)if(xp_assets[i].owner==module){
        Asset *a=xp_assets+i;I n=reason==0?0:mcx_map_copy(a->tag,a->version,0,0);
        if(n>0 && ((U)n<a->minimum || (U)n>a->maximum))n=-2;
        if(n>0)n=mcx_map_copy(a->tag,a->version,xp_asset_buffer,a->maximum);
        a->call(n>0?1:n,(U)reason,n>0?xp_asset_buffer:0,n>0?(U)n:0);
    }
    asset_busy=0;
}

/* State blocks contain no pointers. Validate all blocks before applying them together to avoid partial restoration. */
I xp_save(void *file){
    U header[4]={0x5058314b,1,0,0};U row[5];
    if(xp_previous_save && !xp_previous_save(file))return 0;
    header[2]=xp_state_count;if(!mt_host_write(header,16,file))return 0;
    for(U i=0;i<xp_state_count;i++){
        State *s=xp_states+i;row[0]=(U)s->owner;row[1]=s->version;row[2]=s->bytes;row[3]=checksum(s->data,s->bytes);row[4]=0;
        if(!mt_host_write(row,20,file) || !mt_host_write(s->data,s->bytes,file))return 0;
    }
    return 1;
}
I xp_load(void *file){
    U header[4],row[5];
    if(xp_previous_load && !xp_previous_load(file))return 0;
    if(!mt_host_read(header,16,file) || header[0]!=0x5058314b || header[1]!=1 || header[2]!=xp_state_count || header[3])return 0;
    for(U i=0;i<xp_state_count;i++){
        State *s=xp_states+i;
        if(!mt_host_read(row,20,file) || row[0]!=(U)s->owner || row[1]!=s->version || row[2]!=s->bytes || row[4] ||
           !mt_host_read(s->staging,s->bytes,file) || checksum(s->staging,s->bytes)!=row[3])return 0;
    }
    for(U i=0;i<xp_state_count;i++)copy(xp_states[i].data,xp_states[i].staging,xp_states[i].bytes);
    return 1;
}
