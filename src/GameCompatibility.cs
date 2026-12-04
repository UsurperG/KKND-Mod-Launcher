using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

namespace KKND.Mods
{
    public sealed class GamePattern
    {
        public string pattern { get; set; }
        public string mask { get; set; }
        public int delta { get; set; }
        public int readOffset { get; set; }
        public bool relative { get; set; }
    }
    public sealed class GameFamily
    {
        public string id { get; set; }
        public bool steam { get; set; }
        public Dictionary<string, GamePattern> patterns { get; set; }
        public NativeHook[] hooks { get; set; }
        public uint[] ignored { get; set; }
        public string saveContract { get; set; }
    }
    public sealed class GameReference
    {
        public int offset { get; set; }
        public int kind { get; set; }
        public uint address { get; set; }
        public int addend { get; set; }
    }

    public static class GameCompatibility
    {
        static readonly Dictionary<string,GameProfile> Resolved=new Dictionary<string,GameProfile>();
        // Hashes record identity; actual acceptance depends on unique code signatures and data structures.
        public static GameProfile Resolve(string filename, NativeBundle bundle, GameProfile known)
        {
            if (bundle.families == null || bundle.families.Length == 0)
            {
                if (known != null) return known;
                throw new InvalidDataException("게임 호환 자료가 없습니다.");
            }
            var raw = File.ReadAllBytes(filename);
            string digest=NativeRuntime.Hash(raw);
            string cacheKey=digest+":"+NativeRuntime.Hash(Convert.FromBase64String(bundle.code));
            GameProfile cached;
            lock(Resolved) if(Resolved.TryGetValue(cacheKey,out cached)) return cached;
            var image = new PeImage(raw);
            var failures = new List<string>();
            foreach (var family in bundle.families.Where(x => known == null || x.steam == known.steam))
            {
                try
                {
                    var addresses = new Dictionary<string, uint>();
                    foreach (var pair in family.patterns)
                    {
                        var rule = pair.Value;
                        uint match = image.Find(rule.pattern, rule.mask);
                        uint value = rule.readOffset < 0 ? checked((uint)((long)match + rule.delta)) :
                            rule.relative ? checked((uint)((long)match + rule.readOffset + image.I32(match + (uint)rule.readOffset) + rule.delta)) :
                            checked((uint)((long)image.U32(match + (uint)rule.readOffset) + rule.delta));
                        image.CheckAddress(value);
                        addresses.Add(pair.Key, value);
                    }
                    foreach (uint ignored in family.ignored) addresses[ignored.ToString()] = ignored;
                    // Verify rank-table semantics too, avoiding false matches with unrelated game data.
                    uint[] tables={0x4655c8,0x4655d8,0x4655e8,0x4655f8};
                    uint[][] rankValues={new uint[]{0,51,102},new uint[]{0,38,76},new uint[]{0,1200,600},new uint[]{0,10,20}};
                    for(int t=0;t<tables.Length;t++) for(int rank=0;rank<3;rank++)
                        if(image.U32(addresses[tables[t].ToString()]+(uint)(rank*4))!=rankValues[t][rank])
                            throw new InvalidDataException("기존 계급표의 의미가 다릅니다.");
                    uint table = addresses[0x46f2a8u.ToString()];
                    var costs = new int[79];
                    for (int i = 0; i < 79; i++)
                    {
                        uint row = table + (uint)(i * 100);
                        costs[i] = image.I32(row + 12);
                        int health = image.I32(row + 16), infantry = image.I32(row + 48);
                        if (costs[i] < 0 || costs[i] > 8388607 || health < 0 || health > 8388607 || !(infantry == 0 || infantry == 1))
                            throw new InvalidDataException("개체 능력치 구조가 다릅니다.");
                        uint turret=image.U32(row+68), weapon=image.U32(row+72);
                        if(turret!=0) image.CheckAddress(turret);
                        if(weapon!=0) image.CheckAddress(weapon);
                    }
                    var hooks = family.hooks.Select(x => new NativeHook { address = addresses[x.address.ToString()],
                        expected = BitConverter.ToString(image.Read(addresses[x.address.ToString()], NativeRuntime.Unhex(x.expected).Length)).Replace("-", "").ToLowerInvariant(),
                        target = x.target, kind = x.kind, replacement = x.replacement,owner=x.owner }).ToArray();
                    var result = new GameProfile { sha256 = digest, name = known == null ? "Compatible Xtreme " + family.id : known.name,
                        costs = costs, steam = family.steam, hooks = hooks, addresses = addresses, saveContract = family.saveContract,
                        knownHash = (bundle.profiles ?? new GameProfile[0]).Any(x => x.sha256 == digest) };
                    lock(Resolved) { if(Resolved.Count>=64) Resolved.Clear(); Resolved[cacheKey]=result; }
                    return result;
                }
                // Record edition-specific reasons for rejecting updates; never turn failed validation into permission to launch.
                catch (InvalidDataException error) { failures.Add(family.id + ": " + error.Message); }
                catch (OverflowException error) { failures.Add(family.id + ": " + error.Message); }
                catch (KeyNotFoundException error) { failures.Add(family.id + ": " + error.Message); }
            }
            throw new InvalidDataException("Required game code or unit data could not be verified. Update KKND Mod Launcher.\r\nSHA-256: " +
                digest + "\r\n" + String.Join("\r\n", failures));
        }

