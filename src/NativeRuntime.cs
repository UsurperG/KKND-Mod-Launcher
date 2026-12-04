using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    public sealed class NativeHook
    {
        public uint address { get; set; }
        public string expected { get; set; }
        public string kind { get; set; }
        public int target { get; set; }
        public string replacement { get; set; }
        public string owner { get; set; }
    }
    public sealed class NativeRelocation { public int offset { get; set; } public int sign { get; set; } }
    public sealed class NativeHookOverride
    {
        public NativeHook Previous { get; set; }
        public NativeHook Winner { get; set; }
    }
    public sealed class GameProfile
    {
        public string sha256 { get; set; }
        public string name { get; set; }
        public int[] costs { get; set; }
        public bool steam { get; set; }
        public NativeHook[] hooks { get; set; }
        public Dictionary<string, uint> addresses { get; set; }
        public string saveContract { get; set; }
        public bool knownHash { get; set; }
    }
    public sealed class NativeBundle
    {
        public int schemaVersion { get; set; }
        public uint codeBase { get; set; }
        public string code { get; set; }
        public Dictionary<string, int> symbols { get; set; }
        public NativeHook[] hooks { get; set; }
        public NativeRelocation[] relocations { get; set; }
        public GameProfile[] profiles { get; set; }
        public GameReference[] gameReferences { get; set; }
        public GameFamily[] families { get; set; }
    }
    public sealed class RuntimePlan
    {
        public string GameRoot { get; internal set; }
        public string SourceHash { get; internal set; }
        public string ProfileKey { get; internal set; }
        public int? MapHudTop { get; internal set; }
        public string SaveDirectory { get; internal set; }
        public byte[] Code { get; internal set; }
        public NativeBundle Bundle { get; internal set; }
        public string[] Modules { get; internal set; }
        public bool UseSteam { get; internal set; }
        public bool KnownGameHash { get; internal set; }
        public uint ReferenceImageBase { get; internal set; }
        public ResolvedResource[] Resources { get; internal set; }
        public ContentPlan Content { get; internal set; }
        public NativeHookOverride[] HookOverrides { get; internal set; }
        public SharedHookPlan[] SharedHooks { get; internal set; }
        public object Extensions { get; internal set; }
        public object Network { get; internal set; }
        public bool OriginalFeaturesEnabled { get; internal set; }
        public bool ReusedSaveDirectory { get; internal set; }
        public int OtherSaveDirectories { get; internal set; }
        public bool ResourceOverlayActive { get { return Resources!=null && Resources.Length>0 && Bundle.hooks.Any(x=>x.owner=="KKND.Resources"); } }
    }

    public static class NativeRuntime
    {
        [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)]
        static extern bool MoveFileEx(string source,string destination,uint flags);
        static NativeBundle bundle;
        static string bundleHash;
        static readonly JavaScriptSerializer Json = new JavaScriptSerializer { MaxJsonLength = 4194304, RecursionLimit = 64 };
        public static string Hash(byte[] bytes)
        { using (var sha = SHA256.Create()) return BitConverter.ToString(sha.ComputeHash(bytes)).Replace("-", "").ToLowerInvariant(); }
        public static byte[] Unhex(string text)
        {
            text = text.Replace(" ", "");
            if (text.Length % 2 != 0) throw new InvalidDataException("Invalid hexadecimal data.");
            return Enumerable.Range(0, text.Length / 2).Select(i => Convert.ToByte(text.Substring(i * 2, 2), 16)).ToArray();
        }
        public static NativeBundle Bundle
        {
            get
            {
                if (bundle != null) return bundle;
                using (var resource = Assembly.GetExecutingAssembly().GetManifestResourceStream("KKND.Core"))
                {
                    if (resource == null) throw new InvalidDataException("공통 게임 런타임이 없습니다.");
                    using (var zipped = new GZipStream(resource, CompressionMode.Decompress))
                    using (var output = new MemoryStream())
                    {
                        var buffer = new byte[8192]; int read;
                        while ((read = zipped.Read(buffer, 0, buffer.Length)) != 0)
                        { if (output.Length + read > 4194304) throw new InvalidDataException("Runtime size limit."); output.Write(buffer, 0, read); }
                        var data = output.ToArray();
                        var candidate = Json.Deserialize<NativeBundle>(Encoding.UTF8.GetString(data));
                        if (candidate.schemaVersion != 2) throw new InvalidDataException("Unsupported runtime version.");
                        // Read edition compatibility rules from embedded resources so each build uses matching data without an external folder.
                        bundleHash = Hash(data);
                        bundle = candidate;
                    }
                }
                if (bundle.schemaVersion != 2) throw new InvalidDataException("Unsupported runtime version.");
                return bundle;
            }
        }
        public static GameProfile Identify(string root)
        {
            string executable = Path.Combine(root, "kknd.exe");
            if (!File.Exists(executable)) throw new FileNotFoundException("런처와 Mods 폴더를 kknd.exe 옆에 넣으세요.");
            if (new FileInfo(executable).Length > 16777216) throw new InvalidDataException("지원하지 않는 게임 실행 파일입니다.");
            string hash = Hash(File.ReadAllBytes(executable));
            var profile = Bundle.profiles.SingleOrDefault(x => x.sha256 == hash);
            return GameCompatibility.Resolve(executable, Bundle, profile);
        }

        // Use hook instructions only for editions with verified code and structures; never disable hash restrictions indiscriminately.
        static NativeBundle ForProfile(GameProfile profile,NativeBundle core)
        {
            byte[] code = Convert.FromBase64String(core.code);
            if (core.gameReferences != null && profile.addresses != null)
                foreach (var link in core.gameReferences)
                {
                    uint destination = profile.addresses[link.address.ToString()];
                    long value = (long)destination + link.addend - (link.kind == 1 ? 0 : core.codeBase + (long)link.offset);
                    Put(code, link.offset, BitConverter.GetBytes(unchecked((uint)value)));
                }
            return new NativeBundle { schemaVersion = core.schemaVersion, codeBase = core.codeBase, code = Convert.ToBase64String(code),
                symbols = core.symbols, hooks = profile.hooks, relocations = core.relocations, profiles = core.profiles };
        }

        // Compile ordered static modifiers and dynamic traits into one integer expression.
        public static RuntimePlan Prepare(string root, IEnumerable<ModEntry> ordered, bool persist, bool multiplayer=false)
        {
            root = Path.GetFullPath(root);
            var mods = ordered.Where(x => x.Enabled && !BuiltinGameplay.Replaces(x.Manifest)).ToArray();
            ModCatalog.ValidateSelection(mods);
            multiplayer=multiplayer || BuildingNetwork.AutoEnable(mods);
            var content=ContentRegistry.Resolve(mods);
            var originalProfile = Identify(root);
            var sourceBundle=content.HasBuildings ? ContentRegistry.BuildingRuntime : content.Active ? ContentRegistry.Runtime : Bundle;
            var profile=content.Active ? GameCompatibility.Resolve(Path.Combine(root,"kknd.exe"),sourceBundle,originalProfile) : originalProfile;
            ModPolicy.ValidateGame(mods,profile);
            byte[] gameImage=File.ReadAllBytes(Path.Combine(root,"kknd.exe"));
            var loaded = mods.Select((entry, index) => new { entry, index }).Where(x => x.entry.Manifest.runtime == "native-v1")
                .Select(x => NativeModules.Load(x.entry, x.index, profile.sha256,profile,gameImage)).ToArray();
            if(multiplayer)ClientPresentation.AssignSlots(loaded,mods);
            loaded=BuiltinGameplay.Include(loaded,profile,gameImage);
            byte[] code;
            var native = NativeModules.Compose(ForProfile(profile,sourceBundle), loaded, out code);
            if(multiplayer)ClientPresentation.ValidateHooks(loaded,mods,native.hooks);
            var extensions=ExtensionPlatform.Attach(native,ref code,loaded,profile,gameImage);
            OriginalFeatures.Populate(native,code,profile);
            if(content.Active)ContentRegistry.Populate(content,native,code,profile,gameImage);
            // Connect the existing built-in recycling query so income stops correctly during dismantling.
            if(content.HasBuildings)
            {
                var attack=loaded.Single(x=>x.Data.id==BuiltinAttackMove.Id);
                int at=native.symbols["cb_recycle_query"],target=attack.Offset+attack.Data.symbols["flow_animation_suspended"];
                Put(code,at,BitConverter.GetBytes(native.codeBase+(uint)target));
                native.relocations=native.relocations.Concat(new[]{new NativeRelocation{offset=at,sign=1}}).ToArray();
            }
            var resources=ResourceOverrides.Resolve(root,mods);
            ResourceOverrides.Attach(native,ref code,gameImage,resources);
            var optionHooks=SharedOptions.Attach(native,ref code,loaded,profile,gameImage);
            var sharedHooks=KKND.Mods.SharedHooks.Attach(native,ref code,loaded.SelectMany(x=>x.SharedHooks ?? new SharedHookRequest[0]).Concat(optionHooks));
            if(code.Length>ExtensionPlatform.RuntimeLimit(native))throw new InvalidDataException("Combined runtime size limit.");
            NativeHookOverride[] hookOverrides;
            native.hooks=NativeExtensions.ResolveHooks(native.hooks,mods.Select(x=>x.Manifest.id).ToArray(),resources,out hookOverrides,sharedHooks);
            Put(code, native.symbols["mc_legacy_game"], BitConverter.GetBytes(profile.steam ? 0 : 1));
            Put(code, native.symbols["mc_product_ban_address"], BitConverter.GetBytes(profile.steam && profile.addresses != null ? profile.addresses[0x493710u.ToString()] : profile.steam ? 0x493710u : 0u));
            for (int role = 0; role < 4; role++)
            for (int unit = 0; unit < 79; unit++)
            for (int stat = 0; stat < EditorStats.Count; stat++)
            {
                decimal percent = 0, flat = 0; bool live = true; uint dynamicMask = 0;
                for (int index = 0; index < mods.Length; index++)
                {
                    var mod = mods[index];
                    var dynamicModule=loaded.FirstOrDefault(x=>x.Data.id==mod.Manifest.id);
                    if (dynamicModule!=null && DynamicCombatStats.Supports(dynamicModule.Data,stat) &&
                        (dynamicModule.Data.entityStatCallback!=null || role<2 && dynamicModule.Data.statCallback!=null)) dynamicMask |= 1u << dynamicModule.Index;
                    foreach (var rule in mod.Manifest.rules ?? new RuleDefinition[0])
                    {
                        if (rule.unitType >= 79) throw new InvalidDataException("현재 게임 프로필의 병종 ID 범위는 0~78입니다.");
                        if (!EditorStats.Matches(rule.stat,stat) || (rule.unitType.HasValue && rule.unitType != unit) ||
                            !EditorStats.OwnerMatches(rule.owner,new[]{"player","ai","ally","neutral"}[role])) continue;
                        if (rule.operation == "set") { live = false; dynamicMask = 0; flat = rule.value; percent = 0; }
                        else if (rule.operation == "add") flat += rule.value;
                        else percent += rule.value;
                    }
                }
                decimal coefficient = percent * 10000m, constant = flat * 1000000m;
                var dynamic = loaded.Where(x => (dynamicMask & (1u << x.Index)) != 0).ToArray();
                decimal pmin = dynamic.Sum(x => DynamicCombatStats.Bound(x.Data,stat,0)), pmax = dynamic.Sum(x => DynamicCombatStats.Bound(x.Data,stat,1));
                decimal fmin = dynamic.Sum(x => DynamicCombatStats.Bound(x.Data,stat,2)), fmax = dynamic.Sum(x => DynamicCombatStats.Bound(x.Data,stat,3));
                decimal bound = (Math.Abs(coefficient) + Math.Max(Math.Abs(pmin), Math.Abs(pmax)) * 10000m) * Int32.MaxValue +
                    Math.Abs(constant) + Math.Max(Math.Abs(fmin), Math.Abs(fmax)) * 1000000m + (live ? (decimal)Int32.MaxValue * 1000000m : 0);
                if (bound > Int64.MaxValue / 2m) throw new InvalidDataException("합산값이 게임 런타임의 계산 범위를 넘습니다.");
                if ((stat == 2 && unit < 40 || stat == 17 && unit >= 40) && profile.costs[unit] > 0)
                {
                    foreach (decimal quote in new[] {
                        (live ? profile.costs[unit] : 0) + flat + fmin + profile.costs[unit] * (percent + pmin) / 100m,
                        (live ? profile.costs[unit] : 0) + flat + fmax + profile.costs[unit] * (percent + pmax) / 100m })
                    {
                        decimal rounded = Decimal.Round(quote, 0, MidpointRounding.AwayFromZero);
                        if (rounded < 1 || rounded > 8388607) throw new InvalidDataException("생산 처리에서 지원하는 가격은 1~8,388,607입니다. 병종 ID: " + unit);
                    }
                }
                int offset = native.symbols["mc_plan"] + ((role * 79 + unit) * EditorStats.Count + stat) * 32;
                Put(code, offset, BitConverter.GetBytes((long)coefficient));
                Put(code, offset + 8, BitConverter.GetBytes((long)constant));
                Put(code, offset + 16, BitConverter.GetBytes(live ? 1 : 0));
                Put(code, offset + 20, BitConverter.GetBytes(dynamicMask));
            }
            Put(code, native.symbols["mc_module_count"], BitConverter.GetBytes(Math.Max(mods.Length,loaded.Select(x=>x.Index+1).DefaultIfEmpty(0).Max())));
            // Preserve older turret behavior; evaluate shared reload only when a reload extension provider exists.
            if (native.symbols.ContainsKey("mc_extended_reload"))
                Put(code,native.symbols["mc_extended_reload"],BitConverter.GetBytes(loaded.Any(x=>DynamicCombatStats.Find(x.Data,10)!=null) ? 1 : 0));
            foreach(var mod in mods)foreach(var rule in mod.Manifest.rules ?? new RuleDefinition[0])
                if(rule.stat=="unit.requiredTier")
                {
                    if(rule.unitType>=67 || EditorStats.Tiers[rule.unitType.Value]==0 || rule.unitType==46 || rule.unitType==47)
                        throw new InvalidDataException("해당 종류에는 변경 가능한 생산 티어가 없습니다.");
                    int at=native.symbols["mc_tier_overrides"]+rule.unitType.Value*4;
                    int mask=BitConverter.ToInt32(code,at);
                    for(int role=0;role<4;role++)
                        if(EditorStats.OwnerMatches(rule.owner,new[]{"player","ai","ally","neutral"}[role]))mask|=1<<role;
                    Put(code,at,BitConverter.GetBytes(mask));
                    Put(code,native.symbols["mc_tier_enabled"],BitConverter.GetBytes(1));
                }
            bool stable = loaded.Length > 0 && loaded.All(x=>x.Data.abiVersion==3);
            // Existing entity mods without editor-specific rules retain the same save contract.
            string saveRuntime = mods.Any(x=>x.Manifest.schemaVersion>=2) ? "kknd-editor-1-save1" : "kknd-entities-1-save1";
            var identity = new { runtime = stable ? saveRuntime : bundleHash, game = stable ? (profile.steam ? "xtreme-steam-save1" : "xtreme-retail-save1") : profile.sha256,
                mods = mods.Select(x => new { x.Manifest.id, x.Manifest.version, x.Manifest.runtime, x.Manifest.moduleSha256,
                    rules = x.Manifest.rules ?? new RuleDefinition[0] }).ToArray() };
            string identityJson = Json.Serialize(identity);
            if (stable)
                identityJson = Json.Serialize(new { runtime = saveRuntime, game = profile.steam ? "xtreme-steam-save1" : "xtreme-retail-save1",
                    mods = mods.Select(x => new { x.Manifest.id, contract = loaded.Where(y => y.Data.id == x.Manifest.id).Select(y => y.Data.saveContract).FirstOrDefault() ?? x.Manifest.version,
                        rules = x.Manifest.rules ?? new RuleDefinition[0] }).ToArray() });
            // Do not silently mix saves when additional code or replacement data changes.
            if(resources.Length>0 || loaded.Any(x=>x.Data.abiVersion==4))
                identityJson=Json.Serialize(new { contract="kknd-platform-1",basis=identityJson,
                    resources=resources.Select(x=>new { x.Target,x.ModId,x.Sha256 }).ToArray() });
            identityJson=Json.Serialize(new {contract="kknd-original-features-1",basis=identityJson});
            // Distinguish configurations with fog save blocks from older configurations while preserving existing saves.
            if(BuiltinFog.Available)identityJson=Json.Serialize(new {contract="kknd-builtin-fog-1",basis=identityJson,fog=BuiltinFog.Identity});
            if(BuiltinAttackMove.Available)identityJson=Json.Serialize(new {contract="kknd-builtin-attack-move-1",basis=identityJson,attackMove=BuiltinAttackMove.Identity});
            if(extensions!=null)identityJson=Json.Serialize(new {contract=ExtensionPlatform.Feature,basis=identityJson,runtime=ExtensionPlatform.Identity});
            string key = Hash(Encoding.UTF8.GetBytes(identityJson));
            // Include the new policy in save identities only for configurations with hook replacement.
            if(hookOverrides.Length>0)
            {
                identityJson=Json.Serialize(new {contract=NativeExtensions.HookFeature,basis=identityJson,hooks=native.hooks});
                key=Hash(Encoding.UTF8.GetBytes(identityJson));
            }
            if(content.Active)
            {
                identityJson=Json.Serialize(new {contract="kknd-content-inherited-1",basis=identityJson,registry=content,runtime=Hash(Convert.FromBase64String(sourceBundle.code))}).Replace(",\"building\":null","");
                key=Hash(Encoding.UTF8.GetBytes(identityJson));
            }
            // Attach decorative markers after computing the existing save identity, preserving prior hook-replacement records.
            var markerHooks=MarkerPlatform.Attach(native,ref code,profile,gameImage);
            if(markerHooks.Length>0)
            {
                native.hooks=native.hooks.Where(x=>x.owner!="KKND.Shared").ToArray();
                sharedHooks=KKND.Mods.SharedHooks.Attach(native,ref code,loaded.SelectMany(x=>x.SharedHooks ?? new SharedHookRequest[0]).Concat(optionHooks).Concat(markerHooks));
            }
            // Recheck late default display hooks so they cannot overwrite already selected mod replacements.
            NativeHookOverride[] finalOverrides;
            native.hooks=NativeExtensions.ResolveHooks(native.hooks,mods.Select(x=>x.Manifest.id).ToArray(),resources,out finalOverrides,sharedHooks);
            hookOverrides=hookOverrides.Concat(finalOverrides).ToArray();
            sharedHooks=sharedHooks.Where(x=>native.hooks.Any(h=>h.owner=="KKND.Shared" && h.address==x.Address)).ToArray();
            var network=NetworkPlatform.Attach(native,ref code,loaded,mods,gameImage,root,multiplayer,resources);
            if(network!=null)
            {
                identityJson=Json.Serialize(new {contract=NetworkPlatform.Feature,basis=identityJson,network});
                key=Hash(Encoding.UTF8.GetBytes(identityJson));
            }
            if(code.Length>ExtensionPlatform.RuntimeLimit(native))throw new InvalidDataException("Combined runtime size limit.");
            // Use compatible older folders together with their internal keys, keeping save listings and bodies together.
            var saveProfile=SaveProfiles.Resolve(root,identityJson,bundleHash,Hash(Convert.FromBase64String(sourceBundle.code)));
            identityJson=saveProfile.Identity;key=saveProfile.Key;
            Put(code, native.symbols["mc_profile_key"], Unhex(key));
            string relative = "Mods\\_loader\\saves\\" + key.Substring(0, 32);
            PutString(code, native.symbols["mc_save_list_path"], "%s\\" + relative + "\\save.lst");
            PutString(code, native.symbols["mc_save_slot_path"], "%s\\" + relative + "\\game%d.sav");
            var plan = new RuntimePlan { GameRoot = root, SourceHash = profile.sha256, ProfileKey = key, OriginalFeaturesEnabled=true,
                MapHudTop = mods.Where(x=>x.Manifest.mapHudTop!=null).Select(x=>(int?)((int)x.Manifest.mapHudTop)).LastOrDefault(),
                SaveDirectory = Path.Combine(root, relative), Code = code, Bundle = native, Extensions=extensions,Network=network,
                Modules = mods.Select(x => x.Manifest.id).ToArray(), UseSteam = profile.steam, KnownGameHash = profile.knownHash,Resources=resources,Content=content,HookOverrides=hookOverrides,SharedHooks=sharedHooks,
                ReusedSaveDirectory=saveProfile.Reused,OtherSaveDirectories=saveProfile.OtherFolders };
            if (persist)
            {
                EnsureManagedDirectory(root, "cache");
                EnsureManagedDirectory(root, "saves");
                EnsureManagedDirectory(root, "saves", key.Substring(0, 32));
                string description = Path.Combine(plan.SaveDirectory, "profile.json");
                ModCatalog.RejectLink(description);
                if (File.Exists(description) && File.ReadAllText(description, Encoding.UTF8) != identityJson)
                    throw new InvalidDataException("같은 저장 폴더에 다른 모드 조합 정보가 있습니다.");
                AtomicWrite(description, Encoding.UTF8.GetBytes(identityJson));
                AtomicWrite(Path.Combine(ModCatalog.DataPath(root), "cache", "runtime.bin"), code);
                LauncherDiagnostics.Prepared(plan,mods);
            }
            return plan;
        }
        internal static void Put(byte[] output, int offset, byte[] bytes)
        {
            if (offset < 0 || offset > output.Length - bytes.Length) throw new InvalidDataException("Runtime range mismatch.");
            Buffer.BlockCopy(bytes, 0, output, offset, bytes.Length);
        }
        static void PutString(byte[] output, int offset, string value)
        {
            byte[] bytes = Encoding.ASCII.GetBytes(value + "\0");
            if (bytes.Length > 192) throw new InvalidDataException("Save path is too long.");
            Put(output, offset, bytes);
        }
        internal static void EnsureManagedDirectory(string root, params string[] parts)
        {
            string path = ModCatalog.ModsPath(root); ModCatalog.RejectLink(path);
            path = ModCatalog.DataPath(root); ModCatalog.RejectLink(path); Directory.CreateDirectory(path);
            foreach (string part in parts)
            { path = Path.Combine(path, part); ModCatalog.RejectLink(path); Directory.CreateDirectory(path); }
        }
        internal static void AtomicWrite(string path, byte[] bytes)
        {
            ModCatalog.RejectLink(path);
            if (File.Exists(path) && new FileInfo(path).Length == bytes.Length && Hash(File.ReadAllBytes(path)) == Hash(bytes)) return;
            string staging = Path.Combine(Path.GetDirectoryName(path), Guid.NewGuid().ToString("N") + ".tmp");
            try
            {
                using (var stream = new FileStream(staging, FileMode.CreateNew, FileAccess.Write))
                { stream.Write(bytes, 0, bytes.Length); stream.Flush(true); }
                if (File.Exists(path))
                {
                    // Apply only complete temporary files, including on storage without replacement-file removal support.
                    try { File.Replace(staging, path, null); }
                    catch (IOException)
                    {
                        if(!MoveFileEx(staging,path,1|8)) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
                    }
                }
                else File.Move(staging, path);
            }
            finally { if (File.Exists(staging)) File.Delete(staging); }
        }
        public static byte[] Relocate(RuntimePlan plan, uint address)
        {
            var result = (byte[])plan.Code.Clone();
            long delta = (long)address - plan.Bundle.codeBase;
            foreach (var relocation in plan.Bundle.relocations)
            {
                uint value = BitConverter.ToUInt32(result, relocation.offset);
                Put(result, relocation.offset, BitConverter.GetBytes(unchecked((uint)(value + delta * relocation.sign))));
            }
            // Write display coordinates only into relocated copies so position edits cannot change the save configuration fingerprint.
            if(plan.MapHudTop.HasValue)
            {
                int at;
                if(!plan.Bundle.symbols.TryGetValue("KKND.Options::hud_top",out at))
                    throw new InvalidDataException("Map HUD layout runtime is unavailable.");
                Put(result,at,BitConverter.GetBytes(plan.MapHudTop.Value));
            }
            return result;
        }
        public static byte[] HookBytes(NativeHook hook, uint address)
        {
            var expected = Unhex(hook.expected);
            if (hook.kind == "bytes") return Unhex(hook.replacement);
            uint destination = address + (uint)hook.target;
            if (hook.kind == "pointer") return BitConverter.GetBytes(destination);
            if (!(hook.kind == "call" || hook.kind == "jump") || expected.Length < 5) throw new InvalidDataException("Invalid hook.");
            var bytes = Enumerable.Repeat((byte)0x90, expected.Length).ToArray();
            bytes[0] = hook.kind == "call" ? (byte)0xe8 : (byte)0xe9;
            Put(bytes, 1, BitConverter.GetBytes(unchecked((int)(destination - hook.address - 5))));
            return bytes;
        }
    }
}
