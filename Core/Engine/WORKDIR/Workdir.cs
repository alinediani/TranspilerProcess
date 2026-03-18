namespace Core.Engine;

public partial class Engine
{
    public string WORKDIR
    {
        get => _workdir;
        set
        {
            if (string.IsNullOrWhiteSpace(value))
                throw new ArgumentException("WORKDIR cannot be null or empty.");

            if (value.Contains('\n') || value.Contains('\r'))
                throw new ArgumentException("WORKDIR cannot contain line breaks.");

            _workdir = value.Trim();
        }
    }
}
