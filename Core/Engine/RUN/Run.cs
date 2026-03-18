using System.IO;

namespace Core.Engine;

public partial class Engine
{
    public void RUN(string command)
    {
        if (string.IsNullOrEmpty(command))
        {
            return;
        }
        Run = command;
    }
    public string Run
    {
        get => _run;
        set
        {
            if (string.IsNullOrWhiteSpace(value))
                throw new ArgumentException("LABEL cannot be null or empty.");

            _run = value.Trim();
        }
    }
}
