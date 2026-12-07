using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Threading.Tasks;
using System.Windows.Forms;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

namespace Genjutsu
{
    /// <summary>
    /// The game window: the website in WebView2. Only the website (and Discord's sign-in, for linking an
    /// account) opens inside; payment pages and every other link open in the browser. F11 or the
    /// game's own Fullscreen button fill the screen. The game files never live in the launcher, so the
    /// website's own protections stay in force.
    /// </summary>
    internal sealed class MainForm : Form
    {
        /// <summary>F11 reaches the launcher even while the page has the keyboard.</summary>
        private const string KeysScript = "addEventListener('keydown',function(e){if(e.key==='F11'&&!e.repeat&&window.chrome&&chrome.webview){e.preventDefault();chrome.webview.postMessage('gj:f11');}},true);";

        private static CoreWebView2Environment env;   // one browser profile for every window

        private readonly WebView2 web = new WebView2();
        private readonly bool popup;
        private readonly Timer recheck = new Timer { Interval = 6 * 60 * 60 * 1000 };
        private bool full;
        private bool updating;
        private FormWindowState before;

        public MainForm() : this(false)
        {
        }

        private MainForm(bool popup)
        {
            this.popup = popup;
            Text = "Genjutsu";
            Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
            BackColor = Color.Black;
            MinimumSize = new Size(640, 400);
            web.DefaultBackgroundColor = Color.Black;
            web.Dock = DockStyle.Fill;
            Controls.Add(web);
            if (popup)
            {
                StartPosition = FormStartPosition.CenterScreen;
                Size = Place.Scaled(1100, 760);
            }
            else
            {
                Place.Restore(this);
            }
        }

        protected override async void OnLoad(EventArgs e)
        {
            base.OnLoad(e);
            if (popup)
            {
                return;   // the window that opened it hands it its page
            }
            try
            {
                await Open();
            }
            catch (WebView2RuntimeNotFoundException)
            {
                NoRuntime();
            }
            catch (Exception x)
            {
                Log.Write("window: " + x);
                MessageBox.Show(this, "Genjutsu could not open its window.\n\n" + x.Message, "Genjutsu", MessageBoxButtons.OK, MessageBoxIcon.Error);
                Close();
            }
        }

        private async Task Open()
        {
            Loader.Prepare();
            if (!Config.Local)
            {
                // a player's environment cannot switch on developer tools or another browser
                foreach (string v in new[] { "WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS", "WEBVIEW2_BROWSER_EXECUTABLE_FOLDER", "WEBVIEW2_USER_DATA_FOLDER", "WEBVIEW2_RELEASE_CHANNEL_PREFERENCE", "WEBVIEW2_PIPE_FOR_SCRIPT_DEBUGGER" })
                {
                    Environment.SetEnvironmentVariable(v, null);
                }
            }
            CoreWebView2Environment.GetAvailableBrowserVersionString();   // WebView2RuntimeNotFoundException without it
            env = await CoreWebView2Environment.CreateAsync(null, Path.Combine(Paths.Data, "WebView2"),
                new CoreWebView2EnvironmentOptions("--autoplay-policy=no-user-gesture-required"));
            await web.EnsureCoreWebView2Async(env);
            await Wire();

            // the pages the website's service worker fetches carry no User-Agent of ours: the cookie tells it too
            CoreWebView2CookieManager jar = web.CoreWebView2.CookieManager;
            CoreWebView2Cookie cookie = jar.CreateCookie("gj_shell", "windows/" + Config.Version, Config.Host, "/");
            cookie.Expires = DateTime.Now.AddYears(1);
            cookie.IsSecure = Config.Base.StartsWith("https:", StringComparison.Ordinal);
            cookie.SameSite = CoreWebView2CookieSameSiteKind.Lax;
            jar.AddOrUpdateCookie(cookie);

            web.CoreWebView2.Navigate(Config.Base + "/play");
            CheckForUpdate();
            recheck.Tick += (s, a) => CheckForUpdate();
            recheck.Start();
        }

