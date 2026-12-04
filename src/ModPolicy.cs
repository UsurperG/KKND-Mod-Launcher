using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;

namespace KKND.Mods
{
    internal static class ModPolicy
    {
        internal static readonly string[] Features = { "rules.v1", "rules.editor.v1", "native.events.v1",
            "native.entities.v1", "native.extensions.v1", "resources.redirect.v1", "dependencies.v1", "content.inherited.v1", ContentRegistry.BuildingFeature, BuildingNetwork.Feature, AiContract.Feature, NativeExtensions.HookFeature, SharedHooks.Feature, SharedOptions.Feature, SharedOptions.ChoiceFeature, ExtensionPlatform.Feature, NetworkPlatform.Feature, NetworkPlatform.LobbyFeature, ClientPresentation.Feature, DynamicCombatStats.Feature, MapHudLayout.Feature };
        static bool Id(string value) { return value != null && Regex.IsMatch(value, "^[a-z0-9][a-z0-9._-]{0,63}$"); }

        // Require a minimum launcher version so older launchers cannot silently ignore new contracts.
        public static void Validate(Manifest manifest)
        {
            ClientPresentation.ValidateManifest(manifest);
            MapHudLayout.Validate(manifest);
            BuildingNetwork.ValidateManifest(manifest);
            bool extended = manifest.dependencies != null || manifest.conflicts != null || manifest.loadAfter != null ||
                manifest.loadBefore != null || manifest.requiredFeatures != null || manifest.gameFamilies != null || manifest.files != null;
            Version minimum;
            if((manifest.requiredFeatures ?? new string[0]).Contains(ContentRegistry.BuildingFeature) &&
                (!(manifest.requiredFeatures ?? new string[0]).Contains("content.inherited.v1") || !Version.TryParse(manifest.minimumLauncher,out minimum) || minimum<new Version(0,8,28)))
                throw new InvalidDataException("content.buildings.v1 requires content.inherited.v1 and minimumLauncher 0.8.28.");
            if ((manifest.requiredFeatures ?? new string[0]).Contains(DynamicCombatStats.Feature) &&
                (!Version.TryParse(manifest.minimumLauncher, out minimum) || minimum < new Version(0, 8, 23)))
                throw new InvalidDataException("stats.range-reload.v1 requires minimumLauncher 0.8.23.");
            if((manifest.requiredFeatures ?? new string[0]).Contains(SharedOptions.ChoiceFeature) &&
                (!(manifest.requiredFeatures ?? new string[0]).Contains(SharedOptions.Feature) || !Version.TryParse(manifest.minimumLauncher,out minimum) || minimum<new Version(0,8,12)))
                throw new InvalidDataException("Choice options require ui.options.v1 and minimumLauncher 0.8.12.");
            if((manifest.requiredFeatures ?? new string[0]).Contains(NetworkPlatform.Feature) &&
                (!Version.TryParse(manifest.minimumLauncher,out minimum) || minimum<new Version(0,8,1)))throw new InvalidDataException("network.lockstep.v1 requires minimumLauncher 0.8.1.");
            if((manifest.requiredFeatures ?? new string[0]).Contains(NetworkPlatform.LobbyFeature) &&
                (!(manifest.requiredFeatures ?? new string[0]).Contains(NetworkPlatform.Feature) || !Version.TryParse(manifest.minimumLauncher,out minimum) || minimum<new Version(0,8,4)))
                throw new InvalidDataException("network.lobby-options.v1 requires network.lockstep.v1 and minimumLauncher 0.8.4.");
            if (extended && (!Version.TryParse(manifest.minimumLauncher, out minimum) || minimum < new Version(0,6,0)))
                throw new InvalidDataException(manifest.id + ": extension metadata requires minimumLauncher 0.6.0 or later.");
            foreach (var list in new[] { manifest.conflicts, manifest.loadAfter, manifest.loadBefore })
                if (list != null && (list.Length > 64 || list.Any(x => !Id(x) || x == manifest.id) || list.Distinct().Count() != list.Length))
                    throw new InvalidDataException(manifest.id + ": invalid conflict or load order list.");
            if (manifest.dependencies != null)
            {
                if (manifest.dependencies.Count > 64) throw new InvalidDataException("Too many dependencies: " + manifest.id);
                foreach (var item in manifest.dependencies)
                {
                    if (!Id(item.Key) || item.Key == manifest.id) throw new InvalidDataException("Invalid dependency ID: " + manifest.id);
                    VersionRange.Validate(item.Value);
                }
            }
            if (manifest.requiredFeatures != null && (manifest.requiredFeatures.Length > 32 || manifest.requiredFeatures.Any(x => !Features.Contains(x))))
                throw new InvalidDataException(manifest.id + ": a required launcher feature is unavailable.");
            if((manifest.requiredFeatures ?? new string[0]).Contains(NativeExtensions.HookFeature) &&
                (!Version.TryParse(manifest.minimumLauncher,out minimum) || minimum<new Version(0,7,3)))
                throw new InvalidDataException(manifest.id+": hooks.last-wins.v1 requires minimumLauncher 0.7.3.");
            if((manifest.requiredFeatures ?? new string[0]).Any(x=>x==SharedHooks.Feature || x==SharedOptions.Feature) &&
                (!Version.TryParse(manifest.minimumLauncher,out minimum) || minimum<new Version(0,7,11)))
                throw new InvalidDataException(manifest.id+": shared hooks and options require minimumLauncher 0.7.11.");
            if(ExtensionPlatform.Enabled(manifest) && (!Version.TryParse(manifest.minimumLauncher,out minimum) || minimum<new Version(0,8,0)))
                throw new InvalidDataException(manifest.id+": platform.extensions.v1 requires minimumLauncher 0.8.0.");
            if (manifest.gameFamilies != null && (manifest.gameFamilies.Length == 0 || manifest.gameFamilies.Length > 2 ||
                manifest.gameFamilies.Any(x => x != "steam" && x != "retail") || manifest.gameFamilies.Distinct().Count() != manifest.gameFamilies.Length))
                throw new InvalidDataException(manifest.id + ": invalid gameFamilies; use steam or retail.");
            ResourceOverrides.Validate(manifest);
        }

