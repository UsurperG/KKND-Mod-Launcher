using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Web.Script.Serialization;

namespace KKND.Mods
{
    public static class EditorStats
    {
        public static readonly string[] Names = { "unit.maxHealth", "unit.attack", "unit.productionCost", "economy.oilBonusChance",
            "unit.infantryRefundChance", "unit.armorRefundChance", "unit.movementSpeed", "unit.sightRange", "unit.attackRange",
            "unit.accuracy", "unit.reloadTime", "unit.turretShotDelay", "unit.turretBurstDelay", "unit.productionTime",
            "unit.damageInfantry", "unit.damageVehicle", "unit.damageBuilding", "unit.buildCost", "unit.requiredTier" };
        public static readonly string[] Labels = { "최대 체력", "공격력 공통", "유닛 생산비", "추가 기름 확률", "보병 환급 확률", "기갑 환급 확률",
            "이동 속도 기준", "시야 범위", "사거리", "명중 기준", "본체 재장전", "포탑 탄 간격", "포탑 묶음 대기", "생산·건설 시간 (초)",
            "보병 피해", "차량 피해", "건물 피해", "건설·전개 유닛 비용", "생산 가능 티어" };
        public static readonly int[] Maximum = { 8388607,32767,8388607,100,100,100,1024,2048,2048,99,36000,36000,36000,86400,32767,32767,32767,8388607,5 };
        public static readonly int[] Minimum = { 1,0,1,0,0,0,1,0,0,0,1,1,0,1,0,0,0,1,1 };
        public const int Count = 19;
        public static readonly int[] Tiers = {1,1,2,2,1,1,3,3,0,0,3,3,1,1,4,4,5,5,0,0,0,1,1,3,3,0,1,1,1,1,1,2,2,1,3,2,4,3,5,4,
            0,0,0,0,0,0,1,1,1,1,0,0,2,2,4,3,3,4,1,1,1,1,1,1,1,1,1};
        public static int Index(string name) { return Array.IndexOf(Names, name); }
        public static int Dynamic(int stat) { return stat >= 14 && stat <= 16 ? 1 : stat; }
        public static bool Matches(string rule, int stat) { return rule == Names[stat] || stat >= 14 && stat <= 16 && rule == Names[1]; }
        public static bool OwnerMatches(string rule, string owner)
        { return rule == "world" || rule == owner || (rule == null || rule == "all") && (owner == "player" || owner == "ai"); }
    }

    public sealed class EditorUnit
    {
        public int Id, Sprite;
        public int Faction;
        public string Name, Korean, Group;
        public bool Movable, Armed, Turret, Purchasable;
        public bool Special;
        public int[] Values = new int[EditorStats.Count];
        public bool Supports(int stat)
        {
            if (stat == 0) return Values[0] > 0;
            if (stat == 1 || stat == 8 || stat == 9 || stat >= 14 && stat <= 16) return Armed;
            if (stat == 2) return Purchasable && Id < 40;
            if (stat == 17) return Purchasable && Id >= 40;
            if (stat == 6) return Movable;
            if (stat == 7) return Values[0] > 0;
            if (stat == 10) return Armed && !Turret && Values[10] > 0;
            if (stat == 11 || stat == 12) return Turret && Armed;
            if (stat == 13) return Purchasable && Values[13] > 0;
            if (stat == 18) return Purchasable && Values[18] > 0 && Id!=46 && Id!=47;
            return false;
        }
        public override string ToString()
        {
#if ENGLISH
            return Id + "  " + Name;
#else
            return Id + "  " + Korean + "  / " + Name;
#endif
        }
    }

