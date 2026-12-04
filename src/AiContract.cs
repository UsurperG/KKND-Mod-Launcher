using System;
using System.IO;
using System.Linq;

namespace KKND.Mods
{
    internal static class AiContract
    {
        internal const string Feature="ai.broker.v1";
        internal static readonly string[] Imports={"mc_ai_api_version","mc_ai_now","mc_ai_snapshot","mc_ai_entities","mc_ai_entity",
            "mc_ai_claim","mc_ai_release","mc_ai_holder","mc_ai_claim_entity","mc_ai_release_entity","mc_ai_entity_holder",
            "mc_ai_request_production","mc_ai_request_research","mc_ai_request_command","mc_ai_request_info","mc_ai_cancel","mc_ai_forget"};

        // Only modules declaring the public AI contract may use its documented functions and callbacks.
        internal static bool Enabled(NativeModule data)
        {return data.abiVersion==4 && (data.capabilities ?? new string[0]).Contains(Feature);}
        // Retain old faction bindings only for compatibility; they are not part of the new AI contract.
        static bool BrokerImport(string name)
        {return name!=null&&name.StartsWith("mc_ai_",StringComparison.Ordinal)&&name!="mc_ai_faction";}
        internal static void Validate(NativeModule data,Manifest manifest)
        {
            bool imports=data.links.Any(x=>BrokerImport(x.importName));
            bool callbacks=data.aiDecisionCallback!=null||data.aiRequestCallback!=null;
            bool enabled=Enabled(data);
            if(!imports&&!callbacks&&!enabled)return;
            Version minimum;
            if(!enabled || !(manifest.requiredFeatures ?? new string[0]).Contains(Feature) ||
                !Version.TryParse(manifest.minimumLauncher,out minimum) || minimum<new Version(0,7,2))
                throw new InvalidDataException(manifest.id+": AI broker requires ABI 4, ai.broker.v1 and minimumLauncher 0.7.2.");
            if(data.links.Any(x=>BrokerImport(x.importName)&&!Imports.Contains(x.importName)))
                throw new InvalidDataException(manifest.id+": undocumented AI runtime import.");
            foreach(string name in new[]{data.aiDecisionCallback,data.aiRequestCallback})
                if(name!=null&&!data.symbols.ContainsKey(name))throw new InvalidDataException(manifest.id+": missing AI callback symbol.");
        }
    }
}