        // Preserve user order while checking required versions and explicit ordering constraints before launch.
        public static void ValidateSelection(ModEntry[] active)
        {
            var byId = active.ToDictionary(x => x.Manifest.id);
            var positions = active.Select((x,i) => new { x.Manifest.id, index=i }).ToDictionary(x => x.id, x => x.index);
            var required=active.ToDictionary(x=>x.Manifest.id,x=>(x.Manifest.requires ?? new string[0]).Concat(
                x.Manifest.dependencies==null ? Enumerable.Empty<string>() : x.Manifest.dependencies.Keys).Where(byId.ContainsKey).Distinct().ToList());
            var ordering=active.ToDictionary(x=>x.Manifest.id,x=>(x.Manifest.loadAfter ?? new string[0]).Concat(
                x.Manifest.dependencies==null ? Enumerable.Empty<string>() : x.Manifest.dependencies.Keys).Where(byId.ContainsKey).Distinct().ToList());
            foreach(var entry in active)foreach(string before in entry.Manifest.loadBefore ?? new string[0])
                if(byId.ContainsKey(before))ordering[before].Add(entry.Manifest.id);
            CheckCycles(required);CheckCycles(ordering);
            foreach (var entry in active)
            {
                var m = entry.Manifest;
                foreach (string other in m.conflicts ?? new string[0])
                    if (byId.ContainsKey(other) || BuiltinGameplay.VersionOf(other)!=null) throw new InvalidDataException(m.id + " conflicts with " + other + ". Disable one of these mods.");
                foreach (var dependency in m.dependencies ?? new Dictionary<string,string>())
                {
                    string builtInVersion=BuiltinGameplay.VersionOf(dependency.Key);
                    if(builtInVersion!=null)
                    {
                        if(!VersionRange.Matches(builtInVersion,dependency.Value))throw new InvalidDataException(m.id+" requires "+dependency.Key+" "+dependency.Value+"; built in "+builtInVersion+".");
                        continue;
                    }
                    ModEntry provider;
                    if (!byId.TryGetValue(dependency.Key, out provider))
                        throw new InvalidDataException(m.id + " requires " + dependency.Key + " " + dependency.Value + ". Enable the required mod.");
                    if (!VersionRange.Matches(provider.Manifest.version, dependency.Value))
                        throw new InvalidDataException(m.id + " requires " + dependency.Key + " " + dependency.Value + "; installed " + provider.Manifest.version + ".");
                    After(m.id, dependency.Key, positions);
                }
                foreach (string other in m.loadAfter ?? new string[0]) if (byId.ContainsKey(other)) After(m.id, other, positions);
                foreach (string other in m.loadBefore ?? new string[0]) if (byId.ContainsKey(other)) After(other, m.id, positions);
            }
        }
        static void CheckCycles(Dictionary<string,List<string>> graph)
        {
            var done=new HashSet<string>();var path=new List<string>();
            foreach(string id in graph.Keys)Visit(id,graph,done,path);
        }
        static void Visit(string id,Dictionary<string,List<string>> graph,HashSet<string> done,List<string> path)
        {
            if(done.Contains(id))return;
            if(path.Contains(id))throw new InvalidDataException("Mod dependency/load order cycle: "+String.Join(" -> ",path.Concat(new[]{id}))+". Fix the mod requirements.");
            path.Add(id);foreach(string earlier in graph[id])Visit(earlier,graph,done,path);
            path.RemoveAt(path.Count-1);done.Add(id);
        }
        static void After(string later, string earlier, Dictionary<string,int> positions)
        {
            if (positions[later] <= positions[earlier])
                throw new InvalidDataException(later + " must load after " + earlier + ". Move it below " + earlier + " in the list.");
        }
        public static void ValidateGame(ModEntry[] mods, GameProfile profile)
        {
            string family = profile.steam ? "steam" : "retail";
            foreach (var entry in mods)
                if (entry.Manifest.gameFamilies != null && !entry.Manifest.gameFamilies.Contains(family))
                    throw new InvalidDataException(entry.Manifest.id + " does not support the " + family + " edition.");
        }
    }

