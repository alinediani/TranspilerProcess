using Core;
using Core.Engine;

string path = null;
string output = null;

foreach (var arg in args)
{
    var parts = arg.Split('=', 2);

    if (parts.Length != 2)
        continue;

    var key = parts[0].ToLower();
    var value = parts[1];

    switch (key)
    {
        case "path":
            path = value;
            break;

        case "out":
            output = value;
            break;
    }
}
var engine = new Engine();
var luaReader = new LuaReader.Reader(engine);
var reader = new Reader(luaReader);
var result = reader.Run(path, output).Result;
if (result.ErrorCode != 0)
{
    Console.WriteLine(result.Message);
    return;
}
else
{
    BashWriter.BashProcess bashProcess = new();
    bashProcess.Write(result.OutPath, result.DockFile);
}
    


