using System;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    internal sealed class FogResource { public Manifest manifest {get;set;} public NativeModule module {get;set;} }
    internal static class BuiltinFog
    {
        internal const string Id="kknd1-fog-of-war";
        // Dependency checks use the actual embedded module version rather than a separate constant.
        internal static string Version {get{return version ?? (version=Resource().manifest.version);}}
        internal static readonly bool Available=Assembly.GetExecutingAssembly().GetManifestResourceNames().Contains("KKND.Fog");
        static string payload,identity,version;
        internal static bool Replaces(Manifest manifest){return Available && manifest!=null && manifest.id==Id;}
        static FogResource Resource()
        {
            if(payload==null)
                using(var input=Assembly.GetExecutingAssembly().GetManifestResourceStream("KKND.Fog"))
                using(var zip=new GZipStream(input,CompressionMode.Decompress))
                using(var output=new MemoryStream())
                {zip.CopyTo(output);var bytes=output.ToArray();identity=NativeRuntime.Hash(bytes);payload=Encoding.UTF8.GetString(bytes);}
            return new JavaScriptSerializer {MaxJsonLength=4194304}.Deserialize<FogResource>(payload);
        }
        internal static string Identity {get{Resource();return identity;}}
        // Attach the built-in feature to one empty callback slot without shifting external module indices.
        internal static LoadedModule[] Include(LoadedModule[] modules,GameProfile profile,byte[] image)
        {
            if(!Available)return modules;
            int index=Enumerable.Range(0,32).FirstOrDefault(x=>modules.All(m=>m.Index!=x));
            if(modules.Any(m=>m.Index==index))throw new InvalidDataException("Built-in Fog of War requires one native callback slot. Use at most 31 native modules.");
            var resource=Resource();var entry=new ModEntry("",resource.manifest,null);
            var fog=NativeModules.LoadData(entry,index,profile.sha256,profile,image,resource.module);
            return new[]{fog}.Concat(modules).ToArray();
        }
    }
}