    internal sealed class ModVersion : IComparable<ModVersion>
    {
        readonly int[] numbers;
        readonly string[] prerelease;
        ModVersion(int[] values, string[] pre) { numbers=values; prerelease=pre; }
        public static ModVersion Parse(string value)
        {
            if (value == null || value.Length > 60) throw new InvalidDataException("Invalid mod version.");
            var match = Regex.Match(value, @"^(\d+)(?:\.(\d+))?(?:\.(\d+))?(?:\.(\d+))?(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$");
            if (!match.Success) throw new InvalidDataException("Use a numeric version with an optional prerelease suffix: " + value);
            var values=new int[4];
            for (int i=0;i<4;i++) if (match.Groups[i+1].Success && !Int32.TryParse(match.Groups[i+1].Value,out values[i]))
                throw new InvalidDataException("Version component is too large: " + value);
            return new ModVersion(values,match.Groups[5].Success ? match.Groups[5].Value.Split('.') : new string[0]);
        }
        public int CompareTo(ModVersion other)
        {
            for (int i=0;i<4;i++) { int result=numbers[i].CompareTo(other.numbers[i]); if(result!=0)return result; }
            if(prerelease.Length==0 || other.prerelease.Length==0) return prerelease.Length==other.prerelease.Length ? 0 : prerelease.Length==0 ? 1 : -1;
            for(int i=0;i<Math.Min(prerelease.Length,other.prerelease.Length);i++)
            {
                string a=prerelease[i], b=other.prerelease[i]; bool an=a.All(Char.IsDigit),bn=b.All(Char.IsDigit);
                int result;
                if(an && bn) { a=a.TrimStart('0');b=b.TrimStart('0');result=a.Length.CompareTo(b.Length);if(result==0)result=String.CompareOrdinal(a,b); }
                else result=an!=bn ? (an ? -1 : 1) : String.CompareOrdinal(a,b);
                if(result!=0)return result;
            }
            return prerelease.Length.CompareTo(other.prerelease.Length);
        }
    }
    internal static class VersionRange
    {
        static string[] Terms(string value)
        {
            if(String.IsNullOrWhiteSpace(value) || value.Length>240)throw new InvalidDataException("Invalid dependency version range.");
            return value.Split(new[]{' '},StringSplitOptions.RemoveEmptyEntries);
        }
        public static void Validate(string range) { Matches("0.0.0",range); }
        public static bool Matches(string version,string range)
        {
            var terms=Terms(range); if(terms.Length==1 && terms[0]=="*")return true;
            var actual=ModVersion.Parse(version);bool matches=true;
            foreach(string term in terms)
            {
                var match=Regex.Match(term,@"^(>=|<=|>|<|=)?(.+)$");
                int order=actual.CompareTo(ModVersion.Parse(match.Groups[2].Value));
                switch(match.Groups[1].Value)
                {
                    case ">=":matches &= order>=0;break;case "<=":matches &= order<=0;break;
                    case ">":matches &= order>0;break;case "<":matches &= order<0;break;
                    default:matches &= order==0;break;
                }
            }
            return matches;
        }
    }
}
