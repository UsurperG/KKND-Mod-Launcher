using System;
using System.IO;
using System.Linq;

namespace KKND.Mods
{
    internal static class MultiplayerCompatibility
    {
        public static void Validate(Manifest manifest)
        {
            if(manifest.multiplayer!=null && manifest.multiplayer!="supported" &&
                manifest.multiplayer!="unsupported" && manifest.multiplayer!="unknown")
                throw new InvalidDataException("multiplayer must be supported, unsupported or unknown.");
        }

        // Keep existing checks for shared rules; waive adapters only for verified local presentation contracts.
        internal static string NativeRestriction(NativeModule module,Manifest manifest=null)
        {
            if(module==null)return "unreadable";
            bool buildingNetwork=BuildingNetwork.Enabled(manifest,module);
            if((module.events ?? new System.Collections.Generic.Dictionary<string,string>()).Keys.Any(x=>x!="0" && x!="4" && x!="7" && x!="8" && !(x=="6" && NetworkPlatform.LobbyOptionsSupported(module)) && !(buildingNetwork && (x=="1" || x=="6"))))return "simulation";
            if((module.statCallback!=null || module.entityStatCallback!=null) && !NetworkPlatform.Enabled(module))return "statistics";
            if(module.aiDecisionCallback!=null || module.aiRequestCallback!=null ||
                (module.capabilities ?? new string[0]).Contains(AiContract.Feature))return "ai";
            bool local=ClientPresentation.Local(manifest,module);
            if((manifest!=null && ClientPresentation.Requested(manifest) || (module.capabilities ?? new string[0]).Contains(ClientPresentation.Feature)) && !local)return "presentation";
            if((module.options ?? new ModuleOption[0]).Length>0 && !NetworkPlatform.LobbyOptionsSupported(module) && !local && !BuiltinAttackMove.LocalSelectionOptions(module))return "options";
            if(module.extension!=null && module.extension.mapAssets!=null && module.extension.mapAssets.Length>0)return "map-assets";
            if(module.damageCallback!=null || module.crushCallback!=null || module.turretCallback!=null || module.entityBindCallback!=null)return "combat";
            if(!local && (!NetworkPlatform.Enabled(module) || module.network==null))return "adapter";
            return null;
        }

        internal static NativeModule ReadModule(ModEntry entry)
        {
            if(!entry.MultiplayerChecked)
            {
                try {entry.MultiplayerModule=NativeModules.ReadData(NativeModules.ReadFile(entry.Folder,entry.Manifest),entry.Manifest);}
                catch {entry.MultiplayerModule=null;}
                entry.MultiplayerChecked=true;
            }
            return entry.MultiplayerModule;
        }
        internal static bool Local(ModEntry entry)
        {
            return entry!=null && entry.Error==null && entry.Manifest!=null && ClientPresentation.Local(entry.Manifest,
                entry.Manifest.runtime=="native-v1"?ReadModule(entry):null);
        }

        internal static string Restriction(ModEntry entry,NativeModule module=null)
        {
            if(entry==null || entry.Error!=null || entry.Manifest==null)return null;
            var m=entry.Manifest;
            if((m.rules ?? new RuleDefinition[0]).Length>0 && !NetworkPlatform.RulesSupported(m))return "statistics";
            if((m.units ?? new UnitRegistration[0]).Length>0 || (m.factions ?? new FactionRegistration[0]).Length>0 ||
                (m.factionAssignments ?? new FactionAssignment[0]).Length>0) {
                if(!BuildingNetwork.ContentSupported(m))return "content";
            }
            if((m.requiredFeatures ?? new string[0]).Contains(AiContract.Feature))return "ai";
            if((m.requiredFeatures ?? new string[0]).Contains(SharedOptions.Feature) && !(m.requiredFeatures ?? new string[0]).Contains(NetworkPlatform.LobbyFeature) && !ClientPresentation.Requested(m))return "options";
            if(m.runtime!="native-v1")return null;
            if(module!=null)return NativeRestriction(module,m);
            // Callers supplying their own lists must read actual module contracts and use the same compatibility decision.
            entry.MultiplayerRestriction=NativeRestriction(ReadModule(entry),m);
            return entry.MultiplayerRestriction;
        }

        // Verified runtime limits take precedence over author declarations; missing declarations do not imply support.
        public static string Status(ModEntry entry)
        {
            if(entry==null || entry.Error!=null || entry.Manifest==null)return "unknown";
            string restriction=Restriction(entry);
            if(restriction=="unreadable")return "unknown";
            if(restriction!=null)return "unsupported";
            if(entry.Manifest.multiplayer=="unsupported")return "unsupported";
            if(Local(entry))return "supported";
            if(entry.Manifest.runtime!="native-v1" && (entry.Manifest.rules ?? new RuleDefinition[0]).Length>0)return "supported";
            return entry.Manifest.multiplayer ?? "unknown";
        }

        public static string Label(ModEntry entry)
        {
            switch(Status(entry))
            {
                case "supported":return "멀티 가능";
                case "unsupported":return "멀티 불가능";
                default:return "멀티 미확인";
            }
        }

        public static string Hint(ModEntry entry)
        {
            string reason;
            switch(Restriction(entry))
            {
                case "simulation":reason="공통 시뮬레이션 콜백은 네트워크 대전에서 실행되지 않습니다.";break;
                case "statistics":reason="전체 (동맹·중립 포함) 적용만 지원합니다. 네이티브 수치 콜백에는 동기화 어댑터가 필요합니다.";break;
                case "content":reason="추가 병종·진영 등록은 네트워크 대전을 지원하지 않습니다.";break;
                case "ai":reason="공통 AI 기능은 네트워크 대전을 지원하지 않습니다.";break;
                case "options":reason="공통 인게임 옵션은 네트워크 대전을 지원하지 않습니다.";break;
                case "map-assets":reason="공통 지도 자산 콜백은 네트워크 대전을 지원하지 않습니다.";break;
                case "adapter":reason="The native mod needs the network.lockstep.v1 adapter.";break;
                case "presentation":reason="The client presentation contract contains shared state or unsupported callbacks.";break;
                case "combat":reason="This mod uses an offline-only combat callback.";break;
                default:
                    if(Status(entry)=="supported" && Local(entry)) {reason="로컬 표시·음향 기능입니다. 게임 규칙 동기화 어댑터가 필요하지 않습니다.";break;}
                    reason=Status(entry)=="supported" ? "제작자 선언입니다. 모드 조합 전체의 동기화 검증은 별도입니다." :
                        Status(entry)=="unsupported" ? "제작자가 멀티플레이 미지원으로 표시했습니다." :
                        "멀티플레이 지원 여부를 확인할 수 없습니다.";
                    break;
            }
            return Label(entry)+" · "+reason;
        }
    }
}
