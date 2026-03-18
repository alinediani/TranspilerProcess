using Core.Contracts.Model;
using System.Security.Cryptography.X509Certificates;

namespace Core.Engine;

public partial class Engine
{
    private static readonly List<string> DefaultOrder = new()
    {
        "FROM",
        "LABEL",
        "ENV",
        "WORKDIR",
        "COPY",
        "RUN",
        "EXPOSE",
        "USER",
        "ENTRYPOINT",
        "CMD"
    };

    public Task<LuaResult> Start()
    {
        string dockerfile = string.Empty;
        foreach (var item in DefaultOrder)
        {
            switch (item)
            {
                case "FROM":
                    if (!string.IsNullOrEmpty(_from))
                        dockerfile += $"FROM {_from}\n";
                    break;

                case "LABEL":
                    if (!string.IsNullOrEmpty(_label))
                        dockerfile += $"LABEL {_label}\n";
                    break;

                case "ENV":
                    if (_env_variables != null && _env_variables.Count > 0)
                    {
                        string env = "ENV ";
                        foreach (var kvp in _env_variables)
                        {
                            if (!string.IsNullOrEmpty(kvp.Key) && !string.IsNullOrEmpty(kvp.Value))
                                env += $"{kvp.Key}={kvp.Value} \\\n";
                        }
                        env = env.TrimEnd('\n', '\\', ' ');
                        if (!string.IsNullOrEmpty(env))
                            dockerfile += env + "\n";
                    }
                    break;

                case "WORKDIR":
                    if (!string.IsNullOrEmpty(_workdir))
                        dockerfile += $"WORKDIR {_workdir}\n";
                    break;

                case "COPY":
                    if (!string.IsNullOrEmpty(_copy))
                        dockerfile += $"COPY {_copy}\n";
                    break;

                case "RUN":
                    if (!string.IsNullOrEmpty(_run))
                        dockerfile += $"RUN {_run}\n";
                    break;

                case "EXPOSE":
                    if (EXPOSE != null && EXPOSE.Count() > 0)
                    {
                        var exposeStr = EXPOSE.GENERATE();
                        if (!string.IsNullOrEmpty(exposeStr))
                            dockerfile += "\n" + exposeStr;
                    }
                    break;

                case "USER":
                    if (!string.IsNullOrEmpty(_user))
                        dockerfile += $"USER {_user}\n";
                    break;

                case "ENTRYPOINT":
                    if (!string.IsNullOrEmpty(_entrypoint))
                        dockerfile += $"ENTRYPOINT [\"{_entrypoint}\"]\n";
                    break;

                case "CMD":
                    if (!string.IsNullOrEmpty(_cmd))
                        dockerfile += $"CMD [\"{_cmd}\"]\n";
                    break;

                default:
                    throw new InvalidOperationException($"Unknown instruction: {item}");
            }
        }


        LuaResult luaResult = new() { dockerFile = dockerfile , errorCode = 0};
        return Task.FromResult(luaResult);
    }
}