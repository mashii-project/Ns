using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Net.Http;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Web.Script.Serialization;

namespace Genjutsu
{
    /// <summary>
    /// The website says which launcher is current (GET /api/client/version, signed with the release key
    /// whose public half this file carries). Below the minimum version the launcher updates before it
    /// plays (UpdateForm); a newer one is fetched while playing and goes in at the next start. A file
    /// is used only when it matches the SHA-256 of the signed answer.
    /// </summary>
    internal static class Updater
    {
        internal sealed class Release
        {
            public string Version = "";
            public string MinVersion = "";
            public string Url = "";
            public string Sha256 = "";

            public bool IsNewer => Newer(Version, Config.Version);

            public bool Required => Newer(MinVersion, Config.Version);
        }

        private static string Folder => Path.Combine(Paths.Data, "update");

        private static string Staged => Path.Combine(Folder, "Genjutsu.exe");

        private static string StagedInfo => Path.Combine(Folder, "Genjutsu.txt");

        public static bool Newer(string a, string b)
        {
            System.Version x, y;
            return System.Version.TryParse(a, out x) && System.Version.TryParse(b, out y) && x > y;
        }

        /// <summary>The website's current launcher, or null (no answer, none offered, or not signed by the release key).</summary>
        public static async Task<Release> Check()
        {
            try
            {
                using (HttpClient http = Client(TimeSpan.FromSeconds(15)))
                {
                    http.DefaultRequestHeaders.TryAddWithoutValidation("Accept", "application/json");
                    string json = await http.GetStringAsync(Config.Base + "/api/client/version?platform=windows").ConfigureAwait(false);
                    var j = new JavaScriptSerializer().Deserialize<Dictionary<string, object>>(json);
                    Func<string, string> get = k =>
                    {
                        object v;
                        return j.TryGetValue(k, out v) && v != null ? Convert.ToString(v, CultureInfo.InvariantCulture) : "";
                    };
                    string payload = string.Join("\n", get("platform"), get("version"), get("min_version"), get("url"), get("sha256"));
                    if (get("platform") != "windows" || !Verify(payload, get("signature")))
                    {
                        Log.Write("version check: the answer is not signed by the release key");
                        return null;
                    }
                    return new Release { Version = get("version"), MinVersion = get("min_version"), Url = get("url"), Sha256 = get("sha256").ToLowerInvariant() };
                }
            }
            catch (Exception e)
            {
                Log.Write("version check: " + e.Message);   // offline, or no launcher offered: play on
                return null;
            }
        }

        public static bool Verify(string data, string signature)
        {
            try
            {
                using (var rsa = new RSACryptoServiceProvider())
                {
                    rsa.PersistKeyInCsp = false;
                    rsa.FromXmlString(Config.PublicKey);
                    return rsa.VerifyData(Encoding.UTF8.GetBytes(data), "SHA256", Convert.FromBase64String(signature));
                }
            }
            catch (Exception)
            {
                return false;
            }
        }

        public static bool IsStaged(Release r)
        {
            try
            {
                string[] info = File.ReadAllLines(StagedInfo);
                return File.Exists(Staged) && info.Length >= 2 && info[0] == r.Version && info[1] == r.Sha256;
            }
            catch (Exception)
            {
                return false;
            }
        }

