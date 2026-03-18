using System;
using System.IO;

namespace BashWriter
{
    public class BashProcess
    {
        public bool Write(string out_path, string docker_file)
        {
            try
            {
                File.WriteAllText(out_path, docker_file);

                if (Environment.OSVersion.Platform == PlatformID.Unix ||
                    Environment.OSVersion.Platform == PlatformID.MacOSX)
                {
                    var chmod = new System.Diagnostics.Process();
                    chmod.StartInfo.FileName = "chmod";
                    chmod.StartInfo.Arguments = $"+x {out_path}";
                    chmod.StartInfo.UseShellExecute = false;
                    chmod.StartInfo.CreateNoWindow = true;
                    chmod.Start();
                    chmod.WaitForExit();
                }

                return true;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Erro ao escrever script Bash: {ex.Message}");
                return false;
            }
        }
    }
}