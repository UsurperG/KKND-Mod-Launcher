using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    public sealed class UnitRegistration
    {
        public string id { get; set; }
        public string name { get; set; }
        public int baseType { get; set; }
        public string faction { get; set; }
        public int requiredTier { get; set; }
        public bool replaceBase { get; set; }
        public Dictionary<string,int> stats { get; set; }
        public BuildingRegistration building { get; set; }
    }
    public sealed class BuildingRegistration
    {
        public int[] sprites { get; set; }
        public int construction { get; set; }
        public int idle { get; set; }
        public int icon { get; set; }
    }
    public sealed class FactionRegistration
    {
        public string id { get; set; }
        public string name { get; set; }
        public string inherits { get; set; }
    }
    public sealed class FactionAssignment
    {
        public string owner { get; set; }
        public string faction { get; set; }
    }
    public sealed class RegisteredUnit
    {
        public string Id,ModId; public int RuntimeId,FactionId; public UnitRegistration Definition;
    }
    public sealed class RegisteredFaction
    {
        public string Id,Name; public int RuntimeId,BaseFaction;
    }
    public sealed class RegisteredAssignment { public string Owner; public int FactionId; }
    public sealed class ContentPlan
    {
        public RegisteredUnit[] Units;
        public RegisteredFaction[] Factions;
        public RegisteredAssignment[] Assignments;
        public bool UsesApi;
        [ScriptIgnore] public bool HasBuildings { get { return Units.Any(x=>x.Definition.building!=null); } }
        public bool Active { get { return UsesApi || Units.Length>0 || Factions.Length>2; } }
    }
    public static class ContentRegistry
    {
        static NativeBundle runtime,buildingRuntime;
        public const string BuildingFeature="content.buildings.v1";
        static readonly int[] Supported={0,1,2,3,4,5,6,7,10,11,12,13,14,15,16,17,26,27,28,29,30,31,32,33,34,35,36,37,38,39};
        static readonly string[] StatNames={"cost","health","speed","reload","vision","range","accuracy","productionSeconds","damageInfantry","damageVehicle","damageBuilding"};
        static readonly int[] Fields={12,16,20,24,32,36,40,96,20,24,28};
        static readonly int[] Maximums={8388607,8388607,1024,36000,2048,2048,99,86400,32767,32767,32767};
        static readonly int[] Buttons={0xb78,0xb28,0xb70,0xb20,0xb68,0xb18,0xb60,0xb10,0,0,0xb58,0xaf8,0xb50,0xb08,0xb48,0xb00,0xb40,0xaf0,0,0,0,0x8e4,0x8dc,0xa68,0xa60,0,0xa50,0xa28,0xa48,0xa20,0xa40,0xa18,0xa38,0xa10,0xa70,0xa08,0xa30,0xa00,0xa58,0x9f8};
        static readonly int[] BanBits={18,18,21,21,20,20,23,23,0,0,22,22,19,19,24,24,25,25,0,0,0,17,17,30,30,0,14,15,15,14,16,26,26,16,27,27,28,28,29,29};
        static bool Has(Manifest m) { return m.units!=null || m.factions!=null || m.factionAssignments!=null; }
        static void Name(string name)
        { if(String.IsNullOrEmpty(name) || name.Length>80 || name.Any(c=>c<32 || c>126))throw new InvalidDataException("Content names must use printable English/ASCII (1-80 characters)."); }
        static void Reference(string id)
        {
            if(id=="survivors" || id=="evolved")return;
            if(id==null)throw new InvalidDataException("A faction reference is required.");
            string[] parts=id.Split(':');
            if(parts.Length>2 || parts.Any(x=>!ModCatalog.IsId(x)))throw new InvalidDataException("Invalid content reference: "+id);
        }
        // Reject invalid declarations and features older launchers would silently ignore during mod discovery.
        public static void Validate(Manifest m)
        {
            if(!Has(m))return;
            Version minimum;
            if(!Version.TryParse(m.minimumLauncher,out minimum) || minimum<new Version(0,7,0) ||
                !(m.requiredFeatures ?? new string[0]).Contains("content.inherited.v1"))
                throw new InvalidDataException(m.id+": content requires minimumLauncher 0.7.0 and content.inherited.v1.");
            var units=m.units ?? new UnitRegistration[0];var factions=m.factions ?? new FactionRegistration[0];
            if(units.Length>128 || factions.Length>32)throw new InvalidDataException("Content registration limit exceeded.");
            var ids=new HashSet<string>();
            foreach(var u in units)
            {
                if(u==null || !ModCatalog.IsId(u.id) || !ids.Add(u.id) || (u.building==null ? !Supported.Contains(u.baseType) : u.baseType!=68))throw new InvalidDataException("Duplicate unit ID or unsupported baseType.");
                // Allow buildings only through the explicit new contract, preserving existing unit declaration semantics.
                if(u.building!=null)
                {
                    var b=u.building;
                    if(minimum<new Version(0,8,28) || !(m.requiredFeatures ?? new string[0]).Contains(BuildingFeature) || u.replaceBase)
                        throw new InvalidDataException("Buildings require minimumLauncher 0.8.28, content.buildings.v1 and replaceBase=false.");
                    if(b.sprites==null || b.sprites.Length<1 || b.sprites.Length>8 || b.sprites.Any(x=>x<0 || x>255) ||
                        new[]{b.construction,b.idle,b.icon}.Any(x=>x<0 || x>0x1000000 || x%4!=0))
                        throw new InvalidDataException("Invalid building sprite sequences.");
                    if((u.stats ?? new Dictionary<string,int>()).Keys.Any(x=>!new[]{"cost","health","vision","productionSeconds"}.Contains(x)))
                        throw new InvalidDataException("Buildings support cost, health, vision and productionSeconds only.");
                }
                Name(u.name);Reference(u.faction);
                if(u.requiredTier<1 || u.requiredTier>5)throw new InvalidDataException("requiredTier must be 1-5.");
                foreach(var stat in u.stats ?? new Dictionary<string,int>())
                {
                    int index=Array.IndexOf(StatNames,stat.Key);
                    int min=index==0 || index==1 || index==2 || index==3 || index==7 ? 1 : 0;
                    if(index<0 || stat.Value<min || stat.Value>Maximums[index])throw new InvalidDataException("Invalid registered unit stat: "+stat.Key);
                }
            }
            ids.Clear();
            foreach(var f in factions)
            {
                if(f==null || !ModCatalog.IsId(f.id) || !ids.Add(f.id) || !(f.inherits=="survivors" || f.inherits=="evolved"))throw new InvalidDataException("Invalid faction registration.");
                Name(f.name);
            }
            var assignments=m.factionAssignments ?? new FactionAssignment[0];
            if(assignments.Length>6)throw new InvalidDataException("Too many faction assignments.");
            foreach(var a in assignments)
            {
                if(a==null || !(new[]{"player","1","2","3","4","5","6"}).Contains(a.owner))throw new InvalidDataException("Use player or owner 1-6 for faction assignment.");
                Reference(a.faction);
            }
        }
        static string Qualified(Manifest m,string name)
        {
            Reference(name);
            if(name=="survivors" || name=="evolved")return name;
            if(!name.Contains(":"))return m.id+":"+name;
            string provider=name.Split(':')[0];
            if(provider!=m.id && (m.dependencies==null || !m.dependencies.ContainsKey(provider)))throw new InvalidDataException("Cross-mod content references require a versioned dependency: "+name);
            return name;
        }
        // Sort names for IDs independent of list order and include actual registration results in save keys.
        public static ContentPlan Resolve(ModEntry[] mods)
        {
            foreach(var m in mods)Validate(m.Manifest);
            var factions=new List<RegisteredFaction>{new RegisteredFaction {Id="survivors",Name="Survivors",RuntimeId=1,BaseFaction=1},new RegisteredFaction {Id="evolved",Name="Evolved",RuntimeId=2,BaseFaction=2}};
            foreach(var pair in mods.SelectMany(m=>(m.Manifest.factions ?? new FactionRegistration[0]).Select(f=>new {id=m.Manifest.id+":"+f.id,f})).OrderBy(x=>x.id,StringComparer.Ordinal))
                factions.Add(new RegisteredFaction {Id=pair.id,Name=pair.f.name,RuntimeId=factions.Count+1,BaseFaction=pair.f.inherits=="survivors" ? 1 : 2});
            if(factions.Count>34)throw new InvalidDataException("At most 32 custom factions may be registered.");
            var byId=factions.ToDictionary(x=>x.Id,StringComparer.Ordinal);
            var units=new List<RegisteredUnit>();var replacements=new HashSet<string>();
            foreach(var pair in mods.SelectMany(m=>(m.Manifest.units ?? new UnitRegistration[0]).Select(u=>new {m=m.Manifest,u,id=m.Manifest.id+":"+u.id})).OrderBy(x=>x.id,StringComparer.Ordinal))
            {
                RegisteredFaction f;string reference=Qualified(pair.m,pair.u.faction);
                if(!byId.TryGetValue(reference,out f))throw new InvalidDataException("Unregistered faction: "+reference);
                int basis=pair.u.baseType;int engine=(basis<20 ? basis%2==0 : new[]{26,28,30,32,34,36,38}.Contains(basis)) ? 1 : 2;
                if(pair.u.building==null && f.BaseFaction!=engine)throw new InvalidDataException(pair.id+": baseType belongs to another engine faction.");
                if(pair.u.replaceBase && !replacements.Add(f.Id+":"+basis))throw new InvalidDataException("Two units replace the same faction/baseType: "+f.Id);
                units.Add(new RegisteredUnit {Id=pair.id,ModId=pair.m.id,RuntimeId=79+units.Count,FactionId=f.RuntimeId,Definition=pair.u});
            }
            if(units.Count>128)throw new InvalidDataException("At most 128 additional units may be registered.");
            var assignments=new List<RegisteredAssignment>();var owners=new HashSet<string>();
            foreach(var m in mods)foreach(var a in m.Manifest.factionAssignments ?? new FactionAssignment[0])
            {
                RegisteredFaction f;string reference=Qualified(m.Manifest,a.faction);
                if(!byId.TryGetValue(reference,out f))throw new InvalidDataException("Unregistered assigned faction: "+reference);
                if(!owners.Add(a.owner))throw new InvalidDataException("Conflicting faction assignments for owner "+a.owner);
                assignments.Add(new RegisteredAssignment {Owner=a.owner,FactionId=f.RuntimeId});
            }
            if(owners.Contains("player") && owners.Count>1)throw new InvalidDataException("Do not mix player-relative and fixed owner assignments.");
            return new ContentPlan {Units=units.ToArray(),Factions=factions.ToArray(),Assignments=assignments.OrderBy(x=>x.Owner,StringComparer.Ordinal).ToArray(),UsesApi=mods.Any(x=>(x.Manifest.requiredFeatures ?? new string[0]).Contains("content.inherited.v1"))};
        }
        internal static NativeBundle Runtime
        {
            get
            {
                if(runtime!=null)return runtime;
                using(var stream=typeof(ContentRegistry).Assembly.GetManifestResourceStream("KKND.Content"))
                {
                    if(stream==null)throw new InvalidDataException("This launcher does not include the content runtime.");
                    using(var zip=new GZipStream(stream,CompressionMode.Decompress))using(var reader=new StreamReader(zip,Encoding.UTF8))
                        runtime=new JavaScriptSerializer {MaxJsonLength=8388608}.Deserialize<NativeBundle>(reader.ReadToEnd());
                }
                return runtime;
            }
        }
        internal static NativeBundle BuildingRuntime
        {
            get
            {
                if(buildingRuntime!=null)return buildingRuntime;
                using(var stream=typeof(ContentRegistry).Assembly.GetManifestResourceStream("KKND.Buildings"))
                {
                    if(stream==null)throw new InvalidDataException("This launcher does not include the building runtime.");
                    using(var zip=new GZipStream(stream,CompressionMode.Decompress))using(var reader=new StreamReader(zip,Encoding.UTF8))
                        buildingRuntime=new JavaScriptSerializer {MaxJsonLength=8388608}.Deserialize<NativeBundle>(reader.ReadToEnd());
                }
                return buildingRuntime;
            }
        }
        // Relocate pointers with cloned data so registrations survive different process addresses.
        internal static void Populate(ContentPlan plan,NativeBundle bundle,byte[] code,GameProfile profile,byte[] raw)
        {
            var image=new GameCompatibility.PeImage(raw);var relocations=new List<NativeRelocation>(bundle.relocations);
            Action<int,int> put=(at,value)=>NativeRuntime.Put(code,at,BitConverter.GetBytes(value));
            Action<int,int> pointer=(at,target)=>{put(at,unchecked((int)(bundle.codeBase+(uint)target)));relocations.Add(new NativeRelocation {offset=at,sign=1});};
            int table=bundle.symbols["cn_stats"],strings=bundle.symbols["cn_strings"],end=strings+65536;
            Func<string,int> text=value=>{var bytes=Encoding.ASCII.GetBytes(value+"\0");if(strings+bytes.Length>end)throw new InvalidDataException("Content string table is full.");int at=strings;NativeRuntime.Put(code,at,bytes);strings+=bytes.Length;return at;};
            // Keep original entries in the live game table and allocate only added entries, preserving translations and changes.
            uint originalTable=profile.addresses[0x46f2a8u.ToString()];
            if(plan.HasBuildings)
            {
                NativeRuntime.Put(code,bundle.symbols["cb_footprints"],image.Read(profile.addresses[0x46e5a0u.ToString()],27*24));
                put(bundle.symbols["cb_footprints"]+27*24,-1);
            }
            put(bundle.symbols["cn_unit_end"],79+plan.Units.Length);put(bundle.symbols["cn_faction_end"],plan.Factions.Length+1);
            foreach(var f in plan.Factions)
            {put(bundle.symbols["cn_faction_bases"]+f.RuntimeId*4,f.BaseFaction);pointer(bundle.symbols["cn_faction_names"]+f.RuntimeId*4,text(f.Id));}
            foreach(var a in plan.Assignments)put(a.Owner=="player" ? bundle.symbols["cn_player_faction"] : bundle.symbols["cn_owner_factions"]+Int32.Parse(a.Owner)*4,a.FactionId);
            foreach(var u in plan.Units)
            {
                int id=u.RuntimeId,basis=u.Definition.baseType,row=table+id*100,record=bundle.symbols["cn_units"]+id*32;
                NativeRuntime.Put(code,row,image.Read(originalTable+(uint)(basis*100),100));
                pointer(row+8,text(u.Definition.name));pointer(bundle.symbols["cn_unit_names"]+id*4,text(u.Id));
                var building=u.Definition.building;
                int producer=building==null ? BitConverter.ToInt32(code,row+92) : plan.Factions.Single(x=>x.RuntimeId==u.FactionId).BaseFaction==1 ? 58 : 59;
                if(producer<0 || producer>=79)throw new InvalidDataException("Unsupported producer for "+u.Id);
                int[] fields={basis,producer,u.Definition.requiredTier,building==null ? Buttons[basis] : building.icon,building==null ? (basis<20 ? 0 : producer==62 ? 5 : 1) : 2,building==null ? BanBits[basis] : 0,u.FactionId,u.Definition.replaceBase ? 1 : 0};
                for(int i=0;i<fields.Length;i++)put(record+i*4,fields[i]);
                if(u.Definition.replaceBase)put(bundle.symbols["cn_replacements"]+(u.FactionId*79+basis)*4,id);
                uint turret=BitConverter.ToUInt32(code,row+68),weapon=BitConverter.ToUInt32(code,row+72);int weaponPointer=row+72;
                if(turret!=0)
                {int at=bundle.symbols["cn_turrets"]+id*40;NativeRuntime.Put(code,at,image.Read(turret,40));pointer(row+68,at);weapon=image.U32(turret+32);weaponPointer=at+32;}
                int weaponAt=bundle.symbols["cn_weapons"]+id*80;
                if(weapon!=0){NativeRuntime.Put(code,weaponAt,image.Read(weapon,80));pointer(weaponPointer,weaponAt);}
                foreach(var stat in u.Definition.stats ?? new Dictionary<string,int>())
                {int i=Array.IndexOf(StatNames,stat.Key);if(i>=8 && weapon==0)throw new InvalidDataException("This baseType has no weapon: "+u.Id);put((i<8 ? row : weaponAt)+Fields[i],stat.Value);}
                if(building!=null)
                {
                    int data=bundle.symbols["cb_definitions"]+id*48;
                    put(data,building.sprites.Length);put(data+4,building.construction);put(data+8,building.idle);
                    for(int i=0;i<building.sprites.Length;i++)put(data+16+i*4,building.sprites[i]);
                    put(row,building.sprites[0]);put(row+4,(int)profile.addresses[0x4073d0u.ToString()]);
                    put(row+52,building.construction);put(row+56,building.idle);put(row+60,building.idle);put(row+64,-1);put(row+92,producer);
                    int footprint=bundle.symbols["cb_footprints"]+(27+plan.Units.TakeWhile(x=>x!=u).Count(x=>x.Definition.building!=null))*24;
                    int[] fp={id,2,2,BitConverter.ToInt32(code,row+12),BitConverter.ToInt32(code,row+96),unchecked((int)0xc0000000)};
                    for(int i=0;i<6;i++)put(footprint+i*4,fp[i]);put(footprint+24,-1);
                }
            }
            put(bundle.symbols["mc_entity_enabled"],1);bundle.relocations=relocations.ToArray();
        }
    }
}
