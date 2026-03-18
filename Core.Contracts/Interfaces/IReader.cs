namespace Core.Contracts.Interfaces;

public interface IReader
{
    public Task<int> Run(string path);
}
