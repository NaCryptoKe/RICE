using System;
using System.Collections.Generic;
using System.Globalization;
using System.Net;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using GitHubStreakWidget.Configuration;

namespace GitHubStreakWidget.Services
{
    internal sealed class GitHubContributionService
    {
        private static readonly HttpClient HttpClient = new HttpClient { Timeout = TimeSpan.FromSeconds(15) };
        private readonly WidgetSettings settings;
        private readonly ITokenProvider tokenProvider;

        public GitHubContributionService(WidgetSettings settings, ITokenProvider tokenProvider)
        {
            this.settings = settings;
            this.tokenProvider = tokenProvider;
        }

        public bool TryFetch(out Dictionary<DateTime, int> contributions, out string error)
        {
            contributions = new Dictionary<DateTime, int>();
            error = null;
            string token = tokenProvider.GetToken();
            if (String.IsNullOrWhiteSpace(token))
            {
                error = "Missing GITHUB_TOKEN (.env)";
                return false;
            }

            try
            {
                string body = BuildQueryBody(settings.GitHubUserName);
                using (var request = new HttpRequestMessage(HttpMethod.Post, "https://api.github.com/graphql"))
                {
                    request.Headers.UserAgent.ParseAdd("GitHubStreakWidget-CSharp/1.0");
                    request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token.Trim());
                    request.Content = new StringContent(body, Encoding.UTF8, "application/json");
                    using (var response = HttpClient.Send(request))
                    {
                        if (response.StatusCode == HttpStatusCode.Unauthorized)
                        {
                            error = "GitHub token is invalid";
                            return false;
                        }
                        if (response.StatusCode == HttpStatusCode.Forbidden)
                        {
                            error = "GitHub API access denied";
                            return false;
                        }
                        if (!response.IsSuccessStatusCode)
                        {
                            error = "Could not reach GitHub";
                            return false;
                        }

                        string json = response.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                        using (var document = JsonDocument.Parse(json))
                        {
                            JsonElement root = document.RootElement;
                            if (root.TryGetProperty("errors", out _))
                            {
                                error = "GitHub GraphQL request failed";
                                return false;
                            }

                            JsonElement weeks = root.GetProperty("data").GetProperty("user")
                                .GetProperty("contributionsCollection").GetProperty("contributionCalendar")
                                .GetProperty("weeks");
                            foreach (JsonElement week in weeks.EnumerateArray())
                            foreach (JsonElement day in week.GetProperty("contributionDays").EnumerateArray())
                            {
                                DateTime date;
                                if (DateTime.TryParseExact(day.GetProperty("date").GetString(), "yyyy-MM-dd",
                                    CultureInfo.InvariantCulture, DateTimeStyles.None, out date))
                                    contributions[date.Date] = day.GetProperty("contributionCount").GetInt32();
                            }
                        }

                        if (contributions.Count == 0)
                        {
                            error = "No contribution data returned";
                            return false;
                        }
                        return true;
                    }
                }
            }
            catch (HttpRequestException)
            {
                error = "Could not reach GitHub";
                return false;
            }
            catch
            {
                error = "Could not load GitHub contributions";
                return false;
            }
        }

        private static string BuildQueryBody(string userName)
        {
            string escapedUserName = JsonSerializer.Serialize(userName);
            string query = "query { user(login: " + escapedUserName + ") { contributionsCollection { contributionCalendar { weeks { contributionDays { date contributionCount } } } } } }";
            return JsonSerializer.Serialize(new Dictionary<string, string> { { "query", query } });
        }
    }
}
