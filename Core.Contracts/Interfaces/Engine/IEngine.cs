using Core.Contracts.Model;

namespace Core.Contracts.Interfaces.engine;

public interface IEngine
{
    Task<LuaResult> Start();
}
