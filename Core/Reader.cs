using Core.Contracts.Interfaces;
using Core.Contracts.Model;
using Core.Contracts.Interfaces.engine;

namespace Core;
public class Reader 
{
    private readonly ILuaProcess _lua;
    public Reader(ILuaProcess lua)
    {
        _lua = lua;
    }

    public Task<ResultReader> Run(string? in_path, string? out_path)
    {
        if (string.IsNullOrEmpty(in_path) || string.IsNullOrEmpty(out_path))
            return Task.FromResult(GenericError("parametros path e out não podem ser nulos"));

        if(!File.Exists(in_path))
            return Task.FromResult(GenericError("caminho do script passado em path não existe"));

        bool acess = false;
        try
        {
            using var fs = new FileStream(
                out_path,
                FileMode.OpenOrCreate,
                FileAccess.Write,
                FileShare.None);

            acess = true;
        }
        catch
        {
            acess = false;
        }

        if (!acess)
            return Task.FromResult(
                GenericError("caminho de saida nao e acessivel"));

        var luaResult = _lua.Run(in_path).Result;
        int error_code = luaResult.errorCode;
        string dockerfile = luaResult.dockerFile;
        ResultReader result = new ResultReader()
        {
            ErrorCode = error_code,
            Message = string.Empty,
            OutPath = out_path,
            DockFile = dockerfile
        };
        return Task.FromResult(result);
    }

    private ResultReader GenericError(string Message)
    {
        return new ResultReader()
        {
            ErrorCode = 1,
            Message = Message
        };
    }
}
