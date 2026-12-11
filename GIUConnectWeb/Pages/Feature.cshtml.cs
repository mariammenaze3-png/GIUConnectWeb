using System.Data;
using System.Globalization;
using GIUConnectWeb.Data;
using GIUConnectWeb.Features;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace GIUConnectWeb.Pages;

public class FeatureModel : PageModel
{
    private readonly Db _db;

    public FeatureModel(Db db) => _db = db;

    public Feature Feature { get; private set; } = null!;
    public Dictionary<string, string> Values { get; } = new(StringComparer.OrdinalIgnoreCase);
    public Dictionary<string, List<(string Value, string Text)>> Options { get; } = new(StringComparer.OrdinalIgnoreCase);
    public List<string> ValidationErrors { get; } = new();
    public DbResult? Result { get; private set; }
    public bool Ran { get; private set; }

    private int Me => FeatureCatalog.CurrentUserId(User);

    public async Task<IActionResult> OnGetAsync(string key)
    {
        var denied = Load(key);
        if (denied != null) return denied;

        foreach (var field in Feature.Fields.Where(f => f.Visible))
        {
            string value = Request.Query[field.Name].ToString();
            if (!string.IsNullOrEmpty(value))
                Values[field.Name] = value;
        }

        await LoadOptionsAsync();

        bool runRequested = Request.Query["run"].ToString() == "1";
        if (Feature.RunsOnOpen || (Feature.Kind == FeatureKind.TableFunction && runRequested))
            await RunAsync();

        return Page();
    }

    public async Task<IActionResult> OnPostAsync(string key)
    {
        var denied = Load(key);
        if (denied != null) return denied;

        foreach (var field in Feature.Fields.Where(f => f.Visible))
            Values[field.Name] = Request.Form[field.Name].ToString();

        await LoadOptionsAsync();
        await RunAsync();

        if (Result is { Success: true } && Feature.Kind == FeatureKind.Procedure)
        {
            Values.Clear();
            Options.Clear();
            await LoadOptionsAsync();
        }

        return Page();
    }

    private IActionResult? Load(string key)
    {
        var feature = FeatureCatalog.Get(key);
        if (feature == null)
            return NotFound();
        if (!FeatureCatalog.CanUse(User, feature))
            return RedirectToPage("/Account/AccessDenied");
        Feature = feature;
        return null;
    }

    private async Task LoadOptionsAsync()
    {
        foreach (var field in Feature.Fields.Where(f => f.Visible && f.Type == FieldType.Select))
        {
            var list = new List<(string Value, string Text)>();
            if (field.Options != null)
            {
                foreach (var option in field.Options)
                {
                    var parts = option.Split('|', 2);
                    list.Add((parts[0], parts.Length > 1 ? parts[1] : (parts[0] == "" ? "— none —" : parts[0])));
                }
            }
            else if (field.Lookup != null)
            {
                var parameters = field.Lookup.Contains("@me") ? new[] { Db.P("me", Me) } : Array.Empty<SqlParameter>();
                DataTable table = await _db.TableAsync(field.Lookup, parameters);
                foreach (DataRow row in table.Rows)
                    list.Add((Convert.ToString(row[0], CultureInfo.InvariantCulture) ?? "", Convert.ToString(row[1]) ?? ""));
            }
            Options[field.Name] = list;
        }
    }

