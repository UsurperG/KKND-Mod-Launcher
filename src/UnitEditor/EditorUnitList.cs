using System.Drawing;
using System.Windows.Forms;

namespace KKND.Mods
{
    internal sealed class EditorUnitList : ListView
    {
        readonly float scale;
        public EditorUnitList(float dpiScale)
        {
            scale=dpiScale;OwnerDraw=true;DoubleBuffered=true;
            HeaderStyle=ColumnHeaderStyle.Nonclickable;
        }
        protected override void OnDrawColumnHeader(DrawListViewColumnHeaderEventArgs e)
        {
            LauncherTheme.Fill(e.Graphics,e.Bounds,Color.FromArgb(35,41,33));
            var bounds=e.Bounds;bounds.X+=(int)(8*scale);
            LauncherTheme.Write(e.Graphics,e.Header.Text,Font,bounds,LauncherTheme.Muted,TextFormatFlags.VerticalCenter);
        }
        protected override void OnDrawItem(DrawListViewItemEventArgs e) { }
        protected override void OnDrawSubItem(DrawListViewSubItemEventArgs e)
        {
            var unit=e.Item.Tag as EditorUnit;if(unit==null)return;
            bool selected=e.Item.Selected;
            LauncherTheme.Fill(e.Graphics,e.Bounds,selected?Color.FromArgb(52,54,37):LauncherTheme.Panel);
            // Draw a solid separator above the first special-unit row without inserting dummy list entries.
            var previous=e.ItemIndex>0?Items[e.ItemIndex-1].Tag as EditorUnit:null;
            if(unit.Special && previous!=null && !previous.Special)
                using(var pen=new Pen(LauncherTheme.Brass))e.Graphics.DrawLine(pen,e.Bounds.Left,e.Bounds.Top,e.Bounds.Right,e.Bounds.Top);
            var text=Rectangle.Inflate(e.Bounds,-(int)(5*scale),-2);
            int image=SmallImageList==null?-1:SmallImageList.Images.IndexOfKey(e.Item.ImageKey);
            if(image>=0)
            {
                var size=SmallImageList.ImageSize;
                SmallImageList.Draw(e.Graphics,text.Left,e.Bounds.Top+(e.Bounds.Height-size.Height)/2,size.Width,size.Height,image);
                text.X+=size.Width+(int)(5*scale);text.Width-=size.Width+(int)(5*scale);
            }
            LauncherTheme.Write(e.Graphics,e.SubItem.Text,Font,text,unit.Special&&!selected?LauncherTheme.Muted:LauncherTheme.Text,
                TextFormatFlags.VerticalCenter|TextFormatFlags.WordBreak);
            if(selected&&Focused)ControlPaint.DrawFocusRectangle(e.Graphics,Rectangle.Inflate(e.Bounds,-2,-2),LauncherTheme.Brass,LauncherTheme.Panel);
        }
    }
}
