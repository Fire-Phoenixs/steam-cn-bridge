using System;
using System.IO;
using System.Threading;
using System.Windows.Forms;

namespace SteamCnBridge
{
    internal static class ProductInfo
    {
        public const string Name = "Steam CN Bridge";
        public const string Version = "0.1.0";
        public const string Tagline = "终末地 / 异环 · 国服客户端接入 Steam";
        public const string RepoUrl = "https://github.com/Fire-Phoenixs/steam-cn-bridge";
    }

    // One EXE hosts both upstream runtimes. They keep their own isolated state
    // directories and scheduled tasks; this dispatcher selects the right one.
    internal static class Program
    {
        [STAThread]
        private static int Main(string[] args)
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);

            string profile;
            string[] rest;
            if (TryProfileArgument(args, out profile, out rest))
            {
                if (profile == "endfield") return EndfieldSteamBridge.Program.Run(rest);
                if (profile == "neverness" || profile == "nte") return NTESteamBridge.Program.Run(rest);
                MessageBox.Show("未知的游戏配置：" + profile, ProductInfo.Name, MessageBoxButtons.OK, MessageBoxIcon.Error);
                return 2;
            }

#if BRIDGE_FRONTEND
            try
            {
                if (IsEndfieldContext()) return EndfieldSteamBridge.BridgeRuntime.Run();
                if (IsNevernessContext()) return NTESteamBridge.BridgeRuntime.Run();
                throw new InvalidOperationException("无法识别此启动入口对应的游戏。请通过 Steam CN Bridge 重新载入。");
            }
            catch (Exception error)
            {
                MessageBox.Show(error.Message, ProductInfo.Name, MessageBoxButtons.OK, MessageBoxIcon.Error);
                return 1;
            }
#else
            string exeName = Path.GetFileNameWithoutExtension(Application.ExecutablePath) ?? "";
            if (exeName.Equals("EndfieldSteamBridge", StringComparison.OrdinalIgnoreCase))
                return EndfieldSteamBridge.Program.Run(args);
            if (exeName.Equals("NTESteamBridge", StringComparison.OrdinalIgnoreCase))
                return NTESteamBridge.Program.Run(args);

            bool created;
            using (var mutex = new Mutex(true, @"Local\SteamCnBridgeManager", out created))
            {
                if (!created) return 0;
                using (var form = new ManagerForm())
                    Application.Run(form);
            }
            return 0;
#endif
        }

        private static bool TryProfileArgument(string[] args, out string profile, out string[] rest)
        {
            profile = null; rest = args;
            if (args == null || args.Length < 2 || !args[0].Equals("--profile", StringComparison.OrdinalIgnoreCase)) return false;
            profile = (args[1] ?? "").Trim().ToLowerInvariant();
            rest = new string[args.Length - 2];
            Array.Copy(args, 2, rest, 0, rest.Length);
            return true;
        }

        private static bool IsEndfieldContext()
        {
            string exe = Path.GetFileNameWithoutExtension(Application.ExecutablePath) ?? "";
            if (exe.Equals("EndfieldBridge", StringComparison.OrdinalIgnoreCase) ||
                exe.Equals("Endfield", StringComparison.OrdinalIgnoreCase) ||
                exe.Equals("EndfieldSteamBridge", StringComparison.OrdinalIgnoreCase)) return true;
            string path = Application.ExecutablePath.Replace('/', '\\').ToLowerInvariant();
            if (path.Contains("\\endfield steam cn bridge\\") || path.Contains("\\steamcnbridge\\endfield\\")) return true;
            string appId = (Environment.GetEnvironmentVariable("SteamAppId") ?? "").Trim();
            return appId == "4732690";
        }

        private static bool IsNevernessContext()
        {
            string exe = Path.GetFileNameWithoutExtension(Application.ExecutablePath) ?? "";
            if (exe.Equals("NTEBridge", StringComparison.OrdinalIgnoreCase) ||
                exe.Equals("NTESteamBridge", StringComparison.OrdinalIgnoreCase)) return true;
            string path = Application.ExecutablePath.Replace('/', '\\').ToLowerInvariant();
            if (path.Contains("\\nte steam cn bridge\\") || path.Contains("\\steamcnbridge\\neverness\\")) return true;
            string appId = (Environment.GetEnvironmentVariable("SteamAppId") ?? "").Trim();
            return appId == "4706890" || appId == "4508340";
        }
    }
}