        /// <summary>Fetches the release into the update folder; false when it fails or does not match its SHA-256.</summary>
        public static async Task<bool> Download(Release r, IProgress<int> progress)
        {
            if (!Regex.IsMatch(r.Sha256, "^[0-9a-f]{64}$"))
            {
                Log.Write("update " + r.Version + ": the website gives no SHA-256, so it cannot be checked");
                return false;
            }
            string part = Staged + ".part";
            try
            {
                Directory.CreateDirectory(Folder);
                string hash;
                using (HttpClient http = Client(TimeSpan.FromMinutes(15)))
                using (HttpResponseMessage res = await http.GetAsync(r.Url, HttpCompletionOption.ResponseHeadersRead).ConfigureAwait(false))
                {
                    res.EnsureSuccessStatusCode();
                    long total = res.Content.Headers.ContentLength ?? 0;
                    using (Stream from = await res.Content.ReadAsStreamAsync().ConfigureAwait(false))
                    using (FileStream to = File.Create(part))
                    using (SHA256 sha = SHA256.Create())
                    {
                        var buffer = new byte[81920];
                        long got = 0;
                        int n;
                        while ((n = await from.ReadAsync(buffer, 0, buffer.Length).ConfigureAwait(false)) > 0)
                        {
                            await to.WriteAsync(buffer, 0, n).ConfigureAwait(false);
                            sha.TransformBlock(buffer, 0, n, null, 0);
                            got += n;
                            if (total > 0 && progress != null)
                            {
                                progress.Report((int) (got * 100 / total));
                            }
                        }
                        sha.TransformFinalBlock(new byte[0], 0, 0);
                        hash = Hex(sha.Hash);
                    }
                }
                if (hash != r.Sha256 || !IsProgram(part))
                {
                    Log.Write("update " + r.Version + ": the file does not match the website's SHA-256");
                    File.Delete(part);
                    return false;
                }
                if (File.Exists(Staged))
                {
                    File.Delete(Staged);
                }
                File.Move(part, Staged);
                File.WriteAllLines(StagedInfo, new[] { r.Version, r.Sha256 });
                Log.Write("update " + r.Version + " fetched");
                return true;
            }
            catch (Exception e)
            {
                Log.Write("update " + r.Version + ": " + e.Message);
                try
                {
                    File.Delete(part);
                }
                catch (Exception)
                {
                    // nothing to tidy
                }
                return false;
            }
        }

        /// <summary>At start: a launcher fetched last time (still matching its SHA-256) takes this one's place and starts.</summary>
        public static bool ApplyStaged()
        {
            try
            {
                if (!File.Exists(Staged) || !File.Exists(StagedInfo))
                {
                    return false;
                }
                string[] info = File.ReadAllLines(StagedInfo);
                if (info.Length < 2 || !Newer(info[0], Config.Version) || Sha256Of(Staged) != info[1])
                {
                    Discard();
                    return false;
                }
                Swap(info[0]);
                return true;
            }
            catch (Exception e)
            {
                Log.Write("fetched update: " + e.Message);
                Discard();
                return false;
            }
        }

        /// <summary>Puts the fetched launcher in place of this one and starts it (it waits until this one has closed).</summary>
        public static void Swap(string version)
        {
            string exe = Installer.Exe;
            string old = exe + ".old";
            if (File.Exists(old))
            {
                File.Delete(old);
            }
            File.Move(exe, old);   // a running program can be renamed
            try
            {
                File.Move(Staged, exe);
            }
            catch (Exception)
            {
                File.Move(old, exe);
                throw;
            }
            File.Delete(StagedInfo);
            Log.Write("updated " + Config.Version + " -> " + version);
            Installer.Start(exe, "--wait");
        }

        private static void Discard()
        {
            foreach (string f in new[] { Staged, StagedInfo })
            {
                try
                {
                    File.Delete(f);
                }
                catch (Exception)
                {
                    // next time
                }
            }
        }

        private static HttpClient Client(TimeSpan timeout)
        {
            var http = new HttpClient { Timeout = timeout };
            http.DefaultRequestHeaders.TryAddWithoutValidation("User-Agent", "GenjutsuShell/windows/" + Config.Version);
            return http;
        }

        private static string Sha256Of(string file)
        {
            using (FileStream s = File.OpenRead(file))
            using (SHA256 sha = SHA256.Create())
            {
                return Hex(sha.ComputeHash(s));
            }
        }

        private static string Hex(byte[] bytes)
        {
            return BitConverter.ToString(bytes).Replace("-", "").ToLowerInvariant();
        }

        /// <summary>A Windows program starts with "MZ".</summary>
        private static bool IsProgram(string file)
        {
            using (FileStream s = File.OpenRead(file))
            {
                return s.ReadByte() == 'M' && s.ReadByte() == 'Z';
            }
        }
    }
}
