namespace GIUConnectWeb.Features;

public static class Roles
{
    public const string Admin = "Admin";
    public const string Person = "Person";
    public const string Student = "Student";
    public const string Academic = "GIUAcademic";
    public const string Professor = "PartnerProfessor";
    public const string CompanyRep = "CompanyRep";
    public const string TopicProvider = "TopicProvider";

    public static string Display(string role) => role switch
    {
        Admin => "System Admin",
        Student => "Student",
        Academic => "GIU Academic / Coordinator",
        Professor => "Partner Professor",
        CompanyRep => "Company Representative",
        TopicProvider => "Topic Provider",
        _ => role
    };
}

public enum FieldType { Text, TextArea, Email, Int, Decimal, Date, Time, DateTime, Select, Password }

public enum FeatureKind
{
    Procedure,
    TableFunction
}

public class Field
{
    public string Name { get; init; } = "";
    public string Label { get; init; } = "";
    public FieldType Type { get; init; } = FieldType.Text;
    public bool Required { get; init; }

    public bool CurrentUser { get; init; }

    public string? Lookup { get; init; }

    public string[]? Options { get; init; }

    public string? Help { get; init; }
    public string? Placeholder { get; init; }

    public bool NotParameter { get; init; }

    public bool Visible => !CurrentUser;
}

public class RowAction
{
    public string Label { get; init; } = "";
    public string Feature { get; init; } = "";
    public string Column { get; init; } = "";
    public string Field { get; init; } = "";
}

public class Feature
{
    public string Key { get; init; } = "";
    public string Title { get; init; } = "";
    public string Description { get; init; } = "";
    public string Component { get; init; } = "";
    public string Section { get; init; } = "";
    public string Icon { get; init; } = "bi-circle";
    public string[] Roles { get; init; } = Array.Empty<string>();

    public FeatureKind Kind { get; init; }
    public string DbObject { get; init; } = "";
    public List<Field> Fields { get; init; } = new();

    public string? ButtonText { get; init; }
    public string? EmptyMessage { get; init; }

    public bool CreatesAccount { get; init; }

    public string? AfterProcedure { get; init; }
    public string[] AfterParameters { get; init; } = Array.Empty<string>();

    public List<RowAction> RowActions { get; init; } = new();

    public bool RunsOnOpen => Kind == FeatureKind.TableFunction && !Fields.Any(f => f.Visible && f.Required);
}