    // Read the connected edition's original tables without confusing file pointers with runtime addresses.
    public sealed class EditorCatalog
    {
        public readonly GameProfile Profile;
        public readonly List<EditorUnit> Units = new List<EditorUnit>();
        readonly byte[] raw;
        readonly int section, count;
        readonly uint imageBase;
        public EditorCatalog(string root)
        {
            Profile = NativeRuntime.Identify(root);
            raw = File.ReadAllBytes(Path.Combine(root,"kknd.exe"));
            if (NativeRuntime.Hash(raw) != Profile.sha256) throw new IOException("게임 파일이 바뀌었습니다. 다시 여세요.");
            int pe = BitConverter.ToInt32(raw,60), opt = pe+24;
            imageBase = BitConverter.ToUInt32(raw,opt+28); count=BitConverter.ToUInt16(raw,pe+6);
            section=opt+BitConverter.ToUInt16(raw,pe+20);
            uint table = Address(0x46f2a8);
            var terms = ReadTerms();
            var products = new HashSet<int>(new[] {0,1,2,3,4,5,6,7,10,11,12,13,14,15,16,17,21,22,23,24,
                26,27,28,29,30,31,32,33,34,35,36,37,38,39,48,49,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66});
            for (int id=0;id<79;id++)
            {
                uint at=table+(uint)(id*100);
                int nameAt=U32(at+8)==0?0:Offset(U32(at+8),1); int end=nameAt;
                while(end<raw.Length && end-nameAt<160 && raw[end]!=0) end++;
                string name=nameAt==0?"Internal #"+id:Encoding.ASCII.GetString(raw,nameAt,end-nameAt);
                var u=new EditorUnit { Id=id,Sprite=I32(at),Name=name,Korean=terms.ContainsKey(name)?terms[name]:name,
                    Group=id==74||id>=76 ? "테크 벙커" : id==75||id==8||id==9||id==18||id==19||id==25||id>=69 ? "특수·내부" :
                    id>=46 ? "건물·방어 시설" : id==20||id==21||id==23||id==26||id==28||id==30||id==32||id==34||id==36||id==38||id==40||id<20&&id%2==0 ? "서바이버" : "돌연변이",
                    Purchasable=products.Contains(id),Movable=I32(at+20)>0 };
                // Show shared neutral structures under both factions; list bunkers and reward entities separately.
                u.Faction=id==67||id==73||id>=74 ? 2 : id==25||id>=68&&id<=72 ? -1 :
                    id<20 ? id%2 : id<=45 ? (new[]{20,21,23,26,28,30,32,34,36,38,40,42,44}.Contains(id)?0:1) :
                    id<=61 ? id%2 : id==63||id==65 ? 0 : 1;
                u.Special=!u.Purchasable && (u.Faction!=2 || id==73 || id==75);
                u.Values[0]=I32(at+16);u.Values[2]=u.Values[17]=I32(at+12);
                int[] offsets={20,32,36,40,24};
                for(int i=0;i<5;i++) u.Values[6+i]=I32(at+(uint)offsets[i]);
                u.Values[13]=I32(at+96);
                u.Values[18]=id<EditorStats.Tiers.Length?EditorStats.Tiers[id]:0;
                uint turret=U32(at+68),payload=U32(at+72);
                u.Turret=turret!=0 && I32(at+36)>0;
                if(u.Turret) { payload=U32(turret+32);u.Values[11]=I32(turret+12);u.Values[12]=I32(turret+16); }
                u.Armed=I32(at+36)>0 && payload!=0;
                if(u.Armed) for(int c=0;c<3;c++)u.Values[14+c]=I32(payload+20+(uint)c*4);
                u.Values[1]=u.Values[14]; Units.Add(u);
            }
        }
        public uint Address(uint original) { uint value; return Profile.addresses!=null&&Profile.addresses.TryGetValue(original.ToString(),out value)?value:original; }
        int Offset(uint address,int size)
        {
            uint rva=address-imageBase;
            for(int i=0;i<count;i++) { int s=section+i*40;uint start=BitConverter.ToUInt32(raw,s+12),length=BitConverter.ToUInt32(raw,s+16);
                if(rva>=start && rva-start<=length && size<=length-(rva-start)) { long pos=BitConverter.ToUInt32(raw,s+20)+(long)(rva-start);
                    if(pos>=0 && pos+size<=raw.Length)return (int)pos; } }
            throw new InvalidDataException("유닛 자료의 참조 범위가 올바르지 않습니다.");
        }
        int I32(uint at) { return BitConverter.ToInt32(raw,Offset(at,4)); }
        uint U32(uint at) { return BitConverter.ToUInt32(raw,Offset(at,4)); }
        static Dictionary<string,string> ReadTerms()
        {
            using(var s=typeof(EditorCatalog).Assembly.GetManifestResourceStream("KKND.UnitTerms"))
            { if(s==null)return new Dictionary<string,string>();using(var r=new StreamReader(s,Encoding.UTF8))
                return new JavaScriptSerializer().Deserialize<Dictionary<string,string>>(r.ReadToEnd()); }
        }
    }

    public sealed class EditorPreferences { public int schemaVersion {get;set;} public int unit {get;set;} public string group {get;set;} }
    public static class UnitEditorStore
    {
        public const string Id="unit-editor";
        public static string Folder(string root) { return Path.Combine(ModCatalog.ModsPath(root),"UnitEditor"); }
        public static Manifest Default()
        { return new Manifest { schemaVersion=2,id=Id,name="Unit Editor",version="0.1.0",editor="unit-editor-v1",minimumLauncher="0.7.2",
            description="런처의 유닛 에디터에서 저장한 종류별 능력치 설정입니다.",requires=new string[0],rules=new RuleDefinition[0] }; }
        // Create default data only on first use; never overwrite installed user settings.
        public static void Ensure(string root)
        {
            ModCatalog.RejectLink(ModCatalog.ModsPath(root));ModCatalog.RejectLink(Folder(root));
            string file=Path.Combine(Folder(root),"mod.json");ModCatalog.RejectLink(file);
            if(File.Exists(file))return;
            Directory.CreateDirectory(Folder(root));Save(Folder(root),Default());
        }
        public static void Save(string folder,Manifest manifest)
        {
            ModCatalog.RejectLink(folder);ModCatalog.Validate(manifest);
            var data=Encoding.UTF8.GetBytes(new JavaScriptSerializer().Serialize(manifest));
            if(data.Length>262144)throw new InvalidDataException("설정이 너무 큽니다.");
            NativeRuntime.AtomicWrite(Path.Combine(folder,"mod.json"),data);
        }
        public static Manifest Clone(Manifest source)
        { var j=new JavaScriptSerializer();return j.Deserialize<Manifest>(j.Serialize(source)); }
    }
}