        private async Task Wire()
        {
            CoreWebView2 core = web.CoreWebView2;
            CoreWebView2Settings s = core.Settings;
            // the website knows the launcher and its version (outdated launchers get the update page)
            s.UserAgent = s.UserAgent + " GenjutsuShell/windows/" + Config.Version;
            s.AreDevToolsEnabled = Config.Local;
            s.IsStatusBarEnabled = false;
            s.IsZoomControlEnabled = false;
            s.IsPinchZoomEnabled = false;
            s.IsSwipeNavigationEnabled = false;
            s.IsBuiltInErrorPageEnabled = false;
            s.AreHostObjectsAllowed = false;

            core.NavigationStarting += (o, e) =>
            {
                if (!Rules.Inside(e.Uri))
                {
                    e.Cancel = true;
                    Rules.Outside(e.Uri);
                }
            };
            core.NewWindowRequested += OnNewWindow;
            core.NavigationCompleted += (o, e) =>
            {
                if (!e.IsSuccess && Offline.IsConnection(e.WebErrorStatus))
                {
                    core.NavigateToString(Offline.Page());
                }
            };
            core.ContainsFullScreenElementChanged += (o, e) => SetFull(core.ContainsFullScreenElement);
            core.PermissionRequested += (o, e) => e.State = CoreWebView2PermissionState.Deny;
            core.DownloadStarting += (o, e) =>
            {
                e.Cancel = true;
                Rules.Outside(e.DownloadOperation.Uri);
            };
            core.WindowCloseRequested += (o, e) => Close();
            core.WebMessageReceived += OnMessage;
            core.ProcessFailed += OnProcessFailed;
            await core.AddScriptToExecuteOnDocumentCreatedAsync(KeysScript);
        }

        private async void OnNewWindow(object sender, CoreWebView2NewWindowRequestedEventArgs e)
        {
            if (!Rules.Inside(e.Uri))
            {
                e.Handled = true;
                Rules.Outside(e.Uri);
                return;
            }
            // a page of the website: a second window, signed in like the first (the game keeps running)
            CoreWebView2Deferral wait = e.GetDeferral();
            try
            {
                var w = new MainForm(true);
                w.Show();
                await w.web.EnsureCoreWebView2Async(env);
                await w.Wire();
                e.NewWindow = w.web.CoreWebView2;
                e.Handled = true;
            }
            catch (Exception x)
            {
                Log.Write("new window: " + x.Message);
                e.Handled = true;
            }
            finally
            {
                wait.Complete();
            }
        }

        private async void OnMessage(object sender, CoreWebView2WebMessageReceivedEventArgs e)
        {
            string message;
            try
            {
                message = e.TryGetWebMessageAsString();
            }
            catch (ArgumentException)
            {
                return;
            }
            if (message != "gj:f11" || !Rules.Ours(e.Source))
            {
                return;
            }
            if (web.CoreWebView2.ContainsFullScreenElement)
            {
                await web.CoreWebView2.ExecuteScriptAsync("document.exitFullscreen()");
            }
            else
            {
                SetFull(!full);
            }
        }

        private void OnProcessFailed(object sender, CoreWebView2ProcessFailedEventArgs e)
        {
            Log.Write("browser process failed: " + e.ProcessFailedKind);
            if (e.ProcessFailedKind == CoreWebView2ProcessFailedKind.BrowserProcessExited)
            {
                if (!popup)
                {
                    // the whole browser went away: the launcher starts again
                    Installer.Start(Application.ExecutablePath, "--wait");
                }
                Close();
            }
            else if (e.ProcessFailedKind == CoreWebView2ProcessFailedKind.RenderProcessExited)
            {
                web.CoreWebView2.Reload();
            }
        }

        /// <summary>Full screen: no border, over the task bar; back to the window as it was.</summary>
        private void SetFull(bool on)
        {
            if (on == full)
            {
                return;
            }
            full = on;
            if (on)
            {
                before = WindowState;
                if (WindowState == FormWindowState.Maximized)
                {
                    WindowState = FormWindowState.Normal;   // maximised again without a border it covers the task bar
                }
                FormBorderStyle = FormBorderStyle.None;
                WindowState = FormWindowState.Maximized;
            }
            else
            {
                FormBorderStyle = FormBorderStyle.Sizable;
                WindowState = before;
            }
        }

