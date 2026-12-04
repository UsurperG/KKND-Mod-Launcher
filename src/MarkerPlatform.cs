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
    internal static class MarkerPlatform
    {
        static NativeModule resource;
        static readonly Dictionary<string,LoadedModule> resolved=new Dictionary<string,LoadedModule>();
        internal static NativeModule Resource()
        {
            if(resource!=null)return resource;
            using(var input=Assembly.GetExecutingAssembly().GetManifestResourceStream("KKND.Markers"))
            {
                if(input==null)throw new InvalidDataException("Map marker runtime is unavailable.");
                using(var zip=new GZipStream(input,CompressionMode.Decompress))using(var output=new MemoryStream())
                {
                    zip.CopyTo(output);if(output.Length>1048576)throw new InvalidDataException("Map marker runtime size limit.");
                    resource=new JavaScriptSerializer {MaxJsonLength=1048576}.Deserialize<NativeModule>(Encoding.UTF8.GetString(output.ToArray()));return resource;
                }
            }
        }
        // Attach static markers as a default rendering service without module slots or save trailers.
        internal static SharedHookRequest[] Attach(NativeBundle bundle,ref byte[] code,GameProfile profile,byte[] gameImage)
        {
#if !CONTENT_API
            return new SharedHookRequest[0];
#else
            var data=Resource();var service=new LoadedModule {Data=data,Code=Convert.FromBase64String(data.code)};
            // Reuse only verified signatures when checking the same executable again; rebind job locations each time.
            string hash=NativeRuntime.Hash(gameImage);
            lock(resolved)
            {
                LoadedModule cached;
                if(!resolved.TryGetValue(hash,out cached))
                {
                    cached=new LoadedModule {Data=data,Code=service.Code};
                    NativeExtensions.Resolve(cached,new Manifest {id=data.id,minimumLauncher="0.8.2",requiredFeatures=new[]{SharedHooks.Feature}},profile,gameImage);
                    if(resolved.Count>=16)resolved.Clear();resolved.Add(hash,cached);
                }
                service.Bindings=cached.Bindings;
                service.SharedHooks=cached.SharedHooks.Select(x=>new SharedHookRequest {Module=service,Definition=x.Definition,Address=x.Address,Original=x.Original}).ToArray();
            }
            int start=(code.Length+15)&~15;service.Offset=start;Array.Resize(ref code,start+service.Code.Length);Buffer.BlockCopy(service.Code,0,code,start,service.Code.Length);
            var rel=new List<NativeRelocation>(bundle.relocations);
            foreach(var symbol in data.symbols)bundle.symbols.Add("KKND.Markers::"+symbol.Key,start+symbol.Value);
            foreach(var link in data.links)
            {
                int at=start+link.offset;bool host=(link.importName ?? "").StartsWith("host_",StringComparison.Ordinal);
                long target=link.importName==null?bundle.codeBase+(long)start+link.target:host?service.Bindings[link.importName]:bundle.codeBase+(long)bundle.symbols[link.importName];
                NativeRuntime.Put(code,at,BitConverter.GetBytes(unchecked((uint)(target+link.addend-(link.kind==1?0:bundle.codeBase+(long)at)))));
                if(link.kind==1&&!host || link.kind!=1&&host)rel.Add(new NativeRelocation {offset=at,sign=link.kind==1?1:-1});
            }
            // Discard marker jobs first, preserving original initialization arguments; the network adapter preserves this call too.
            var bytes=new List<byte>(code);while(bytes.Count%16!=0)bytes.Add(0);int wrapper=bytes.Count;
            var emit=new SharedHooks.Emitter(bytes,rel,bundle.codeBase);emit.B(0x9c,0x60);
            emit.Relative(0xe8,bundle.codeBase+(uint)(start+data.symbols["mk_reset"]),false);emit.B(0x61,0x9d);
            emit.Relative(0xe9,bundle.codeBase+(uint)bundle.symbols["mt_reset"],false);
            int call=bundle.symbols["mc_reset_game"]+1;
            // The additional-unit runtime has one extra initialization call before standard map initialization.
            if(bundle.symbols.ContainsKey("cn_reset") && code[call]==0xe8 && call+5+BitConverter.ToInt32(code,call+1)==bundle.symbols["cn_reset"])call+=5;
            if(code[call]!=0xe8 || call+5+BitConverter.ToInt32(code,call+1)!=bundle.symbols["mt_reset"])throw new InvalidDataException("Map marker reset contract differs.");
            var value=BitConverter.GetBytes(wrapper-call-5);for(int i=0;i<4;i++)bytes[call+1+i]=value[i];
            // Attach only error reporting before shared Draw to avoid overlapping old mods' direct overlay hooks.
            while(bytes.Count%16!=0)bytes.Add(0);int notice=bytes.Count;
            emit.B(0x9c,0x60,0x6a,0x00);
            emit.Relative(0xe8,bundle.codeBase+(uint)(start+data.symbols["mk_notice"]),false);emit.B(0x83,0xc4,0x04,0x61,0x9d);
            emit.Relative(0xe9,bundle.codeBase+(uint)bundle.symbols["mc_draw_event"],false);
            int drawCall=bundle.symbols["mc_draw_hook"]+2;
            if(code[drawCall]!=0xe8 || drawCall+5+BitConverter.ToInt32(code,drawCall+1)!=bundle.symbols["mc_draw_event"])throw new InvalidDataException("Map marker draw contract differs.");
            value=BitConverter.GetBytes(notice-drawCall-5);for(int i=0;i<4;i++)bytes[drawCall+1+i]=value[i];
            code=bytes.ToArray();bundle.relocations=rel.ToArray();return service.SharedHooks;
#endif
        }
    }
}
