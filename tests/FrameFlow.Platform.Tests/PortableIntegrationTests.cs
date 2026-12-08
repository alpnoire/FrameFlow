using System.Runtime.Versioning;
using FrameFlow.Platform.Windows;
using Microsoft.Win32;

namespace FrameFlow.Platform.Tests;

[SupportedOSPlatform("windows")]
public sealed class PortableIntegrationTests
{
    [Theory]
    [InlineData("\"C:\\Portable FrameFlow\\FrameFlow.exe\" --background", true)]
    [InlineData("\"C:\\Other\\FrameFlow.exe\" --background", false)]
    [InlineData("\"C:\\Portable FrameFlow\\FrameFlow.exe.old\" --background", false)]
    [InlineData("\"C:\\Other\\launcher.exe\" \"C:\\Portable FrameFlow\\FrameFlow.exe\"", false)]
    [InlineData("FrameFlow.exe --background", false)]
    [InlineData("\"C:\\Portable FrameFlow\\FrameFlow.exe", false)]
    public void Ownership_requires_the_exact_executable_as_the_command_target(string command, bool expected)
    {
        Assert.SkipUnless(OperatingSystem.IsWindows(), "Windows paths.");
        Assert.Equal(expected, PortableIntegration.CommandTargets(command, @"C:\Portable FrameFlow\FrameFlow.exe"));
    }

    [Theory]
    [InlineData(true, true)]
    [InlineData(false, false)]
    [InlineData(true, false)]
    [InlineData(false, true)]
    public void Cleanup_removes_only_owned_entries_in_an_isolated_registry_tree(bool ownedRun, bool ownedVerb)
    {
        Assert.SkipUnless(OperatingSystem.IsWindows(), "Windows registry.");
        var path = @"Software\FrameFlow.PortableTests\" + Guid.NewGuid().ToString("N");
        try
        {
            using var root = Registry.CurrentUser.CreateSubKey(path);
            using var run = root.CreateSubKey(PortableIntegration.RunKey);
            using var command = root.CreateSubKey(PortableIntegration.VerbKey + @"\command");
            var executable = @"C:\Portable FrameFlow\FrameFlow.exe";
            var target = ownedRun ? executable : @"C:\Installed\FrameFlow.exe";
            var verbTarget = ownedVerb ? executable : @"C:\Installed\FrameFlow.exe";
            run.SetValue("FrameFlow", $"\"{target}\" --background");
            run.SetValue("OtherApp", "keep");
            command.SetValue(null, $"\"{verbTarget}\" --convert \"%1\"");
            command.Close();
            Assert.Equal(ownedRun || ownedVerb, PortableIntegration.HasRegistryEntries(root, executable));
            PortableIntegration.RemoveRegistryEntries(root, executable);
            Assert.Equal(ownedRun ? null : $"\"{target}\" --background", run.GetValue("FrameFlow"));
            Assert.Equal("keep", run.GetValue("OtherApp"));
            using var remaining = root.OpenSubKey(PortableIntegration.VerbKey);
            Assert.Equal(!ownedVerb, remaining is not null);
        }
        finally { Registry.CurrentUser.DeleteSubKeyTree(path, false); }
    }
}
