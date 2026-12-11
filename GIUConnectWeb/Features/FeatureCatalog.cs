using System.Data;
using System.Globalization;
using System.Security.Claims;

namespace GIUConnectWeb.Features;

public static class FeatureCatalog
{
    public static readonly List<Feature> All =
        GeneralComponent.Features
            .Concat(Component1_CatalogueAndProfiles.Features)
            .Concat(Component2_AgreementsAndVisits.Features)
            .Concat(Component3_OpportunitiesAndApplications.Features)
            .Concat(Component4_InterviewsAndParticipations.Features)
            .Concat(Component5_ResearchNotificationsDashboards.Features)
            .ToList();

    public static Feature? Get(string? key) =>
        All.FirstOrDefault(f => string.Equals(f.Key, key, StringComparison.OrdinalIgnoreCase));

    public static bool CanUse(ClaimsPrincipal user, Feature feature) =>
        feature.Roles.Any(user.IsInRole);

    public static List<Feature> ForUser(ClaimsPrincipal user) =>
        All.Where(f => CanUse(user, f)).ToList();

    public static List<IGrouping<string, Feature>> SectionsForUser(ClaimsPrincipal user) =>
        ForUser(user).GroupBy(f => f.Section).ToList();

    public static int CurrentUserId(ClaimsPrincipal user) =>
        int.TryParse(user.FindFirstValue(ClaimTypes.NameIdentifier), out int id) ? id : 0;
}

public static class Display
{
    public static string Header(string column)
    {
        var text = column.Replace('_', ' ').Trim();
        return text.Length == 0 ? column : char.ToUpper(text[0]) + text[1..];
    }

    public static string Value(object? value) => value switch
    {
        null or DBNull => "—",
        DateTime d when d.TimeOfDay == TimeSpan.Zero => d.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture),
        DateTime d => d.ToString("yyyy-MM-dd HH:mm", CultureInfo.InvariantCulture),
        TimeSpan t => t.ToString(@"hh\:mm", CultureInfo.InvariantCulture),
        bool b => b ? "Yes" : "No",
        decimal m => m.ToString("0.##", CultureInfo.InvariantCulture),
        _ => Convert.ToString(value, CultureInfo.InvariantCulture) ?? ""
    };

    public static bool IsStatusColumn(string column) =>
        column.Contains("status", StringComparison.OrdinalIgnoreCase) || column.Equals("timing", StringComparison.OrdinalIgnoreCase);

    public static string BadgeClass(string value) => value.ToLowerInvariant() switch
    {
        "accepted" or "active" or "approved" or "open" or "completed" or "confirmed" or "passed" or "yes" or "upcoming" => "bg-success-subtle text-success-emphasis",
        "pending" or "planned" or "requested" or "scheduled" or "proposed" or "draft" or "ongoing" => "bg-warning-subtle text-warning-emphasis",
        "rejected" or "cancelled" or "terminated" or "suspended" or "expired" or "withdrawn" or "inactive" or "closed" or "failed" => "bg-danger-subtle text-danger-emphasis",
        _ => "bg-secondary-subtle text-secondary-emphasis"
    };

    public static string CellText(DataRow row, DataColumn column) => Value(row[column]);
}
