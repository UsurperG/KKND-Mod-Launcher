using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

namespace KKND.Mods
{
    internal static class EditorFixedValues
    {
        static readonly string[] Roles={"player","ai","ally","neutral"};
        static int Group(int stat) {return stat>=14 && stat<=16 ? 1 : stat;}
        static string Key(RuleDefinition rule) {return rule.unitType+":"+Group(EditorStats.Index(rule.stat));}

        // Convert old additive and percentage rules to fixed values using the current edition's original bases.
        internal static Manifest Convert(Manifest source,EditorCatalog catalog)
        {
            ModCatalog.Validate(source);
            var result=UnitEditorStore.Clone(source);result.rules=result.rules ?? new RuleDefinition[0];
            var changed=new HashSet<string>(result.rules.Where(r=>r.operation!="set").Select(Key));
            if(changed.Count==0)return result;
            if(result.rules.Any(r=>!r.unitType.HasValue || r.unitType<0 || r.unitType>=catalog.Units.Count))
                throw new InvalidDataException("고정값 변환에는 현재 판본의 병종 ID가 필요합니다.");
            var basis=UnitEditorStore.Default();basis.rules=result.rules;
            var entry=new ModEntry("fixed-editor",basis,null) {Enabled=true};
            var converted=result.rules.Where(r=>!changed.Contains(Key(r))).ToList();
            foreach(var group in result.rules.Where(r=>changed.Contains(Key(r)))
                .Select(r=>new {Type=r.unitType.Value,Stat=Group(EditorStats.Index(r.stat))}).Distinct().OrderBy(x=>x.Type).ThenBy(x=>x.Stat))
            {
                // Split common damage percentages into three fixed values because damage types have different original bases.
                var stats=group.Stat==1 ? new[]{14,15,16} : new[]{group.Stat};
                foreach(int stat in stats)
                {
                    var values=new Dictionary<string,decimal>();
                    foreach(string role in Roles)
                    {
                        if(!basis.rules.Any(r=>r.unitType==group.Type && EditorStats.Matches(r.stat,stat) && EditorStats.OwnerMatches(r.owner,role)))continue;
                        var snapshot=new StatSnapshot(EditorStats.Names[stat],catalog.Units[group.Type].Values[stat],group.Type,role);
                        values.Add(role,ModifierEngine.Evaluate(snapshot,new[]{entry}).FinalValue);
                    }
                    if(values.Count==4 && values.Values.Distinct().Count()==1)
                    {Add(converted,group.Type,stat,"world",values[Roles[0]]);continue;}
                    if(values.ContainsKey("player") && values.ContainsKey("ai") && values["player"]==values["ai"])
                    {Add(converted,group.Type,stat,"all",values["player"]);values.Remove("player");values.Remove("ai");}
                    foreach(string role in Roles)if(values.ContainsKey(role))Add(converted,group.Type,stat,role,values[role]);
                }
            }
            result.rules=converted.ToArray();ModCatalog.Validate(result);return result;
        }
        static void Add(List<RuleDefinition> rules,int type,int stat,string owner,decimal value)
        {rules.Add(new RuleDefinition {unitType=type,stat=EditorStats.Names[stat],owner=owner,operation="set",value=value});}
    }
}
