using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

namespace KKND.Mods
{
    public sealed class SharedHook
    {
        public string binding { get; set; }
        public int offset { get; set; }
        public string expected { get; set; }
        public string kind { get; set; }
        public int stackBytes { get; set; }
        public bool calleePops { get; set; }
        public string policy { get; set; }
        public string before { get; set; }
        public string after { get; set; }
    }
    public sealed class SharedHookPlan
    {
        public uint Address { get; set; }
        public string Kind { get; set; }
        public string Policy { get; set; }
        public string[] Members { get; set; }
    }
    internal sealed class SharedHookRequest
    {
        internal LoadedModule Module;
        internal SharedHook Definition;
        internal uint Address, Original;
    }
    internal static class SharedHooks
    {
        internal const string Feature="hooks.shared.v1";
        internal const int Locals=128;

        // Shared hooks declare original-call and result-combination contracts; they do not automatically replicate arbitrary existing branches.
        internal static void Resolve(LoadedModule module,Manifest manifest,GameCompatibility.PeImage image)
        {
            var definitions=module.Data.sharedHooks ?? new SharedHook[0];
            if(definitions.Length>128)throw new InvalidDataException(manifest.id+": too many shared hooks.");
            if(definitions.Length>0)Require(manifest,module.Data,Feature);
            var requests=new List<SharedHookRequest>();
            foreach(var h in definitions)
            {
                if(h==null || h.binding==null || !module.Bindings.ContainsKey(h.binding) || h.offset < -512 || h.offset>512 ||
                    h.expected==null || h.expected.Length>128 || h.stackBytes<0 || h.stackBytes>64 || h.stackBytes%4!=0 ||
                    !(h.policy=="observe" || h.policy=="all" || h.policy=="pipeline" || h.policy=="guard") ||
                    h.before==null && h.after==null ||
                    new[]{h.before,h.after}.Any(x=>x!=null && !module.Data.symbols.ContainsKey(x)))
                    throw new InvalidDataException(manifest.id+": invalid shared hook contract.");
                byte[] expected=NativeRuntime.Unhex(h.expected);
                uint address=checked((uint)((long)module.Bindings[h.binding]+h.offset));
                if(!image.Read(address,expected.Length).SequenceEqual(expected))
                    throw new InvalidDataException(manifest.id+": shared hook original bytes differ at "+address.ToString("x8"));
                uint original=0;
                if(h.kind=="call")
                {
                    if(expected.Length!=5 || expected[0]!=0xe8)throw new InvalidDataException("Shared calls require one direct E8 instruction.");
                    original=unchecked(address+5+(uint)BitConverter.ToInt32(expected,1));image.CheckAddress(original);
                }
                else if(h.kind!="inline" || !InlineInstruction(expected) || h.policy!="observe" || h.stackBytes!=0 || h.calleePops || h.after!=null)
                    throw new InvalidDataException("Shared inline observers require one supported MOV instruction and a before callback.");
                requests.Add(new SharedHookRequest { Module=module,Definition=h,Address=address,Original=original });
            }
            module.SharedHooks=requests.ToArray();
        }
        internal static void Require(Manifest manifest,NativeModule data,string feature)
        {
            Version version;
            if(data.abiVersion!=4 || !(manifest.requiredFeatures ?? new string[0]).Contains(feature) ||
                !(data.capabilities ?? new string[0]).Contains(feature) || !Version.TryParse(manifest.minimumLauncher,out version) || version<new Version(0,7,11))
                throw new InvalidDataException(manifest.id+": "+feature+" requires ABI 4, capabilities, requiredFeatures and minimumLauncher 0.7.11.");
        }
        // Replay only instructions without relative branches or stack changes; use explicit call sites for the rest.
        internal static bool InlineInstruction(byte[] bytes)
        {
            return bytes.Length==6 && bytes[0]==0x8b && (bytes[1]&0xc7)==5 && ((bytes[1]>>3)&7)!=4 ||
                   bytes.Length==5 && bytes[0]>=0xb8 && bytes[0]<=0xbf && bytes[0]!=0xbc;
        }
        internal static SharedHookPlan[] Attach(NativeBundle bundle,ref byte[] code,IEnumerable<SharedHookRequest> source)
        {
            var requests=source.ToArray();
            if(requests.Length==0)return new SharedHookPlan[0];
            if(requests.Length>512)throw new InvalidDataException("Too many shared hook subscribers.");
            var bytes=new List<byte>(code);var relocations=new List<NativeRelocation>(bundle.relocations);
            var hooks=new List<NativeHook>(bundle.hooks);var plans=new List<SharedHookPlan>();
            // Preserve user mod order and report all conflicting contracts at the same address before launch.
            foreach(var group in requests.GroupBy(x=>x.Address))
            {
                var first=group.First();var d=first.Definition;byte[] expected=NativeRuntime.Unhex(d.expected);
                if(group.Any(x=>x.Definition.kind!=d.kind || x.Definition.stackBytes!=d.stackBytes || x.Definition.calleePops!=d.calleePops ||
                    x.Definition.policy!=d.policy || !NativeRuntime.Unhex(x.Definition.expected).SequenceEqual(expected)))
                    throw new InvalidDataException("Shared hook contracts disagree at "+group.Key.ToString("x8")+": "+String.Join(", ",group.Select(x=>x.Module.Data.id)));
                // Build complete hook candidates even when overlapping direct replacements, then choose one through shared priority resolution.
                // Do not preemptively reject external replacements merely because a hook supplies default input or display behavior.
                while(bytes.Count%16!=0)bytes.Add(0);
                var emitter=new Emitter(bytes,relocations,bundle.codeBase);int start=bytes.Count;
                Emit(emitter,group.ToArray(),bundle.codeBase);
                hooks.Add(new NativeHook {address=group.Key,expected=d.expected,kind=d.kind=="call" ? "call" : "jump",target=start,owner="KKND.Shared"});
                plans.Add(new SharedHookPlan {Address=group.Key,Kind=d.kind,Policy=d.policy,Members=group.Select(x=>x.Module.Data.id).ToArray()});
            }
            if(bytes.Count>ExtensionPlatform.RuntimeLimit(bundle))throw new InvalidDataException("Shared runtime size limit.");
            code=bytes.ToArray();bundle.relocations=relocations.ToArray();bundle.hooks=hooks.ToArray();return plans.ToArray();
        }

