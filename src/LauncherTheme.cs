using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Windows.Forms;

namespace KKND.Mods
{
    // Read embedded menu artwork without creating separate image files in the installation directory.
    internal static class LauncherTheme
    {
        public static readonly Color Ink = Color.FromArgb(13, 17, 16);
        public static readonly Color Panel = Color.FromArgb(22, 26, 23);
        public static readonly Color Line = Color.FromArgb(86, 77, 55);
        public static readonly Color Brass = Color.FromArgb(220, 176, 104);
        public static readonly Color Text = Color.FromArgb(224, 222, 206);
        public static readonly Color Muted = Color.FromArgb(157, 164, 148);
        public static readonly Color Green = Color.FromArgb(153, 184, 115);
        public static readonly Color Red = Color.FromArgb(225, 124, 93);
        public static Bitmap Brand = Load("KKND.Brand");
        public static Bitmap Battle = Load("KKND.Battle");
        public static Bitmap Metal = CreateMetal(Brand);

        // Replace artwork before creating windows; retain embedded defaults if game data cannot be read.
        internal static void UseGameArtwork(string root)
        {
            Bitmap brand, battle;
            if (!LauncherGameArt.TryLoad(root, out brand, out battle)) return;
            Bitmap metal;
            try { metal = CreateMetal(brand); }
            catch { brand.Dispose(); battle.Dispose(); throw; }
            var previousBrand = Brand; var previousBattle = Battle; var previousMetal = Metal;
            Brand = brand; Battle = battle; Metal = metal;
            previousMetal.Dispose(); previousBrand.Dispose(); previousBattle.Dispose();
        }

        // Preserve the original crop and keep smaller replacement artwork within its actual bounds.
        static Bitmap CreateMetal(Bitmap source)
        {
            int width = Math.Min(175, source.Width), height = Math.Min(165, source.Height);
            int x = Math.Min(235, source.Width - width), y = Math.Min(270, source.Height - height);
            return source.Clone(new Rectangle(x, y, width, height), System.Drawing.Imaging.PixelFormat.Format32bppArgb);
        }

        static Bitmap Load(string name)
        {
            using (var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream(name))
            using (var image = new Bitmap(stream)) return new Bitmap(image);
        }

        public static void Fill(Graphics g, Rectangle rect, Color color)
        { using (var brush = new SolidBrush(color)) g.FillRectangle(brush, rect); }

        public static void Box(Graphics g, Rectangle rect, Color color)
        { using (var pen = new Pen(color)) g.DrawRectangle(pen, rect.X, rect.Y, Math.Max(0, rect.Width - 1), Math.Max(0, rect.Height - 1)); }

        public static void Write(Graphics g, string text, Font font, Rectangle bounds, Color color,
            TextFormatFlags extra = TextFormatFlags.Left)
        { TextRenderer.DrawText(g, text, font, bounds, color, extra | TextFormatFlags.NoPrefix | TextFormatFlags.EndEllipsis); }

        public static void Rivet(Graphics g, int x, int y, int size)
        {
            using (var fill = new LinearGradientBrush(new Rectangle(x, y, size, size), Color.FromArgb(142, 128, 94), Color.FromArgb(34, 32, 26), 70f))
                g.FillEllipse(fill, x, y, size, size);
            using (var pen = new Pen(Color.FromArgb(10, 13, 11)))
            { g.DrawEllipse(pen, x, y, size, size); g.DrawLine(pen, x + size / 3, y + size * 2 / 3, x + size * 2 / 3, y + size / 3); }
        }
    }

