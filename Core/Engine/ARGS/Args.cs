namespace Core.Engine;

public partial class Engine
{
    public string GET_ARG(string KEY)
    {
        return _args.TryGetValue(KEY, out var value) ? value : string.Empty;
    }

    public bool SET_ARG(string KEY, string value)
    {
        if (string.IsNullOrWhiteSpace(KEY))
            return false;

        _args[KEY] = value;
        return true;
    }
}
