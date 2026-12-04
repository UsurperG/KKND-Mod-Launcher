using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Linq;
using System.Windows.Forms;

namespace KKND.Mods
{
    public sealed partial class LauncherForm
    {
        // Combine fixed margins and display scaling to prevent list and button overlap when resizing.
        protected override void OnLayout(LayoutEventArgs e)
        {
            base.OnLayout(e);
            if (launch == null) return;
            int side = ClientSize.Width - P(264), leftWidth = side - P(42);
            list.SetBounds(P(36), P(264), leftWidth - P(24), ClientSize.Height - P(496));
            up.SetBounds(side + P(18), P(274), P(96), P(40));
            down.SetBounds(side + P(126), P(274), P(96), P(40));
            Controls["refresh"].SetBounds(side + P(18), P(328), P(96), P(40));
            Controls["verify"].SetBounds(side + P(126), P(328), P(96), P(40));
            Controls["editor"].SetBounds(side + P(18), P(378), P(204), P(40));
            details.SetBounds(P(40), ClientSize.Height - P(164), leftWidth - P(32), P(52));
            status.SetBounds(P(44), ClientSize.Height - P(83), ClientSize.Width - P(354), P(56));
            launch.SetBounds(ClientSize.Width - P(284), ClientSize.Height - P(84), P(260), P(56));
            Invalidate();
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            base.OnPaint(e);
            var g = e.Graphics; int width = ClientSize.Width, height = ClientSize.Height;
            if (width < P(500) || height < P(400)) return;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            var hero = new Rectangle(P(24), P(54), width - P(48), P(146));
            LauncherTheme.Fill(g, hero, LauncherTheme.Ink);
            var art = new Rectangle(P(407), P(54), width - P(431), P(146));
            int artWidth = Math.Min(640, LauncherTheme.Battle.Width), artTop = Math.Min(70, LauncherTheme.Battle.Height - 1);
            int artHeight = Math.Max(1, Math.Min(LauncherTheme.Battle.Height - artTop, artWidth * art.Height / art.Width));
            g.DrawImage(LauncherTheme.Battle, art, new Rectangle(0, artTop, artWidth, artHeight), GraphicsUnit.Pixel);
            using (var dark = new LinearGradientBrush(art, Color.FromArgb(215, 13, 17, 13), Color.FromArgb(145, 13, 17, 13), 0f)) g.FillRectangle(dark, art);
            g.DrawImage(LauncherTheme.Brand, R(25, 55, 382, 144), new Rectangle(0, 0, Math.Min(640, LauncherTheme.Brand.Width), Math.Min(242, LauncherTheme.Brand.Height)), GraphicsUnit.Pixel);
            using (var title = new Font("Bahnschrift", 24f, FontStyle.Bold))
                LauncherTheme.Write(g, "MOD LAUNCHER", title, new Rectangle(P(440), P(81), width - P(480), P(44)), LauncherTheme.Text);
            LauncherTheme.Write(g, "모드를 선택하고 전장을 준비하세요.", Font, new Rectangle(P(443), P(134), width - P(480), P(24)), LauncherTheme.Brass);
            LauncherTheme.Box(g, hero, LauncherTheme.Line);

            int side = width - P(264), leftWidth = side - P(42);
            DrawPanel(g, new Rectangle(P(24), P(220), leftWidth, height - P(440)));
            DrawPanel(g, new Rectangle(side, P(220), P(240), height - P(318)));
            DrawPanel(g, new Rectangle(P(24), height - P(202), leftWidth, P(104)));
            using (var heading = new Font("Bahnschrift", 11f, FontStyle.Bold))
            {
                LauncherTheme.Write(g, "MOD LOAD ORDER", heading, R(40, 235, 220, 24), LauncherTheme.Brass);
                LauncherTheme.Write(g, "CONTROL PANEL", heading, new Rectangle(side + P(18), P(237), P(204), P(24)), LauncherTheme.Brass);
                LauncherTheme.Write(g, "MOD BRIEFING", heading, new Rectangle(P(40), height - P(188), P(200), P(22)), LauncherTheme.Brass);
            }
            LauncherTheme.Write(g, entries.Count(x => x.Enabled) + " / " + entries.Count + "  활성", Font,
                new Rectangle(leftWidth - P(115), P(235), P(120), P(22)), LauncherTheme.Green, TextFormatFlags.Right);
            LauncherTheme.Write(g, "모드는 위에서 순서대로 덮어 씌워지며 적용 됩니다.", Font,
                new Rectangle(side + P(20), P(438), P(200), P(64)), LauncherTheme.Text, TextFormatFlags.WordBreak);
            using (var pen = new Pen(LauncherTheme.Line)) g.DrawLine(pen, P(24), height - P(88), width - P(306), height - P(88));
            using (var brush = new SolidBrush(running != null ? LauncherTheme.Green : launch != null && launch.Enabled ? LauncherTheme.Brass : LauncherTheme.Muted))
                g.FillEllipse(brush, P(27), height - P(61), P(7), P(7));
            if (height >= P(680))
                LauncherTheme.Write(g, "XTREME  /  MOD SYNC", Font, new Rectangle(side + P(20), height - P(130), P(200), P(22)), LauncherTheme.Muted);
        }

        void DrawPanel(Graphics g, Rectangle rect)
        {
            LauncherTheme.Fill(g, rect, LauncherTheme.Panel);
            LauncherTheme.Box(g, rect, LauncherTheme.Line);
            LauncherTheme.Box(g, Rectangle.Inflate(rect, -P(3), -P(3)), Color.FromArgb(8, 13, 10));
        }

        void SetEditingEnabled(bool enabled)
        {
            foreach (Control control in Controls) if (!IsChrome(control)) control.Enabled = enabled;
            status.Enabled = true;
        }
    }
}
