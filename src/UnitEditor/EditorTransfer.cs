using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    public sealed class UnitEditorTransfer
    {
        public string format { get; set; }
        public int schemaVersion { get; set; }
        public string gameFamily { get; set; }
        public RuleDefinition[] rules { get; set; }
    }

    internal static class EditorTransfer
    {
        internal const string Format="kknd-unit-editor";
        internal const int SizeLimit=262144;
        static JavaScriptSerializer Json()
        {return new JavaScriptSerializer {MaxJsonLength=SizeLimit,RecursionLimit=32};}

        // Accept only rules representable in the editor, rejecting hidden rules and invalid unit types.
        internal static void Validate(RuleDefinition[] rules,EditorCatalog catalog)
        {
            if(rules==null)throw new InvalidDataException("유닛 편집 데이터에 규칙 목록이 없습니다.");
            var candidate=UnitEditorStore.Default();candidate.rules=rules;ModCatalog.Validate(candidate);
            var keys=new HashSet<string>();
            foreach(var rule in rules)
            {
                int stat=EditorStats.Index(rule.stat);
                if(!rule.unitType.HasValue || rule.unitType<0 || rule.unitType>=catalog.Units.Count || stat<0 ||
                    !catalog.Units[rule.unitType.Value].Supports(stat))
                    throw new InvalidDataException("해당 병종에서 편집할 수 없는 항목입니다: "+rule.stat+" / "+rule.unitType);
                if(rule.operation=="set" && (rule.value<EditorStats.Minimum[stat] || rule.value>EditorStats.Maximum[stat]))
                    throw new InvalidDataException("허용 범위를 벗어난 편집값입니다: "+rule.stat);
                string key=rule.unitType+"|"+rule.stat+"|"+(rule.owner ?? "all");
                if(!keys.Add(key))throw new InvalidDataException("같은 병종과 적용 대상의 능력치가 중복되어 있습니다: "+rule.stat);
            }
        }

        // Atomically export all edited values to a separate file, excluding mod identity and enabled state.
        internal static void Write(string path,Manifest draft,EditorCatalog catalog)
        {
            Validate(draft.rules,catalog);var fixedDraft=EditorFixedValues.Convert(draft,catalog);Validate(fixedDraft.rules,catalog);
            if(!String.Equals(Path.GetExtension(path),".json",StringComparison.OrdinalIgnoreCase))
                throw new InvalidDataException("내보내기 파일은 .kkndunits.json 또는 .json 확장자를 사용하세요.");
            if(String.Equals(Path.GetFileName(path),"mod.json",StringComparison.OrdinalIgnoreCase))
                throw new InvalidDataException("내보내기는 mod.json과 다른 파일 이름을 사용하세요.");
            var data=new UnitEditorTransfer {format=Format,schemaVersion=1,
                gameFamily=catalog.Profile.steam ? "steam" : "retail",rules=fixedDraft.rules};
            byte[] bytes=new UTF8Encoding(false).GetBytes(Json().Serialize(data));
            if(bytes.Length>SizeLimit)throw new InvalidDataException("유닛 편집 파일은 최대 256 KiB입니다.");
            NativeRuntime.AtomicWrite(Path.GetFullPath(path),bytes);
        }

        // Validate the whole file before returning so failed reads leave current edited values unchanged.
        internal static UnitEditorTransfer Read(string path,EditorCatalog catalog)
        {
            ModCatalog.RejectLink(path);
            UnitEditorTransfer data;
            using(var stream=new FileStream(path,FileMode.Open,FileAccess.Read,FileShare.Read))
            {
                if(stream.Length<1 || stream.Length>SizeLimit)throw new InvalidDataException("유닛 편집 파일은 1바이트 이상 256 KiB 이하여야 합니다.");
                try
                {
                    using(var reader=new StreamReader(stream,new UTF8Encoding(false,true)))
                        data=Json().Deserialize<UnitEditorTransfer>(reader.ReadToEnd());
                }
                catch(ArgumentException error){throw new InvalidDataException("유닛 편집 파일의 JSON 형식이 올바르지 않습니다.",error);}
                catch(InvalidOperationException error){throw new InvalidDataException("유닛 편집 파일의 JSON 형식이 올바르지 않습니다.",error);}
            }
            if(data==null || data.format!=Format || data.schemaVersion!=1 || !(data.gameFamily=="steam" || data.gameFamily=="retail"))
                throw new InvalidDataException("지원하지 않는 유닛 편집 파일입니다. 내보내기로 만든 파일을 선택하세요.");
            Validate(data.rules,catalog);
            var candidate=UnitEditorStore.Default();candidate.rules=data.rules;
            data.rules=EditorFixedValues.Convert(candidate,catalog).rules;Validate(data.rules,catalog);
            return data;
        }
    }
}
