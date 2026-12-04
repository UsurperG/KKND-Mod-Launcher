using System;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    internal static class BuiltinAttackMove
    {
        internal const string Id="kknd1-attack-move";
        // Updating embedded assets automatically updates the version used for dependency checks.
        internal static string Version {get{return version ?? (version=Resource().manifest.version);}}
        internal static readonly bool Available=Assembly.GetExecutingAssembly().GetManifestResourceNames().Contains("KKND.AttackMove");
        static string payload,identity,version;
        // Built-in selection policy is a personal option encoded into existing selection packets; it does not change network rules.
        internal static bool LocalSelectionOptions(NativeModule data)
        {
            if(!Available || data==null || data.id!=Id || data.options==null || data.options.Length!=1)return false;
            var row=data.options[0];
            return row!=null && row.id=="selection" && row.kind=="choice" && row.minimum==0 && row.maximum==2 && row.step==1 &&
                row.scope==null && row.refresh==null && row.value=="flow_selection_mode" && row.changed=="flow_selection_change" &&
                row.choices!=null && row.choices.SequenceEqual(new[]{"Default Selection","Smart Select","Combat Units First"});
        }
        internal static bool Replaces(Manifest manifest){return Available && manifest!=null && manifest.id==Id;}
        static FogResource Resource()
        {
            if(payload==null)
                using(var input=Assembly.GetExecutingAssembly().GetManifestResourceStream("KKND.AttackMove"))
                using(var zip=new GZipStream(input,CompressionMode.Decompress))
                using(var output=new MemoryStream())
                {zip.CopyTo(output);var bytes=output.ToArray();identity=NativeRuntime.Hash(bytes);payload=Encoding.UTF8.GetString(bytes);}
            return new JavaScriptSerializer {MaxJsonLength=4194304}.Deserialize<FogResource>(payload);
        }
        internal static string Identity {get{Resource();return identity;}}
        // Use only empty slots to preserve external module IDs.
        internal static LoadedModule[] Include(LoadedModule[] modules,GameProfile profile,byte[] image)
        {
            if(!Available)return modules;
            int index=Enumerable.Range(0,32).FirstOrDefault(x=>modules.All(m=>m.Index!=x));
            if(modules.Any(m=>m.Index==index))throw new InvalidDataException("Built-in Fog of War and Attack Move require two native callback slots. Use at most 30 native modules.");
            var resource=Resource();var entry=new ModEntry("",resource.manifest,null);
            var attack=NativeModules.LoadData(entry,index,profile.sha256,profile,image,resource.module);
            return modules.Concat(new[]{attack}).ToArray();
        }
    }
    internal static class BuiltinGameplay
    {
        internal static string[] Ids {get{return new[]{BuiltinFog.Available?BuiltinFog.Id:null,BuiltinAttackMove.Available?BuiltinAttackMove.Id:null}.Where(x=>x!=null).ToArray();}}
        internal static bool Replaces(Manifest manifest){return BuiltinFog.Replaces(manifest) || BuiltinAttackMove.Replaces(manifest);}
        internal static string VersionOf(string id)
        {
            if(BuiltinFog.Available && id==BuiltinFog.Id)return BuiltinFog.Version;
            if(BuiltinAttackMove.Available && id==BuiltinAttackMove.Id)return BuiltinAttackMove.Version;
            return null;
        }
        internal static LoadedModule[] Include(LoadedModule[] modules,GameProfile profile,byte[] image)
        {
            if(modules.Length+Ids.Length>32)throw new InvalidDataException("Built-in gameplay requires two native callback slots. Use at most 30 native modules.");
            modules=BuiltinFog.Include(modules,profile,image);
            modules=BuiltinAttackMove.Include(modules,profile,image);
            // Connect built-in shared subscribers first, retaining relative order among external mods.
            var ids=Ids;return modules.OrderBy(x=>ids.Contains(x.Data.id)?0:1).ToArray();
        }
    }
}
