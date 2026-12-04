using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;

namespace KKND.Mods
{
    public sealed class ModuleHook
    {
        public string binding { get; set; }
        public int offset { get; set; }
        public string expected { get; set; }
        public string kind { get; set; }
        public string target { get; set; }
        public string replacement { get; set; }
    }
    internal static class NativeExtensions
    {
        internal const string HookFeature="hooks.last-wins.v1";
        sealed class HookSpan
        {
            internal NativeHook Hook;
            internal int Index;
            internal int Priority;
            internal int Length;
        }
        // Choose complete hooks starting from later mods so fragments of earlier overlapping branches cannot remain.
        public static NativeHook[] ResolveHooks(NativeHook[] hooks,string[] modOrder,ResolvedResource[] resources,out NativeHookOverride[] overrides,SharedHookPlan[] shared=null)
        {
            int resourcePriority=(resources ?? new ResolvedResource[0]).Select(x=>Array.IndexOf(modOrder,x.ModId)+1).DefaultIfEmpty(0).Max();
            // Built-in shared providers have lowest priority; external subscribers follow their mod-list order.
            var sharedPriority=(shared ?? new SharedHookPlan[0]).ToDictionary(x=>x.Address,x=>x.Members.Select(id=>Array.IndexOf(modOrder,id)+1).DefaultIfEmpty(0).Max());
            var ordered=hooks.Select((hook,index)=>new HookSpan {Hook=hook,Index=index,
                Priority=hook.owner=="KKND.Resources" ? resourcePriority : hook.owner=="KKND.Shared" && sharedPriority.ContainsKey(hook.address) ? sharedPriority[hook.address] : Array.IndexOf(modOrder,hook.owner)+1,
                Length=NativeRuntime.Unhex(hook.expected).Length})
                .OrderBy(x=>x.Priority).ThenBy(x=>x.Hook.owner=="KKND.Resources" ? 0 : 1).ThenBy(x=>x.Index).ToArray();
            var chosen=new List<HookSpan>();var replaced=new List<NativeHookOverride>();
            for(int i=ordered.Length-1;i>=0;i--)
            {
                var candidate=ordered[i];
                var winner=chosen.FirstOrDefault(x=>(ulong)candidate.Hook.address+(uint)candidate.Length>x.Hook.address &&
                    (ulong)x.Hook.address+(uint)x.Length>candidate.Hook.address);
                if(winner==null)chosen.Add(candidate);
                else replaced.Add(new NativeHookOverride {Previous=candidate.Hook,Winner=winner.Hook});
            }
            overrides=replaced.AsEnumerable().Reverse().ToArray();
            var result=chosen.AsEnumerable().Reverse().Select(x=>x.Hook).ToArray();
            ValidateHooks(result);return result;
        }
        // Modules may declare new hook points without rebuilding the launcher, but all addresses must be validated first.
        public static void Resolve(LoadedModule module, Manifest manifest, GameProfile game, byte[] raw)
        {
            var data=module.Data;
            if(data.abiVersion!=4)
            {
                if(data.bindings!=null || data.hooks!=null || data.exports!=null || data.sharedHooks!=null || data.options!=null)
                    throw new InvalidDataException(manifest.id+": bindings, hooks and exports require ABI 4.");
                return;
            }
            Version minimum;
            if(!Version.TryParse(manifest.minimumLauncher,out minimum) || minimum<new Version(0,6,0))
                throw new InvalidDataException(manifest.id+": ABI 4 requires minimumLauncher 0.6.0.");
            if(game==null || raw==null || data.gameFamilies==null || data.gameFamilies.Length==0 || data.gameFamilies.Length>2 ||
                data.gameFamilies.Any(x=>x!="steam" && x!="retail") || !data.gameFamilies.Contains(game.steam ? "steam" : "retail"))
                throw new InvalidDataException(manifest.id+": native extension does not support this game edition.");
            if(data.profiles!=null && !data.profiles.Contains(game.sha256))throw new InvalidDataException(manifest.id+": game hash is not in the module's supported profiles.");
            var bindings=data.bindings ?? new Dictionary<string,GamePattern>();
            var hooks=data.hooks ?? new ModuleHook[0];
            if(bindings.Count>128 || hooks.Length>128 || (data.exports!=null && data.exports.Count>128))
                throw new InvalidDataException(manifest.id+": too many extension entries.");
            var image=new GameCompatibility.PeImage(raw);
            module.Bindings=new Dictionary<string,uint>();
            foreach(var pair in bindings)
            {
                if(!Regex.IsMatch(pair.Key,"^host_[a-zA-Z0-9_]{1,80}$"))throw new InvalidDataException("Invalid binding name: "+pair.Key);
                try { module.Bindings.Add(pair.Key,image.ResolveBinding(pair.Value)); }
                catch(Exception error) { throw new InvalidDataException(manifest.id+": cannot resolve "+pair.Key+". "+error.Message,error); }
            }
            foreach(var pair in data.exports ?? new Dictionary<string,string>())
                if(!Regex.IsMatch(pair.Key,"^[a-zA-Z0-9_]{1,80}$") || pair.Value==null || !data.symbols.ContainsKey(pair.Value))
                    throw new InvalidDataException(manifest.id+": invalid exported symbol.");
            foreach(var link in data.links.Where(x=>x.importName!=null))
            {
                string name=link.importName;
                if(name.StartsWith("host_",StringComparison.Ordinal))
                { if(!module.Bindings.ContainsKey(name))throw new InvalidDataException(manifest.id+": undeclared binding "+name); }
                else if(name.StartsWith("mod:",StringComparison.Ordinal))
                {
                    string[] parts=SharedName(name);
                    if(manifest.dependencies==null || !manifest.dependencies.ContainsKey(parts[1]))
                        throw new InvalidDataException(manifest.id+": shared API import requires a versioned dependency on "+parts[1]);
                }
                else if(!name.StartsWith("mc_",StringComparison.Ordinal) && !ExtensionPlatform.Imports.Contains(name) && !NetworkPlatform.Imports.Contains(name))
                    throw new InvalidDataException(manifest.id+": ABI 4 uses named host bindings instead of fixed game addresses.");
            }
            var resolved=new List<NativeHook>();
            foreach(var hook in hooks)
            {
                if(hook==null || hook.binding==null || !module.Bindings.ContainsKey(hook.binding) || hook.offset < -512 || hook.offset>512 ||
                    hook.expected==null || hook.expected.Length>512)throw new InvalidDataException(manifest.id+": invalid hook binding.");
                byte[] expected=NativeRuntime.Unhex(hook.expected);
                if(expected.Length==0 || expected.Length>64)throw new InvalidDataException(manifest.id+": invalid hook length.");
                uint address=checked((uint)((long)module.Bindings[hook.binding]+hook.offset));
                if(!image.Read(address,expected.Length).SequenceEqual(expected))throw new InvalidDataException(manifest.id+": hook original bytes do not match at "+address.ToString("x8"));
                if(hook.kind=="bytes")
                {
                    if(hook.target!=null || hook.replacement==null || NativeRuntime.Unhex(hook.replacement).Length!=expected.Length)
                        throw new InvalidDataException(manifest.id+": replacement must match the original byte count.");
                }
                else if(!(hook.kind=="call" || hook.kind=="jump" || hook.kind=="pointer") || hook.target==null || !data.symbols.ContainsKey(hook.target) ||
                    hook.replacement!=null || (hook.kind=="pointer" ? expected.Length!=4 : expected.Length<5))
                    throw new InvalidDataException(manifest.id+": invalid native hook target or instruction span.");
                resolved.Add(new NativeHook { address=address,expected=hook.expected,kind=hook.kind,replacement=hook.replacement,
                    target=hook.target==null ? 0 : data.symbols[hook.target],owner=manifest.id });
            }
            module.Hooks=resolved.ToArray();
            SharedHooks.Resolve(module,manifest,image);
        }
        static string[] SharedName(string name)
        {
            if(!Regex.IsMatch(name,@"^mod:[a-z0-9][a-z0-9._-]{0,63}:[a-zA-Z0-9_]{1,80}$"))throw new InvalidDataException("Invalid shared API import: "+name);
            return name.Split(':');
        }
        public static long ExportAddress(LoadedModule[] modules,string name,uint codeBase)
        {
            string[] parts=SharedName(name);
            var provider=modules.SingleOrDefault(x=>x.Data.id==parts[1]);string symbol;
            if(provider==null || provider.Data.abiVersion!=4 || provider.Data.exports==null || !provider.Data.exports.TryGetValue(parts[2],out symbol))
                throw new InvalidDataException("Required shared API export is missing: "+name);
            return (long)codeBase+provider.Offset+provider.Data.symbols[symbol];
        }
        // The final applied list must contain no overlapping bytes after priority resolution.
        public static void ValidateHooks(NativeHook[] hooks)
        {
            var ordered=hooks.OrderBy(x=>x.address).ToArray();
            for(int i=1;i<ordered.Length;i++)
                if((ulong)ordered[i-1].address+(uint)NativeRuntime.Unhex(ordered[i-1].expected).Length>ordered[i].address)
                    throw new InvalidDataException("Resolved native hooks still overlap at "+ordered[i].address.ToString("x8"));
        }
    }
}
