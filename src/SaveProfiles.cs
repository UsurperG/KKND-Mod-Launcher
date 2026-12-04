using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    internal sealed class SaveProfileChoice
    {
        internal string Key, Identity;
        internal bool Reused;
        internal int OtherFolders;
    }

    internal static class SaveProfiles
    {
        // Compare save layouts rather than implementation hashes; increment the contract version when the layout changes.
        internal const string CoreContract="kknd-core-save2-triggers2-ai1";
        internal const string ContentContract="kknd-content-save1";
        static readonly string[] CoreHashes={
            "9e3fbb528647a5e906ec5917e099b70c5c1825a2b23801341fc2dc2e361c9630",
            "d092b0d022c3a4984851f8d1c6e525ecc9e1459a23bd3e150f60043ccab86c3c"};
        static readonly string[] ContentHashes={
            "d430f62c7ed5bf0bd186bce3295109be2efaae2abae7f9410deee7581090fe7c",
            "06ac64f230f9e87733a310a40b18416c72283d7a9347de548f232921eaceb73a"};
        static readonly string[] FogHashes={
            "d5921dd3ed8f366e53c389845f622c6543e2215cf01be522a5ce9db231c9dab4",
            "6a0f6693a315c2f3e5a08a6f6cf9378c003ac005d9e7aab4bfadcbf64f0af784"};
        const string AttackHash="5cfe3ad02bae7b10f3fa18e5cf2681a813a64f4129d35e610cf344aaf2e6a263";
        static JavaScriptSerializer Serializer(){return new JavaScriptSerializer {MaxJsonLength=4194304,RecursionLimit=64};}

        // Still compare mod hashes, rules, order, replacement data and game edition; do not merge unverified older contracts.
        internal static string Normalize(string identity,string coreHash,string contentHash)
        {
            var json=Serializer();
            return json.Serialize(NormalizeValue(json.DeserializeObject(identity),json,coreHash,contentHash,0));
        }
        static object NormalizeValue(object value,JavaScriptSerializer json,string coreHash,string contentHash,int depth)
        {
            if(depth>24)throw new InvalidDataException("Save profile nesting limit.");
            var map=value as IDictionary<string,object>;
            if(map!=null)
            {
                var result=new SortedDictionary<string,object>(StringComparer.Ordinal);
                object contractValue;map.TryGetValue("contract",out contractValue);string contract=contractValue as string;
                // The basis already includes external mods, rules and order; generated address lists are unrelated to saved data.
                if(contract==NativeExtensions.HookFeature && map.ContainsKey("basis"))
                {
                    object basis=map["basis"];if(basis is string)basis=json.DeserializeObject((string)basis);
                    return NormalizeValue(basis,json,coreHash,contentHash,depth+1);
                }
                foreach(var pair in map)
                {
                    object item=pair.Value;string text=item as string;
                    if(pair.Key=="basis" && text!=null)item=json.DeserializeObject(text);
                    if(pair.Key=="runtime" && text!=null && map.ContainsKey("mods") && map.ContainsKey("game") &&
                        (text==coreHash || CoreHashes.Contains(text)))item=CoreContract;
                    if(pair.Key=="runtime" && contract=="kknd-content-inherited-1" &&
                        (text==contentHash || ContentHashes.Contains(text)))item=ContentContract;
                    if(pair.Key=="fog" && contract=="kknd-builtin-fog-1" &&
                        (FogHashes.Contains(text) || BuiltinFog.Available && text==BuiltinFog.Identity))item="kknd1-fog-state1";
                    if(pair.Key=="attackMove" && contract=="kknd-builtin-attack-move-1" &&
                        (text==AttackHash || BuiltinAttackMove.Available && text==BuiltinAttackMove.Identity))item="kknd1-attack-move-state2";
                    result[pair.Key]=NormalizeValue(item,json,coreHash,contentHash,depth+1);
                }
                return result;
            }
            var list=value as IEnumerable;
            if(list!=null && !(value is string))return list.Cast<object>().Select(x=>NormalizeValue(x,json,coreHash,contentHash,depth+1)).ToArray();
            return value;
        }

        internal static SaveProfileChoice Resolve(string root,string identity,string coreHash,string contentHash)
        {
            string normalized=Normalize(identity,coreHash,contentHash);
            var result=new SaveProfileChoice {Identity=normalized,Key=NativeRuntime.Hash(Encoding.UTF8.GetBytes(normalized))};
            string loader=ModCatalog.DataPath(root),folder=Path.Combine(loader,"saves");
            ModCatalog.RejectLink(ModCatalog.ModsPath(root));ModCatalog.RejectLink(loader);ModCatalog.RejectLink(folder);
            if(!Directory.Exists(folder))return result;
            var matches=new List<Tuple<SaveProfileChoice,bool,bool,DateTime>>();
            foreach(string directory in Directory.GetDirectories(folder).OrderBy(x=>x,StringComparer.Ordinal))
            {
                if(!Regex.IsMatch(Path.GetFileName(directory),"^[0-9a-f]{32}$"))continue;
                try
                {
                    ModCatalog.RejectLink(directory);string file=Path.Combine(directory,"profile.json");ModCatalog.RejectLink(file);
                    if(!File.Exists(file) || new FileInfo(file).Length>4194304)continue;
                    string previous=File.ReadAllText(file,Encoding.UTF8),key=NativeRuntime.Hash(Encoding.UTF8.GetBytes(previous));
                    if(Path.GetFileName(directory)!=key.Substring(0,32) || Normalize(previous,coreHash,contentHash)!=normalized)continue;
                    string index=Path.Combine(directory,"save.lst");ModCatalog.RejectLink(index);
                    bool used=File.Exists(index) && new FileInfo(index).Length>0;
                    var choice=new SaveProfileChoice {Identity=previous,Key=key,Reused=true};
                    matches.Add(Tuple.Create(choice,used,previous.Contains(CoreHashes[0]),used?File.GetLastWriteTimeUtc(index):Directory.GetLastWriteTimeUtc(directory)));
                }
                catch(Exception error)
                {
                    // Preserve damaged or differently formatted old records, excluding them only from reuse candidates.
                    if(!(error is IOException || error is UnauthorizedAccessException || error is ArgumentException || error is InvalidCastException || error is InvalidOperationException))throw;
                }
            }
            // Prefer an older folder containing actual saves; if both contain saves, return to the pre-update folder without moving files.
            if(matches.Count==0)return result;
            result=matches.OrderByDescending(x=>x.Item2).ThenByDescending(x=>x.Item3).ThenByDescending(x=>x.Item4).First().Item1;
            result.OtherFolders=matches.Count-1;return result;
        }
    }
}
