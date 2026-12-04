using System;

namespace KKND.Mods
{
    public sealed class StatPolicy
    {
        public decimal Minimum { get; private set; }
        public decimal Maximum { get; private set; }
        public int DecimalPlaces { get; private set; }
        public bool IsChance { get; private set; }
        internal StatPolicy(decimal minimum, decimal maximum, int decimals, bool chance)
        { Minimum = minimum; Maximum = maximum; DecimalPlaces = decimals; IsChance = chance; }
    }

    public static class AggregationRules
    {
        static readonly StatPolicy Health = new StatPolicy(1m, 8388607m, 0, false);
        static readonly StatPolicy Attack = new StatPolicy(0m, 32767m, 0, false);
        static readonly StatPolicy Cost = new StatPolicy(0m, 2147483647m, 0, false);
        static readonly StatPolicy Chance = new StatPolicy(0m, 100m, 2, true);

        // Follow existing growth-mod health and damage limits; clamp probabilities in percent units.
        public static StatPolicy Find(string stat)
        {
            switch (stat)
            {
                case "unit.maxHealth": return Health;
                case "unit.attack": return Attack;
                case "unit.productionCost": return Cost;
                case "economy.oilBonusChance":
                case "unit.infantryRefundChance":
                case "unit.armorRefundChance": return Chance;
                default:
                    int index=EditorStats.Index(stat);
                    return index<6?null:new StatPolicy(EditorStats.Minimum[index],EditorStats.Maximum[index],0,false);
            }
        }

        // Convert once after aggregation and final set overrides, without intermediate per-mod rounding.
        internal static decimal Finish(StatPolicy policy, decimal value, out bool clamped, out bool rounded)
        {
            decimal bounded = Math.Max(policy.Minimum, Math.Min(policy.Maximum, value));
            decimal final = Decimal.Round(bounded, policy.DecimalPlaces, MidpointRounding.AwayFromZero);
            clamped = bounded != value;
            rounded = final != bounded;
            return final;
        }

        public static string Description
        {
            get
            {
                return "모든 모드는 변경되지 않은 동일한 기준값을 읽습니다.\r\n\r\n" +
                    "1. 모드를 위에서 아래로, 각 모드의 규칙을 배열 순서로 처리합니다.\r\n" +
                    "2. 비율은 원본값 기준으로 계산하고 고정값과 함께 더합니다.\r\n" +
                    "3. 최종값 지정은 그 앞의 보정만 덮어씁니다. 뒤의 보정은 계속 적용합니다.\r\n" +
                    "4. 허용 범위를 적용한 뒤 한 번만 반올림합니다.\r\n\r\n" +
                    "예: 원본 100, +10%, +20%, +5 → 135\r\n" +
                    "예: 원본 100, +30%, 지정 150, +20%, +5 → 175\r\n" +
                    "최대 체력: 1~8,388,607 / 공격력: 0~32,767\r\n" +
                    "양수 원가 유닛의 생산 비용: 1~8,388,607\r\n" +
                    "능력치는 정수, 확률은 0~100%와 소수점 둘째 자리까지입니다.\r\n" +
                    "확률에 고정값 5를 더하면 5%p 증가합니다.\r\n" +
                    "지정 뒤의 +20%도 원본 100의 20%인 20을 더합니다.\r\n" +
                    "같은 모드 안에서도 지정 뒤에 오는 규칙은 유지됩니다.";
            }
        }
    }
}
