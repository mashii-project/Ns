using System;
using System.Drawing;
using System.Windows.Forms;

namespace Genjutsu
{
    /// <summary>
    /// A launcher below the website's minimum version updates before it plays: this window fetches the
    /// new launcher, swaps it in and starts it. If that fails, the website's Download page is offered.
    /// </summary>
    internal sealed class UpdateForm : Form
    {
        private readonly Updater.Release release;
        private readonly Label text = new Label();
        private readonly ProgressBar bar = new ProgressBar();
        private readonly Button site = new Button();
        private readonly Button close = new Button();

        public UpdateForm(Updater.Release release)
        {
            this.release = release;
            SuspendLayout();
            Text = "Genjutsu";
            Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
            FormBorderStyle = FormBorderStyle.FixedDialog;
            ControlBox = false;
            ShowInTaskbar = false;
            StartPosition = FormStartPosition.CenterParent;
            BackColor = Color.FromArgb(22, 12, 38);
            ForeColor = Color.FromArgb(234, 223, 249);
            Font = new Font("Segoe UI", 10f);
            AutoScaleDimensions = new SizeF(96f, 96f);
            AutoScaleMode = AutoScaleMode.Dpi;
            ClientSize = new Size(440, 160);

            text.SetBounds(20, 18, 400, 48);
            text.Text = "This Genjutsu is too old to play. Getting version " + release.Version + ": your account and ninjas stay as they are.";
            bar.SetBounds(20, 76, 400, 16);
            bar.Style = ProgressBarStyle.Continuous;
            site.SetBounds(20, 108, 250, 34);
            site.Text = "Download it from the website";
            site.Visible = false;
            site.Click += (s, e) =>
            {
                Rules.Outside(Config.Base + "/download");
                Application.Exit();
            };
            close.SetBounds(290, 108, 130, 34);
            close.Text = "Close";
            close.Visible = false;
            close.Click += (s, e) => Application.Exit();
            foreach (Button b in new[] { site, close })
            {
                b.FlatStyle = FlatStyle.Flat;
                b.BackColor = Color.FromArgb(124, 58, 237);
                b.ForeColor = Color.White;
            }
            Controls.AddRange(new Control[] { text, bar, site, close });
            ResumeLayout();
        }

        protected override async void OnShown(EventArgs e)
        {
            base.OnShown(e);
            bool ok = await Updater.Download(release, new Progress<int>(p => bar.Value = Math.Max(0, Math.Min(100, p))));
            if (ok)
            {
                text.Text = "Starting Genjutsu " + release.Version + "...";
                try
                {
                    Updater.Swap(release.Version);
                    Application.Exit();
                    return;
                }
                catch (Exception x)
                {
                    Log.Write("update: " + x.Message);
                }
            }
            text.Text = "The update could not be finished here. Get the new Genjutsu from the website: your account and ninjas stay as they are.";
            bar.Visible = false;
            site.Visible = true;
            close.Visible = true;
        }
    }
}
