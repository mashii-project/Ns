using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

namespace Genjutsu
{
    /// <summary>
    /// Genjutsu for Windows: the live website in a window of its own (Edge WebView2), so new game
    /// content never needs a new launcher. The downloaded file installs itself for this Windows user
    /// (no admin rights, Installer), keeps itself up to date through the website's signed version
    /// check (Updater) and removes itself with --uninstall.
    /// </summary>
    internal static class Program
    {
        private static readonly Dictionary<string, Assembly> Embedded = new Dictionary<string, Assembly>();

        [STAThread]
        private static int Main(string[] args)
        {
            // the WebView2 libraries travel inside this file
            AppDomain.CurrentDomain.AssemblyResolve += Resolve;
            var flags = new HashSet<string>(args, StringComparer.OrdinalIgnoreCase);
            Log.Write("start " + Config.Version + (args.Length > 0 ? " " + string.Join(" ", args) : ""));
            try
            {
                if (flags.Contains("--uninstall"))
                {
                    return Installer.Uninstall(flags.Contains("--quiet")) ? 0 : 1;
                }
                if (!Installer.IsInstalledCopy)
                {
                    // the downloaded file: install this user's copy (or refresh it), then start that one
                    Installer.Start(Installer.Install(), null);
                    return 0;
                }
                return Run(flags.Contains("--wait"));
            }
            catch (Exception e)
            {
                Log.Write("fatal: " + e);
                MessageBox.Show("Genjutsu could not start.\n\n" + e.Message, "Genjutsu", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return 1;
            }
        }

        /// <summary>One game window at a time: a second start brings the first window forward.</summary>
        [MethodImpl(MethodImplOptions.NoInlining)]
        private static int Run(bool wait)
        {
            using (var single = new Mutex(false, @"Local\Genjutsu.Launcher"))
            {
                bool mine;
                try
                {
                    // after an update or a restart the old window may still be closing
                    mine = single.WaitOne(wait ? 20000 : 0);
                }
                catch (AbandonedMutexException)
                {
                    mine = true;
                }
                if (!mine)
                {
                    Native.ShowOther();
                    return 0;
                }
                try
                {
                    Installer.Tidy();
                    if (Updater.ApplyStaged())
                    {
                        return 0;   // the newer launcher fetched last time starts instead
                    }
                    Application.EnableVisualStyles();
                    Application.SetCompatibleTextRenderingDefault(false);
                    Application.Run(new MainForm());
                    return 0;
                }
                finally
                {
                    single.ReleaseMutex();
                }
            }
        }

        private static Assembly Resolve(object sender, ResolveEventArgs e)
        {
            string name = new AssemblyName(e.Name).Name;
            lock (Embedded)
            {
                Assembly found;
                if (Embedded.TryGetValue(name, out found))
                {
                    return found;
                }
                using (Stream s = typeof(Program).Assembly.GetManifestResourceStream(name + ".dll"))
                {
                    if (s == null)
                    {
                        return null;
                    }
                    var bytes = new MemoryStream();
                    s.CopyTo(bytes);
                    found = Assembly.Load(bytes.ToArray());
                }
                Embedded[name] = found;
                return found;
            }
        }
    }

    /// <summary>Where the launcher keeps its things (all per Windows user).</summary>
    internal static class Paths
    {
        public static readonly string Local = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);

        /// <summary>The browser profile (the sign-in), fetched updates, the window's place and the log.</summary>
        public static readonly string Data = Path.Combine(Local, "Genjutsu");
    }

    /// <summary>A short log for support questions (no links with their query, no passwords).</summary>
    internal static class Log
    {
        private static readonly object Gate = new object();

        public static void Write(string line)
        {
            try
            {
                lock (Gate)
                {
                    Directory.CreateDirectory(Paths.Data);
                    string file = Path.Combine(Paths.Data, "launcher.log");
                    var info = new FileInfo(file);
                    if (info.Exists && info.Length > 256 * 1024)
                    {
                        info.Delete();
                    }
                    File.AppendAllText(file, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " " + line + Environment.NewLine);
                }
            }
            catch (Exception)
            {
                // a log must never stop the game
            }
        }
    }

    internal static class Native
    {
        [DllImport("user32.dll")]
        private static extern bool SetForegroundWindow(IntPtr window);

        [DllImport("user32.dll")]
        private static extern bool ShowWindow(IntPtr window, int command);

        [DllImport("user32.dll")]
        private static extern bool IsIconic(IntPtr window);

        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        private static extern bool DeleteFile(string path);

        /// <summary>Brings the window of the Genjutsu that is already running to the front.</summary>
        public static void ShowOther()
        {
            int me = Process.GetCurrentProcess().Id;
            foreach (Process p in Process.GetProcessesByName("Genjutsu"))
            {
                using (p)
                {
                    if (p.Id == me || p.MainWindowHandle == IntPtr.Zero)
                    {
                        continue;
                    }
                    if (IsIconic(p.MainWindowHandle))
                    {
                        ShowWindow(p.MainWindowHandle, 9);   // SW_RESTORE
                    }
                    SetForegroundWindow(p.MainWindowHandle);
                    return;
                }
            }
        }

        /// <summary>Closes the other running launchers (before an uninstall).</summary>
        public static void CloseOthers()
        {
            int me = Process.GetCurrentProcess().Id;
            foreach (Process p in Process.GetProcessesByName("Genjutsu"))
            {
                using (p)
                {
                    try
                    {
                        if (p.Id == me)
                        {
                            continue;
                        }
                        if (!p.CloseMainWindow() || !p.WaitForExit(8000))
                        {
                            p.Kill();
                            p.WaitForExit(5000);
                        }
                    }
                    catch (Exception)
                    {
                        // already gone
                    }
                }
            }
        }

        /// <summary>The installed copy loses the downloaded file's "from the internet" mark (Windows asked once already).</summary>
        public static void ForgetDownloadMark(string file)
        {
            DeleteFile(file + ":Zone.Identifier");
        }
    }
}
