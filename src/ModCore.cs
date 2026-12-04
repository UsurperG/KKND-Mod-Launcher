using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    public sealed class RuleDefinition
    {
        public string stat { get; set; }
        public string operation { get; set; }
        public decimal value { get; set; }
        public int? unitType { get; set; }
        public string owner { get; set; }
    }

    public sealed class Manifest
    {
        public int schemaVersion { get; set; }
        public string id { get; set; }
        public string name { get; set; }
        public string version { get; set; }
        public string description { get; set; }
        public string multiplayer { get; set; }
        public string runtime { get; set; }
        public string editor { get; set; }
        public bool? editorEnabled { get; set; }
        public string minimumLauncher { get; set; }
        public string module { get; set; }
        public string moduleSha256 { get; set; }
        public string[] requires { get; set; }
        public Dictionary<string, string> dependencies { get; set; }
        public string[] conflicts { get; set; }
        public string[] loadAfter { get; set; }
        public string[] loadBefore { get; set; }
        public string[] requiredFeatures { get; set; }
        public string[] gameFamilies { get; set; }
        public object mapHudTop { get; set; }
        public ResourceOverride[] files { get; set; }
        public RuleDefinition[] rules { get; set; }
        public UnitRegistration[] units { get; set; }
        public FactionRegistration[] factions { get; set; }
        public FactionAssignment[] factionAssignments { get; set; }
    }

    public sealed class Selection
    {
        public string id { get; set; }
        public bool enabled { get; set; }
    }

    public sealed class Settings
    {
        public int schemaVersion { get; set; }
        public Selection[] mods { get; set; }
    }

    public sealed class ModEntry
    {
        public string Folder { get; private set; }
        public Manifest Manifest { get; private set; }
        public string Error { get; internal set; }
        public bool Enabled { get; set; }
        internal string MultiplayerRestriction { get; set; }
        internal bool MultiplayerChecked { get; set; }
        internal NativeModule MultiplayerModule { get; set; }
        public string Name { get { return Manifest == null ? Path.GetFileName(Folder) : Manifest.name; } }
        internal ModEntry(string folder, Manifest manifest, string error)
        { Folder = folder; Manifest = manifest; Error = error; }
    }

    public static class ModCatalog
    {
        static readonly Regex IdPattern = new Regex("^[a-z0-9][a-z0-9._-]{0,63}$");
        public static bool IsId(string id) { return id != null && IdPattern.IsMatch(id); }

        // Validate manifest values and ranges without executing arbitrary code or external paths.
        public static void Validate(Manifest m)
        {
            if (m == null || !(m.schemaVersion == 1 || m.schemaVersion == 2)) throw new InvalidDataException("지원하지 않는 모드 형식입니다.");
            MultiplayerCompatibility.Validate(m);
            if (m.editor != null && m.editor != "unit-editor-v1") throw new InvalidDataException("지원하지 않는 편집 화면입니다.");
            Version minimum;
            if (m.minimumLauncher != null && (!Version.TryParse(m.minimumLauncher,out minimum) || minimum > typeof(Program).Assembly.GetName().Version))
                throw new InvalidDataException("더 새로운 런처가 필요한 모드입니다.");
            if (!IsId(m.id) || String.IsNullOrWhiteSpace(m.name) || m.name.Length > 120 ||
                String.IsNullOrWhiteSpace(m.version) || m.version.Length > 60)
                throw new InvalidDataException("모드 ID, 이름 또는 버전을 확인하세요.");
            if (m.runtime != null && m.runtime != "native-v1")
                throw new InvalidDataException("지원하지 않는 모드 런타임입니다. 이전 내장 성장 모드는 외부 모듈 배포본으로 교체하세요.");
            if (m.runtime == "native-v1" ? m.module == null || !Regex.IsMatch(m.module, "^[a-zA-Z0-9][a-zA-Z0-9._-]{0,79}\\.kmod$") ||
                m.moduleSha256 == null || !Regex.IsMatch(m.moduleSha256, "^[0-9a-f]{64}$") : m.module != null || m.moduleSha256 != null)
                throw new InvalidDataException("외부 모듈 파일명과 SHA-256을 확인하세요.");
            var dependencies = m.requires ?? new string[0];
            if (dependencies.Length > 64 || dependencies.Any(x => !IsId(x) || x == m.id) ||
                dependencies.Distinct(StringComparer.OrdinalIgnoreCase).Count() != dependencies.Length)
                throw new InvalidDataException("필수 모드 목록이 올바르지 않습니다.");
            ModPolicy.Validate(m);
            ContentRegistry.Validate(m);
            var rules = m.rules ?? new RuleDefinition[0];
            if (rules.Length > 1024) throw new InvalidDataException("한 모드는 최대 1,024개 규칙을 사용할 수 있습니다.");
            foreach (var r in rules)
            {
                if (r == null || AggregationRules.Find(r.stat) == null ||
                    !(r.operation == "add" || r.operation == "addPercent" || r.operation == "set"))
                    throw new InvalidDataException("지원하지 않는 능력치 또는 보정 방식입니다.");
                if (AggregationRules.Find(r.stat).IsChance && r.operation == "addPercent")
                    throw new InvalidDataException("확률 증가는 add를 사용하세요. 값 5는 5%p 증가입니다.");
                if (r.value < -1000000m || r.value > (m.schemaVersion == 2 && r.operation == "set" ? 8388607m : 1000000m) ||
                    Decimal.Round(r.value, 4) != r.value ||
                    (r.operation == "set" && r.value < 0) || r.unitType < 0 || r.unitType > 255 ||
                    !(r.owner == null || r.owner == "all" || r.owner == "player" || r.owner == "ai" ||
                        m.schemaVersion == 2 && (r.owner == "world" || r.owner == "ally" || r.owner == "neutral")))
                    throw new InvalidDataException("보정값, 병종 또는 소유자 범위를 확인하세요.");
                if (EditorStats.Index(r.stat)>=6 && m.schemaVersion!=2) throw new InvalidDataException("추가 능력치는 schemaVersion 2가 필요합니다.");
                if (r.stat=="unit.requiredTier" && (!r.unitType.HasValue ||
                    r.operation!="set" || r.value<1 || r.value>5 || Decimal.Truncate(r.value)!=r.value))
                    throw new InvalidDataException("생산 티어는 특정 병종에 1~5 정수 고정값으로 지정하세요.");
                if(r.stat=="unit.requiredTier" && r.owner!="player" &&
                    (!Version.TryParse(m.minimumLauncher,out minimum) || minimum<new Version(0,7,2)))
                    throw new InvalidDataException("플레이어 이외 대상의 생산 티어는 런처 0.7.2 이상이 필요합니다.");
            }
        }

        public static string ModsPath(string gameRoot) { return Path.Combine(Path.GetFullPath(gameRoot), "Mods"); }
        public static string DataPath(string gameRoot) { return Path.Combine(ModsPath(gameRoot), "_loader"); }

        // Restrict managed paths so following linked folders cannot write into the original game or other directories.
        internal static void RejectLink(string path)
        {
            if ((File.Exists(path) || Directory.Exists(path)) &&
                (File.GetAttributes(path) & FileAttributes.ReparsePoint) != 0)
                throw new IOException("연결 파일 또는 연결 폴더는 사용할 수 없습니다: " + Path.GetFileName(path));
        }

        internal static T ReadJson<T>(string path)
        {
            RejectLink(path);
            if (new FileInfo(path).Length > 262144) throw new InvalidDataException("설정 파일이 너무 큽니다.");
            return new JavaScriptSerializer { MaxJsonLength = 262144, RecursionLimit = 32 }
                .Deserialize<T>(File.ReadAllText(path, Encoding.UTF8));
        }

        public static List<ModEntry> Discover(string gameRoot)
        {
            string root = ModsPath(gameRoot);
            RejectLink(root);
            var entries = new List<ModEntry>();
            if (!Directory.Exists(root)) return entries;
            foreach (string folder in Directory.GetDirectories(root).OrderBy(x => x, StringComparer.OrdinalIgnoreCase))
            {
                if (String.Equals(Path.GetFileName(folder), "_loader", StringComparison.OrdinalIgnoreCase)) continue;
                try
                {
                    RejectLink(folder);
                    string manifestPath=Path.Combine(folder,"mod.json");
                    // Exclude data and backup folders from mod discovery while still reporting damaged actual manifests.
                    if(!File.Exists(manifestPath) && !Directory.Exists(manifestPath))continue;
                    var manifest = ReadJson<Manifest>(manifestPath);
                    // Replace old standalone modules with built-in features without deleting their folders.
                    if(BuiltinGameplay.Replaces(manifest))continue;
                    Validate(manifest);
                    var entry=new ModEntry(folder,manifest,null);
                    if (manifest.runtime == "native-v1") {
                        entry.MultiplayerModule=NativeModules.ReadData(NativeModules.ReadFile(folder,manifest),manifest);
                        entry.MultiplayerRestriction=MultiplayerCompatibility.NativeRestriction(entry.MultiplayerModule,manifest);
                        entry.MultiplayerChecked=true;
                    }
                    entries.Add(entry);
                }
                catch (Exception error)
                { entries.Add(new ModEntry(folder, null, error.Message)); }
            }
            foreach (var group in entries.Where(x => x.Manifest != null).GroupBy(x => x.Manifest.id, StringComparer.OrdinalIgnoreCase))
                if (group.Count() > 1) foreach (var entry in group) entry.Error = "모드 ID가 중복됩니다: " + group.Key;
            return entries;
        }

        public static List<ModEntry> LoadOrdered(string gameRoot)
        {
            var entries = Discover(gameRoot);
            RejectLink(DataPath(gameRoot));
            string file = Path.Combine(DataPath(gameRoot), "settings.json");
            if (!File.Exists(file)) return entries;
            var settings = ReadJson<Settings>(file);
            if (settings == null || settings.schemaVersion != 1 || settings.mods == null ||
                settings.mods.Any(x => x == null || !IsId(x.id)) ||
                settings.mods.Select(x => x.id).Distinct(StringComparer.OrdinalIgnoreCase).Count() != settings.mods.Length)
                throw new InvalidDataException("모드 순서 설정이 손상되었습니다. Mods/_loader/settings.json을 확인하세요.");
            var result = new List<ModEntry>();
            foreach (var selection in settings.mods)
            {
                var entry = entries.FirstOrDefault(x => x.Error == null && x.Manifest.id == selection.id);
                if (entry == null) continue;
                entry.Enabled = selection.enabled;
                result.Add(entry);
                entries.Remove(entry);
            }
            result.AddRange(entries);
            return result;
        }

        // Preserve the user's top-to-bottom order and replace configuration only with a complete file.
        public static void SaveOrder(string gameRoot, IEnumerable<ModEntry> entries)
        {
            string mods = ModsPath(gameRoot), data = DataPath(gameRoot);
            RejectLink(mods); RejectLink(data);
            Directory.CreateDirectory(data);
            string target = Path.Combine(data, "settings.json");
            RejectLink(target);
            var state = new Settings { schemaVersion = 1, mods = entries.Where(x => x.Error == null)
                .Select(x => new Selection { id = x.Manifest.id, enabled = x.Enabled }).ToArray() };
            string staging = Path.Combine(data, Guid.NewGuid().ToString("N") + ".tmp");
            try
            {
                var bytes = new UTF8Encoding(false).GetBytes(new JavaScriptSerializer().Serialize(state));
                using (var stream = new FileStream(staging, FileMode.CreateNew, FileAccess.Write))
                { stream.Write(bytes, 0, bytes.Length); stream.Flush(true); }
                if (File.Exists(target)) File.Replace(staging, target, null);
                else File.Move(staging, target);
            }
            finally { if (File.Exists(staging)) File.Delete(staging); }
        }

        public static void ValidateSelection(IEnumerable<ModEntry> entries)
        {
            var active = entries.Where(x => x.Enabled && !BuiltinGameplay.Replaces(x.Manifest)).ToArray();
            if (active.Length > 32) throw new InvalidDataException("동시에 최대 32개 모드를 사용할 수 있습니다.");
            var ids = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (var entry in active)
            {
                if (entry.Error != null) throw new InvalidDataException(entry.Error);
                Validate(entry.Manifest);
                if (!ids.Add(entry.Manifest.id)) throw new InvalidDataException("같은 모드를 두 번 적용할 수 없습니다.");
            }
            var graph = active.ToDictionary(x => x.Manifest.id, x => x.Manifest.requires ?? new string[0]);
            foreach(string id in BuiltinGameplay.Ids)graph[id]=new string[0];
            var visited = new HashSet<string>();
            var visiting = new HashSet<string>();
            foreach (var id in ids) Visit(id, graph, visited, visiting);
            ModPolicy.ValidateSelection(active);
        }

        static void Visit(string id, IDictionary<string, string[]> graph, ISet<string> visited, ISet<string> visiting)
        {
            if (visited.Contains(id)) return;
            if (!graph.ContainsKey(id)) throw new InvalidDataException("필수 모드를 켜세요: " + id);
            if (!visiting.Add(id)) throw new InvalidDataException("필수 모드가 서로 순환 참조합니다: " + id);
            foreach (var dependency in graph[id]) Visit(dependency, graph, visited, visiting);
            visiting.Remove(id); visited.Add(id);
        }
    }

    // Every mod receives the same read-only base values, not another mod's result.
    public sealed class StatSnapshot
    {
        public string Stat { get; private set; }
        public decimal BaseValue { get; private set; }
        public decimal OriginalValue { get; private set; }
        public int UnitType { get; private set; }
        public string Owner { get; private set; }
        public StatSnapshot(string stat, decimal value, int unitType, string owner, decimal? originalValue = null)
        {
            if (AggregationRules.Find(stat) == null ||
                value < 0 || value > 2147483647m || unitType < 0 || unitType > 255 ||
                !(owner == "player" || owner == "ai" || owner == "ally" || owner == "neutral")) throw new ArgumentException("Invalid base snapshot.");
            if (originalValue < 0 || originalValue > Int32.MaxValue) throw new ArgumentException("Invalid original result.");
            Stat = stat; BaseValue = value; UnitType = unitType; Owner = owner;
            OriginalValue = originalValue ?? value;
        }
    }

    public sealed class Contribution
    {
        public string ModId { get; private set; }
        public string Operation { get; private set; }
        public decimal Value { get; private set; }
        public decimal BaseValue { get; private set; }
        internal Contribution(string id, string operation, decimal value, decimal baseValue)
        { ModId = id; Operation = operation; Value = value; BaseValue = baseValue; }
    }

    public sealed class StatResult
    {
        public decimal BaseValue { get; private set; }
        public decimal FinalValue { get; private set; }
        public decimal CombinedValue { get; private set; }
        public decimal FlatTotal { get; private set; }
        public decimal PercentTotal { get; private set; }
        public bool WasClamped { get; private set; }
        public bool WasRounded { get; private set; }
        public string OverrideModId { get; private set; }
        public ReadOnlyCollection<Contribution> Contributions { get; private set; }
        internal StatResult(decimal basis, decimal final, decimal combined, decimal flat, decimal percent,
            string replacement, bool clamped, bool rounded, List<Contribution> contributions)
        {
            BaseValue = basis; FinalValue = final; CombinedValue = combined; FlatTotal = flat; PercentTotal = percent;
            OverrideModId = replacement; WasClamped = clamped; WasRounded = rounded;
            Contributions = contributions.AsReadOnly();
        }
    }

    public static class ModifierEngine
    {
        public static StatResult Evaluate(StatSnapshot snapshot, IEnumerable<ModEntry> orderedMods)
        {
            var mods = orderedMods.ToArray();
            ModCatalog.ValidateSelection(mods);
            var contributions = new List<Contribution>();
            decimal flat = 0, percent = 0;
            decimal? replacement = null;
            string replacementId = null;
            foreach (var mod in mods.Where(x => x.Enabled))
            {
                foreach (var rule in mod.Manifest.rules ?? new RuleDefinition[0])
                {
                    if (!EditorStats.Matches(rule.stat, EditorStats.Index(snapshot.Stat)) || (rule.unitType.HasValue && rule.unitType.Value != snapshot.UnitType) ||
                        !EditorStats.OwnerMatches(rule.owner,snapshot.Owner)) continue;
                    contributions.Add(new Contribution(mod.Manifest.id, rule.operation, rule.value, snapshot.BaseValue));
                    if (rule.operation == "add") flat += rule.value;
                    else if (rule.operation == "addPercent") percent += rule.value;
                    else
                    {
                        // A set value clears only earlier modifiers; subsequent rules accumulate again.
                        replacement = rule.value; replacementId = mod.Manifest.id;
                        flat = 0; percent = 0;
                    }
                }
            }
            // Percentage modifiers retain the shared original base even after set overrides.
            decimal combined = (replacement ?? snapshot.OriginalValue) + snapshot.BaseValue * percent / 100m + flat;
            bool clamped, rounded;
            decimal result = AggregationRules.Finish(AggregationRules.Find(snapshot.Stat), combined,
                out clamped, out rounded);
            return new StatResult(snapshot.BaseValue, result, combined, flat, percent,
                replacementId, clamped, rounded, contributions);
        }
    }
}
