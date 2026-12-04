typedef unsigned int U;
typedef int I;
typedef unsigned char B;
typedef B *P;
#define F __attribute__((fastcall))
#define V(p,o) (*(U*)((P)(p)+(o)))
#define PTR(p,o) ((P)V(p,o))
typedef I (*Policy)(U event,U type,U owner,P entity);
typedef struct {U count,construction,idle,reserved,sprites[8];} Definition;
Definition cb_definitions[256];
Policy cb_policies[256];
I (*cb_recycle_query)(P);
extern I mc_content_unit(P),mc_is_active(void);
extern P F cb_entity_create(P);
extern void F cb_remove_empty(P);
extern void F cb_build_init(P,U,U,U),cb_construct(P,P),cb_sequence(P,U,U);
extern void cb_original_ctor(P);
extern void cb_schedule(P,U,U);
extern B cb_finish_address[],cb_event_address[],cb_idle_address[],cb_wait_address[];
I cb_active(void);
static I cb_ctor_allowed(U,U);

/* Store callbacks only in the registration table, never in original save structures. */
I mc_building_bind(U type,Policy policy){
 if(type<79 || type>255 || !cb_definitions[type].count || !policy)return 0;
 if(cb_policies[type] && cb_policies[type]!=policy)return 0;
 cb_policies[type]=policy;return 1;
}
I cb_type(P e){if(!e)return 0;I id=mc_content_unit(e);return id>=79 && id<256 && cb_definitions[id].count?id:0;}
I mc_building_phase(P e){
 if(!cb_type(e) || V(e,0x8c) || !V(e,0x130))return 0;
 if(cb_recycle_query && cb_recycle_query(PTR(e,0x5c)))return 3;
 return PTR(e,0x40)==cb_wait_address?1:2;
}
/* Use ordinary building initialization, construction and occupancy paths, preserving original neutral buildings. */
void cb_ctor(P script){
 P e=PTR(script,0x3c),sprite=PTR(script,0x38);
 U type=e?(U)cb_type(e):(sprite?V(sprite,0x7c)&65535u:0);
 if(type<79 || type>255 || !cb_definitions[type].count){cb_original_ctor(script);return;}
 if(!e){
  /* Approve immediately before the common initialization point and commit the reservation within the same call. */
  Policy policy=cb_policies[type];U owner=V(sprite,0x7c)>>16;
  if(!cb_active() || !cb_ctor_allowed(type,owner) || !policy || policy(0,type,owner,0)<=0){cb_remove_empty(sprite);return;}
  e=cb_entity_create(script);
  if(!e){policy(2,type,owner,0);cb_remove_empty(sprite);return;}
  V(script,0x34)=(U)cb_event_address;V(e,0x7c)=0;
  cb_build_init(e,5,0,0);
  U variant=(U)policy(1,type,V(e,0x14),e);
  if(!variant || variant>cb_definitions[type].count)variant=1;
  V(sprite,12)=cb_definitions[type].sprites[variant-1];
  /* Use logical IDs for occupancy initialization; restore deferred payment event IDs separately when consumed. */
  U basis=V(e,0x10);V(e,0x10)=type;cb_construct(e,cb_finish_address);V(e,0x10)=basis;
 }
 if(cb_recycle_query && cb_recycle_query(PTR(e,0x5c))){cb_schedule(script,0x80000000u,1);return;}
 ((void(F*)(P))V(e,0x40))(e);
}
void F cb_finish(P e){
 U type=(U)cb_type(e);if(!type)return;
 cb_sequence(PTR(e,0x5c),cb_definitions[type].idle,0);
 V(e,0x40)=(U)cb_idle_address;
}
#include "building-network.c"
