using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Globalization;
using System.Threading;
using System.Windows.Forms;
using GitHubStreakWidget.Configuration;
using GitHubStreakWidget.Services;

namespace GitHubStreakWidget.UI
{
    internal sealed class HeatmapForm : Form
    {
        private const int Columns = 16;
        private const int Cell = 24;
        private const int Gap = 5;
        private const int GridLeft = 13;
        private const int GridTop = 42;
        private readonly GitHubContributionService contributionService;
        private readonly System.Windows.Forms.Timer refreshTimer;
        private readonly ToolTip tooltip;
        private readonly Dictionary<DateTime, int> counts = new Dictionary<DateTime, int>();
        private string status = "Loading GitHub contributions…";
        private bool loading;
        private Point dragOrigin;
        private bool dragging;

        public HeatmapForm(WidgetSettings settings, GitHubContributionService contributionService)
        {
            this.contributionService = contributionService;
            Text = "GitHub Contributions";
            ClientSize = new Size(488, 260);
            FormBorderStyle = FormBorderStyle.None;
            ShowInTaskbar = false;
            TopMost = true;
            StartPosition = FormStartPosition.Manual;
            Location = new Point(Screen.PrimaryScreen.WorkingArea.Right - Width - 26,
                Screen.PrimaryScreen.WorkingArea.Top + 28);
            BackColor = Color.FromArgb(13, 10, 24);
            DoubleBuffered = true;
            SetStyle(ControlStyles.ResizeRedraw | ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint, true);

            tooltip = new ToolTip { InitialDelay = 250, ReshowDelay = 100, AutoPopDelay = 5000 };
            refreshTimer = new System.Windows.Forms.Timer { Interval = (int)settings.RefreshInterval.TotalMilliseconds };
            refreshTimer.Tick += delegate { RefreshContributions(); };
            refreshTimer.Start();

            MouseDown += HandleMouseDown;
            MouseMove += HandleMouseMove;
            MouseUp += HandleMouseUp;
            MouseDoubleClick += delegate { RefreshContributions(); };
            MouseClick += delegate(object sender, MouseEventArgs e) { if (e.Button == MouseButtons.Right) Close(); };
            FormClosed += delegate
            {
                refreshTimer.Stop();
                refreshTimer.Dispose();
                tooltip.Dispose();
            };
            RefreshContributions();
        }

