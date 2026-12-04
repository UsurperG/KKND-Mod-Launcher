/* Enable turret-frame tracing only in diagnostic builds, preserving normal release behavior and cost. */
#ifdef FLOW_FRAME_TRACE
enum {
 FRAME_NATIVE_BEFORE=1,FRAME_NATIVE_AFTER,FRAME_RENDER_BEFORE,FRAME_RENDER_AFTER,
 FRAME_DRAW_BEFORE,FRAME_DRAW_AFTER,FRAME_CURSOR_BEFORE,FRAME_CURSOR_AFTER,
 FRAME_CURSOR_RESTORE_BEFORE,FRAME_CURSOR_RESTORE_AFTER,FRAME_RECYCLE_BEFORE,FRAME_RECYCLE_AFTER,
 FRAME_TURRET_UPDATE_BEFORE,FRAME_TURRET_UPDATE_AFTER
};
void flow_frame_trace_record(P,U,U);
static void frame_trace_all(U);
#define frame_trace_record(p,stage,caller) flow_frame_trace_record(p,stage,caller)
#else
#define frame_trace_record(p,stage,caller) ((void)0)
#define frame_trace_all(stage) ((void)0)
#endif
