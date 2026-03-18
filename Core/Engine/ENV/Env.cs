namespace Core.Engine;

public partial class Engine
{
    public string ENV(string KEY)
    {
        return _env_variables.TryGetValue(KEY, out var value)
            ? value
            : string.Empty;
    }
    public bool SET_ENV(string KEY, string value)
    {
        if (string.IsNullOrWhiteSpace(KEY))
            return false;

        _env_variables[KEY] = value;
        return true;
    }
}
