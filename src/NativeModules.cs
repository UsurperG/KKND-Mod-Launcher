using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    public sealed class ModuleLink
    {
        public int offset { get; set; }
        public int kind { get; set; }
        public int target { get; set; }
        public string importName { get; set; }
        public int addend { get; set; }
    }
    public sealed class NativeModule
    {
        internal string SourceHash;
        public int abiVersion { get; set; }
        public string id { get; set; }
        public string code { get; set; }
        public Dictionary<string, int> symbols { get; set; }
        public ModuleLink[] links { get; set; }
        public string[] profiles { get; set; }
        public Dictionary<string, string> events { get; set; }
        public string statCallback { get; set; }
        public DynamicCombatStat[] dynamicCombatStats { get; set; }
        public string saveCallback { get; set; }
        public string loadCallback { get; set; }
        public string indexSymbol { get; set; }
        public string apiContract { get; set; }
        public string saveContract { get; set; }
        public string[] capabilities { get; set; }
        public string[] gameFamilies { get; set; }
        public Dictionary<string, GamePattern> bindings { get; set; }
        public Dictionary<string, string> exports { get; set; }
        public ModuleHook[] hooks { get; set; }
        public SharedHook[] sharedHooks { get; set; }
        public ModuleOption[] options { get; set; }
        public ModuleExtension extension { get; set; }
        public ModuleNetwork network { get; set; }
        public string entityStatCallback { get; set; }
        public string entityBindCallback { get; set; }
        public string damageCallback { get; set; }
        public string crushCallback { get; set; }
        public string turretCallback { get; set; }
        public string aiDecisionCallback { get; set; }
        public string aiRequestCallback { get; set; }
        public decimal[] percentMinimum { get; set; }
        public decimal[] percentMaximum { get; set; }
        public decimal[] flatMinimum { get; set; }
        public decimal[] flatMaximum { get; set; }
    }
    internal sealed class LoadedModule
    {
        public NativeModule Data;
        public byte[] Code;
        public int Index, Offset;
        public Dictionary<string,uint> Bindings;
        public NativeHook[] Hooks;
        internal SharedHookRequest[] SharedHooks;
    }

    internal static class NativeModules
    {
        // Read only direct files within the mod folder; report missing or damaged data using manifest checksums first.
        internal static byte[] ReadFile(string folder, Manifest manifest)
        {
            ModCatalog.RejectLink(folder);
            string path = Path.Combine(folder, manifest.module);
            ModCatalog.RejectLink(path);
            if (!File.Exists(path)) throw new InvalidDataException("외부 모듈 파일이 없습니다: " + manifest.module);
            if (new FileInfo(path).Length > (ExtensionPlatform.Enabled(manifest) ? 8388608 : 1048576)) throw new InvalidDataException("모듈 파일이 너무 큽니다.");
            byte[] bytes = File.ReadAllBytes(path);
            if (NativeRuntime.Hash(bytes) != manifest.moduleSha256)
                throw new InvalidDataException("외부 모듈 검사값이 다릅니다. mod.json과 모듈 파일을 함께 교체하세요.");
            return bytes;
        }

        // Listing and launch preparation read module declarations through the same parser and size limits.
        internal static NativeModule ReadData(byte[] compressed,Manifest manifest)
        {
            int jsonLimit=ExtensionPlatform.Enabled(manifest) ? 16777216 : 4194304;
            using (var stream = new MemoryStream(compressed))
            using (var zip = new GZipStream(stream, CompressionMode.Decompress))
            using (var output = new MemoryStream())
            {
                var buffer = new byte[8192]; int read;
                while ((read = zip.Read(buffer, 0, buffer.Length)) != 0)
                {
                    if (output.Length + read > jsonLimit) throw new InvalidDataException("모듈의 압축 해제 크기를 넘었습니다.");
                    output.Write(buffer, 0, read);
                }
                var serializer=new JavaScriptSerializer {MaxJsonLength=jsonLimit,RecursionLimit=32};
                var parsed=serializer.DeserializeObject(Encoding.UTF8.GetString(output.ToArray()));
                ExtensionPlatform.ValidateShape(parsed);
                NetworkPlatform.ValidateShape(parsed);
                var module=serializer.ConvertToType<NativeModule>(parsed);
                module.SourceHash=NativeRuntime.Hash(compressed);
                return module;
            }
        }

        internal static LoadedModule Load(ModEntry entry, int index, string profile, GameProfile game = null, byte[] gameImage = null)
        {
            var data=ReadData(ReadFile(entry.Folder,entry.Manifest),entry.Manifest);
            return LoadData(entry,index,profile,game,gameImage,data);
        }
        // Validate built-in features against the same code and hook contracts as external modules.
        internal static LoadedModule LoadData(ModEntry entry,int index,string profile,GameProfile game,byte[] gameImage,NativeModule data)
        {
            entry.MultiplayerModule=data;
            entry.MultiplayerRestriction=MultiplayerCompatibility.NativeRestriction(data,entry.Manifest);
            entry.MultiplayerChecked=true;
            bool entityApi = data != null && data.abiVersion == 3 && data.apiContract == "kknd-entities-1";
            bool extensionApi = data != null && data.abiVersion == 4 && data.apiContract == "kknd-extensions-1";
            if (data == null || !(data.abiVersion == 2 || entityApi || extensionApi) || data.id != entry.Manifest.id ||
                (!entityApi && !extensionApi && (data.profiles == null || !data.profiles.Contains(profile))))
                throw new InvalidDataException("모듈 API, ID 또는 게임 프로필이 호환되지 않습니다.");
            var supported = new[] { "entity.identity.v1", "combat.damage-credit.v1", "stats.entity.v1", "combat.crush-policy.v1", "combat.turret-timing.v1", "save.entity-state.v1", "ui.text.v1", ContentRegistry.BuildingFeature, BuildingNetwork.Feature, AiContract.Feature, KKND.Mods.SharedHooks.Feature, SharedOptions.Feature, SharedOptions.ChoiceFeature, ExtensionPlatform.Feature, NetworkPlatform.Feature, NetworkPlatform.LobbyFeature, ClientPresentation.Feature, DynamicCombatStats.Feature, MapHudLayout.Feature };
            if ((entityApi || extensionApi) && (data.capabilities == null || data.capabilities.Any(x => !supported.Contains(x)) ||
                String.IsNullOrWhiteSpace(data.saveContract))) throw new InvalidDataException("모듈에서 요구한 개체 기능 또는 저장 계약을 지원하지 않습니다.");
            var code = Convert.FromBase64String(data.code ?? "");
            if (code.Length == 0 || code.Length > (ExtensionPlatform.Enabled(data) ? 4194304 : 524288) || data.symbols == null || data.symbols.Count > 8192 ||
                data.symbols.Any(x => String.IsNullOrEmpty(x.Key) || x.Key.Length > 120 || !x.Key.All(c => c < 128) ||
                    x.Key.StartsWith("mc_", StringComparison.Ordinal) || x.Value < 0 || x.Value >= code.Length) ||
                data.links == null || data.links.Length > 32768)
                throw new InvalidDataException("모듈 코드 또는 심볼 범위가 올바르지 않습니다.");
            foreach (var link in data.links)
                if (link == null || link.offset < 0 || link.offset > code.Length - 4 ||
                    !(link.kind == 1 || link.kind == 2 || link.kind == 4) ||
                    (link.importName == null ? link.target < 0 || link.target >= code.Length :
                        !(Regex.IsMatch(link.importName, "^game_[0-9a-f]{6}$") ||
                          link.importName.StartsWith("mc_", StringComparison.Ordinal) && (NativeRuntime.Bundle.symbols.ContainsKey(link.importName) ||
                            (entry.Manifest.requiredFeatures ?? new string[0]).Contains("content.inherited.v1") && new[]{"mc_content_unit","mc_content_faction","mc_content_find_unit","mc_content_find_faction"}.Contains(link.importName) ||
                            (entry.Manifest.requiredFeatures ?? new string[0]).Contains(ContentRegistry.BuildingFeature) && new[]{"mc_building_bind","mc_building_phase"}.Contains(link.importName)) ||
                          extensionApi && (link.importName.StartsWith("host_",StringComparison.Ordinal) || link.importName.StartsWith("mod:",StringComparison.Ordinal) || ExtensionPlatform.Imports.Contains(link.importName) || NetworkPlatform.Imports.Contains(link.importName)))))
                    throw new InvalidDataException("모듈 재배치 또는 가져오기 항목이 올바르지 않습니다.");
            if (data.events == null || data.events.Any(x => !Regex.IsMatch(x.Key, "^[0-9]$") || !data.symbols.ContainsKey(x.Value)))
                throw new InvalidDataException("모듈 이벤트 목록이 올바르지 않습니다.");
            // Check building API feature declarations and module permissions using the same criteria as the packaging validator.
            bool buildingApi=data.links.Any(x=>(x.importName ?? "").StartsWith("mc_building_",StringComparison.Ordinal));
            bool buildingCapability=(data.capabilities ?? new string[0]).Contains(ContentRegistry.BuildingFeature);
            if(buildingApi || buildingCapability)
            {
                Version buildingMinimum;var features=entry.Manifest.requiredFeatures ?? new string[0];
                if(!buildingCapability || !features.Contains(ContentRegistry.BuildingFeature) || !features.Contains("content.inherited.v1") ||
                    !Version.TryParse(entry.Manifest.minimumLauncher,out buildingMinimum) || buildingMinimum<new Version(0,8,28))
                    throw new InvalidDataException("Building API requires capability, content.inherited.v1/content.buildings.v1 and minimumLauncher 0.8.28.");
            }
            AiContract.Validate(data,entry.Manifest);
            DynamicCombatStats.Validate(data,entry.Manifest);
            MapHudLayout.Validate(data,entry.Manifest);
            SharedOptions.Validate(data,entry.Manifest);
            ExtensionPlatform.Validate(data,entry.Manifest);
            NetworkPlatform.Validate(data,entry.Manifest);
            BuildingNetwork.ValidateModule(entry.Manifest,data);
            ClientPresentation.Validate(data,entry.Manifest);
            foreach (string name in new[] { data.statCallback, data.saveCallback, data.loadCallback, data.indexSymbol })
                if (name != null && !data.symbols.ContainsKey(name)) throw new InvalidDataException("모듈 진입점이 없습니다.");
            foreach (string name in new[] { data.entityStatCallback, data.entityBindCallback, data.damageCallback, data.crushCallback, data.turretCallback })
                if (name != null && (!(entityApi || extensionApi) || !data.symbols.ContainsKey(name))) throw new InvalidDataException("개체 모듈 진입점이 없습니다.");
            if (entityApi && data.links.Any(x => x.importName != null && !x.importName.StartsWith("mc_", StringComparison.Ordinal)))
                throw new InvalidDataException("개체 모듈은 공통 API만 사용할 수 있습니다.");
            if ((data.saveCallback == null) != (data.loadCallback == null) ||
                (data.indexSymbol != null && data.symbols[data.indexSymbol] > code.Length - 4))
                throw new InvalidDataException("모듈 저장 또는 초기화 항목이 올바르지 않습니다.");
            foreach (var values in new[] { data.percentMinimum, data.percentMaximum, data.flatMinimum, data.flatMaximum })
                if (values == null || values.Length != 6 || values.Any(x => Math.Abs(x) > (entityApi || extensionApi ? 50000000m : 1000000m) || Decimal.Round(x, 4) != x))
                    throw new InvalidDataException("모듈의 동적 보정 범위가 올바르지 않습니다.");
            for (int i = 0; i < 6; i++)
                if (data.percentMinimum[i] > data.percentMaximum[i] || data.flatMinimum[i] > data.flatMaximum[i] ||
                    (i >= 3 && (data.percentMinimum[i] != 0 || data.percentMaximum[i] != 0)))
                    throw new InvalidDataException("모듈의 동적 보정 최솟값과 최댓값을 확인하세요.");
            var loaded=new LoadedModule { Data = data, Code = code, Index = index };
            NativeExtensions.Resolve(loaded,entry.Manifest,game,gameImage);
            return loaded;
        }

        // Leave shared code intact and append external code; allow imports only from shared APIs and game addresses.
        internal static NativeBundle Compose(NativeBundle core, LoadedModule[] modules, out byte[] code)
        {
            var bytes = new List<byte>(Convert.FromBase64String(core.code));
            var symbols = new Dictionary<string, int>(core.symbols);
            var relocations = new List<NativeRelocation>(core.relocations);
            var hooks=new List<NativeHook>(core.hooks);
            foreach (var module in modules)
            {
                while (bytes.Count % 16 != 0) bytes.Add(0);
                module.Offset = bytes.Count;
                bytes.AddRange(module.Code);
                foreach (var symbol in module.Data.symbols) symbols.Add(module.Data.id + "::" + symbol.Key, module.Offset + symbol.Value);
            }
            if (bytes.Count > (modules.Any(x=>ExtensionPlatform.Enabled(x.Data)) ? 67108864 : 16777216)) throw new InvalidDataException("전체 모듈 코드가 너무 큽니다.");
            code = bytes.ToArray();
            foreach (var module in modules)
            {
                foreach (var link in module.Data.links)
                {
                    // Bind optional extension service addresses once, after attaching the service.
                    if(link.importName!=null && (link.importName.StartsWith("mcx_",StringComparison.Ordinal) || NetworkPlatform.Imports.Contains(link.importName)))continue;
                    int offset = module.Offset + link.offset;
                    bool host = link.importName != null && link.importName.StartsWith("host_", StringComparison.Ordinal);
                    bool shared = link.importName != null && link.importName.StartsWith("mod:", StringComparison.Ordinal);
                    bool game = host || link.importName != null && link.importName.StartsWith("game_", StringComparison.Ordinal);
                    long destination = link.importName == null ? core.codeBase + (long)module.Offset + link.target :
                        host ? module.Bindings[link.importName] : shared ? NativeExtensions.ExportAddress(modules,link.importName,core.codeBase) :
                        game ? Convert.ToInt64(link.importName.Substring(5), 16) : core.codeBase + (long)core.symbols[link.importName];
                    long value = destination + link.addend - (link.kind == 1 ? 0 : core.codeBase + (long)offset);
                    NativeRuntime.Put(code, offset, BitConverter.GetBytes(unchecked((uint)value)));
                    if ((link.kind == 1 && !game) || (link.kind != 1 && game))
                        relocations.Add(new NativeRelocation { offset = offset, sign = link.kind == 1 ? 1 : -1 });
                }
                foreach (var callback in module.Data.events)
                    Bind(code, core, module, "mc_callbacks", Int32.Parse(callback.Key) * 32 + module.Index, callback.Value, relocations);
                Bind(code, core, module, "mc_stat_callbacks", module.Index, module.Data.statCallback, relocations);
                Bind(code, core, module, "mc_save_callbacks", module.Index, module.Data.saveCallback, relocations);
                Bind(code, core, module, "mc_load_callbacks", module.Index, module.Data.loadCallback, relocations);
                Bind(code, core, module, "mc_entity_stats", module.Index, module.Data.entityStatCallback, relocations);
                Bind(code, core, module, "mc_entity_binders", module.Index, module.Data.entityBindCallback, relocations);
                Bind(code, core, module, "mc_entity_damage", module.Index, module.Data.damageCallback, relocations);
                Bind(code, core, module, "mc_crush_policies", module.Index, module.Data.crushCallback, relocations);
                Bind(code, core, module, "mc_turret_policies", module.Index, module.Data.turretCallback, relocations);
                Bind(code, core, module, "mc_ai_private_decisions", module.Index, module.Data.aiDecisionCallback, relocations);
                Bind(code, core, module, "mc_ai_private_adapters", module.Index, module.Data.aiRequestCallback, relocations);
                if (module.Data.indexSymbol != null)
                    NativeRuntime.Put(code, module.Offset + module.Data.symbols[module.Data.indexSymbol], BitConverter.GetBytes(module.Index));
                foreach(var hook in module.Hooks ?? new NativeHook[0])
                    hooks.Add(new NativeHook { address=hook.address,expected=hook.expected,kind=hook.kind,replacement=hook.replacement,
                        target=module.Offset+hook.target,owner=hook.owner });
            }
            NativeRuntime.Put(code, core.symbols["mc_entity_enabled"], BitConverter.GetBytes(modules.Any(x => x.Data.entityBindCallback != null) ? 1 : 0));
            uint aiMask=0;foreach(var module in modules)if(AiContract.Enabled(module.Data))aiMask|=1u<<module.Index;
            NativeRuntime.Put(code,core.symbols["mc_ai_private_modules"],BitConverter.GetBytes(aiMask));
            return new NativeBundle { schemaVersion = core.schemaVersion, codeBase = core.codeBase, symbols = symbols,
                hooks = hooks.ToArray(), relocations = relocations.ToArray(), profiles = core.profiles };
        }
        static void Bind(byte[] code, NativeBundle core, LoadedModule module, string table, int index, string callback, IList<NativeRelocation> relocations)
        {
            if (callback == null) return;
            int offset = core.symbols[table] + index * 4;
            NativeRuntime.Put(code, offset, BitConverter.GetBytes(core.codeBase + (uint)(module.Offset + module.Data.symbols[callback])));
            relocations.Add(new NativeRelocation { offset = offset, sign = 1 });
        }
    }
}
