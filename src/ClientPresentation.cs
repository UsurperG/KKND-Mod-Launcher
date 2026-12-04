using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

namespace KKND.Mods
{
    internal static class ClientPresentation
    {
        internal const string Feature="client.presentation.v1";
        static readonly string[] Features={Feature,"native.events.v1","native.extensions.v1","resources.redirect.v1","ui.text.v1",SharedHooks.Feature,SharedOptions.Feature,SharedOptions.ChoiceFeature};
        // Accept undeclared legacy releases only after reviewing actual display and audio bindings; names and author strings are not evidence.
        static readonly string[] ReviewedModules={
            "977bcc7877db6f11dc976b3f11799c0b302d32999a0abbb8375e3699def1a601",
            "c6608ef441e0035676836842e5d421c0a4d197362d77e9cffc048ba9538b9e26"};
        static readonly Dictionary<string,string> ReviewedMenus=new Dictionary<string,string> {
            {"levels/640/super.lvl","0229eb846d27bcdc8b511a6b4d3241690074ef139807e030c01c5b6471cab321"},
            {"levels/640/supspr.lvl","a85921ffce7cbc186d7afb32fc6b89c970aadab2fe27c4f904a9427412b1bc34"}};
        internal static bool Requested(Manifest m){return (m.requiredFeatures ?? new string[0]).Contains(Feature);}
        static bool SharedState(Manifest m)
        {
            return (m.rules ?? new RuleDefinition[0]).Length>0 || (m.units ?? new UnitRegistration[0]).Length>0 ||
                (m.factions ?? new FactionRegistration[0]).Length>0 || (m.factionAssignments ?? new FactionAssignment[0]).Length>0 ||
                (m.requiredFeatures ?? new string[0]).Any(x=>!Features.Contains(x));
        }
        // Do not classify map or unit data as audio. Menu LVL exceptions require matching hashes of reviewed content.
        internal static bool ResourceAllowed(ResourceOverride file)
        {
            if(file==null || String.IsNullOrWhiteSpace(file.target))return false;
            string name=file.target.Replace('\\','/').ToLowerInvariant();
            if(name.Split('/').Any(x=>x==".." || x=="." || x==""))return false;
            string expected;
            if(ReviewedMenus.TryGetValue(name,out expected))return file.sha256==expected;
            string ext=Path.GetExtension(name);
            if(new[]{".wav",".vbc",".ogg",".mp3",".ttf",".otf"}.Contains(ext))return true;
            if((name.StartsWith("strings/",StringComparison.Ordinal) && (ext==".yaml" || ext==".yml")) ||
                name.EndsWith("font-license.txt",StringComparison.Ordinal))return true;
            return new[]{"font.slv","sound.slv","sound_en.slv","sound_de.slv","sound_fr.slv","speech.slv","voice.slv",
                "kknd-korean-font.slv","kknd-korean-speech.slv"}.Contains(name);
        }
        internal static void ValidateManifest(Manifest m)
        {
            if(!Requested(m))return;
            Version minimum;
            if(!Version.TryParse(m.minimumLauncher,out minimum) || minimum<new Version(0,8,18) || SharedState(m) ||
                (m.files ?? new ResourceOverride[0]).Any(x=>!ResourceAllowed(x)))
                throw new InvalidDataException("client.presentation.v1 requires minimumLauncher 0.8.18 and presentation-only resources without game rules.");
        }
        static bool NativeAllowed(NativeModule n)
        {
            if(n==null || n.abiVersion!=4 || (n.events ?? new Dictionary<string,string>()).Keys.Any(x=>x!="0" && x!="4" && x!="7" && x!="8") ||
                new[]{n.statCallback,n.entityStatCallback,n.entityBindCallback,n.damageCallback,n.crushCallback,n.turretCallback,
                    n.aiDecisionCallback,n.aiRequestCallback,n.saveCallback,n.loadCallback}.Any(x=>x!=null) || n.network!=null || n.extension!=null ||
                (n.exports!=null && n.exports.Count>0) || (n.capabilities ?? new string[0]).Any(x=>!Features.Contains(x)) ||
                (n.options ?? new ModuleOption[0]).Any(x=>x==null || x.scope!="main") ||
                (n.sharedHooks ?? new SharedHook[0]).Any(x=>x==null || x.policy!="observe"))return false;
            if(new[]{n.percentMinimum,n.percentMaximum,n.flatMinimum,n.flatMaximum}.Any(x=>x==null || x.Length!=6 || x.Any(y=>y!=0)))return false;
            // The local presentation contract cannot import random, command or state-write APIs. Authors remain responsible for arbitrary original hooks.
            var reads=new[]{"mc_legacy_game","mc_is_active","mc_is_paused","mc_draw_health_number"};
            return n.links!=null && n.links.All(x=>x!=null && (x.importName==null ||
                !(x.importName.StartsWith("mc",StringComparison.Ordinal) || x.importName.StartsWith("mod:",StringComparison.Ordinal)) || reads.Contains(x.importName)));
        }
        internal static bool Local(Manifest m,NativeModule n=null)
        {
            if(m==null || SharedState(m))return false;
            Version minimum;
            if(Requested(m) && (!Version.TryParse(m.minimumLauncher,out minimum) || minimum<new Version(0,8,18)))return false;
            bool reviewed=n!=null && n.SourceHash==m.moduleSha256 && ReviewedModules.Contains(n.SourceHash);
            if((m.files ?? new ResourceOverride[0]).Any(x=>!ResourceAllowed(x)))return false;
            if(m.runtime!="native-v1")return Requested(m) || (m.files ?? new ResourceOverride[0]).Length>0;
            return NativeAllowed(n) && (reviewed || Requested(m) && (n.capabilities ?? new string[0]).Contains(Feature));
        }
        internal static void Validate(NativeModule n,Manifest m)
        {
            if(!Requested(m) && !(n.capabilities ?? new string[0]).Contains(Feature))return;
            ValidateManifest(m);
            if(!Requested(m) || !(n.capabilities ?? new string[0]).Contains(Feature) || !Local(m,n))
                throw new InvalidDataException("Invalid client.presentation.v1 module: declare both sides and remove simulation, save, network and shared-state callbacks.");
        }
        // Keep simulation slots identical regardless of local translation mods; allocate local modules from later free slots.
        internal static void AssignSlots(LoadedModule[] loaded,ModEntry[] mods)
        {
            var local=new HashSet<string>(mods.Where(x=>Local(x.Manifest,loaded.Where(y=>y.Data.id==x.Manifest.id).Select(y=>y.Data).FirstOrDefault())).Select(x=>x.Manifest.id));
            var shared=mods.Where(x=>!local.Contains(x.Manifest.id)).Select((x,i)=>new{x.Manifest.id,index=i}).ToDictionary(x=>x.id,x=>x.index);
            int next=32-loaded.Count(x=>local.Contains(x.Data.id));
            foreach(var module in loaded)module.Index=local.Contains(module.Data.id)?next++:shared[module.Data.id];
        }
        // A local mod replacing shared commands or another mod's hooks cannot run as presentation-only.
        internal static void ValidateHooks(LoadedModule[] loaded,ModEntry[] mods,NativeHook[] hooks)
        {
            var local=new HashSet<string>(mods.Where(x=>Local(x.Manifest,loaded.Where(y=>y.Data.id==x.Manifest.id).Select(y=>y.Data).FirstOrDefault())).Select(x=>x.Manifest.id));
            foreach(var module in loaded.Where(x=>local.Contains(x.Data.id)))
                foreach(var a in module.Hooks ?? new NativeHook[0])
                    if(hooks.Any(b=>b.owner!=module.Data.id && !local.Contains(b.owner ?? "") && a.address<(long)b.address+NativeRuntime.Unhex(b.expected).Length && b.address<(long)a.address+NativeRuntime.Unhex(a.expected).Length))
                        throw new InvalidDataException("A client presentation hook overlaps shared game code: "+module.Data.id);
        }
    }
}
