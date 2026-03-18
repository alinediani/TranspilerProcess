using Core.Contracts.Interfaces.engine;
using System.Text;

namespace Core.Engine;

public partial class Engine : IEngine
{
    private string _syntax = "# syntax=docker/dockerfile:1";
    private string _from = "";
    private string _label = "";
    private string _copy = "";
    private string _run = "";
    private string _user = "";
    private string _entrypoint = "";
    private string _cmd = "";
    private string _workdir = "";
    public Expose EXPOSE = new();
    private Dictionary<string, string> _args = new();
    private Dictionary<string, string> _env_variables = new();
    private readonly List<string> runs = new();
}
