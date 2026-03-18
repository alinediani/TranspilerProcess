namespace Core.Engine;

public partial class Engine
{
    public class Expose()
    {
        private HashSet<string> exposeds = new HashSet<string>();

        public int Count() => exposeds.Count;

        public void ADD(string name)
        {
            exposeds.Add(name);
        }

        public void REMOVE(string name)
        {
            exposeds.Remove(name.ToLower());
        }

        public void CLEAR()
        {
            exposeds.Clear();
        }

        public string GENERATE()
        {
            string result = string.Empty;
            foreach (string port in exposeds)
            {
                result += $"EXPOSE {port}\n";
            }
            return result;
        }
    }
}