        // Keep context on each call's stack and recopy it per receiver to isolate reentry and temporary writes between mods.
        static void Emit(Emitter e,SharedHookRequest[] requests,uint codeBase)
        {
            var first=requests[0];var d=first.Definition;
            e.B(0x9c,0x60,0x89,0xe5); // pushfd, pushad, mov ebp,esp
            e.B(0x81,0xec);e.I(Locals);
            e.B(0xc7,0x45,0xfc);e.I(1); // guard allowed
            e.B(0xc7,0x45,0xf8);e.I(0); // original called
            e.B(0x8b,0x45,0x1c,0x89,0x45,0xf4);
            foreach(var r in requests.Where(x=>x.Definition.before!=null))
            {
                Callback(e,r,r.Definition.before,d.stackBytes,codeBase);
                if(d.policy=="guard") { e.B(0x85,0xc0);int yes=e.Jcc(0x85);e.B(0xc7,0x45,0xfc);e.I(0);e.Patch(yes); }
            }
            if(d.kind=="inline")
            {
                e.B(0x89,0xec,0x61,0x9d);e.B(NativeRuntime.Unhex(d.expected));e.Relative(0xe9,first.Address+(uint)NativeRuntime.Unhex(d.expected).Length,true);return;
            }
            int denied=-1,after=-1;
            if(d.policy=="guard") {e.B(0x83,0x7d,0xfc,0);denied=e.Jcc(0x84);}
            // Copy original stack arguments and call exactly once with the original registers and flags.
            if(d.stackBytes>0)
            {
                e.B(0x83,0xec,(byte)d.stackBytes,0x89,0xe7,0x8d,0x75,0x28,0xb9);e.I(d.stackBytes/4);e.B(0xfc,0xf3,0xa5);
            }
            e.B(0x83,0xec,36,0x89,0xe7,0x89,0xee,0xb9);e.I(9);e.B(0xfc,0xf3,0xa5,0x61,0x9d);
            e.Relative(0xe8,first.Original,true);
            if(!d.calleePops && d.stackBytes>0)e.B(0x8d,0x64,0x24,(byte)d.stackBytes);
            e.B(0x9c,0x60,0x8d,0xac,0x24);e.I(Locals+36);
            e.B(0x89,0xe6,0x89,0xef,0xb9);e.I(9);e.B(0xfc,0xf3,0xa5);
            e.B(0x8d,0xa5);e.I(-Locals);
            e.B(0x8b,0x45,0x1c,0x89,0x45,0xf4,0xc7,0x45,0xf8);e.I(1);
            if(denied>=0)
            {
                after=e.Jump();e.Patch(denied);
                e.B(0xc7,0x45,0x1c);e.I(0);e.B(0xc7,0x45,0xf4);e.I(0);e.Patch(after);
            }
            foreach(var r in requests.Where(x=>x.Definition.after!=null))
            {
                Callback(e,r,r.Definition.after,d.stackBytes,codeBase);
                if(d.policy=="pipeline")e.B(0x89,0x45,0x1c);
                if(d.policy=="all")
                {
                    e.B(0x85,0xc0,0x0f,0x95,0xc0,0x83,0x7d,0x1c,0,0x0f,0x95,0xc1,0x20,0xc8,0x0f,0xb6,0xc0,0x89,0x45,0x1c);
                }
            }
            e.B(0x89,0xec,0x61,0x9d);
            if(d.calleePops && d.stackBytes>0)e.B(0xc2,(byte)d.stackBytes,0);else e.B(0xc3);
        }
        static void Callback(Emitter e,SharedHookRequest request,string symbol,int stackBytes,uint codeBase)
        {
            e.B(0x89,0xee,0x8d,0xbd);e.I(-Locals);e.B(0xb9);e.I(9);e.B(0xfc,0xf3,0xa5);
            e.B(0x8b,0x45,0xf4,0xab,0x8b,0x45,0xf8,0xab,0xb8);e.I(stackBytes/4);e.B(0xab);
            // Write argument copies only into context, leaving original call arguments unchanged.
            e.B(0x8d,0x75,0x28,0xb9);e.I(stackBytes/4);e.B(0xf3,0xa5);
            e.B(0x8d,0x85);e.I(-Locals);e.B(0x50);
            e.Relative(0xe8,codeBase+(uint)(request.Module.Offset+request.Module.Data.symbols[symbol]),false);
            e.B(0x83,0xc4,4);
        }
        internal sealed class Emitter
        {
            readonly List<byte> bytes;readonly List<NativeRelocation> relocations;readonly uint codeBase;
            internal Emitter(List<byte> data,List<NativeRelocation> links,uint basis){bytes=data;relocations=links;codeBase=basis;}
            internal void B(params byte[] values){bytes.AddRange(values);}
            internal void I(int value){B(BitConverter.GetBytes(value));}
            internal void Relative(byte instruction,uint target,bool host)
            {
                B(instruction);int at=bytes.Count;I(unchecked((int)(target-codeBase-(uint)at-4)));
                if(host)relocations.Add(new NativeRelocation {offset=at,sign=-1});
            }
            internal int Jcc(byte kind){B(0x0f,kind);int at=bytes.Count;I(0);return at;}
            internal int Jump(){B(0xe9);int at=bytes.Count;I(0);return at;}
            internal void Patch(int at){var value=BitConverter.GetBytes(bytes.Count-at-4);for(int i=0;i<4;i++)bytes[at+i]=value[i];}
        }
    }
}
