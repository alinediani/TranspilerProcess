using Core.Contracts.Model;

namespace Core.Contracts.Interfaces;

public interface ILuaProcess
{
    public Task<LuaResult> Run(string path);
}
