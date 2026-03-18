namespace Core.Engine;

public partial class Engine
{
    public string FROM
    {
        get => _from;
        set
        {
            if (string.IsNullOrWhiteSpace(value))
                throw new ArgumentException("LABEL cannot be null or empty.");

            if (value.Contains('\n') || value.Contains('\r'))
                throw new ArgumentException("LABEL cannot contain line breaks.");

            _from = value.Trim();
        }
    }
}