        private async void CheckForUpdate()
        {
            if (popup || updating)
            {
                return;
            }
            Updater.Release r = await Updater.Check();
            if (r == null || !r.IsNewer || IsDisposed)
            {
                return;
            }
            if (!r.Required)
            {
                // a newer launcher: fetched now, in use from the next start
                if (!Updater.IsStaged(r))
                {
                    await Updater.Download(r, null);
                }
                return;
            }
            // below the minimum version: it updates before it plays
            updating = true;
            using (var f = new UpdateForm(r))
            {
                f.ShowDialog(this);
            }
        }

        private void NoRuntime()
        {
            if (MessageBox.Show(this, "Genjutsu needs Microsoft Edge WebView2, a free part of Windows. Install it, then start Genjutsu again.\n\nOpen the download now?",
                    "Genjutsu", MessageBoxButtons.YesNo, MessageBoxIcon.Information) == DialogResult.Yes)
            {
                Rules.Outside("https://go.microsoft.com/fwlink/p/?LinkId=2124703");
            }
            Close();
        }

        protected override void OnFormClosing(FormClosingEventArgs e)
        {
            recheck.Stop();
            if (!popup)
            {
                Place.Save(this, full ? before : WindowState);
            }
            base.OnFormClosing(e);
        }
    }

    /// <summary>What opens inside the launcher and what goes to the browser.</summary>
    internal static class Rules
    {
        public static bool Ours(string uri)
        {
            Uri u;
            return Uri.TryCreate(uri, UriKind.Absolute, out u) && (u.Scheme == Uri.UriSchemeHttps || u.Scheme == Uri.UriSchemeHttp)
                && (u.Host.Equals(Config.Host, StringComparison.OrdinalIgnoreCase) || u.Host.Equals("www." + Config.Host, StringComparison.OrdinalIgnoreCase));
        }

        /// <summary>The website, the offline page, and Discord's sign-in for linking an account (it comes back to the website).</summary>
        public static bool Inside(string uri)
        {
            if (Ours(uri) || uri.StartsWith("about:", StringComparison.OrdinalIgnoreCase) || uri.StartsWith("data:", StringComparison.OrdinalIgnoreCase))
            {
                return true;
            }
            Uri u;
            return Uri.TryCreate(uri, UriKind.Absolute, out u) && u.Scheme == Uri.UriSchemeHttps && u.Host.Equals("discord.com", StringComparison.OrdinalIgnoreCase)
                && (u.AbsolutePath.StartsWith("/oauth2/", StringComparison.Ordinal) || u.AbsolutePath == "/login");
        }

        /// <summary>Opens a link in the computer's browser (web and mail links only).</summary>
        public static void Outside(string uri)
        {
            Uri u;
            if (!Uri.TryCreate(uri, UriKind.Absolute, out u) || (u.Scheme != Uri.UriSchemeHttps && u.Scheme != Uri.UriSchemeHttp && u.Scheme != Uri.UriSchemeMailto))
            {
                Log.Write("link refused: " + (u != null ? u.Scheme : "?") + ":");
                return;
            }
            Log.Write("to the browser: " + u.GetLeftPart(UriPartial.Path));
            if (Config.Local && Environment.GetEnvironmentVariable("GENJUTSU_TEST") == "1")
            {
                return;   // automated tests of a local build: the log line is enough
            }
            try
            {
                Process.Start(new ProcessStartInfo(u.AbsoluteUri) { UseShellExecute = true });
            }
            catch (Exception e)
            {
                Log.Write("browser: " + e.Message);
            }
        }
    }

    /// <summary>The page shown when the website cannot be reached.</summary>
    internal static class Offline
    {
        public static bool IsConnection(CoreWebView2WebErrorStatus status)
        {
            switch (status)
            {
                case CoreWebView2WebErrorStatus.CannotConnect:
                case CoreWebView2WebErrorStatus.HostNameNotResolved:
                case CoreWebView2WebErrorStatus.Timeout:
                case CoreWebView2WebErrorStatus.Disconnected:
                case CoreWebView2WebErrorStatus.ConnectionAborted:
                case CoreWebView2WebErrorStatus.ConnectionReset:
                case CoreWebView2WebErrorStatus.ServerUnreachable:
                    return true;
                default:
                    return false;
            }
        }

