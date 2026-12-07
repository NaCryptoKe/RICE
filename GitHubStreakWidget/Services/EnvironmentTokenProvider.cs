using System;
using System.Collections.Generic;
using System.IO;

namespace GitHubStreakWidget.Services
{
    internal sealed class EnvironmentTokenProvider : ITokenProvider
    {
        public string GetToken()
        {
            string token = Environment.GetEnvironmentVariable("GITHUB_TOKEN");
            return String.IsNullOrWhiteSpace(token) ? ReadTokenFromEnvFile() : token.Trim();
        }

        private static string ReadTokenFromEnvFile()
        {
            string current = AppDomain.CurrentDomain.BaseDirectory;
            var candidates = new List<string>();
            for (int i = 0; i < 6 && !String.IsNullOrEmpty(current); ++i)
            {
                candidates.Add(Path.Combine(current, ".env"));
                candidates.Add(Path.Combine(current, "GitHubStreakWidget", ".env"));
                DirectoryInfo parent = Directory.GetParent(current);
                current = parent == null ? null : parent.FullName;
            }

            foreach (string file in candidates)
            {
                if (!File.Exists(file)) continue;
                foreach (string line in File.ReadAllLines(file))
                {
                    string clean = line.Trim();
                    if (clean.StartsWith("GITHUB_TOKEN=", StringComparison.OrdinalIgnoreCase))
                        return clean.Substring(clean.IndexOf('=') + 1).Trim().Trim('"', '\'');
                }
            }
            return null;
        }
    }
}
