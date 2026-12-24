using System;
using System.Drawing;
using System.Windows.Forms;

namespace SteamCnBridge
{
    // Single manager window: each tab is one upstream adapter form, embedded
    // as a child control. Each adapter keeps its own state, so both can be
    // enabled and used from Steam at the same time.
    internal sealed class ManagerForm : Form
    {
        private readonly EndfieldSteamBridge.MainForm endfield;
        private readonly NTESteamBridge.MainForm neverness;

        public ManagerForm()
        {
            Text = ProductInfo.Name + " · " + ProductInfo.Tagline + " · v" + ProductInfo.Version;
            Font = new Font("Microsoft YaHei UI", 9.5f);
            BackColor = Color.FromArgb(240, 243, 247);
            StartPosition = FormStartPosition.CenterScreen;
            ClientSize = new Size(892, 812);
            MinimumSize = new Size(892, 850);
            AutoScaleMode = AutoScaleMode.Dpi;
            Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);

            var tabs = new TabControl { Dock = DockStyle.Fill, Font = new Font("Microsoft YaHei UI", 10.5f) };
            var endfieldPage = new TabPage("   终末地 · Endfield   ");
            var nevernessPage = new TabPage("   异环 · Neverness to Everness   ");
            endfieldPage.BackColor = Color.FromArgb(240, 243, 245);
            nevernessPage.BackColor = Color.FromArgb(240, 244, 248);

            endfield = new EndfieldSteamBridge.MainForm { TopLevel = false, FormBorderStyle = FormBorderStyle.None, Dock = DockStyle.Fill };
            neverness = new NTESteamBridge.MainForm { TopLevel = false, FormBorderStyle = FormBorderStyle.None, Dock = DockStyle.Fill };
            endfieldPage.Controls.Add(endfield);
            nevernessPage.Controls.Add(neverness);
            tabs.TabPages.Add(endfieldPage);
            tabs.TabPages.Add(nevernessPage);
            Controls.Add(tabs);

            Shown += delegate
            {
                // Shown on the adapter forms fires their initial detection.
                endfield.Show();
                neverness.Show();
            };
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                if (endfield != null) endfield.Dispose();
                if (neverness != null) neverness.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
