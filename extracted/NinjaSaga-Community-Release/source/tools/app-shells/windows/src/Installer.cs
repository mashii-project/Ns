using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Windows.Forms;
using Microsoft.Win32;

namespace Genjutsu
{
    /// <summary>
    /// The launcher installs itself for this Windows user: %LOCALAPPDATA%\Programs\Genjutsu, a Start
    /// menu and a desktop shortcut, and an entry in Settings, Apps to remove it. No admin rights.
    /// </summary>
    internal static class Installer
    {
        private const string AppsKey = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\Genjutsu";

        public static readonly string Dir = Path.Combine(Paths.Local, "Programs", "Genjutsu");
        public static readonly string Exe = Path.Combine(Dir, "Genjutsu.exe");

        private static string[] Shortcuts => new[]
        {
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs), "Genjutsu.lnk"),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "Genjutsu.lnk"),
        };

        public static bool IsInstalledCopy => string.Equals(Path.GetFullPath(Application.ExecutablePath), Path.GetFullPath(Exe), StringComparison.OrdinalIgnoreCase);

        /// <summary>Copies this file in as Genjutsu.exe (a running copy is moved aside), then the shortcuts and the Apps entry.</summary>
        public static string Install()
        {
            Directory.CreateDirectory(Dir);
            if (File.Exists(Exe))
            {
                Delete(Exe + ".old");
                try
                {
                    File.Delete(Exe);
                }
                catch (Exception e) when (e is IOException || e is UnauthorizedAccessException)
                {
                    File.Move(Exe, Exe + ".old");   // still running: a running program can be renamed
                }
            }
            File.Copy(Application.ExecutablePath, Exe);
            Native.ForgetDownloadMark(Exe);
            foreach (string link in Shortcuts)
            {
                Shortcut(link);
            }
            Register();
            Log.Write("installed " + Config.Version + " in " + Dir);
            return Exe;
        }

        public static void Start(string exe, string args)
        {
            Process.Start(new ProcessStartInfo(exe, args ?? "") { UseShellExecute = false, WorkingDirectory = Path.GetDirectoryName(exe) });
        }

        /// <summary>At each start: the copy an update moved aside goes, and the Apps entry shows this version.</summary>
        public static void Tidy()
        {
            Delete(Exe + ".old");
            try
            {
                using (RegistryKey k = Registry.CurrentUser.OpenSubKey(AppsKey))
                {
                    if (k != null && (k.GetValue("DisplayVersion") as string) == Config.Version)
                    {
                        return;
                    }
                }
                Register();
            }
            catch (Exception e)
            {
                Log.Write("apps entry: " + e.Message);
            }
        }

        private static void Register()
        {
            using (RegistryKey k = Registry.CurrentUser.CreateSubKey(AppsKey))
            {
                k.SetValue("DisplayName", "Genjutsu");
                k.SetValue("DisplayVersion", Config.Version);
                k.SetValue("Publisher", "Genjutsu");
                k.SetValue("DisplayIcon", Exe + ",0");
                k.SetValue("InstallLocation", Dir);
                k.SetValue("UninstallString", "\"" + Exe + "\" --uninstall");
                k.SetValue("QuietUninstallString", "\"" + Exe + "\" --uninstall --quiet");
                k.SetValue("URLInfoAbout", Config.Base);
                k.SetValue("NoModify", 1, RegistryValueKind.DWord);
                k.SetValue("NoRepair", 1, RegistryValueKind.DWord);
                k.SetValue("EstimatedSize", (int) (new FileInfo(Exe).Length / 1024), RegistryValueKind.DWord);
                k.SetValue("InstallDate", DateTime.Now.ToString("yyyyMMdd"));
            }
        }

        /// <summary>Settings, Apps, Uninstall: shortcuts, the entry, the program and its data (the sign-in too).</summary>
        public static bool Uninstall(bool quiet)
        {
            if (!quiet && MessageBox.Show("Remove Genjutsu from this computer?\n\nYour account and ninjas stay safe: you can play again any time in your browser.",
                    "Genjutsu", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes)
            {
                return false;
            }
            Native.CloseOthers();
            foreach (string link in Shortcuts)
            {
                Delete(link);
            }
            try
            {
                Registry.CurrentUser.DeleteSubKeyTree(AppsKey, false);
            }
            catch (Exception e)
            {
                Log.Write("apps entry: " + e.Message);
            }
            // the folders go once this program has closed (it runs from one of them)
            Process.Start(new ProcessStartInfo("cmd.exe", "/d /c ping -n 3 127.0.0.1 >nul & rmdir /s /q \"" + Dir + "\" & rmdir /s /q \"" + Paths.Data + "\"")
            {
                CreateNoWindow = true,
                UseShellExecute = false,
                WorkingDirectory = Path.GetTempPath(),
            });
            return true;
        }

        /// <summary>A shortcut to the installed launcher (Windows' own shell object makes .lnk files).</summary>
        private static void Shortcut(string link)
        {
            object shell = null;
            object item = null;
            try
            {
                Type type = Type.GetTypeFromProgID("WScript.Shell");
                shell = Activator.CreateInstance(type);
                item = type.InvokeMember("CreateShortcut", BindingFlags.InvokeMethod, null, shell, new object[] { link });
                Type t = item.GetType();
                t.InvokeMember("TargetPath", BindingFlags.SetProperty, null, item, new object[] { Exe });
                t.InvokeMember("WorkingDirectory", BindingFlags.SetProperty, null, item, new object[] { Dir });
                t.InvokeMember("IconLocation", BindingFlags.SetProperty, null, item, new object[] { Exe + ",0" });
                t.InvokeMember("Description", BindingFlags.SetProperty, null, item, new object[] { "Play Genjutsu" });
                t.InvokeMember("Save", BindingFlags.InvokeMethod, null, item, null);
            }
            catch (Exception e)
            {
                Log.Write("shortcut " + Path.GetFileName(Path.GetDirectoryName(link)) + ": " + e.Message);
            }
            finally
            {
                if (item != null)
                {
                    Marshal.FinalReleaseComObject(item);
                }
                if (shell != null)
                {
                    Marshal.FinalReleaseComObject(shell);
                }
            }
        }

        private static void Delete(string file)
        {
            try
            {
                File.Delete(file);
            }
            catch (Exception)
            {
                // in use: next time
            }
        }
    }
}
