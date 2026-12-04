using System;
using System.IO;
using System.Linq;

namespace KKND.Mods
{
    internal static class MapHudLayout
    {
        internal const string Feature = "ui.map-hud-layout.v1";

        // Position is a mod-local presentation setting; do not alter game variables, maps or saves.
        internal static void Validate(Manifest manifest)
        {
            bool declared = (manifest.requiredFeatures ?? new string[0]).Contains(Feature);
            if (manifest.mapHudTop == null && !declared) return;
            Version minimum;
            if (!declared || !(manifest.mapHudTop is int) || (int)manifest.mapHudTop < 0 || (int)manifest.mapHudTop > 8192 ||
                !Version.TryParse(manifest.minimumLauncher, out minimum) || minimum < new Version(0, 9, 1))
                throw new InvalidDataException("mapHudTop requires ui.map-hud-layout.v1, minimumLauncher 0.9.1 and an integer from 0 to 8192.");
        }

        internal static void Validate(NativeModule module, Manifest manifest)
        {
            Validate(manifest);
            if ((module.capabilities ?? new string[0]).Contains(Feature) !=
                (manifest.requiredFeatures ?? new string[0]).Contains(Feature))
                throw new InvalidDataException("Map HUD layout capability must match the manifest feature.");
        }
    }
}
