namespace Core.Contracts.Model;
public class ResultReader
{
    public int ErrorCode { get; set; }
    public string Message { get; set; } = string.Empty;
    public string OutPath { get; set; } = string.Empty;
    public string DockFile { get; set; } = string.Empty;
}
