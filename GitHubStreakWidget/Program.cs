using System;
using System.Windows.Forms;
using GitHubStreakWidget.Configuration;
using GitHubStreakWidget.Services;
using GitHubStreakWidget.UI;

namespace GitHubStreakWidget
{
    internal static class Program
    {
        [STAThread]
        private static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);

            var settings = WidgetSettings.Load();
            var tokenProvider = new EnvironmentTokenProvider();
            var contributionService = new GitHubContributionService(settings, tokenProvider);
            Application.Run(new HeatmapForm(settings, contributionService));
        }
    }
}
