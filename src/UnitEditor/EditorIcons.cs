using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Linq;

namespace KKND.Mods
{
    // Use the connected game's original frames and map palette, treating color index zero as transparent.
    internal static class EditorIcons
    {
        static int I(byte[] b,int at)
        {if(at<0||at>b.Length-4)throw new InvalidDataException("그림 자료의 참조 범위가 올바르지 않습니다.");return BitConverter.ToInt32(b,at);}
        static byte[] Data(string path)
        {
            if(new FileInfo(path).Length>64000000)throw new InvalidDataException("그림 파일이 너무 큽니다.");
            byte[] f=File.ReadAllBytes(path);if(f.Length<12||System.Text.Encoding.ASCII.GetString(f,0,4)!="DATA")throw new InvalidDataException("DATA 그림이 아닙니다.");
            int size=(f[4]<<24)|(f[5]<<16)|(f[6]<<8)|f[7];if(size<4||size>f.Length-8)throw new InvalidDataException("그림 크기가 올바르지 않습니다.");
            return f.Skip(8).Take(size).ToArray();
        }
        static int[] Slots(byte[] data,string tag)
        {
            int toc=I(data,0);
            for(int n=0;n<128;n++,toc+=8)
            {
                int code=I(data,toc);if(code==0)break;
                string name=System.Text.Encoding.ASCII.GetString(data,toc,4);int start=I(data,toc+4),end=I(data,toc+8)==0?I(data,0):I(data,toc+12);
                if(name!=tag)continue;
                if(start<4||end<start||end>data.Length||(end-start)%4!=0)throw new InvalidDataException("그림 목록이 손상되었습니다.");
                return Enumerable.Range(0,(end-start)/4).Select(i=>I(data,start+i*4)).ToArray();
            }
            throw new InvalidDataException("그림 항목이 없습니다: "+tag);
        }
        public static Dictionary<int,Bitmap> Load(string root,EditorCatalog catalog)
        {
            var result=new Dictionary<int,Bitmap>();
            string levels=Path.Combine(root,"LEVELS"),sprites=Path.Combine(levels,catalog.Profile.steam?"sprite_en.lvl":"640\\SPRITES.LVL");
            if(!File.Exists(sprites))return result;
            byte[] data=Data(sprites),palette=null;int[] slots=Slots(data,"MOBD");
            var folders=new[]{Path.Combine(levels,"640"),Path.Combine(levels,"single"),Path.Combine(levels,"multi")};
            foreach(string folder in folders.Where(Directory.Exists))
            {
                foreach(string file in Directory.GetFiles(folder,"*.lvl").OrderBy(x=>x,StringComparer.OrdinalIgnoreCase))
                {
                    if(Path.GetFileName(file).IndexOf("sprite",StringComparison.OrdinalIgnoreCase)>=0)continue;
                    try {byte[] map=Data(file);int start=Slots(map,"MAPD").First(x=>x>0);int layers=I(map,start),colors=I(map,start+4+layers*4);
                        if(layers<1||layers>16||colors!=256)continue;
                        int pos=start+8+layers*4;if(pos>map.Length-1024)continue;palette=map.Skip(pos).Take(1024).ToArray();break;}
                    catch(InvalidDataException) { }
                }
                if(palette!=null)break;
            }
            if(palette==null)return result;
            string multiplayer=Path.Combine(levels,"multi.pal");
            if(File.Exists(multiplayer))
            {
                var lines=File.ReadAllLines(multiplayer).Where(x=>!String.IsNullOrWhiteSpace(x)).ToArray();
                if(lines.Length==256)for(int n=0;n<256;n++)
                {var parts=lines[n].Split((char[])null,StringSplitOptions.RemoveEmptyEntries);if(parts.Length!=3)throw new InvalidDataException("팔레트 형식이 다릅니다.");
                    for(int c=0;c<3;c++)palette[n*4+c]=Byte.Parse(parts[c]);}
            }
            foreach(var unit in catalog.Units)
            {
                if(unit.Sprite<0||unit.Sprite>=slots.Length||slots[unit.Sprite]<=0)continue;
                try {var bitmap=Read(data,slots,unit.Sprite,palette);if(bitmap!=null)result.Add(unit.Id,bitmap);}
                catch(InvalidDataException) { }
            }
            return result;
        }
        static Bitmap Read(byte[] data,int[] slots,int slot,byte[] palette)
        {
            int start=slots[slot],end=slots.Skip(slot+1).FirstOrDefault(x=>x>start);if(end==0)end=data.Length;
            int frame=I(data,start+4);if(frame<start||frame>end-28)return null;
            int trps=I(data,frame+12);if(trps<start||trps>end-12||System.Text.Encoding.ASCII.GetString(data,trps,4)!="TRPS")return null;
            int flags=I(data,trps+4),image=I(data,trps+8);if(image<start||image>end-9)return null;
            int w=I(data,image),h=I(data,image+4);if(w<1||h<1||w>512||h>512)return null;
            byte[] pixels=new byte[w*h];int pos=image+9;
            if(data[image+8]==2)
            {
                for(int y=0;y<h;y++)
                {
                    if(pos>=end)return null;int stop=pos+data[pos];pos++;if(stop>end||stop<pos)return null;
                    int x=0;bool skip=true;
                    while(pos<stop)
                    {int run=data[pos++];if(x+run>w||!skip&&pos+run>stop)return null;
                        if(!skip){Array.Copy(data,pos,pixels,y*w+x,run);pos+=run;}x+=run;skip=!skip;}
                }
            }
            else {if(pos>end-pixels.Length)return null;Array.Copy(data,pos,pixels,0,pixels.Length);}
            using(var full=new Bitmap(w,h))
            {
                for(int y=0;y<h;y++)for(int x=0;x<w;x++)
                {int index=pixels[y*w+((flags&1)==0?x:w-1-x)];if(index!=0)full.SetPixel(x,y,Color.FromArgb(palette[index*4],palette[index*4+1],palette[index*4+2]));}
                var icon=new Bitmap(48,48);using(var g=Graphics.FromImage(icon))
                {g.InterpolationMode=InterpolationMode.NearestNeighbor;float scale=Math.Min(44f/w,44f/h);g.DrawImage(full,(48-w*scale)/2,(48-h*scale)/2,w*scale,h*scale);}return icon;
            }
        }
    }
}