        public static string Page()
        {
            return "<!doctype html><html><head><meta charset='utf-8'><title>Genjutsu</title>"
                + "<style>html,body{height:100%;margin:0;background:#0d0716;color:#e8dcf5;font:16px 'Segoe UI',sans-serif}"
                + "body{display:grid;place-content:center;text-align:center;gap:14px;padding:20px}"
                + "a{display:inline-block;padding:12px 26px;border-radius:6px;background:#8f2fd6;color:#fff;text-decoration:none;font-weight:700}</style>"
                + "</head><body><h2 style='margin:0'>No connection</h2><p style='margin:0'>Genjutsu needs the internet. Check it, then try again.</p>"
                + "<p><a href='" + Config.Base + "/play'>Try again</a></p></body></html>";
        }
    }

    /// <summary>WebView2Loader.dll (native, one per processor type) travels inside this file and is unpacked once.</summary>
    internal static class Loader
    {
        public static void Prepare()
        {
            string arch = (Environment.GetEnvironmentVariable("PROCESSOR_ARCHITECTURE") ?? "").ToUpperInvariant();
            string kind = arch == "ARM64" ? "arm64" : arch == "X86" ? "x86" : "x64";
            string dir = Path.Combine(Paths.Data, "loader", kind);
            string file = Path.Combine(dir, "WebView2Loader.dll");
            byte[] want;
            using (Stream s = typeof(Loader).Assembly.GetManifestResourceStream("WebView2Loader." + kind + ".dll"))
            using (var m = new MemoryStream())
            {
                s.CopyTo(m);
                want = m.ToArray();
            }
            if (!File.Exists(file) || !Same(File.ReadAllBytes(file), want))
            {
                Directory.CreateDirectory(dir);
                File.WriteAllBytes(file + ".tmp", want);
                if (File.Exists(file))
                {
                    File.Delete(file);
                }
                File.Move(file + ".tmp", file);
            }
            CoreWebView2Environment.SetLoaderDllFolderPath(dir);
        }

        private static bool Same(byte[] a, byte[] b)
        {
            if (a.Length != b.Length)
            {
                return false;
            }
            for (int i = 0; i < a.Length; i++)
            {
                if (a[i] != b[i])
                {
                    return false;
                }
            }
            return true;
        }
    }

    /// <summary>The game window opens where it was closed (when a screen still shows that place).</summary>
    internal static class Place
    {
        private static string Store => Path.Combine(Paths.Data, "window.txt");

        public static Size Scaled(int width, int height)
        {
            float k;
            using (Graphics g = Graphics.FromHwnd(IntPtr.Zero))
            {
                k = g.DpiX / 96f;
            }
            return new Size((int) (width * k), (int) (height * k));
        }

        public static void Restore(Form f)
        {
            f.StartPosition = FormStartPosition.Manual;
            Rectangle area = Screen.PrimaryScreen.WorkingArea;
            Size want = Scaled(1280, 860);
            var r = new Rectangle(0, 0, Math.Min(want.Width, area.Width * 9 / 10), Math.Min(want.Height, area.Height * 9 / 10));
            r.Location = new Point(area.Left + (area.Width - r.Width) / 2, area.Top + (area.Height - r.Height) / 2);
            bool max = false;
            try
            {
                string[] p = File.ReadAllText(Store).Split(' ');
                var saved = new Rectangle(int.Parse(p[0]), int.Parse(p[1]), int.Parse(p[2]), int.Parse(p[3]));
                foreach (Screen s in Screen.AllScreens)
                {
                    if (saved.Width >= 400 && saved.Height >= 300 && s.WorkingArea.IntersectsWith(saved))
                    {
                        r = saved;
                        max = p.Length > 4 && p[4] == "max";
                        break;
                    }
                }
            }
            catch (Exception)
            {
                // first start: the middle of the screen
            }
            f.Bounds = r;
            if (max)
            {
                f.WindowState = FormWindowState.Maximized;
            }
        }

        public static void Save(Form f, FormWindowState state)
        {
            Rectangle r = f.WindowState == FormWindowState.Normal ? f.Bounds : f.RestoreBounds;
            try
            {
                Directory.CreateDirectory(Paths.Data);
                File.WriteAllText(Store, r.X + " " + r.Y + " " + r.Width + " " + r.Height + (state == FormWindowState.Maximized ? " max" : ""));
            }
            catch (Exception)
            {
                // next time
            }
        }
    }
}