        internal sealed class PeImage
        {
            readonly byte[] raw;
            readonly uint imageBase;
            readonly int sections, count;
            readonly uint textRva;
            readonly int textOffset, textLength;
            public PeImage(byte[] bytes)
            {
                raw = bytes;
                if (raw.Length < 256 || raw[0] != 77 || raw[1] != 90) throw new InvalidDataException("Windows Xtreme 실행 파일이 아닙니다.");
                int pe = BitConverter.ToInt32(raw, 60);
                if (pe < 64 || pe > raw.Length - 256 || BitConverter.ToUInt32(raw, pe) != 0x4550 || BitConverter.ToUInt16(raw, pe + 4) != 0x14c)
                    throw new InvalidDataException("지원하지 않는 실행 형식입니다.");
                int optional = pe + 24;
                if (BitConverter.ToUInt16(raw, optional) != 0x10b || (BitConverter.ToUInt16(raw, optional + 70) & 0x40) != 0)
                    throw new InvalidDataException("지원하지 않는 로드 방식입니다.");
                imageBase = BitConverter.ToUInt32(raw, optional + 28);
                count = BitConverter.ToUInt16(raw, pe + 6);
                sections = optional + BitConverter.ToUInt16(raw, pe + 20);
                if (count < 1 || count > 96 || sections > raw.Length - count * 40) throw new InvalidDataException("섹션 표가 손상되었습니다.");
                for (int i = 0; i < count; i++)
                {
                    int at = sections + i * 40;
                    if (raw[at] == 46 && raw[at+1] == 116 && raw[at+2] == 101 && raw[at+3] == 120 && raw[at+4] == 116)
                    {
                        textRva = BitConverter.ToUInt32(raw, at + 12);
                        textLength = checked((int)BitConverter.ToUInt32(raw, at + 16));
                        textOffset = checked((int)BitConverter.ToUInt32(raw, at + 20));
                    }
                }
                if (textLength < 4096 || textOffset < 0 || textOffset > raw.Length - textLength) throw new InvalidDataException("게임 코드 구간이 없습니다.");
            }
            public void CheckAddress(uint address)
            {
                uint rva = address - imageBase;
                for (int i = 0; i < count; i++)
                {
                    int at = sections + i*40;
                    uint start = BitConverter.ToUInt32(raw, at+12), size = Math.Max(BitConverter.ToUInt32(raw,at+8),BitConverter.ToUInt32(raw,at+16));
                    if (rva >= start && rva-start < size) return;
                }
                throw new InvalidDataException("게임 참조가 메모리 구간 밖입니다.");
            }
            int Offset(uint address, int length)
            {
                uint rva = address - imageBase;
                for (int i = 0; i < count; i++)
                {
                    int at = sections+i*40;
                    uint start = BitConverter.ToUInt32(raw,at+12), size = BitConverter.ToUInt32(raw,at+16);
                    if (rva < start || rva-start > size || length > size-(rva-start)) continue;
                    long offset = BitConverter.ToUInt32(raw,at+20)+(long)(rva-start);
                    if (offset >= 0 && offset <= raw.Length-length) return (int)offset;
                }
                throw new InvalidDataException("게임 참조를 파일에서 읽을 수 없습니다.");
            }
            public byte[] Read(uint address,int length) { var value = new byte[length]; Buffer.BlockCopy(raw,Offset(address,length),value,0,length); return value; }
            public uint U32(uint address) { return BitConverter.ToUInt32(raw,Offset(address,4)); }
            public int I32(uint address) { return unchecked((int)U32(address)); }
            // Validate mod hook addresses against unique signatures and valid ranges in the original file too.
            public uint ResolveBinding(GamePattern rule)
            {
                if(rule==null || rule.pattern==null || rule.mask==null)throw new InvalidDataException("Missing native binding signature.");
                byte[] bytes=NativeRuntime.Unhex(rule.pattern),mask=NativeRuntime.Unhex(rule.mask);
                if(bytes.Length<8 || bytes.Length>256 || bytes.Length!=mask.Length || mask.Any(x=>x!=0 && x!=255) ||
                    rule.delta < -512 || rule.delta>512 || rule.readOffset < -1 || rule.readOffset>bytes.Length-4)
                    throw new InvalidDataException("Invalid native binding signature range.");
                uint match=Find(rule.pattern,rule.mask);
                uint result=rule.readOffset<0 ? checked((uint)((long)match+rule.delta)) : rule.relative ?
                    checked((uint)((long)match+rule.readOffset+I32(match+(uint)rule.readOffset)+rule.delta)) :
                    checked((uint)((long)U32(match+(uint)rule.readOffset)+rule.delta));
                CheckAddress(result);return result;
            }
            public uint Import(string dll,string name)
            {
                int optional=BitConverter.ToInt32(raw,60)+24;
                uint imports=BitConverter.ToUInt32(raw,optional+104);
                if(imports==0)throw new InvalidDataException("Missing game import table.");
                for(int row=0;row<256;row++)
                {
                    uint at=checked(imageBase+imports+(uint)(row*20));
                    uint lookup=U32(at),dllName=U32(at+12),iat=U32(at+16);
                    if(dllName==0)break;
                    if(!String.Equals(CString(checked(imageBase+dllName)),dll,StringComparison.OrdinalIgnoreCase))continue;
                    if(lookup==0)lookup=iat;
                    for(uint i=0;i<4096;i++)
                    {
                        uint item=U32(checked(imageBase+lookup+i*4));if(item==0)break;
                        if((item&0x80000000)==0 && CString(checked(imageBase+item+2))==name)return checked(imageBase+iat+i*4);
                    }
                }
                throw new InvalidDataException("Required game import is missing: "+dll+"!"+name);
            }
            string CString(uint address)
            {
                var bytes=new List<byte>();
                for(uint i=0;i<256;i++) { byte value=Read(checked(address+i),1)[0];if(value==0)return System.Text.Encoding.ASCII.GetString(bytes.ToArray());bytes.Add(value); }
                throw new InvalidDataException("Game import name is too long.");
            }
            public uint UniqueImportCall(uint import)
            {
                byte[] target=BitConverter.GetBytes(import);int found=-1;
                for(int i=textOffset;i<=textOffset+textLength-6;i++)
                    if(raw[i]==255 && raw[i+1]==21 && raw.Skip(i+2).Take(4).SequenceEqual(target))
                    { if(found>=0)throw new InvalidDataException("Ambiguous resource open call.");found=i; }
                if(found<0)throw new InvalidDataException("Resource open call was not found.");
                return imageBase+textRva+(uint)(found-textOffset);
            }
            public uint Find(string pattern,string mask)
            {
                byte[] data = NativeRuntime.Unhex(pattern), keep = NativeRuntime.Unhex(mask);
                if (data.Length < 8 || data.Length != keep.Length) throw new InvalidDataException("코드 서명이 올바르지 않습니다.");
                int anchor = Array.FindIndex(keep,x => x != 0), found = -1;
                if (anchor < 0) throw new InvalidDataException("빈 코드 서명입니다.");
                for (int offset = textOffset; offset <= textOffset+textLength-data.Length; offset++)
                {
                    if (raw[offset+anchor] != data[anchor]) continue;
                    bool match = true;
                    for (int j=0;j<data.Length;j++) if (keep[j] != 0 && raw[offset+j] != data[j]) { match=false; break; }
                    if (!match) continue;
                    if (found >= 0) throw new InvalidDataException("코드 서명이 중복됩니다.");
                    found = offset;
                }
                if (found < 0) throw new InvalidDataException("필수 코드 서명이 없습니다.");
                return imageBase+textRva+(uint)(found-textOffset);
            }
        }
    }
}