    private async Task RunAsync()
    {
        Ran = true;
        var parameters = new List<SqlParameter>();
        var converted = new Dictionary<string, object?>(StringComparer.OrdinalIgnoreCase);

        foreach (var field in Feature.Fields)
        {
            if (field.CurrentUser)
            {
                converted[field.Name] = Me;
                parameters.Add(Db.P(field.Name, Me));
                continue;
            }

            Values.TryGetValue(field.Name, out string? raw);
            raw ??= "";
            if (field.Type != FieldType.Password)
                raw = raw.Trim();

            if (raw.Length == 0)
            {
                if (field.Required)
                    ValidationErrors.Add($"{field.Label} is required.");
                converted[field.Name] = null;
                if (!field.NotParameter)
                    parameters.Add(Db.P(field.Name, null));
                continue;
            }

            if (field.Type == FieldType.Select && Options.TryGetValue(field.Name, out var choices)
                && !choices.Any(c => c.Value == raw))
            {
                ValidationErrors.Add($"The value chosen for {field.Label} is no longer available. Choose one from the list.");
                continue;
            }

            if (!TryConvert(field, raw, out object? value, out string error))
            {
                ValidationErrors.Add(error);
                continue;
            }

            converted[field.Name] = value;
            if (!field.NotParameter)
                parameters.Add(Db.P(field.Name, value));
        }

        if (ValidationErrors.Count > 0)
            return;

        if (Feature.Kind == FeatureKind.Procedure)
        {
            Result = await _db.ProcAsync(Feature.DbObject, parameters);
        }
        else
        {
            string args = string.Join(", ", parameters.Select(p => p.ParameterName));
            Result = await _db.QueryAsync($"SELECT * FROM dbo.{Feature.DbObject}({args})", parameters);
        }

        if (!Result.Success)
            return;

        if (Feature.CreatesAccount && converted.TryGetValue("password", out object? hash) && hash is string passwordHash)
        {
            var newId = Result.Tables.FirstOrDefault() is { Rows.Count: > 0 } t ? t.Rows[0][0] : null;
            if (newId != null && newId != DBNull.Value)
            {
                var account = await _db.ProcAsync("SetAccountPassword",
                    new[] { Db.P("person_id", Convert.ToInt32(newId)), Db.P("password_hash", passwordHash) });
                if (account.Success)
                    Result.Messages.Add("The login account was created. The user can now log in with their email and the password you chose.");
                else
                {
                    Result.Error = "The person was added, but the login password could not be saved: " + account.Error;
                    Result.Hint = "Use 'Set a user's password' to give this person a password.";
                }
            }
        }

        if (Result.Success && Feature.AfterProcedure != null)
        {
            var afterParams = Feature.AfterParameters.Select(name => Db.P(name, converted.GetValueOrDefault(name)));
            var after = await _db.ProcAsync(Feature.AfterProcedure, afterParams);
            Result.Messages.AddRange(after.Messages);
        }
    }

    private static bool TryConvert(Field field, string raw, out object? value, out string error)
    {
        var ci = CultureInfo.InvariantCulture;
        value = null;
        error = "";

        switch (field.Type)
        {
            case FieldType.Int:
                if (int.TryParse(raw, NumberStyles.Integer, ci, out int i)) { value = i; return true; }
                error = $"{field.Label} must be a whole number (for example 5).";
                return false;

            case FieldType.Decimal:
                if (decimal.TryParse(raw.Replace(',', '.'), NumberStyles.Number, ci, out decimal d)) { value = d; return true; }
                error = $"{field.Label} must be a number (for example 1.7).";
                return false;

            case FieldType.Date:
                if (DateTime.TryParseExact(raw, "yyyy-MM-dd", ci, DateTimeStyles.None, out DateTime date)) { value = date.Date; return true; }
                error = $"{field.Label} must be a valid date.";
                return false;

            case FieldType.Time:
                if (TimeSpan.TryParseExact(raw, new[] { @"hh\:mm", @"hh\:mm\:ss" }, ci, out TimeSpan time)) { value = time; return true; }
                error = $"{field.Label} must be a valid time (for example 10:00).";
                return false;

            case FieldType.DateTime:
                if (DateTime.TryParseExact(raw, new[] { "yyyy-MM-ddTHH:mm", "yyyy-MM-ddTHH:mm:ss" }, ci, DateTimeStyles.None, out DateTime dt)) { value = dt; return true; }
                error = $"{field.Label} must be a valid date and time.";
                return false;

            case FieldType.Select when field.Lookup != null:
                if (int.TryParse(raw, NumberStyles.Integer, ci, out int id)) { value = id; return true; }
                error = $"Choose a value for {field.Label} from the list.";
                return false;

            case FieldType.Password:
                if (raw.Length < 6) { error = $"{field.Label} must be at least 6 characters long."; return false; }
                value = PasswordHasher.Hash(raw);
                return true;

            case FieldType.Email:
                if (!raw.Contains('@') || !raw.Contains('.')) { error = $"{field.Label} must be a valid email address."; return false; }
                value = raw;
                return true;

            default:
                value = raw;
                return true;
        }
    }
}
