using System;

namespace KKND.Mods
{
    internal static class OriginalFeatures
    {
        // Always apply original-feature extensions; ignore old disabled values in configuration files.
        // Resolve game data addresses through edition-specific signatures without writing to the original executable.
        internal static void Populate(NativeBundle bundle,byte[] code,GameProfile profile)
        {
            NativeRuntime.Put(code,bundle.symbols["mc_original_features"],BitConverter.GetBytes(1));
            uint basis=profile.steam ? 0x493710u : 0x466068u;
            uint address=profile.addresses==null ? basis : profile.addresses[basis.ToString()];
            NativeRuntime.Put(code,bundle.symbols["mc_original_airstrike_table"],BitConverter.GetBytes(address+(profile.steam ? 8u : 32u)));
        }
    }
}
