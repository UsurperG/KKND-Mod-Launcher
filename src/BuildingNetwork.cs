using System;
using System.IO;
using System.Linq;

namespace KKND.Mods {
    // Use an explicit contract to distinguish building multiplayer support from ordinary unit registration.
    internal static class BuildingNetwork {
        internal const string Feature="content.buildings.network.v1";
        internal static bool Requested(Manifest m) {return m!=null && (m.requiredFeatures ?? new string[0]).Contains(Feature);}
        internal static bool Enabled(Manifest m,NativeModule d) {
            return Requested(m) && d!=null && (d.capabilities ?? new string[0]).Contains(Feature) && NetworkPlatform.Enabled(d) && d.network!=null;
        }
        internal static bool ContentSupported(Manifest m) {
            return Requested(m) && (m.units ?? new UnitRegistration[0]).Length>0 &&
                m.units.All(x=>x.building!=null && x.baseType==68 && !x.replaceBase) &&
                (m.factions ?? new FactionRegistration[0]).Length==0 && (m.factionAssignments ?? new FactionAssignment[0]).Length==0;
        }
        internal static void ValidateManifest(Manifest m) {
            if(!Requested(m))return;
            Version version;var features=m.requiredFeatures ?? new string[0];
            if(!Version.TryParse(m.minimumLauncher,out version) || version<new Version(0,9,4) ||
                !features.Contains(ContentRegistry.BuildingFeature) || !features.Contains(NetworkPlatform.Feature) || !ContentSupported(m))
                throw new InvalidDataException("Network buildings require minimumLauncher 0.9.4, building registrations only, and network.lockstep.v1.");
        }
        internal static void ValidateModule(Manifest m,NativeModule d) {
            bool declared=(d.capabilities ?? new string[0]).Contains(Feature);
            if(!Requested(m) && !declared)return;
            ValidateManifest(m);
            if(!Enabled(m,d) || !(d.capabilities ?? new string[0]).Contains(ContentRegistry.BuildingFeature))
                throw new InvalidDataException("Network building capabilities and callbacks must match the manifest.");
        }
        // Prepare both runtimes through the existing launch button only for compatible building combinations.
        internal static bool AutoEnable(ModEntry[] mods) {
            return mods.Any(x=>Requested(x.Manifest)) && mods.All(x=>NetworkPlatform.Unsupported(x)==null);
        }
    }
}