        private void RefreshContributions()
        {
            if (loading) return;
            loading = true;
            status = "Updating contributions…";
            Invalidate();
            ThreadPool.QueueUserWorkItem(delegate
            {
                Dictionary<DateTime, int> result;
                string error;
                bool succeeded = contributionService.TryFetch(out result, out error);
                if (IsDisposed) return;
                try
                {
                    BeginInvoke((Action)delegate
                    {
                        loading = false;
                        if (succeeded)
                        {
                            counts.Clear();
                            foreach (var entry in result) counts[entry.Key] = entry.Value;
                            status = null;
                        }
                        else status = error;
                        Invalidate();
                    });
                }
                catch (InvalidOperationException) { }
            });
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            base.OnPaint(e);
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.ClearTypeGridFit;
            using (var bg = new SolidBrush(BackColor)) g.FillRectangle(bg, ClientRectangle);
            if (!String.IsNullOrEmpty(status))
            {
                using (var font = new Font("Segoe UI", 10, FontStyle.Bold))
                using (var brush = new SolidBrush(Color.FromArgb(220, 200, 195, 220)))
                using (var format = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
                    g.DrawString(status, font, brush, ClientRectangle, format);
                return;
            }

            DateTime today = DateTime.UtcNow.Date;
            DateTime firstDay = StartOfWeek(today).AddDays(-(Columns - 1) * 7);
            DrawMonthLabels(g, firstDay);
            for (int col = 0; col < Columns; col++)
            for (int row = 0; row < 7; row++)
            {
                DateTime date = firstDay.AddDays(col * 7 + row);
                if (date > today) continue;
                int count;
                if (!counts.TryGetValue(date, out count)) count = 0;
                DrawCell(g, col, row, count);
            }
        }

        private static DateTime StartOfWeek(DateTime date)
        {
            return date.AddDays(-(int)date.DayOfWeek).Date;
        }

        private void DrawMonthLabels(Graphics g, DateTime firstDay)
        {
            using (var font = new Font("Segoe UI", 10, FontStyle.Regular))
            using (var brush = new SolidBrush(Color.FromArgb(210, 183, 174, 225)))
            {
                for (int col = 0; col < Columns; col++)
                {
                    DateTime weekStart = firstDay.AddDays(col * 7);
                    DateTime weekEnd = weekStart.AddDays(6);
                    for (int day = 0; day < 7; day++)
                    {
                        DateTime date = weekStart.AddDays(day);
                        if (date.Day == 1 && date >= firstDay && date <= weekEnd)
                            g.DrawString(date.ToString("MMM", CultureInfo.InvariantCulture), font, brush,
                                GridLeft + col * (Cell + Gap) - 2, 9);
                    }
                }
            }
        }

        private void DrawCell(Graphics g, int col, int row, int count)
        {
            int x = GridLeft + col * (Cell + Gap);
            int y = GridTop + row * (Cell + Gap);
            var rect = new Rectangle(x, y, Cell, Cell);
            Color color = count > 0 ? Color.FromArgb(0, 220, 255) : Color.FromArgb(255, 45, 165);
            using (var path = RoundedRectangle(rect, 6))
            {
                using (var glow = new Pen(Color.FromArgb(80, color), 4))
                {
                    glow.LineJoin = LineJoin.Round;
                    g.DrawPath(glow, path);
                }
                using (var halo = new Pen(Color.FromArgb(135, color), 2))
                {
                    halo.LineJoin = LineJoin.Round;
                    g.DrawPath(halo, path);
                }
                using (var brush = new SolidBrush(Color.FromArgb(50, color))) g.FillPath(brush, path);
                using (var pen = new Pen(Color.FromArgb(235, color), 1.5f))
                {
                    pen.LineJoin = LineJoin.Round;
                    g.DrawPath(pen, path);
                }
            }
        }

        private static GraphicsPath RoundedRectangle(Rectangle rectangle, int radius)
        {
            int diameter = radius * 2;
            var path = new GraphicsPath();
            path.AddArc(rectangle.X, rectangle.Y, diameter, diameter, 180, 90);
            path.AddArc(rectangle.Right - diameter, rectangle.Y, diameter, diameter, 270, 90);
            path.AddArc(rectangle.Right - diameter, rectangle.Bottom - diameter, diameter, diameter, 0, 90);
            path.AddArc(rectangle.X, rectangle.Bottom - diameter, diameter, diameter, 90, 90);
            path.CloseFigure();
            return path;
        }

        private void HandleMouseDown(object sender, MouseEventArgs e)
        {
            if (e.Button != MouseButtons.Left) return;
            dragging = true;
            dragOrigin = e.Location;
        }

        private void HandleMouseMove(object sender, MouseEventArgs e)
        {
            if (dragging && (Control.MouseButtons & MouseButtons.Left) != 0)
            {
                Point screen = PointToScreen(e.Location);
                Location = new Point(screen.X - dragOrigin.X, screen.Y - dragOrigin.Y);
                return;
            }
            int col = (e.X - GridLeft) / (Cell + Gap);
            int row = (e.Y - GridTop) / (Cell + Gap);
            if (col < 0 || col >= Columns || row < 0 || row >= 7)
            {
                tooltip.SetToolTip(this, "");
                return;
            }
            DateTime date = StartOfWeek(DateTime.UtcNow.Date).AddDays(-(Columns - 1) * 7 + col * 7 + row);
            int count;
            if (date > DateTime.UtcNow.Date || !counts.TryGetValue(date.Date, out count))
            {
                tooltip.SetToolTip(this, "");
                return;
            }
            tooltip.SetToolTip(this, date.ToString("ddd, MMM d, yyyy", CultureInfo.InvariantCulture) + ": " + count
                + (count == 1 ? " contribution" : " contributions"));
        }

        private void HandleMouseUp(object sender, MouseEventArgs e)
        {
            if (e.Button == MouseButtons.Left) dragging = false;
        }
    }
}
