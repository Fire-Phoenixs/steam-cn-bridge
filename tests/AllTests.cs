using System;

namespace SteamCnBridge
{
    internal static class TestsAll
    {
        private static int Main(string[] args)
        {
            // The Endfield suite owns helper modes used by its child-process and Node tests.
            if (args != null && args.Length > 0) return EndfieldSteamBridge.CoreTests.Main(args);
            int result = EndfieldSteamBridge.CoreTests.Main(new string[0]);
            if (result != 0) return result;
            NTESteamBridge.CoreTests.Main(new string[0]);
            Console.WriteLine("ALL PASS: Endfield + Neverness suites");
            return 0;
        }
    }
}
