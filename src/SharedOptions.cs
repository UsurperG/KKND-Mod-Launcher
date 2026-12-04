using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    public sealed class ModuleOption
    {
        public string id { get; set; }
        public string label { get; set; }
        public string kind { get; set; }
        public int minimum { get; set; }
        public int maximum { get; set; }
        public int step { get; set; }
        public string value { get; set; }
        public string changed { get; set; }
        public string enabled { get; set; }
        public string scope { get; set; }
        public string refresh { get; set; }
        public string[] choices { get; set; }
    }
    internal static class SharedOptions
    {
        internal const string Feature="ui.options.v1";
        internal const string ChoiceFeature="ui.options.choice.v1";
        internal const uint SelectionMagic=0x4c53314b;
        // Inject personal selection settings immediately before launch, excluding them from save profiles and shared room configuration.
        internal static uint SelectionDefault(string root)
        {
            try
            {
                string path=Path.Combine(root,"Mods","_loader","selection-options.dat");
                if(!File.Exists(path))return 0;
                ModCatalog.RejectLink(path);
                using(var stream=new FileStream(path,FileMode.Open,FileAccess.Read,FileShare.Read))
                {
                    if(stream.Length!=16)return 0;var bytes=new byte[16];if(stream.Read(bytes,0,16)!=16)return 0;
                    uint magic=BitConverter.ToUInt32(bytes,0),version=BitConverter.ToUInt32(bytes,4),value=BitConverter.ToUInt32(bytes,8),check=BitConverter.ToUInt32(bytes,12);
                    return magic==SelectionMagic && version==1 && value<=2 && check==(magic^version^value)?value:0;
                }
            }
            catch(IOException){return 0;}
            catch(UnauthorizedAccessException){return 0;}
        }
        // Inject display language only immediately before launch so save profiles and multiplayer configuration bytes match across languages.
        internal static void ConfigurePresentation(RuntimePlan plan,byte[] code)
        {
            int at;if(!plan.Bundle.symbols.TryGetValue("KKND.Options::opt_korean",out at))return;
#if ENGLISH
            const uint korean=0;
#else
            const uint korean=1;
#endif
            NativeRuntime.Put(code,at,BitConverter.GetBytes(korean));
            if(plan.Bundle.symbols.TryGetValue(BuiltinAttackMove.Id+"::flow_selection_mode",out at))
                NativeRuntime.Put(code,at,BitConverter.GetBytes(SelectionDefault(plan.GameRoot)));
        }
        internal static void Validate(NativeModule data,Manifest manifest)
        {
            var rows=data.options ?? new ModuleOption[0];
            if(rows.Length==0)return;
            SharedHooks.Require(manifest,data,Feature);
            if(rows.Length>64 || rows.Any(x=>x==null || !ModCatalog.IsId(x.id)) || rows.Select(x=>x.id).Distinct().Count()!=rows.Length)
                throw new InvalidDataException(manifest.id+": invalid or duplicate option IDs.");
            int length=Convert.FromBase64String(data.code).Length;
            foreach(var row in rows)
            {
                bool choice=row.kind=="choice";
                Version choiceMinimum;
                if(choice && (!(data.capabilities ?? new string[0]).Contains(ChoiceFeature) || !(manifest.requiredFeatures ?? new string[0]).Contains(ChoiceFeature) ||
                    !Version.TryParse(manifest.minimumLauncher,out choiceMinimum) || choiceMinimum<new Version(0,8,12) ||
                    row.choices==null || row.choices.Length<2 || row.choices.Length>8 || row.minimum!=0 || row.maximum!=row.choices.Length-1 || row.step!=1 ||
                    row.choices.Any(x=>String.IsNullOrWhiteSpace(x) || x.Length>33 || x.Any(c=>c<32 || c>126)) || row.choices.Distinct(StringComparer.OrdinalIgnoreCase).Count()!=row.choices.Length) ||
                    !choice && row.choices!=null)
                    throw new InvalidDataException(manifest.id+": invalid choice option or minimum launcher.");
                Version scopedMinimum;
                bool lobby=row.scope=="setup" || row.scope=="lobby";
                if((row.scope!=null || row.refresh!=null) &&
                    (!Version.TryParse(manifest.minimumLauncher,out scopedMinimum) || scopedMinimum<new Version(0,8,lobby || row.refresh!=null?4:3) ||
                     row.scope!=null && !(row.scope=="main" || row.scope=="game" || lobby)))
                    throw new InvalidDataException(manifest.id+": invalid option scope, refresh callback or minimum launcher.");
                if(lobby && !NetworkPlatform.LobbyOptionsSupported(data))throw new InvalidDataException(manifest.id+": lobby options require network.lobby-options.v1.");
                if(lobby && choice && row.maximum>3)throw new InvalidDataException(manifest.id+": lobby choices support at most four values.");
                if(String.IsNullOrWhiteSpace(row.label) || row.label.Length>33 || row.label.Any(x=>x<32 || x>126) ||
                    row.value==null || !data.symbols.ContainsKey(row.value) || data.symbols[row.value]>length-4 ||
                    new[]{row.changed,row.enabled,row.refresh}.Any(x=>x!=null && !data.symbols.ContainsKey(x)) ||
                    !(row.kind=="toggle" || row.kind=="range" || choice) || row.minimum < -1000000 || row.maximum>1000000 ||
                    row.minimum>=row.maximum || row.step<1 || row.step>row.maximum-row.minimum ||
                    row.kind=="toggle" && (row.minimum!=0 || row.maximum!=1 || row.step!=1))
                    throw new InvalidDataException(manifest.id+": invalid shared option: "+row.id);
            }
        }
        static NativeModule Resource()
        {
            using(var input=Assembly.GetExecutingAssembly().GetManifestResourceStream("KKND.Shared"))
            {
                if(input==null)throw new InvalidDataException("Shared options runtime is unavailable.");
                using(var zipped=new GZipStream(input,CompressionMode.Decompress))
                using(var output=new MemoryStream())
                {
                    var bytes=new byte[8192];int count;
                    while((count=zipped.Read(bytes,0,bytes.Length))!=0){if(output.Length+count>4194304)throw new InvalidDataException("Shared options runtime size limit.");output.Write(bytes,0,count);}
                    return new JavaScriptSerializer {MaxJsonLength=4194304}.Deserialize<NativeModule>(Encoding.UTF8.GetString(output.ToArray()));
                }
            }
        }
        // Attach the service only when registered options exist, preserving older configurations' code and save keys.
        internal static SharedHookRequest[] Attach(NativeBundle bundle,ref byte[] code,LoadedModule[] modules,GameProfile profile,byte[] gameImage)
        {
            var options=modules.SelectMany(module=>(module.Data.options ?? new ModuleOption[0]).Select(row=>new {module,row})).ToArray();
            if(options.Length==0)return new SharedHookRequest[0];
            if(options.Length>64)throw new InvalidDataException("At most 64 shared options can be registered.");
            var data=Resource();var service=new LoadedModule {Data=data,Code=Convert.FromBase64String(data.code),Index=options[0].module.Index};
            NativeExtensions.Resolve(service,new Manifest {id=data.id,minimumLauncher="0.7.11",requiredFeatures=new[]{SharedHooks.Feature}},profile,gameImage);
            int start=(code.Length+15)&~15;service.Offset=start;Array.Resize(ref code,start+service.Code.Length);Buffer.BlockCopy(service.Code,0,code,start,service.Code.Length);
            var relocations=new List<NativeRelocation>(bundle.relocations);
            foreach(var symbol in data.symbols)bundle.symbols.Add("KKND.Options::"+symbol.Key,start+symbol.Value);
            foreach(var link in data.links)
            {
                int at=start+link.offset;bool host=link.importName!=null && link.importName.StartsWith("host_",StringComparison.Ordinal);
                long target=link.importName==null ? bundle.codeBase+(long)start+link.target :
                    host ? service.Bindings[link.importName] : bundle.codeBase+(long)bundle.symbols[link.importName];
                long value=target+link.addend-(link.kind==1 ? 0 : bundle.codeBase+(long)at);
                NativeRuntime.Put(code,at,BitConverter.GetBytes(unchecked((uint)value)));
                if(link.kind==1 && !host || link.kind!=1 && host)relocations.Add(new NativeRelocation {offset=at,sign=link.kind==1 ? 1 : -1});
            }
            NativeRuntime.Put(code,start+data.symbols["opt_count"],BitConverter.GetBytes(options.Length));
            NativeRuntime.Put(code,start+data.symbols["opt_owner"],BitConverter.GetBytes(-2));
            for(int i=0;i<options.Length;i++)
            {
                var item=options[i];int at=start+data.symbols["opt_rows"]+i*100;
                var names=new[]{item.row.value,item.row.changed,item.row.enabled};
                for(int p=0;p<3;p++)if(names[p]!=null)
                {
                    NativeRuntime.Put(code,at+p*4,BitConverter.GetBytes(bundle.codeBase+(uint)(item.module.Offset+item.module.Data.symbols[names[p]])));
                    relocations.Add(new NativeRelocation {offset=at+p*4,sign=1});
                }
                int flags=(item.row.kind=="toggle" ? 1 : item.row.kind=="choice" ? 16 : 0)|(item.row.scope=="main" ? 2 : item.row.scope=="game" ? 4 : item.row.scope=="setup" ? 10 : item.row.scope=="lobby" ? 8 : 0);
                // Persist only built-in selection modes in the personal settings file; preserve external mod option contracts.
                if(item.module.Data.id==BuiltinAttackMove.Id && item.row.id=="selection")flags|=32;
                int[] values={item.row.minimum,item.row.maximum,item.row.step,flags};
                for(int p=0;p<4;p++)NativeRuntime.Put(code,at+12+p*4,BitConverter.GetBytes(values[p]));
                NativeRuntime.Put(code,at+28,Encoding.ASCII.GetBytes(item.row.label+"\0"));
                NativeRuntime.Put(code,at+68,Encoding.ASCII.GetBytes(item.module.Data.id.Substring(0,Math.Min(31,item.module.Data.id.Length))+"\0"));
                if(item.row.kind=="choice")for(int j=0;j<item.row.choices.Length;j++)
                    NativeRuntime.Put(code,start+data.symbols["opt_choices"]+(i*8+j)*40,Encoding.ASCII.GetBytes(item.row.choices[j]+"\0"));
                if(item.row.refresh!=null)
                {
                    int refresh=start+data.symbols["opt_refresh"]+i*4;
                    NativeRuntime.Put(code,refresh,BitConverter.GetBytes(bundle.codeBase+(uint)(item.module.Offset+item.module.Data.symbols[item.row.refresh])));
                    relocations.Add(new NativeRelocation {offset=refresh,sign=1});
                }
            }
            // Wrap existing module event slots and forward the same arguments once to the original callback.
            var bytes=new List<byte>(code);
            foreach(var entry in new[]{new {Event=0,Callback="opt_reset"},new {Event=6,Callback="opt_reset"},new {Event=7,Callback="opt_frame"},new {Event=8,Callback="opt_input"}})
            {
                while(bytes.Count%16!=0)bytes.Add(0);int wrapper=bytes.Count;
                int at=bundle.symbols["mc_callbacks"]+(entry.Event*32+service.Index)*4;
                uint previous=BitConverter.ToUInt32(code,at);
                var emitter=new SharedHooks.Emitter(bytes,relocations,bundle.codeBase);
                emitter.B(0x9c,0x60);emitter.Relative(0xe8,bundle.codeBase+(uint)(start+data.symbols[entry.Callback]),false);
                if(previous!=0)
                {
                    emitter.B(0xff,0x74,0x24,48,0xff,0x74,0x24,48,0xff,0x74,0x24,48);
                    emitter.Relative(0xe8,previous,false);emitter.B(0x83,0xc4,12);
                }
                emitter.B(0x61,0x9d,0xc3);
                var pointer=BitConverter.GetBytes(bundle.codeBase+(uint)wrapper);for(int p=0;p<4;p++)bytes[at+p]=pointer[p];
                // Do not duplicate relocation entries already present in the slot.
                if(!relocations.Any(x=>x.offset==at))relocations.Add(new NativeRelocation {offset=at,sign=1});
            }
            code=bytes.ToArray();bundle.relocations=relocations.ToArray();return service.SharedHooks;
        }
    }
}
