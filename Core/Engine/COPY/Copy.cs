namespace Core.Engine;

public partial class Engine
{
    public void COPY(string path, string out_path)
    {
        if (string.IsNullOrEmpty(path) || string.IsNullOrEmpty(out_path))
        {
            return;
        }
        Copy = path + " " + out_path;
    }

    public string Copy
    {
        get => _copy;
        set
        {
            if (string.IsNullOrWhiteSpace(value))
                throw new ArgumentException("LABEL cannot be null or empty.");

            if (value.Contains('\n') || value.Contains('\r'))
                throw new ArgumentException("LABEL cannot contain line breaks.");

            _copy = value.Trim();
        }
    }
}
