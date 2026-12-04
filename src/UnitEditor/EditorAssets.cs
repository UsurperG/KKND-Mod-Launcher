using System;
using System.Collections.Generic;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using System.Windows.Forms;

namespace KKND.Mods
{
    // Reuse tables and native image lists when edition and artwork are unchanged, reducing repeated editor-opening delays.
    internal sealed class EditorAssets
    {
        static EditorAssets cached;
        internal readonly EditorCatalog Catalog;
        internal readonly Dictionary<int,Bitmap> Icons;
        internal readonly ImageList Images;
        readonly string key;
        int users;

        EditorAssets(string root,float scale,string stamp)
        {
            key=stamp;Catalog=new EditorCatalog(root);Icons=EditorIcons.Load(root,Catalog);
            Images=new ImageList {ImageSize=new Size((int)Math.Round(40*scale),(int)Math.Round(40*scale)),ColorDepth=ColorDepth.Depth32Bit};
            try {foreach(var image in Icons)Images.Images.Add(image.Key.ToString(),image.Value);}
            catch {Destroy();throw;}
        }

        internal static EditorAssets Acquire(string root,float scale)
        {
            string stamp=Stamp(root,scale);
            if(cached==null || cached.key!=stamp)
            {
                var next=new EditorAssets(root,scale,stamp);var previous=cached;cached=next;
                if(previous!=null && previous.users==0)previous.Destroy();
            }
            cached.users++;return cached;
        }
        internal void Release()
        {
            users--;
            if(users==0 && this!=cached)Destroy();
        }
        internal static void Clear()
        {
            var previous=cached;cached=null;
            if(previous!=null && previous.users==0)previous.Destroy();
        }
        void Destroy()
        {Images.Dispose();foreach(var bitmap in Icons.Values)bitmap.Dispose();}

        // Discard caches when original data changes, then reread the edition and artwork.
        static string Stamp(string root,float scale)
        {
            root=Path.GetFullPath(root);
            var text=new StringBuilder(root.ToUpperInvariant()).Append('|').Append(scale.ToString(CultureInfo.InvariantCulture));
            var paths=new List<string> {Path.Combine(root,"kknd.exe"),Path.Combine(root,"LEVELS/sprite_en.lvl"),
                Path.Combine(root,"LEVELS/640/SPRITES.LVL"),Path.Combine(root,"LEVELS/multi.pal")};
            foreach(string folder in new[]{"LEVELS/640","LEVELS/single","LEVELS/multi"}.Select(x=>Path.Combine(root,x)).Where(Directory.Exists))
                paths.AddRange(Directory.GetFiles(folder,"*.lvl"));
            foreach(string path in paths.Distinct(StringComparer.OrdinalIgnoreCase).OrderBy(x=>x,StringComparer.OrdinalIgnoreCase))
            {
                var file=new FileInfo(path);text.Append('|').Append(path.ToUpperInvariant());
                if(file.Exists)text.Append(':').Append(file.Length).Append(':').Append(file.LastWriteTimeUtc.Ticks).Append(':').Append(file.CreationTimeUtc.Ticks);
            }
            return text.ToString();
        }
    }
}
