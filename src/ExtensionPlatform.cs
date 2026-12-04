using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    public sealed class ExtensionService { public string id {get;set;} public int major {get;set;} public int minor {get;set;} public string table {get;set;} public int bytes {get;set;} }
    public sealed class ExtensionImport { public string id {get;set;} public int major {get;set;} public int minimumMinor {get;set;} public int bytes {get;set;} public string slot {get;set;} public bool optional {get;set;} }
    public sealed class ExtensionTopic { public string id {get;set;} public int maximumBytes {get;set;} public string slot {get;set;} }
    public sealed class ExtensionSubscription { public string id {get;set;} public string callback {get;set;} public bool optional {get;set;} }
    public sealed class ExtensionBuffer { public string slot {get;set;} public int bytes {get;set;} public string lifetime {get;set;} }
    public sealed class ExtensionState { public string slot {get;set;} public int bytes {get;set;} public int version {get;set;} }
    public sealed class ExtensionAsset { public string tag {get;set;} public int version {get;set;} public int minimumBytes {get;set;} public int maximumBytes {get;set;} public string callback {get;set;} }
    public sealed class ModuleExtension
    {
        public ExtensionService[] services {get;set;}
        public ExtensionImport[] imports {get;set;}
        public ExtensionTopic[] publishes {get;set;}
        public ExtensionSubscription[] subscribes {get;set;}
        public ExtensionBuffer[] buffers {get;set;}
        public ExtensionState state {get;set;}
        public ExtensionAsset[] mapAssets {get;set;}
    }
    internal static class ExtensionPlatform
    {
        internal const string Feature="platform.extensions.v1";
        internal static readonly string[] Imports={"mcx_api_version","mcx_publish","mcx_map_copy","mcx_map_info","mcx_spawn"};
        internal static bool Enabled(NativeModule data){return (data.capabilities ?? new string[0]).Contains(Feature);}
        internal static bool Enabled(Manifest manifest){return (manifest.requiredFeatures ?? new string[0]).Contains(Feature);}
        internal static int RuntimeLimit(NativeBundle bundle){return bundle.symbols!=null && bundle.symbols.ContainsKey("mcx_api_version") ? 67108864 : 16777216;}
        // Read extension fields strictly so silently ignored undeclared fields do not mislead authors about support.
        internal static void ValidateShape(object parsed)
        {
            var root=parsed as Dictionary<string,object>;object raw;
            if(root==null || !root.TryGetValue("extension",out raw) || raw==null)return;
            var e=raw as Dictionary<string,object>;
            var fields=new Dictionary<string,string[]> {
                {"services",new[]{"id","major","minor","table","bytes"}}, {"imports",new[]{"id","major","minimumMinor","bytes","slot","optional"}},
                {"publishes",new[]{"id","maximumBytes","slot"}}, {"subscribes",new[]{"id","callback","optional"}},
                {"buffers",new[]{"slot","bytes","lifetime"}}, {"state",new[]{"slot","bytes","version"}},
                {"mapAssets",new[]{"tag","version","minimumBytes","maximumBytes","callback"}} };
            if(e==null || e.Keys.Any(x=>!fields.ContainsKey(x)))throw new InvalidDataException("Unknown extension declaration field.");
            foreach(var pair in e)
            {
                if(pair.Value==null)continue;
                var rows=pair.Key=="state" ? new object[]{pair.Value} : pair.Value as object[];
                if(rows==null)throw new InvalidDataException("Invalid extension declaration list.");
                foreach(var row in rows)
                {
                    var value=row as Dictionary<string,object>;
                    if(value==null || value.Keys.Any(x=>!fields[pair.Key].Contains(x)) || fields[pair.Key].Where(x=>x!="optional").Any(x=>!value.ContainsKey(x)))throw new InvalidDataException("Unknown or missing extension "+pair.Key+" field.");
                    foreach(var item in value)
                    {
                        bool number=new[]{"major","minor","minimumMinor","bytes","maximumBytes","minimumBytes","version"}.Contains(item.Key);
                        if(number ? !(item.Value is int) : item.Key=="optional" ? !(item.Value is bool) : !(item.Value is string))throw new InvalidDataException("Invalid extension field type: "+item.Key);
                    }
                }
            }
        }
        static T[] Rows<T>(T[] rows,int limit,string label) where T:class
        {
            rows=rows ?? new T[0];if(rows.Length>limit || rows.Any(x=>x==null))throw new InvalidDataException("Invalid extension "+label+" list.");return rows;
        }
        static string Provider(string id)
        {
            if(id==null || !Regex.IsMatch(id,@"^[a-z0-9][a-z0-9._-]{0,63}:[a-z0-9][a-z0-9._-]{0,63}$"))throw new InvalidDataException("Use a qualified extension ID: mod-id:name.");
            return id.Split(':')[0];
        }
        static void Dependency(Manifest manifest,string id,bool optional)
        {
            string owner=Provider(id);if(owner==manifest.id)return;
            if(!optional && (manifest.dependencies==null || !manifest.dependencies.ContainsKey(owner)))throw new InvalidDataException(manifest.id+": required extension needs a versioned dependency on "+owner+".");
        }
        static void Unique(IEnumerable<string> ids,string label){var a=ids.ToArray();if(a.Distinct().Count()!=a.Length)throw new InvalidDataException("Duplicate extension "+label+".");}
        static void Symbol(NativeModule data,string name,int bytes)
        {
            int offset;if(name==null || !data.symbols.TryGetValue(name,out offset) || offset<0 || offset>Convert.FromBase64String(data.code).Length-bytes)
                throw new InvalidDataException(data.id+": invalid extension symbol "+name+".");
        }
        // Allow new features only through explicit contracts; never expose internal symbols or unknown feature names automatically.
        internal static void Validate(NativeModule data,Manifest manifest)
        {
            bool used=data.extension!=null || Enabled(data) || Enabled(manifest) || data.links.Any(x=>x.importName!=null && x.importName.StartsWith("mcx_",StringComparison.Ordinal));
            if(!used)return;
            Version version;
            if(data.abiVersion!=4 || !Enabled(data) || !Enabled(manifest) || !Version.TryParse(manifest.minimumLauncher,out version) || version<new Version(0,8,0))
                throw new InvalidDataException(manifest.id+": platform.extensions.v1 requires ABI 4, capabilities, requiredFeatures and minimumLauncher 0.8.0.");
            if(data.symbols.Keys.Any(x=>x.StartsWith("mcx_",StringComparison.Ordinal)))throw new InvalidDataException("Module symbols cannot redefine the public mcx_ API.");
            foreach(var link in data.links.Where(x=>x.importName!=null && x.importName.StartsWith("mcx_",StringComparison.Ordinal)))
                if(!Imports.Contains(link.importName))throw new InvalidDataException("Unknown public extension API: "+link.importName);
            var e=data.extension ?? new ModuleExtension();var slots=new List<int>();
            Action<string> slot=name=>{Symbol(data,name,4);int at=data.symbols[name];if(at%4!=0 || slots.Any(x=>Math.Abs(x-at)<4) || data.links.Any(x=>x.offset<at+4 && at<x.offset+4))throw new InvalidDataException(data.id+": overlapping or unaligned extension slot.");slots.Add(at);};
            var services=Rows(e.services,32,"services");Unique(services.Select(x=>x.id),"service");
            foreach(var s in services){if(!ModCatalog.IsId(s.id) || s.major<1 || s.major>65535 || s.minor<0 || s.minor>65535 || s.bytes<4 || s.bytes>4096 || s.bytes%4!=0)throw new InvalidDataException("Invalid service contract.");Symbol(data,s.table,s.bytes);}
            var imports=Rows(e.imports,32,"imports");Unique(imports.Select(x=>x.id),"import");
            foreach(var i in imports){Dependency(manifest,i.id,i.optional);if(i.major<1 || i.major>65535 || i.minimumMinor<0 || i.minimumMinor>65535 || i.bytes<4 || i.bytes>4096 || i.bytes%4!=0)throw new InvalidDataException("Invalid required service contract.");slot(i.slot);}
            var topics=Rows(e.publishes,16,"publications");Unique(topics.Select(x=>x.id),"topic");
            foreach(var t in topics){if(!ModCatalog.IsId(t.id) || t.maximumBytes<0 || t.maximumBytes>1024)throw new InvalidDataException("Invalid topic contract.");slot(t.slot);}
            var subs=Rows(e.subscribes,32,"subscriptions");Unique(subs.Select(x=>x.id),"subscription");
            foreach(var s in subs){Dependency(manifest,s.id,s.optional);Symbol(data,s.callback,1);}
            foreach(var b in Rows(e.buffers,8,"buffers")){if(b.bytes<1 || b.bytes>1048576 || !(b.lifetime=="mission" || b.lifetime=="process"))throw new InvalidDataException("Invalid extension buffer.");slot(b.slot);}
            if(e.state!=null){if(e.state.bytes<1 || e.state.bytes>262144 || e.state.version<1)throw new InvalidDataException("Invalid persistent state block.");slot(e.state.slot);}
            var assets=Rows(e.mapAssets,8,"map assets");Unique(assets.Select(x=>x.tag),"map asset");
            foreach(var a in assets){if(a.tag==null || !Regex.IsMatch(a.tag,"^[A-Z0-9_]{4}$") || a.version<1 || a.minimumBytes<16 || a.maximumBytes<a.minimumBytes || a.maximumBytes>1048576)throw new InvalidDataException("Invalid map asset contract.");Symbol(data,a.callback,1);}
            foreach(var s in services){int at=data.symbols[s.table];if(slots.Any(x=>x<at+s.bytes && at<x+4))throw new InvalidDataException("Service table overlaps an extension output slot.");}
        }

        static NativeModule runtime;static string identity;
        internal static string Identity {get{Resource();return identity;}}
        static NativeModule Resource()
        {
            if(runtime!=null)return runtime;
            using(var input=Assembly.GetExecutingAssembly().GetManifestResourceStream("KKND.Extensions"))
            {
                if(input==null)throw new InvalidDataException("Extension runtime is unavailable.");
                using(var zip=new GZipStream(input,CompressionMode.Decompress))using(var output=new MemoryStream())
                {
                    byte[] buffer=new byte[8192];int n;while((n=zip.Read(buffer,0,buffer.Length))!=0){if(output.Length+n>4194304)throw new InvalidDataException("Extension runtime size limit.");output.Write(buffer,0,n);}
                    byte[] raw=output.ToArray();runtime=new JavaScriptSerializer {MaxJsonLength=4194304}.Deserialize<NativeModule>(Encoding.UTF8.GetString(raw));identity=NativeRuntime.Hash(raw);return runtime;
                }
            }
        }
        sealed class Writer
        {
            internal List<byte> Bytes;internal NativeBundle Bundle;internal List<NativeRelocation> Relocations;
            internal Writer(NativeBundle bundle,byte[] code){Bundle=bundle;Bytes=new List<byte>(code);Relocations=new List<NativeRelocation>(bundle.relocations);}
            internal int Allocate(int count){while(Bytes.Count%16!=0)Bytes.Add(0);int at=Bytes.Count;if((long)at+count>67108864)throw new InvalidDataException("Extension memory limit.");Bytes.AddRange(new byte[count]);return at;}
            internal void Put(int at,int value){var raw=BitConverter.GetBytes(value);for(int i=0;i<4;i++)Bytes[at+i]=raw[i];}
            internal void Pointer(int at,int target){Put(at,unchecked((int)(Bundle.codeBase+(uint)target)));if(!Relocations.Any(x=>x.offset==at))Relocations.Add(new NativeRelocation {offset=at,sign=1});}
        }
        // Resolve provider names and versions at link time so adding providers does not require expanding the launcher's feature list.
        internal static object Attach(NativeBundle bundle,ref byte[] code,LoadedModule[] all,GameProfile profile,byte[] gameImage)
        {
            var modules=all.Where(x=>Enabled(x.Data)).ToArray();if(modules.Length==0)return null;
            var services=modules.SelectMany(m=>(m.Data.extension ?? new ModuleExtension()).services ?? new ExtensionService[0],(m,row)=>new {m,row,id=m.Data.id+":"+row.id}).ToArray();
            var topics=modules.SelectMany(m=>(m.Data.extension ?? new ModuleExtension()).publishes ?? new ExtensionTopic[0],(m,row)=>new {m,row,id=m.Data.id+":"+row.id}).ToArray();
            if(services.Length>128 || topics.Length>128)throw new InvalidDataException("At most 128 extension services and 128 topics can be registered.");
            var w=new Writer(bundle,code);var data=Resource();byte[] service=Convert.FromBase64String(data.code);int start=w.Allocate(service.Length);
            for(int i=0;i<service.Length;i++)w.Bytes[start+i]=service[i];
            foreach(var symbol in data.symbols)bundle.symbols.Add("KKND.Extensions::"+symbol.Key,start+symbol.Value);
            foreach(string name in Imports)bundle.symbols.Add(name,start+data.symbols[name]);
            var image=new GameCompatibility.PeImage(gameImage);var bindings=data.bindings.ToDictionary(x=>x.Key,x=>image.ResolveBinding(x.Value));
            Action<int,ModuleLink,int> link=(baseOffset,item,targetOffset)=>{
                bool host=item.importName!=null && item.importName.StartsWith("host_",StringComparison.Ordinal);int at=baseOffset+item.offset;
                long target=host ? bindings[item.importName] : bundle.codeBase+(long)targetOffset;
                w.Put(at,unchecked((int)(target+item.addend-(item.kind==1 ? 0 : bundle.codeBase+(long)at))));
                if(item.kind==1&&!host || item.kind!=1&&host)w.Relocations.Add(new NativeRelocation {offset=at,sign=item.kind==1?1:-1});
            };
            foreach(var item in data.links)link(start,item,item.importName==null?start+item.target:item.importName.StartsWith("host_",StringComparison.Ordinal)?0:bundle.symbols[item.importName]);
            foreach(var m in modules)foreach(var item in m.Data.links.Where(x=>x.importName!=null && x.importName.StartsWith("mcx_",StringComparison.Ordinal)))link(m.Offset,item,bundle.symbols[item.importName]);
            Func<string,int> location=name=>start+data.symbols[name];
            int buffers=0,states=0,subscriptions=0,assets=0,bufferBytes=0,stateBytes=0,mapBytes=0;
            var resolutions=new List<object>();
            foreach(var m in modules)
            {
                var e=m.Data.extension ?? new ModuleExtension();
                foreach(var request in e.imports ?? new ExtensionImport[0])
                {
                    var provider=services.SingleOrDefault(x=>x.id==request.id);
                    bool compatible=provider!=null && provider.row.major==request.major && provider.row.minor>=request.minimumMinor && provider.row.bytes>=request.bytes;
                    int slot=m.Offset+m.Data.symbols[request.slot];
                    if(compatible)w.Pointer(slot,provider.m.Offset+provider.m.Data.symbols[provider.row.table]);
                    else if(request.optional)w.Put(slot,0);
                    else throw new InvalidDataException(m.Data.id+": required service is missing or incompatible: "+request.id);
                    resolutions.Add(new {consumer=m.Data.id,request.id,request.major,request.minimumMinor,request.bytes,request.optional,resolved=compatible});
                }
                foreach(var row in e.publishes ?? new ExtensionTopic[0])
                {
                    int i=Array.FindIndex(topics,x=>x.m==m && x.row==row);int at=location("xp_topics")+i*8;
                    w.Put(at,m.Index);w.Put(at+4,row.maximumBytes);w.Put(m.Offset+m.Data.symbols[row.slot],i+1);
                }
                foreach(var row in e.subscribes ?? new ExtensionSubscription[0])
                {
                    int topic=Array.FindIndex(topics,x=>x.id==row.id);
                    if(topic<0){if(row.optional)continue;throw new InvalidDataException(m.Data.id+": required topic is missing: "+row.id);}
                    if(subscriptions==256)throw new InvalidDataException("Too many extension subscribers.");
                    int at=location("xp_subscriptions")+subscriptions++*12;w.Put(at,topic+1);w.Put(at+4,m.Index);w.Pointer(at+8,m.Offset+m.Data.symbols[row.callback]);
                }
                foreach(var row in e.buffers ?? new ExtensionBuffer[0])
                {
                    bufferBytes+=row.bytes;if(bufferBytes>8388608 || buffers==256)throw new InvalidDataException("Extension buffers exceed 8 MiB.");
                    int target=w.Allocate(row.bytes),at=location("xp_buffers")+buffers++*12;
                    w.Pointer(m.Offset+m.Data.symbols[row.slot],target);w.Pointer(at,target);w.Put(at+4,row.bytes);w.Put(at+8,row.lifetime=="mission"?1:0);
                }
                if(e.state!=null)
                {
                    stateBytes+=e.state.bytes;if(stateBytes>4194304 || states==32)throw new InvalidDataException("Extension persistent state exceeds 4 MiB.");
                    int target=w.Allocate(e.state.bytes),staging=w.Allocate(e.state.bytes),at=location("xp_states")+states++*20;
                    w.Pointer(m.Offset+m.Data.symbols[e.state.slot],target);w.Put(at,m.Index);w.Pointer(at+4,target);w.Put(at+8,e.state.bytes);w.Put(at+12,e.state.version);w.Pointer(at+16,staging);
                }
                foreach(var row in e.mapAssets ?? new ExtensionAsset[0])
                {
                    if(assets==256)throw new InvalidDataException("Too many map asset subscribers.");
                    int at=location("xp_assets")+assets++*24;w.Put(at,m.Index);w.Put(at+4,BitConverter.ToInt32(Encoding.ASCII.GetBytes(row.tag),0));w.Put(at+8,row.version);
                    w.Put(at+12,row.minimumBytes);w.Put(at+16,row.maximumBytes);w.Pointer(at+20,m.Offset+m.Data.symbols[row.callback]);mapBytes=Math.Max(mapBytes,row.maximumBytes);
                }
            }
            if(mapBytes>0)w.Pointer(location("xp_asset_buffer"),w.Allocate(mapBytes));
            w.Put(location("xp_topic_count"),topics.Length);w.Put(location("xp_subscription_count"),subscriptions);w.Put(location("xp_buffer_count"),buffers);w.Put(location("xp_state_count"),states);w.Put(location("xp_asset_count"),assets);
            foreach(var m in modules)foreach(int evt in new[]{0,1,6})
            {
                if(evt==1 && ((m.Data.extension ?? new ModuleExtension()).mapAssets ?? new ExtensionAsset[0]).Length==0)continue;
                int at=bundle.symbols["mc_callbacks"]+(evt*32+m.Index)*4;uint previous=BitConverter.ToUInt32(w.Bytes.ToArray(),at);int wrapper=w.Allocate(0);
                var emit=new SharedHooks.Emitter(w.Bytes,w.Relocations,bundle.codeBase);emit.B(0x9c,0x60);
                if(evt==0 && m==modules[0])emit.Relative(0xe8,bundle.codeBase+(uint)location("xp_reset"),false);
                if(evt==1){emit.B(0x6a,(byte)evt,0x6a,(byte)m.Index);emit.Relative(0xe8,bundle.codeBase+(uint)location("xp_notify_assets"),false);emit.B(0x83,0xc4,8);}
                if(previous!=0){emit.B(0xff,0x74,0x24,48,0xff,0x74,0x24,48,0xff,0x74,0x24,48);emit.Relative(0xe8,previous,false);emit.B(0x83,0xc4,12);}
                if(evt!=1){emit.B(0x6a,(byte)evt,0x6a,(byte)m.Index);emit.Relative(0xe8,bundle.codeBase+(uint)location("xp_notify_assets"),false);emit.B(0x83,0xc4,8);}
                emit.B(0x61,0x9d,0xc3);w.Pointer(at,wrapper);
            }
            if(states>0)foreach(string kind in new[]{"save","load"})
            {
                int at=bundle.symbols["mc_"+kind+"_callbacks"]+modules[0].Index*4;uint previous=BitConverter.ToUInt32(w.Bytes.ToArray(),at);
                if(previous!=0)w.Pointer(location("xp_previous_"+kind),checked((int)(previous-bundle.codeBase)));
                w.Pointer(at,location("xp_"+kind));
            }
            code=w.Bytes.ToArray();bundle.relocations=w.Relocations.ToArray();
            return new {contract=Feature,services=services.Select(x=>new {x.id,x.row.major,x.row.minor,x.row.bytes}).ToArray(),imports=resolutions.ToArray(),topics=topics.Select(x=>new {x.id,x.row.maximumBytes}).ToArray(),subscriptions,buffers,bufferBytes,states,stateBytes,mapAssets=assets};
        }
    }
}
