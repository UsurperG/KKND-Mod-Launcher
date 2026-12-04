using System;
using System.IO;
using System.Linq;
using System.Text;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    internal static class LauncherDiagnostics
    {
        // Record actual selection order, hook ownership and file priority so authors can reproduce conflicts.
        public static void Prepared(RuntimePlan plan,ModEntry[] mods)
        {
            var report=new { launcher=typeof(Program).Assembly.GetName().Version.ToString(),gameHash=plan.SourceHash,
                gameFamily=plan.UseSteam ? "steam" : "retail",gameCompatibility=plan.KnownGameHash ? "known-signature" : "signature",saveProfile=plan.ProfileKey,
                reusedSaveDirectory=plan.ReusedSaveDirectory,otherSaveDirectories=plan.OtherSaveDirectories,
                mods=mods.Select(x=>new { x.Manifest.id,x.Manifest.version,x.Manifest.moduleSha256,x.Manifest.multiplayer,
                    multiplayerStatus=MultiplayerCompatibility.Status(x),multiplayerRestriction=MultiplayerCompatibility.Restriction(x) }).ToArray(),
                hooks=plan.Bundle.hooks.Select(x=>new { owner=x.owner ?? "KKND.Core",address=x.address.ToString("x8"),x.kind }).ToArray(),
                hookOverrides=(plan.HookOverrides ?? new NativeHookOverride[0]).Select(x=>new {
                    previous=x.Previous.owner ?? "KKND.Core",previousAddress=x.Previous.address.ToString("x8"),
                    winner=x.Winner.owner ?? "KKND.Core",winnerAddress=x.Winner.address.ToString("x8") }).ToArray(),
                sharedHooks=plan.SharedHooks ?? new SharedHookPlan[0],
                extensions=plan.Extensions,
                network=plan.Network,
                resources=(plan.Resources ?? new ResolvedResource[0]).Select(x=>new { x.Target,x.ModId,x.Sha256,x.Shadowed,active=plan.ResourceOverlayActive }).ToArray(),
                content=plan.Content,originalFeatures=plan.OriginalFeaturesEnabled,
                gameExecuted=false };
            NativeRuntime.EnsureManagedDirectory(plan.GameRoot,"logs");
            NativeRuntime.AtomicWrite(Path.Combine(ModCatalog.DataPath(plan.GameRoot),"logs","last-plan.json"),
                Encoding.UTF8.GetBytes(new JavaScriptSerializer().Serialize(report)));
        }
        public static void Failed(string root,Exception error)
        {
            try
            {
                NativeRuntime.EnsureManagedDirectory(root,"logs");
                NativeRuntime.AtomicWrite(Path.Combine(ModCatalog.DataPath(root),"logs","last-error.txt"),
                    Encoding.UTF8.GetBytes(DateTime.UtcNow.ToString("o")+Environment.NewLine+error));
            }
            catch(IOException) { }
            catch(UnauthorizedAccessException) { }
        }
        public static string Summary(RuntimePlan plan)
        {
            var files=plan.ResourceOverlayActive ? plan.Resources : new ResolvedResource[0];
            string text="현재 구성의 실행 준비 검사를 통과했습니다.\r\n모드 "+plan.Modules.Count(x=>x!=UnitEditorStore.Id)+"개, 교체 파일 "+files.Length+"개.";
            // Explain actual executable validation independently of the game's displayed version.
            text+="\r\n게임: "+(plan.UseSteam ? "Steam Xtreme" : "Xtreme 정식판")+" / "+
                (plan.KnownGameHash ? "확인된 실행 파일, 코드와 자료 구조 검증 완료." : "업데이트 파일 자동 호환 검사 통과.");
            if(plan.Modules.Contains(UnitEditorStore.Id))text+="\r\n유닛 편집값 적용.";
            if(plan.OriginalFeaturesEnabled)text+="\r\n원본 기능 제한 해제 적용.";
            text+="\r\n게임은 실행하지 않았습니다.";
            if(plan.ReusedSaveDirectory)text+="\r\n기존 저장 폴더를 이어 사용합니다.";
            if(plan.OtherSaveDirectories>0)text+="\r\n다른 호환 저장 폴더의 파일도 그대로 보존했습니다.";
            if((plan.HookOverrides ?? new NativeHookOverride[0]).Any(x=>x.Previous.address==0x409b02 && x.Previous.owner=="KKND.Triggers"))
                text+="\r\nAI 모드의 생산 설정이 지도 AI 성향보다 우선합니다.";
            foreach(var file in files.Where(x=>x.Shadowed.Length>0).Take(8))text+="\r\n"+file.Target+": "+file.ModId+" 적용 ("+String.Join(", ",file.Shadowed)+"보다 우선)";
            foreach(var hook in (plan.HookOverrides ?? new NativeHookOverride[0]).Take(8))
                text+=String.Format("\r\n후크 0x{0:X8}: {1} -> {2} 적용",hook.Previous.address,hook.Previous.owner ?? "KKND.Core",hook.Winner.owner ?? "KKND.Core");
            if((plan.Resources ?? new ResolvedResource[0]).Length>0 && !plan.ResourceOverlayActive)
                text+="\r\n파일 교체는 뒤쪽 후크에 의해 제외됩니다.";
            if(plan.Content!=null && plan.Content.Active)text+="\r\n추가 병종 "+plan.Content.Units.Length+"개, 추가 진영 "+(plan.Content.Factions.Length-2)+"개 등록.";
            return text+"\r\n상세 기록: Mods\\_loader\\logs\\last-plan.json";
        }
    }
}
