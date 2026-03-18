using Core.Contracts.Interfaces;
using Core.Contracts.Interfaces.engine;
using Core.Contracts.Model;
using NLua;
using System.Text.RegularExpressions;

namespace LuaReader;

public class Reader : ILuaProcess
{
    private readonly IEngine _engine;
    public Reader(IEngine engine)
    {
        _engine = engine;
    }
    public Task<LuaResult> Run(string path)
    {
        try
        {
            using var lua = new Lua();
            var engine = _engine;
            lua["engine"] = engine;
            lua.DoFile(path);
            dynamic result = lua.GetFunction("Dockerize").Call();
            return Task.FromResult(engine.Start().Result);
        }
        catch (NLua.Exceptions.LuaScriptException ex)
        {
            Console.WriteLine("Erro no script:");
            Console.WriteLine(ex.Message);
            Console.WriteLine($"Linha detectada: {ExtractLine(ex.Message)}");
            throw;
        }
        catch(Exception ex)
        {
            Console.WriteLine("Erro .NET:");
            Console.WriteLine(ex.ToString());
            throw;
        }


    }

    private static string ExtractLine(string message)
    {
        var match = Regex.Match(message, @":(\d+):");
        return match.Success ? match.Groups[1].Value : "não encontrada";
    }
}
