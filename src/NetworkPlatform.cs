using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    public sealed class ModuleNetwork
    {
        public string ready {get;set;}
        public string tick {get;set;}
        public string command {get;set;}
        public string checksum {get;set;}
        public string validate {get;set;}
        public string decide {get;set;}
    }
    internal sealed class NetworkCall {public int offset {get;set;} public string target {get;set;} public string expected {get;set;}}
    internal class NetworkLayout
    {
        public NetworkCall[] calls {get;set;}
        public NetworkCall spawnBranch {get;set;}
        public NetworkCall[] chancePatches {get;set;}
        public NetworkCall refundCandidates {get;set;}
        public NetworkCall[] tierEntries {get;set;}
    }
    internal sealed class NetworkResource : NetworkLayout
    {
        public NativeModule module {get;set;}
        public GamePattern commandHook {get;set;}
        public NetworkLayout contentLayout {get;set;}
        public NetworkLayout buildingLayout {get;set;}
    }
    internal static class NetworkPlatform
    {
        internal const string Feature="network.lockstep.v1";
        internal const string LobbyFeature="network.lobby-options.v1";
        internal static readonly string[] LobbyImports={"mcn_lobby_context","mcn_lobby_get","mcn_lobby_set"};
        internal static readonly string[] Imports={"mcn_api_version","mcn_status","mcn_error","mcn_tick","mcn_players","mcn_coordinator","mcn_submit","mcn_broadcast","mcn_random","mcn_host_random","mcn_stop","mcn_lobby_context","mcn_lobby_get","mcn_lobby_set"};
        internal static bool Enabled(NativeModule data){return (data.capabilities ?? new string[0]).Contains(Feature);}
        // Only explicit network providers scoped to the lobby bypass shared options' multiplayer restrictions.
        internal static bool LobbyOptionsSupported(NativeModule data)
        {
            return Enabled(data) && (data.capabilities ?? new string[0]).Contains(LobbyFeature) &&
                (data.options ?? new ModuleOption[0]).All(x=>x!=null && (x.scope=="main" || x.scope=="setup" || x.scope=="lobby"));
        }
        internal static string[] Callbacks(ModuleNetwork n){return n==null?new string[0]:new[]{n.ready,n.tick,n.command,n.checksum,n.validate,n.decide};}
        internal static void ValidateShape(object parsed)
        {
            var root=parsed as Dictionary<string,object>;object value;
            if(root==null || !root.TryGetValue("network",out value) || value==null)return;
            var row=value as Dictionary<string,object>;var names=new[]{"ready","tick","command","checksum","validate","decide"};
            if(row==null || row.Count!=6 || row.Any(x=>!names.Contains(x.Key) || !(x.Value is string)))throw new InvalidDataException("Invalid network callback contract.");
        }
        internal static void Validate(NativeModule data,Manifest manifest)
        {
            bool requested=(manifest.requiredFeatures ?? new string[0]).Contains(Feature);
            if(!Enabled(data) && !requested && data.network==null && !data.links.Any(x=>(x.importName ?? "").StartsWith("mcn_",StringComparison.Ordinal)))return;
            Version minimum;
            if(data.abiVersion!=4 || !Enabled(data) || !requested || data.network==null ||
                !Version.TryParse(manifest.minimumLauncher,out minimum) || minimum<new Version(0,8,1))
                throw new InvalidDataException("network.lockstep.v1 requires ABI 4 and minimumLauncher 0.8.1.");
            if(data.symbols.Keys.Any(x=>x.StartsWith("mcn_",StringComparison.Ordinal)) ||
                Callbacks(data.network).Any(x=>x==null || !data.symbols.ContainsKey(x)) ||
                data.links.Any(x=>(x.importName ?? "").StartsWith("mcn_",StringComparison.Ordinal) && !Imports.Contains(x.importName)))
                throw new InvalidDataException("Invalid network API or callback symbol.");
            bool lobby=(data.capabilities ?? new string[0]).Contains(LobbyFeature);
            bool declared=(manifest.requiredFeatures ?? new string[0]).Contains(LobbyFeature);
            if((lobby || declared || data.links.Any(x=>LobbyImports.Contains(x.importName))) &&
                (!lobby || !declared || minimum<new Version(0,8,4) || !LobbyOptionsSupported(data)))
                throw new InvalidDataException("Lobby options require network.lobby-options.v1 and minimumLauncher 0.8.4.");
            if((data.options ?? new ModuleOption[0]).Count(x=>x.kind=="choice" && (x.scope=="setup" || x.scope=="lobby"))>1)
                throw new InvalidDataException("Each module can declare one lobby choice option.");
        }

        // Allow stats and production tiers only as world-wide rules so local owner interpretation cannot diverge.
        internal static bool RulesSupported(Manifest manifest)
        {
            return (manifest.rules ?? new RuleDefinition[0]).All(x=>x.owner=="world");
        }
        internal static string Unsupported(ModEntry entry,NativeModule module=null)
        {
            if(entry.Error!=null || entry.Manifest==null)return entry.Error ?? "Invalid mod.";
            var m=entry.Manifest;
            if(m.multiplayer=="unsupported")return "The author has disabled multiplayer.";
            if(m.runtime=="native-v1" && module==null)module=NativeModules.ReadData(NativeModules.ReadFile(entry.Folder,m),m);
            // Use the same restriction decision for list display and launch eligibility.
            switch(MultiplayerCompatibility.Restriction(entry,module))
            {
                case "statistics":
                    if((m.rules ?? new RuleDefinition[0]).Any(x=>x.owner!="world"))return "멀티플레이의 유닛 편집값은 적용 대상을 전체 (동맹·중립 포함)로 설정해야 합니다.";
                    return "The native stat callback requires network.lockstep.v1.";
                case "content":return "Added unit and faction registration is not synchronized yet.";
                case "adapter":return "The native mod needs the network.lockstep.v1 adapter.";
                case "simulation":return "Move simulation callbacks to the network contract.";
                case "ai":case "options":case "combat":case "map-assets":return "This mod still uses an offline-only AI, combat, options or map callback.";
                case "unreadable":return "The native module could not be verified.";
                case "presentation":return "The client presentation contract contains shared state or unsupported callbacks.";
            }
            return null;
        }
        static NetworkResource resource;static string identity;
        static NetworkResource Resource()
        {
            if(resource!=null)return resource;
            using(var input=Assembly.GetExecutingAssembly().GetManifestResourceStream("KKND.Network"))
            {
                if(input==null)throw new InvalidDataException("Network runtime is unavailable.");
                using(var zip=new GZipStream(input,CompressionMode.Decompress))using(var output=new MemoryStream())
                {
                    zip.CopyTo(output);byte[] raw=output.ToArray();identity=NativeRuntime.Hash(raw);
                    resource=new JavaScriptSerializer {MaxJsonLength=4194304}.Deserialize<NetworkResource>(Encoding.UTF8.GetString(raw));return resource;
                }
            }
        }
        static string FileHash(string path){ModCatalog.RejectLink(path);using(var sha=SHA256.Create())using(var input=File.OpenRead(path))return BitConverter.ToString(sha.ComputeHash(input)).Replace("-","").ToLowerInvariant();}
        static object[] RuntimeHashes()
        {
            var assembly=Assembly.GetExecutingAssembly();
            return assembly.GetManifestResourceNames().Where(x=>new[]{"KKND.Core","KKND.Content","KKND.Buildings","KKND.Shared","KKND.Overlay","KKND.Extensions","KKND.Network","KKND.Markers","KKND.Fog","KKND.AttackMove"}.Contains(x)).OrderBy(x=>x,StringComparer.Ordinal).Select(x=>{
                using(var input=assembly.GetManifestResourceStream(x))using(var output=new MemoryStream()){input.CopyTo(output);return (object)new {name=x,sha256=NativeRuntime.Hash(output.ToArray())};}
            }).ToArray();
        }
        // Compare actual map file contents and relative paths, excluding install paths and display language.
        internal static object[] Maps(string root)
        {
            var rows=new SortedDictionary<string,string>(StringComparer.Ordinal);var pending=new Stack<string>();
            string levels=Path.Combine(root,"levels");if(Directory.Exists(levels))pending.Push(levels);
            while(pending.Count>0)
            {
                string folder=pending.Pop();ModCatalog.RejectLink(folder);
                foreach(string directory in Directory.GetDirectories(folder))pending.Push(directory);
                foreach(string file in Directory.GetFiles(folder))
                {
                    // Exclude briefing audio, video and fonts from map-rule identity checks.
                    if(new[]{".wav",".vbc",".ogg",".mp3",".ttf",".otf"}.Contains(Path.GetExtension(file).ToLowerInvariant()))continue;
                    if(rows.Count>=8192)throw new InvalidDataException("Too many level files to verify.");
                    string relative=file.Substring(root.Length).TrimStart('\\','/').Replace('\\','/').ToLowerInvariant();
                    rows.Add(relative,FileHash(file));
                }
            }
            return rows.Select(x=>(object)new {path=x.Key,sha256=x.Value}).ToArray();
        }
        internal static object Attach(NativeBundle bundle,ref byte[] code,LoadedModule[] all,ModEntry[] mods,byte[] gameImage,string root,bool multiplayer,ResolvedResource[] files)
        {
            var modules=all.Where(x=>Enabled(x.Data)).ToArray();if(!multiplayer && modules.Length==0)return null;
            if(multiplayer)foreach(var entry in mods){string reason=Unsupported(entry,all.Where(x=>x.Data.id==entry.Manifest.id).Select(x=>x.Data).FirstOrDefault());if(reason!=null)throw new InvalidDataException(entry.Name+": "+reason);}
            var r=Resource();var data=r.module;var bytes=new List<byte>(code);var rel=new List<NativeRelocation>(bundle.relocations);
            // Do not overwrite the additional-unit core's wrapper and command locations with base-core locations.
            NetworkLayout layout=bundle.symbols.ContainsKey("cb_definitions") ? r.buildingLayout : bundle.symbols.ContainsKey("cn_stats") ? r.contentLayout : r;
            if(layout==null)throw new InvalidDataException("Content network adapter layout is missing.");
            Func<int,int> allocate=count=>{while(bytes.Count%16!=0)bytes.Add(0);int at=bytes.Count;bytes.AddRange(new byte[count]);return at;};
            Action<int,int> put=(at,value)=>{var raw=BitConverter.GetBytes(value);for(int i=0;i<4;i++)bytes[at+i]=raw[i];};
            Action<int,int> pointer=(at,target)=>{put(at,unchecked((int)(bundle.codeBase+(uint)target)));rel.Add(new NativeRelocation {offset=at,sign=1});};
            Action<int,int> jump=(at,target)=>{bytes[at]=0xe9;put(at+1,target-at-5);};
            byte[] service=Convert.FromBase64String(data.code);int start=allocate(service.Length);for(int i=0;i<service.Length;i++)bytes[start+i]=service[i];
            foreach(var symbol in data.symbols)bundle.symbols.Add("KKND.Network::"+symbol.Key,start+symbol.Value);
            foreach(string name in Imports)bundle.symbols.Add(name,start+data.symbols[name]);
            Func<string,int> loc=name=>start+data.symbols[name];
            if(multiplayer && bundle.symbols.ContainsKey("cb_network_enabled")) {
                put(bundle.symbols["cb_network_enabled"],1);
                pointer(bundle.symbols["cb_network_status"],loc("mcn_status"));
                foreach(string name in new[]{"reset","capture","tick","checksum"})
                    pointer(loc("nx_building_"+name),bundle.symbols["cb_network_"+name]);
            }
            var image=new GameCompatibility.PeImage(gameImage);var bindings=data.bindings.ToDictionary(x=>x.Key,x=>image.ResolveBinding(x.Value));
            var originals=new Dictionary<string,int>();
            // Preserve offline code and save paths with a trampoline retaining the six-byte entry sequence.
            foreach(var pair in new[]{new[]{"mc_reset_game","nx_reset_hook","nx_reset_original"},new[]{"mc_tick","nx_tick_hook","nx_tick_original"},new[]{"mc_draw_event","nx_draw_hook","nx_draw_original"}})
            {
                int at=bundle.symbols[pair[0]],trampoline=allocate(11);
                if(bytes[at]!=0x60 || bytes[at+1]!=0xe8)throw new InvalidDataException("Unexpected network adapter prologue.");
                for(int i=0;i<6;i++)bytes[trampoline+i]=bytes[at+i];
                int target=at+6+BitConverter.ToInt32(bytes.ToArray(),at+2);put(trampoline+2,target-trampoline-6);jump(trampoline+6,at+6);
                originals.Add(pair[2],trampoline);jump(at,loc(pair[1]));bytes[at+5]=0x90;
            }
            // Reject local modal APIs in multiplayer; use their original implementation for ordinary execution.
            int modal=bundle.symbols["mc_acquire_modal"],modalCopy=allocate(15);
            if(!bytes.Skip(modal).Take(4).SequenceEqual(new byte[]{0x8b,0x44,0x24,4}))throw new InvalidDataException("Unexpected modal adapter.");
            // Preserve the first four-byte instruction and the following six-byte comparison.
            for(int i=0;i<10;i++)bytes[modalCopy+i]=bytes[modal+i];
            foreach(var relocation in bundle.relocations.Where(x=>x.offset>=modal && x.offset<modal+10))rel.Add(new NativeRelocation {offset=modalCopy+relocation.offset-modal,sign=relocation.sign});
            jump(modalCopy+10,modal+10);originals.Add("nx_modal_original",modalCopy);jump(modal,loc("nx_modal_hook"));
            rel.RemoveAll(x=>x.offset>=modal && x.offset<modal+5);
            // Keep original shared-tier entry instructions and internal address relocations in a separate path.
            foreach(var entry in layout.tierEntries)
            {
                byte[] prefix=NativeRuntime.Unhex(entry.expected);int at=entry.offset,copy=allocate(prefix.Length+5);
                if(prefix.Length<5 || !bytes.Skip(at).Take(prefix.Length).SequenceEqual(prefix))throw new InvalidDataException("Unexpected tier adapter prologue.");
                for(int i=0;i<prefix.Length;i++)bytes[copy+i]=bytes[at+i];
                foreach(var item in rel.Where(x=>x.offset>=at && x.offset<at+prefix.Length).ToArray())rel.Add(new NativeRelocation {offset=copy+item.offset-at,sign=item.sign});
                jump(copy+prefix.Length,at+prefix.Length);originals.Add(entry.target.Replace("_hook","_original"),copy);
                if(multiplayer){jump(at,loc(entry.target));for(int i=5;i<prefix.Length;i++)bytes[at+i]=0x90;rel.RemoveAll(x=>x.offset>=at && x.offset<at+prefix.Length);}
            }
            var tierHooks=new List<NativeHook>();
            // Verify original payment acceptance and deduction instructions and branch targets, hooking only production products.
            for(int i=0;i<2;i++)
            {
                uint at=bindings[i==0?"host_payment_add":"host_payment_step"];int length=i==0?7:9;
                byte[] prefix=image.Read(at,length);
                bool valid=i==0 ? prefix[0]==0x56 && prefix[1]==0x8b && prefix[2]==0x35 && BitConverter.ToUInt32(prefix,3)==bindings["host_payment_free"] :
                    prefix[0]==0x83 && prefix[1]==0x38 && prefix[2]==0 && prefix[3]==0x0f && prefix[4]==0x84 &&
                    at+9+BitConverter.ToInt32(prefix,5)==bindings["host_payment_skip"] && at+9==bindings["host_payment_accept"];
                if(!valid)throw new InvalidDataException("Unexpected production payment adapter.");
                if(i==0)
                {
                    int copy=allocate(length+5);for(int n=0;n<length;n++)bytes[copy+n]=prefix[n];
                    bytes[copy+length]=0xe9;put(copy+length+1,unchecked((int)(at+(uint)length-(bundle.codeBase+(uint)copy+(uint)length+5))));
                    rel.Add(new NativeRelocation {offset=copy+length+1,sign=-1});originals.Add("nx_payment_add_original",copy);
                }
                if(multiplayer)
                {
                    if(bundle.hooks.Concat(tierHooks).Any(x=>x.address<at+(uint)length && at<x.address+(uint)NativeRuntime.Unhex(x.expected).Length))throw new InvalidDataException("A mod overlaps a multiplayer production entry.");
                    tierHooks.Add(new NativeHook {address=at,expected=BitConverter.ToString(prefix).Replace("-","").ToLowerInvariant(),kind="jump",target=loc(i==0?"nx_payment_add_hook":"nx_payment_step_hook"),owner="KKND.Network"});
                }
            }
            foreach(var item in data.links)
            {
                int at=start+item.offset;bool host=(item.importName ?? "").StartsWith("host_",StringComparison.Ordinal);
                long target=item.importName==null ? bundle.codeBase+(long)start+item.target : host ? bindings[item.importName] : bundle.codeBase+(long)(originals.ContainsKey(item.importName)?originals[item.importName]:bundle.symbols[item.importName]);
                put(at,unchecked((int)(target+item.addend-(item.kind==1?0:bundle.codeBase+(long)at))));
                if(item.kind==1&&!host || item.kind!=1&&host)rel.Add(new NativeRelocation {offset=at,sign=item.kind==1?1:-1});
            }
            foreach(var m in modules)
            {
                foreach(var item in m.Data.links.Where(x=>Imports.Contains(x.importName)))
                {
                    int at=m.Offset+item.offset,target=bundle.symbols[item.importName];put(at,unchecked((int)(bundle.codeBase+(long)target+item.addend-(item.kind==1?0:bundle.codeBase+(long)at))));
                    if(item.kind==1)rel.Add(new NativeRelocation {offset=at,sign=1});
                }
                var callbacks=Callbacks(m.Data.network);for(int i=0;i<callbacks.Length;i++)pointer(loc("nx_callbacks")+m.Index*24+i*4,m.Offset+m.Data.symbols[callbacks[i]]);
            }
            uint registered=0;foreach(var m in modules)registered|=1u<<m.Index;put(loc("nx_modules"),unchecked((int)registered));put(loc("nx_enabled"),multiplayer?1:0);
            uint lobbyModules=0;foreach(var m in modules.Where(x=>(x.Data.capabilities ?? new string[0]).Contains(LobbyFeature)))lobbyModules|=1u<<m.Index;
            put(loc("nx_lobby_modules"),unchecked((int)lobbyModules));
            // Use remaining original room-description bits for multi-choice values without reducing existing toggle capacity.
            uint extended=0;
            foreach(var m in modules.Where(x=>(lobbyModules&(1u<<x.Index))!=0))
            {
                var choices=(m.Data.options ?? new ModuleOption[0]).Where(x=>x.kind=="choice" && (x.scope=="setup" || x.scope=="lobby")).ToArray();
                if(choices.Length>1)throw new InvalidDataException("Each module can declare one lobby choice option.");
                int maximum=choices.Length==0?1:choices[0].maximum;
                put(loc("nx_lobby_maximum")+m.Index*4,maximum);if(maximum>1)extended|=1u<<m.Index;
            }
            if(Enumerable.Range(0,32).Count(x=>(extended&(1u<<x))!=0)>16)throw new InvalidDataException("At most 16 modules can declare multi-value lobby options.");
            put(loc("nx_lobby_extended"),unchecked((int)extended));
            int context;
            if(multiplayer && lobbyModules!=0 && bundle.symbols.TryGetValue("KKND.Options::opt_context",out context))pointer(context,loc("mcn_lobby_context"));
            string digest=null;
            if(multiplayer)
            {
                // Connect only verified economic hooks to shared randomness, also removing relocations for deleted absolute addresses.
                foreach(var patch in layout.chancePatches)
                {
                    byte[] patchBytes=NativeRuntime.Unhex(patch.expected);
                    if(patchBytes.Length<5 || !bytes.Skip(patch.offset).Take(patchBytes.Length).SequenceEqual(patchBytes))throw new InvalidDataException("Unexpected economy random adapter.");
                    for(int i=0;i<patchBytes.Length;i++)bytes[patch.offset+i]=0x90;
                    bytes[patch.offset]=0xe8;put(patch.offset+1,loc(patch.target)-patch.offset-5);
                    rel.RemoveAll(x=>x.offset>=patch.offset && x.offset<patch.offset+patchBytes.Length);
                }
                var candidates=layout.refundCandidates;
                if(!bytes.Skip(candidates.offset).Take(5).SequenceEqual(NativeRuntime.Unhex(candidates.expected)))throw new InvalidDataException("Unexpected refund eligibility adapter.");
                put(candidates.offset+1,loc(candidates.target)-candidates.offset-5);
                foreach(var call in layout.calls)
                {
                    int at=call.offset;if(at==bundle.symbols["mc_draw_event"]+1)at=originals["nx_draw_original"]+1;
                    if(bytes[at]!=0xe8 || at+5+BitConverter.ToInt32(bytes.ToArray(),at+1)!=bundle.symbols["mc_is_active"])throw new InvalidDataException("Unexpected stat adapter call.");
                    put(at+1,loc(call.target)-at-5);
                }
                var spawn=layout.spawnBranch;byte[] expected=NativeRuntime.Unhex(spawn.expected);
                if(!bytes.Skip(spawn.offset).Take(expected.Length).SequenceEqual(expected))throw new InvalidDataException("Unexpected spawn adapter.");
                for(int i=0;i<expected.Length;i++)bytes[spawn.offset+i]=0x90;
                uint hook=image.ResolveBinding(r.commandHook);var hooks=bundle.hooks.Concat(tierHooks).ToList();
                if(hooks.Any(x=>x.address<hook+6 && hook<x.address+(uint)NativeRuntime.Unhex(x.expected).Length))throw new InvalidDataException("A mod overlaps the multiplayer command entry.");
                var original=image.Read(hook,6);
                if(original[0]!=0x8b || original[1]!=0x0d || BitConverter.ToUInt32(original,2)!=bindings["host_singleplayer"])throw new InvalidDataException("Unexpected player command entry.");
                hooks.Add(new NativeHook {address=hook,expected=BitConverter.ToString(original).Replace("-","").ToLowerInvariant(),kind="jump",target=loc("nx_command_hook"),owner="KKND.Network"});bundle.hooks=hooks.ToArray();
                var json=new JavaScriptSerializer {MaxJsonLength=16777216};
                var local=new HashSet<string>(mods.Where(x=>ClientPresentation.Local(x.Manifest,all.Where(y=>y.Data.id==x.Manifest.id).Select(y=>y.Data).FirstOrDefault())).Select(x=>x.Manifest.id));
                // Keep room fingerprints independent of translation and audio presence while still comparing actual shared module slots, rules and maps.
                digest=NativeRuntime.Hash(Encoding.UTF8.GetBytes(json.Serialize(new {protocol=Feature,presentation=ClientPresentation.Feature,runtime=identity,runtimes=RuntimeHashes(),
                    game=NativeRuntime.Hash(gameImage),mods=mods.Where(x=>!local.Contains(x.Manifest.id)).Select(x=>new {x.Manifest.id,x.Manifest.version,x.Manifest.moduleSha256,x.Manifest.rules,x.Manifest.units,x.Manifest.factions,x.Manifest.factionAssignments}).ToArray(),
                    slots=modules.Select(x=>new{x.Data.id,x.Index}).ToArray(),
                    resources=files.Where(x=>!local.Contains(x.ModId)).Select(x=>new{x.Target,x.ModId,x.Sha256}).ToArray(),maps=Maps(root)})));
                byte[] sha=NativeRuntime.Unhex(digest);for(int i=0;i<32;i++)bytes[loc("nx_digest")+i]=sha[i];
            }
            code=bytes.ToArray();bundle.relocations=rel.ToArray();return new {contract=Feature,enabled=multiplayer,digest,modules=modules.Select(x=>x.Data.id).ToArray(),authority="room-host",experimental=true};
        }
    }
}
