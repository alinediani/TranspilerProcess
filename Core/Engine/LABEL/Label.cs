namespace Core.Engine;

public partial class Engine
{
    public string LABEL
    {
        get => _label;
        set
        {
            if (string.IsNullOrWhiteSpace(value))
                throw new ArgumentException("LABEL cannot be null or empty.");

            if (value.Contains('\n') || value.Contains('\r'))
                throw new ArgumentException("LABEL cannot contain line breaks.");

            _label = value.Trim();
        }
    }
}
