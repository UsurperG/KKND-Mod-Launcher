using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    public sealed class ResourceOverride
    {
        public string source { get; set; }
        public string target { get; set; }
        public string sha256 { get; set; }
    }
    public sealed class ResolvedResource
    {
        public string Target, SourcePath, AbsoluteTarget, ModId, Sha256;
        public string[] Shadowed;
    }
    internal static class ResourceOverrides
    {
        static readonly Encoding Ansi=Encoding.GetEncoding(Encoding.Default.CodePage,EncoderFallback.ExceptionFallback,DecoderFallback.ExceptionFallback);
        public static string Relative(string value)
        {
            if(String.IsNullOrWhiteSpace(value) || value.Length>180 || value.Any(c=>c<32 || c>=127) ||
                value.IndexOfAny(new[]{':','*','?','"','<','>','|'})>=0)throw new InvalidDataException("Use a relative ASCII resource path.");
            string path=value.Replace('/','\\');
            foreach(string part in path.Split('\\'))
                if(part.Length==0 || part=="." || part==".." || part.EndsWith(".") || part.EndsWith(" ") ||
                    Regex.IsMatch(part,@"^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])(?:\.|$)",RegexOptions.IgnoreCase))
                    throw new InvalidDataException("Invalid resource path: "+value);
            return path;
        }
        public static string Contained(string root,string relative)
        {
            string basis=Path.GetFullPath(root).TrimEnd(Path.DirectorySeparatorChar)+Path.DirectorySeparatorChar;
            string full=Path.GetFullPath(Path.Combine(basis,Relative(relative)));
            if(!full.StartsWith(basis,StringComparison.OrdinalIgnoreCase))throw new InvalidDataException("Resource path leaves its mod folder.");
            string current=Path.GetFullPath(root);ModCatalog.RejectLink(current);
            foreach(string part in Relative(relative).Split('\\')) { current=Path.Combine(current,part);ModCatalog.RejectLink(current); }
            return full;
        }
        public static void Validate(Manifest manifest)
        {
            var files=manifest.files ?? new ResourceOverride[0];
            if(files.Length>512)throw new InvalidDataException(manifest.id+": too many resource overrides.");
            var targets=new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach(var file in files)
            {
                if(file==null)throw new InvalidDataException(manifest.id+": null resource entry.");
                Relative(file.source);string target=Relative(file.target);
                string first=target.Split('\\')[0],extension=Path.GetExtension(target).ToLowerInvariant();
                if(String.Equals(first,"Mods",StringComparison.OrdinalIgnoreCase) || first.StartsWith(".") ||
                    new[]{".exe",".dll",".asi",".com",".bat",".cmd",".ps1",".sav",".sve"}.Contains(extension) ||
                    String.Equals(Path.GetFileName(target),"save.lst",StringComparison.OrdinalIgnoreCase))
                    throw new InvalidDataException(manifest.id+": executable, launcher and save files cannot be resource overrides.");
                if(!targets.Add(target) || file.sha256==null || !Regex.IsMatch(file.sha256,"^[0-9a-f]{64}$"))
                    throw new InvalidDataException(manifest.id+": duplicate target or invalid resource SHA-256.");
            }
        }
        static byte[] PathBytes(string value)
        {
            byte[] result=Ansi.GetBytes(value+"\0");
            if(result.Length>260)throw new InvalidDataException("Resource path exceeds the game's 259-byte path limit: "+value);
            return result;
        }
        internal static string HashFile(string path)
        {
            if(!File.Exists(path))throw new InvalidDataException("Resource file is missing: "+path);
            if(new FileInfo(path).Length>536870912)throw new InvalidDataException("Resource file exceeds 512 MiB: "+path);
            using(var input=new FileStream(path,FileMode.Open,FileAccess.Read,FileShare.Read))
            using(var sha=SHA256.Create()) return BitConverter.ToString(sha.ComputeHash(input)).Replace("-","").ToLowerInvariant();
        }
        // Use files from later mods and include shadowed mods in the validation report.
        public static ResolvedResource[] Resolve(string root,ModEntry[] mods)
        {
            var chosen=new Dictionary<string,ResolvedResource>(StringComparer.OrdinalIgnoreCase);
            foreach(var entry in mods)
            foreach(var file in entry.Manifest.files ?? new ResourceOverride[0])
            {
                string target=Relative(file.target).ToLowerInvariant(),source=Contained(entry.Folder,file.source),absolute=Contained(root,target);
                PathBytes(source);PathBytes(absolute);
                if(HashFile(source)!=file.sha256)throw new InvalidDataException(entry.Manifest.id+": resource checksum mismatch: "+file.source);
                ResolvedResource previous;
                var shadowed=chosen.TryGetValue(target,out previous) ? previous.Shadowed.Concat(new[]{previous.ModId}).ToArray() : new string[0];
                chosen[target]=new ResolvedResource { Target=target,SourcePath=source,AbsoluteTarget=absolute,ModId=entry.Manifest.id,Sha256=file.sha256,Shadowed=shadowed };
            }
            if(chosen.Count>1024)throw new InvalidDataException("At most 1024 resource paths may be redirected.");
            return chosen.Values.OrderBy(x=>x.Target,StringComparer.Ordinal).ToArray();
        }
        public static void Recheck(ResolvedResource[] files)
        {
            foreach(var file in files ?? new ResolvedResource[0])
            {
                string path=file.SourcePath;
                for(string current=path;current!=null;current=Path.GetDirectoryName(current))ModCatalog.RejectLink(current);
                if(HashFile(path)!=file.Sha256)throw new InvalidDataException(file.ModId+": resource changed after preparation: "+file.Target);
            }
        }
        // Attach dedicated overlay code only when resource mods exist, preserving other configurations' shared runtime and save keys.
        public static void Attach(NativeBundle bundle,ref byte[] code,byte[] raw,ResolvedResource[] files)
        {
            if(files.Length==0)return;
            NativeBundle overlay;
            using(var resource=typeof(ResourceOverrides).Assembly.GetManifestResourceStream("KKND.Overlay"))
            {
                if(resource==null)throw new InvalidDataException("This launcher has no resource overlay runtime.");
                using(var zip=new GZipStream(resource,CompressionMode.Decompress))
                using(var reader=new StreamReader(zip,Encoding.UTF8))
                    overlay=new JavaScriptSerializer().Deserialize<NativeBundle>(reader.ReadToEnd());
            }
            var image=new GameCompatibility.PeImage(raw);
            uint create=image.Import("KERNEL32.dll","CreateFileA"),fullpath=image.Import("KERNEL32.dll","GetFullPathNameA");
            uint call=image.UniqueImportCall(create);
            var result=new List<byte>(code);while(result.Count%16!=0)result.Add(0);
            int start=result.Count;byte[] payload=Convert.FromBase64String(overlay.code);
            var relocations=new List<NativeRelocation>(bundle.relocations);
            foreach(var relocation in overlay.relocations)
            {
                uint value=BitConverter.ToUInt32(payload,relocation.offset);
                NativeRuntime.Put(payload,relocation.offset,BitConverter.GetBytes(unchecked((uint)(value+start*relocation.sign))));
                relocations.Add(new NativeRelocation { offset=start+relocation.offset,sign=relocation.sign });
            }
            NativeRuntime.Put(payload,overlay.symbols["ov_create_iat"],BitConverter.GetBytes(create));
            NativeRuntime.Put(payload,overlay.symbols["ov_fullpath_iat"],BitConverter.GetBytes(fullpath));
            NativeRuntime.Put(payload,overlay.symbols["ov_count"],BitConverter.GetBytes(files.Length));
            result.AddRange(payload);
            int table=result.Count;result.AddRange(new byte[files.Length*8]);
            for(int i=0;i<files.Length;i++)
            {
                int target=result.Count;result.AddRange(PathBytes(files[i].AbsoluteTarget));
                int source=result.Count;result.AddRange(PathBytes(files[i].SourcePath));
                WritePointer(result,table+i*8,bundle.codeBase+(uint)target,relocations);
                WritePointer(result,table+i*8+4,bundle.codeBase+(uint)source,relocations);
            }
            WritePointer(result,start+overlay.symbols["ov_table"],bundle.codeBase+(uint)table,relocations);
            if(result.Count>ExtensionPlatform.RuntimeLimit(bundle))throw new InvalidDataException("Combined runtime size limit.");
            code=result.ToArray();bundle.relocations=relocations.ToArray();
            bundle.symbols=new Dictionary<string,int>(bundle.symbols);
            foreach(var symbol in overlay.symbols)bundle.symbols.Add("loader."+symbol.Key,start+symbol.Value);
            bundle.hooks=bundle.hooks.Concat(new[]{new NativeHook { address=call,expected=BitConverter.ToString(image.Read(call,6)).Replace("-",""),
                kind="call",target=start+overlay.symbols["ov_open"],owner="KKND.Resources" }}).ToArray();
        }
        static void WritePointer(List<byte> bytes,int at,uint value,List<NativeRelocation> relocations)
        {
            byte[] pointer=BitConverter.GetBytes(value);for(int i=0;i<4;i++)bytes[at+i]=pointer[i];
            relocations.Add(new NativeRelocation { offset=at,sign=1 });
        }
    }
}