    internal sealed class MetalButton : Button
    {
        public bool Primary { get; set; }
        public string Glyph { get; set; }
        bool hover, pressed;
        public MetalButton()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
            FlatStyle = FlatStyle.Flat; FlatAppearance.BorderSize = 0;
            BackColor = LauncherTheme.Panel; ForeColor = LauncherTheme.Text;
            Cursor = Cursors.Hand; UseVisualStyleBackColor = false;
        }
        protected override void OnMouseEnter(EventArgs e) { hover = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hover = pressed = false; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnMouseDown(MouseEventArgs e) { pressed = true; Invalidate(); base.OnMouseDown(e); }
        protected override void OnMouseUp(MouseEventArgs e) { pressed = false; Invalidate(); base.OnMouseUp(e); }
        protected override void OnEnabledChanged(EventArgs e) { Invalidate(); base.OnEnabledChanged(e); }
        protected override void OnPaint(PaintEventArgs e)
        {
            var g = e.Graphics; var rect = ClientRectangle;
            if (rect.Width < 2 || rect.Height < 2) return;
            Color top = Primary ? Color.FromArgb(177, 131, 65) : Color.FromArgb(65, 66, 52);
            Color bottom = Primary ? Color.FromArgb(104, 73, 37) : Color.FromArgb(32, 37, 30);
            if (!Enabled) { top = Color.FromArgb(36, 40, 33); bottom = Color.FromArgb(25, 30, 26); }
            else if (pressed) { var swap = top; top = bottom; bottom = swap; }
            else if (hover) { top = ControlPaint.Light(top, .2f); bottom = ControlPaint.Light(bottom, .12f); }
            using (var texture = new TextureBrush(LauncherTheme.Metal)) g.FillRectangle(texture, rect);
            using (var brush = new LinearGradientBrush(rect, Color.FromArgb(224, top), Color.FromArgb(237, bottom), 90f)) g.FillRectangle(brush, rect);
            LauncherTheme.Box(g, rect, Enabled && (hover || Primary) ? LauncherTheme.Brass : LauncherTheme.Line);
            LauncherTheme.Box(g, Rectangle.Inflate(rect, -2, -2), Color.FromArgb(80, 153, 144, 107));
            var color = Enabled ? (Primary ? Color.FromArgb(255, 239, 202) : LauncherTheme.Text) : Color.FromArgb(112, 121, 105);
            if (!String.IsNullOrEmpty(Glyph))
            {
                int cx = Width / 2, cy = Height / 2, span = Math.Max(4, Height / 7);
                using (var pen = new Pen(hover && Glyph == "close" ? LauncherTheme.Red : color, Math.Max(1, Height / 24f)))
                {
                    if (Glyph == "close") { g.DrawLine(pen, cx - span, cy - span, cx + span, cy + span); g.DrawLine(pen, cx + span, cy - span, cx - span, cy + span); }
                    else if (Glyph == "min") g.DrawLine(pen, cx - span, cy + span / 2, cx + span, cy + span / 2);
                    else if (Glyph == "max") g.DrawRectangle(pen, cx - span, cy - span, span * 2, span * 2);
                    else
                    {
                        g.DrawRectangle(pen, cx - span + 2, cy - span - 2, span * 2, span * 2);
                        LauncherTheme.Fill(g, new Rectangle(cx - span - 2, cy - span + 2, span * 2, span * 2), bottom);
                        g.DrawRectangle(pen, cx - span - 2, cy - span + 2, span * 2, span * 2);
                    }
                }
            }
            else LauncherTheme.Write(g, Text, Font, Rectangle.Inflate(rect, -8, -3), color,
                TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
            if (Focused && ShowFocusCues) ControlPaint.DrawFocusRectangle(g, Rectangle.Inflate(rect, -5, -5), LauncherTheme.Brass, bottom);
        }
    }

    // Paint the whole window while using standard OS messages for movement and resizing.
    public class IndustrialForm : Form
    {
        protected readonly float UiScale;
        readonly MetalButton minimize, maximize, close;
        readonly ToolTip chromeTips = new ToolTip();
        public IndustrialForm()
        {
            using (var graphics = Graphics.FromHwnd(IntPtr.Zero)) UiScale = graphics.DpiX / 96f;
            Font = new Font("Malgun Gothic", 10f);
            BackColor = LauncherTheme.Ink; ForeColor = LauncherTheme.Text;
            FormBorderStyle = FormBorderStyle.None; AutoScaleMode = AutoScaleMode.None;
            DoubleBuffered = true; ResizeRedraw = true; StartPosition = FormStartPosition.CenterScreen;
            minimize = Chrome("min", "최소화"); maximize = Chrome("max", "최대화 / 복원"); close = Chrome("close", "닫기");
            minimize.Click += delegate { WindowState = FormWindowState.Minimized; };
            maximize.Click += delegate { WindowState = WindowState == FormWindowState.Maximized ? FormWindowState.Normal : FormWindowState.Maximized; };
            close.Click += delegate { Close(); };
        }
        protected int P(int value) { return (int)Math.Round(value * UiScale); }
        protected Rectangle R(int x, int y, int width, int height) { return new Rectangle(P(x), P(y), P(width), P(height)); }
        MetalButton Chrome(string glyph, string name)
        {
            var button = new MetalButton { Glyph = glyph, AccessibleName = name, TabStop = false };
            chromeTips.SetToolTip(button, name); Controls.Add(button); return button;
        }
        protected bool IsChrome(Control control) { return control == minimize || control == maximize || control == close; }
        protected override CreateParams CreateParams
        {
            get { var cp = base.CreateParams; cp.Style |= 0x00080000 | 0x00020000 | 0x00010000; return cp; }
        }
        protected override void OnLayout(LayoutEventArgs e)
        {
            base.OnLayout(e);
            if (close == null) return;
            close.SetBounds(ClientSize.Width - P(54), P(9), P(38), P(28));
            maximize.SetBounds(ClientSize.Width - P(96), P(9), P(38), P(28));
            minimize.SetBounds(ClientSize.Width - P(138), P(9), P(38), P(28));
            maximize.Glyph = WindowState == FormWindowState.Maximized ? "restore" : "max";
            close.BringToFront(); maximize.BringToFront(); minimize.BringToFront();
        }
        protected override void OnPaint(PaintEventArgs e)
        {
            base.OnPaint(e);
            var g = e.Graphics; var rect = ClientRectangle;
            if (rect.Width < 2 || rect.Height < 2) return;
            using (var texture = new TextureBrush(LauncherTheme.Metal)) g.FillRectangle(texture, rect);
            using (var brush = new LinearGradientBrush(rect, Color.FromArgb(80, 85, 78, 55), Color.FromArgb(100, 30, 35, 29), 30f)) g.FillRectangle(brush, rect);
            LauncherTheme.Fill(g, Rectangle.Inflate(rect, -P(7), -P(7)), LauncherTheme.Ink);
            var titleStrip = new Rectangle(P(8), P(8), Width - P(16), P(34));
            using (var texture = new TextureBrush(LauncherTheme.Metal)) g.FillRectangle(texture, titleStrip);
            LauncherTheme.Fill(g, titleStrip, Color.FromArgb(206, 27, 33, 25));
            LauncherTheme.Box(g, rect, Color.FromArgb(133, 115, 77));
            LauncherTheme.Box(g, Rectangle.Inflate(rect, -P(3), -P(3)), Color.FromArgb(9, 14, 11));
            LauncherTheme.Box(g, Rectangle.Inflate(rect, -P(6), -P(6)), Color.FromArgb(83, 77, 56));
            LauncherTheme.Write(g, Text.ToUpperInvariant(), Font, new Rectangle(P(34), P(12), Width - P(190), P(22)), LauncherTheme.Muted, TextFormatFlags.VerticalCenter);
            LauncherTheme.Rivet(g, P(17), P(20), P(6));
            LauncherTheme.Rivet(g, P(13), Height - P(20), P(7));
            LauncherTheme.Rivet(g, Width - P(21), Height - P(20), P(7));
        }
        protected override void WndProc(ref Message m)
        {
            // Update only activation state on return so the system title bar does not cover the custom header.
            if (m.Msg == 0x86 && WindowState != FormWindowState.Minimized) m.LParam = new IntPtr(-1);
            if (m.Msg == 0x83 && m.WParam != IntPtr.Zero) { m.Result = IntPtr.Zero; return; }
            if (m.Msg == 0x84)
            {
                long packed = m.LParam.ToInt64();
                var point = PointToClient(new Point((short)(packed & 0xffff), (short)((packed >> 16) & 0xffff)));
                int edge = P(8), result = 1;
                bool left = point.X < edge, right = point.X >= Width - edge;
                bool top = point.Y < edge, bottom = point.Y >= Height - edge;
                if (WindowState != FormWindowState.Maximized)
                    result = top ? (left ? 13 : right ? 14 : 12) : bottom ? (left ? 16 : right ? 17 : 15) : left ? 10 : right ? 11 : 1;
                if (result == 1 && point.Y < P(43) && point.X < Width - P(144)) result = 2;
                m.Result = (IntPtr)result; return;
            }
            if (m.Msg == 0x24)
            {
                base.WndProc(ref m);
                var screen = Screen.FromHandle(Handle);
                var info = (MinMaxInfo)Marshal.PtrToStructure(m.LParam, typeof(MinMaxInfo));
                info.MaxPosition = new Point(screen.WorkingArea.Left - screen.Bounds.Left, screen.WorkingArea.Top - screen.Bounds.Top);
                info.MaxSize = screen.WorkingArea.Size;
                info.MinTrackSize = MinimumSize;
                Marshal.StructureToPtr(info, m.LParam, false); m.Result = IntPtr.Zero; return;
            }
            base.WndProc(ref m);
        }
        [StructLayout(LayoutKind.Sequential)]
        struct MinMaxInfo { public Point Reserved; public Size MaxSize; public Point MaxPosition; public Size MinTrackSize; public Size MaxTrackSize; }
        protected override void Dispose(bool disposing)
        {
            if (disposing) chromeTips.Dispose();
            base.Dispose(disposing);
        }
    }

    // Draw rows and checkmarks while preserving original list check states and keyboard behavior.
    internal sealed class ModListView : ListView
    {
        readonly ImageList rows;
        readonly ToolTip cellTip = new ToolTip { InitialDelay = 450, ReshowDelay = 100, AutoPopDelay = 15000 };
        ListViewItem.ListViewSubItem tipCell;
        readonly float scale;
        bool fittingColumns;
        int fittedWidth;
        public ModListView(float dpiScale)
        {
            scale = dpiScale; DoubleBuffered = true; OwnerDraw = true;
            BackColor = LauncherTheme.Ink; ForeColor = LauncherTheme.Text; BorderStyle = BorderStyle.None;
            CheckBoxes = true; View = View.Details; FullRowSelect = true; HideSelection = false; MultiSelect = false;
            HeaderStyle = ColumnHeaderStyle.Nonclickable;
            ShowItemToolTips = false;
            rows = new ImageList { ImageSize = new Size(1, (int)(46 * scale)), ColorDepth = ColorDepth.Depth32Bit };
            SmallImageList = rows;
            Columns.Add("모드 / 적용 순서"); Columns.Add("버전"); Columns.Add("상태"); Columns.Add("멀티플레이");
        }
        protected override void OnResize(EventArgs e)
        {
            base.OnResize(e);
            if (Columns.Count != 4 || fittingColumns || fittedWidth == ClientSize.Width) return;
            fittingColumns = true;
            fittedWidth = ClientSize.Width;
            try
            {
                BeginUpdate();
                Columns[0].Width = Math.Max((int)(180 * scale), ClientSize.Width - (int)(78 * scale) - (int)(86 * scale) - (int)(132 * scale) - 1);
                Columns[1].Width = (int)(78 * scale);
                Columns[2].Width = (int)(86 * scale);
                Columns[3].Width = (int)(132 * scale);
                EndUpdate();
            }
            finally { fittingColumns = false; }
        }
        protected override void OnHandleCreated(EventArgs e) { base.OnHandleCreated(e); OnResize(EventArgs.Empty); }
        // Show explanations only over the status cell; clear them immediately over other cells or empty areas.
        protected override void OnMouseMove(MouseEventArgs e)
        {
            base.OnMouseMove(e);
            var hit = HitTest(e.Location);
            var cell = hit.Item!=null && hit.SubItem!=null && hit.Item.SubItems.IndexOf(hit.SubItem)==3 ? hit.SubItem : null;
            if (Object.ReferenceEquals(cell, tipCell)) return;
            tipCell = cell;
            cellTip.Hide(this);
            cellTip.SetToolTip(this, cell==null ? String.Empty : cell.Tag as string ?? String.Empty);
        }
        void ClearCellTip()
        {
            tipCell = null;
            cellTip.Hide(this);
            cellTip.SetToolTip(this, String.Empty);
        }
        protected override void OnMouseLeave(EventArgs e) { ClearCellTip(); base.OnMouseLeave(e); }
        protected override void OnMouseWheel(MouseEventArgs e) { ClearCellTip(); base.OnMouseWheel(e); }
        // Fit columns to window width to avoid losing vertical space to a horizontal scrollbar.
        protected override void WndProc(ref Message m)
        {
            if (m.Msg == 0x115 || m.Msg == 0x201 || m.Msg == 0x203) ClearCellTip();
            if (m.Msg == 0x201 || m.Msg == 0x203)
            {
                long packed = m.LParam.ToInt64();
                var point = new Point((short)(packed & 0xffff), (short)((packed >> 16) & 0xffff));
                var hit = HitTest(point);
                // Consume input before default checkbox handling to avoid toggling twice.
                if (point.X >= 0 && point.X < (int)(40 * scale) && hit.Item != null)
                {
                    Focus(); hit.Item.Selected = true; hit.Item.Focused = true;
                    hit.Item.Checked = !hit.Item.Checked;
                    m.Result = IntPtr.Zero; return;
                }
            }
            base.WndProc(ref m);
            if ((m.Msg == 0x47 || m.Msg == 0x0f) && (GetWindowLong(Handle, -16) & 0x00100000) != 0)
                ShowScrollBar(Handle, 0, false);
        }
        [DllImport("user32.dll", EntryPoint = "GetWindowLongW")] static extern int GetWindowLong(IntPtr window, int index);
        [DllImport("user32.dll")] static extern bool ShowScrollBar(IntPtr window, int bar, bool show);
        protected override void OnDrawColumnHeader(DrawListViewColumnHeaderEventArgs e)
        {
            var fill = e.Bounds;
            if (e.ColumnIndex == Columns.Count - 1) fill.Width += 3;
            LauncherTheme.Fill(e.Graphics, fill, Color.FromArgb(35, 41, 33));
            var bounds = e.Bounds; bounds.X += (int)(12 * scale); bounds.Width -= (int)(16 * scale);
            LauncherTheme.Write(e.Graphics, e.Header.Text, Font, bounds, LauncherTheme.Muted, TextFormatFlags.VerticalCenter);
        }
        protected override void OnDrawItem(DrawListViewItemEventArgs e) { }
        protected override void OnDrawSubItem(DrawListViewSubItemEventArgs e)
        {
            bool selected = e.Item.Selected;
            LauncherTheme.Fill(e.Graphics, e.Bounds, selected ? Color.FromArgb(52, 54, 37) : e.ItemIndex % 2 == 0 ? Color.FromArgb(21, 27, 23) : LauncherTheme.Ink);
            var bounds = e.Bounds; bounds.X += (int)(12 * scale); bounds.Width -= (int)(16 * scale);
            if (e.ColumnIndex == 0)
            {
                int size = (int)(18 * scale);
                var check = new Rectangle(bounds.X, bounds.Y + (bounds.Height - size) / 2, size, size);
                LauncherTheme.Fill(e.Graphics, check, e.Item.Checked ? Color.FromArgb(131, 103, 56) : Color.FromArgb(11, 15, 12));
                LauncherTheme.Box(e.Graphics, check, e.Item.Checked ? LauncherTheme.Brass : LauncherTheme.Line);
                if (e.Item.Checked)
                    using (var pen = new Pen(Color.FromArgb(245, 229, 190), Math.Max(1.5f, 2 * scale)))
                        e.Graphics.DrawLines(pen, new[] { new Point(check.X + size / 5, check.Y + size / 2), new Point(check.X + size * 2 / 5, check.Y + size * 3 / 4), new Point(check.X + size * 4 / 5, check.Y + size / 4) });
                bounds.X += (int)(31 * scale); bounds.Width -= (int)(31 * scale);
                var number = bounds; number.Width = (int)(29 * scale);
                LauncherTheme.Write(e.Graphics, (e.ItemIndex + 1).ToString("00"), Font, number, LauncherTheme.Brass, TextFormatFlags.VerticalCenter);
                bounds.X += (int)(34 * scale); bounds.Width -= (int)(34 * scale);
                if (selected) LauncherTheme.Fill(e.Graphics, new Rectangle(e.Bounds.X, e.Bounds.Y, Math.Max(2, (int)(3 * scale)), e.Bounds.Height), LauncherTheme.Brass);
            }
            Color text = e.ColumnIndex == 2 ? (e.Item.ForeColor == LauncherTheme.Red ? LauncherTheme.Red : e.Item.Checked ? LauncherTheme.Green : LauncherTheme.Muted) : LauncherTheme.Text;
            if(e.ColumnIndex==3)
            {
                string multiplayer=MultiplayerCompatibility.Status(e.Item.Tag as ModEntry);
                text=multiplayer=="supported" ? LauncherTheme.Green : multiplayer=="unsupported" ? LauncherTheme.Red : LauncherTheme.Muted;
            }
            LauncherTheme.Write(e.Graphics, e.SubItem.Text, Font, bounds, text, TextFormatFlags.VerticalCenter);
            if (selected && Focused && e.ColumnIndex == 0) ControlPaint.DrawFocusRectangle(e.Graphics, Rectangle.Inflate(e.Bounds, -2, -2), LauncherTheme.Brass, LauncherTheme.Panel);
        }
        protected override void Dispose(bool disposing) { if (disposing) { cellTip.Dispose(); rows.Dispose(); } base.Dispose(disposing); }
    }

    internal sealed class BriefingText : TextBox
    {
        bool adjusting;
        public BriefingText()
        {
            Multiline = ReadOnly = WordWrap = true; BorderStyle = BorderStyle.None;
            BackColor = LauncherTheme.Panel; ForeColor = LauncherTheme.Text;
        }
        // Show scrollbars only for long descriptions; leave short descriptions uncluttered.
        void FitScrollBar()
        {
            if (adjusting || ClientSize.Width < 1 || ClientSize.Height < 1) return;
            adjusting = true;
            try
            {
                int height = TextRenderer.MeasureText(Text, Font,
                    new Size(Math.Max(1, Width - SystemInformation.VerticalScrollBarWidth - 4), Int32.MaxValue),
                    TextFormatFlags.WordBreak | TextFormatFlags.TextBoxControl | TextFormatFlags.NoPadding).Height;
                var desired = height > Height ? ScrollBars.Vertical : ScrollBars.None;
                if (ScrollBars != desired) ScrollBars = desired;
            }
            finally { adjusting = false; }
        }
        protected override void OnTextChanged(EventArgs e) { base.OnTextChanged(e); FitScrollBar(); }
        protected override void OnSizeChanged(EventArgs e) { base.OnSizeChanged(e); FitScrollBar(); }
    }

    internal sealed class ThemeDialog : IndustrialForm
    {
        readonly BriefingText body;
        readonly MetalButton done;
        public ThemeDialog(string title, string message)
        {
            Text = title; ClientSize = new Size(P(640), P(490)); MinimumSize = new Size(P(500), P(340));
            StartPosition = FormStartPosition.CenterParent; ShowInTaskbar = false;
            body = new BriefingText { BackColor = LauncherTheme.Ink, Text = message, TabStop = false };
            done = new MetalButton { Text = "확인", Primary = true, DialogResult = DialogResult.OK };
            Controls.Add(body); Controls.Add(done); AcceptButton = CancelButton = done; PerformLayout();
        }
        protected override void OnLayout(LayoutEventArgs e)
        {
            base.OnLayout(e); if (body == null) return;
            body.SetBounds(P(28), P(66), ClientSize.Width - P(56), ClientSize.Height - P(150));
            done.SetBounds(ClientSize.Width - P(150), ClientSize.Height - P(66), P(122), P(38));
        }
        public static void ShowMessage(IWin32Window owner, string title, string message)
        { using (var dialog = new ThemeDialog(title, message)) dialog.ShowDialog(owner); }
    }
}
