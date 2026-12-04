using System;
using System.IO;
using System.Linq;

namespace KKND.Mods
{
    public sealed class DynamicCombatStat
    {
        public int stat { get; set; }
        public decimal percentMinimum { get; set; }
        public decimal percentMaximum { get; set; }
        public decimal flatMinimum { get; set; }
        public decimal flatMaximum { get; set; }
    }

    internal static class DynamicCombatStats
    {
        internal const string Feature = "stats.range-reload.v1";

        // Only mods declaring extended fields receive new stat events; preserve the original six-field contract.
        internal static void Validate(NativeModule data, Manifest manifest)
        {
            var rows = data.dynamicCombatStats ?? new DynamicCombatStat[0];
            bool enabled = (manifest.requiredFeatures ?? new string[0]).Contains(Feature);
            bool declared = (data.capabilities ?? new string[0]).Contains(Feature);
            if (rows.Length == 0 && !enabled && !declared) return;
            Version minimum;
            if (!enabled || !(data.capabilities ?? new string[0]).Contains(Feature) ||
                !Version.TryParse(manifest.minimumLauncher, out minimum) || minimum < new Version(0, 8, 23))
                throw new InvalidDataException("Dynamic combat stats require stats.range-reload.v1 and minimumLauncher 0.8.23.");
            if (data.statCallback == null && data.entityStatCallback == null || rows.Length == 0 || rows.Length > 2 ||
                rows.Any(x => x == null || x.stat != 8 && x.stat != 10) || rows.Select(x => x.stat).Distinct().Count() != rows.Length)
                throw new InvalidDataException("Declare one range or reload bound per dynamic combat stat.");
            decimal limit = data.abiVersion == 2 ? 1000000m : 50000000m;
            foreach (var row in rows)
            {
                var values = new[] { row.percentMinimum, row.percentMaximum, row.flatMinimum, row.flatMaximum };
                if (values.Any(x => Math.Abs(x) > limit || Decimal.Round(x, 4) != x) ||
                    row.percentMinimum > row.percentMaximum || row.flatMinimum > row.flatMaximum)
                    throw new InvalidDataException("Dynamic combat stat bounds are invalid.");
            }
        }

        internal static DynamicCombatStat Find(NativeModule data, int stat)
        { return data.dynamicCombatStats == null ? null : data.dynamicCombatStats.FirstOrDefault(x => x.stat == stat); }

        internal static bool Supports(NativeModule data, int stat)
        { return EditorStats.Dynamic(stat) < 6 || Find(data, stat) != null; }

        // Existing ordered aggregation clears module masks before the final set override; extended stats follow the same order.
        internal static decimal Bound(NativeModule data, int stat, int kind)
        {
            int index = EditorStats.Dynamic(stat);
            if (index < 6)
                return new[] { data.percentMinimum, data.percentMaximum, data.flatMinimum, data.flatMaximum }[kind][index];
            var row = Find(data, stat);
            if (row == null) return 0;
            return new[] { row.percentMinimum, row.percentMaximum, row.flatMinimum, row.flatMaximum }[kind];
        }
    }
}
