using System;

namespace GitHubStreakWidget.Configuration
{
    internal sealed class WidgetSettings
    {
        public string GitHubUserName { get; private set; }
        public TimeSpan RefreshInterval { get; private set; }

        private WidgetSettings(string gitHubUserName, TimeSpan refreshInterval)
        {
            GitHubUserName = gitHubUserName;
            RefreshInterval = refreshInterval;
        }

        public static WidgetSettings Load()
        {
            string userName = Environment.GetEnvironmentVariable("GITHUB_USERNAME");
            if (String.IsNullOrWhiteSpace(userName)) userName = "NaCryptoKe";

            int refreshMinutes;
            if (!Int32.TryParse(Environment.GetEnvironmentVariable("WIDGET_REFRESH_MINUTES"), out refreshMinutes)
                || refreshMinutes < 1)
                refreshMinutes = 30;

            return new WidgetSettings(userName.Trim(), TimeSpan.FromMinutes(refreshMinutes));
        }
    }
}
