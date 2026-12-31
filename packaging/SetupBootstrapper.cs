using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

internal static class SetupBootstrapper
{
    [STAThread]
    private static int Main()
    {
        string folder = Path.Combine(Path.GetTempPath(), "Smooth-Setup-" + Guid.NewGuid().ToString("N"));
        string executable = Path.Combine(folder, "smooth.exe");
        try
        {
            Directory.CreateDirectory(folder);
            using (Stream source = Assembly.GetExecutingAssembly().GetManifestResourceStream("smooth.exe"))
            {
                if (source == null) throw new InvalidOperationException("The Smooth executable is missing from this setup package.");
                using (FileStream target = File.Create(executable)) source.CopyTo(target);
            }
            using (Process process = Process.Start(new ProcessStartInfo(executable, "--install")
            {
                UseShellExecute = false,
                CreateNoWindow = true,
                WorkingDirectory = folder
            }))
            {
                if (process == null) throw new InvalidOperationException("Windows could not start the Smooth installer.");
                process.WaitForExit();
                if (process.ExitCode != 0) throw new InvalidOperationException("Smooth could not be installed. The installer returned " + process.ExitCode + ".");
            }
            return 0;
        }
        catch (Exception error)
        {
            MessageBox.Show(error.Message, "Smooth Setup", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
        finally
        {
            try { if (Directory.Exists(folder)) Directory.Delete(folder, true); }
            catch { }
        }
    }
}
