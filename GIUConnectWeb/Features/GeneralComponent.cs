namespace GIUConnectWeb.Features;

public static class GeneralComponent
{
    private const string Component = "General";
    private const string Section = "Accounts";

    private static readonly string[] StatusOptions = { "Active", "Inactive", "Suspended", "Pending" };

    private static Field Password() => new()
    {
        Name = "password", Label = "Login password", Type = FieldType.Password, Required = true,
        NotParameter = true, Help = "At least 6 characters. The new user logs in with their email and this password."
    };

    public static readonly List<Feature> Features = new()
    {
        new Feature
        {
            Key = "add-student", Title = "Add a student", Component = Component, Section = Section,
            Icon = "bi-person-plus", Roles = new[] { Roles.Admin },
            Description = "Creates the student and their login account.",
            Kind = FeatureKind.Procedure, DbObject = "AddStudent", CreatesAccount = true,
            ButtonText = "Add student",
            Fields = new()
            {
                new() { Name = "full_name", Label = "Full name", Required = true },
                new() { Name = "email", Label = "Email", Type = FieldType.Email, Required = true },
                new() { Name = "phone", Label = "Phone" },
                new() { Name = "student_no", Label = "Student number", Required = true },
                new() { Name = "current_semester", Label = "Current semester", Type = FieldType.Int, Help = "1 to 12" },
                new() { Name = "gpa", Label = "GPA", Type = FieldType.Decimal, Help = "German scale, 0.00 to 5.00" },
                new() { Name = "language_level", Label = "German language level", Options = new[] { "", "A1", "A2", "B1", "B2", "C1", "C2" } , Type = FieldType.Select },
                new() { Name = "cv", Label = "CV file reference", Placeholder = "cv/name.pdf" },
                new() { Name = "program_id", Label = "Program", Type = FieldType.Select, Lookup = Lookups.Programs, Required = true },
                Password()
            }
        },
        new Feature
        {
            Key = "add-academic", Title = "Add a GIU academic", Component = Component, Section = Section,
            Icon = "bi-person-badge", Roles = new[] { Roles.Admin },
            Description = "Creates the GIU academic and their login account.",
            Kind = FeatureKind.Procedure, DbObject = "AddGIUAcademic", CreatesAccount = true,
            ButtonText = "Add academic",
            Fields = new()
            {
                new() { Name = "full_name", Label = "Full name", Required = true },
                new() { Name = "email", Label = "Email", Type = FieldType.Email, Required = true },
                new() { Name = "phone", Label = "Phone" },
                new() { Name = "academic_rank", Label = "Academic rank", Placeholder = "Associate Professor" },
                new() { Name = "dept_id", Label = "Department", Type = FieldType.Select, Lookup = Lookups.Departments, Required = true },
                Password()
            }
        },
        new Feature
        {
            Key = "add-professor", Title = "Add a partner professor", Component = Component, Section = Section,
            Icon = "bi-person-video3", Roles = new[] { Roles.Admin },
            Description = "Creates the partner professor and their login account.",
            Kind = FeatureKind.Procedure, DbObject = "AddPartnerProfessor", CreatesAccount = true,
            ButtonText = "Add professor",
            Fields = new()
            {
                new() { Name = "full_name", Label = "Full name", Required = true },
                new() { Name = "email", Label = "Email", Type = FieldType.Email, Required = true },
                new() { Name = "phone", Label = "Phone" },
                new() { Name = "title", Label = "Title", Placeholder = "Prof. Dr." },
                new() { Name = "pdept_id", Label = "Partner department", Type = FieldType.Select, Lookup = Lookups.PartnerDepartments, Required = true },
                Password()
            }
        },
        new Feature
        {
            Key = "add-company-rep", Title = "Add a company representative", Component = Component, Section = Section,
            Icon = "bi-building-add", Roles = new[] { Roles.Admin },
            Description = "Creates the company representative and their login account.",
            Kind = FeatureKind.Procedure, DbObject = "AddCompanyRep", CreatesAccount = true,
            ButtonText = "Add representative",
            Fields = new()
            {
                new() { Name = "full_name", Label = "Full name", Required = true },
                new() { Name = "email", Label = "Email", Type = FieldType.Email, Required = true },
                new() { Name = "phone", Label = "Phone" },
                new() { Name = "company_name", Label = "Company name", Required = true },
                new() { Name = "sector", Label = "Sector" },
                new() { Name = "position", Label = "Position" },
                new() { Name = "location", Label = "Location" },
                Password()
            }
        },
        new Feature
        {
            Key = "view-person", Title = "View a person's information", Component = Component, Section = Section,
            Icon = "bi-person-vcard", Roles = new[] { Roles.Admin },
            Description = "Complete information of any person, including the details of their role.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewPersonInfo", ButtonText = "Show information",
            Fields = new()
            {
                new() { Name = "person_id", Label = "Person", Type = FieldType.Select, Lookup = Lookups.Persons, Required = true }
            },
            RowActions = new()
            {
                new() { Label = "Change status", Feature = "account-status", Column = "person_id", Field = "person_id" }
            }
        },
        new Feature
        {
            Key = "account-status", Title = "Activate / deactivate / suspend an account", Component = Component, Section = Section,
            Icon = "bi-toggle-on", Roles = new[] { Roles.Admin },
            Description = "Only Active accounts can log in.",
            Kind = FeatureKind.Procedure, DbObject = "UpdateAccountStatus", ButtonText = "Update status",
            Fields = new()
            {
                new() { Name = "person_id", Label = "Person", Type = FieldType.Select, Lookup = Lookups.Persons, Required = true },
                new() { Name = "account_status", Label = "New status", Type = FieldType.Select, Options = StatusOptions, Required = true }
            }
        },
        new Feature
        {
            Key = "set-password", Title = "Set a user's password", Component = Component, Section = Section,
            Icon = "bi-key", Roles = new[] { Roles.Admin },
            Description = "Gives an existing person a login password, or resets a forgotten one.",
            Kind = FeatureKind.Procedure, DbObject = "SetAccountPassword", ButtonText = "Save password",
            Fields = new()
            {
                new() { Name = "person_id", Label = "Person", Type = FieldType.Select, Lookup = Lookups.Persons, Required = true },
                new() { Name = "password_hash", Label = "New password", Type = FieldType.Password, Required = true, Help = "At least 6 characters." }
            }
        },
        new Feature
        {
            Key = "register-topic-provider", Title = "Allow a person to submit thesis topics", Component = Component, Section = Section,
            Icon = "bi-journal-plus", Roles = new[] { Roles.Admin },
            Description = "Registers a GIU academic, partner professor or company representative as a topic provider. They see the change the next time they log in.",
            Kind = FeatureKind.Procedure, DbObject = "RegisterTopicProvider", ButtonText = "Register topic provider",
            Fields = new()
            {
                new() { Name = "person_id", Label = "Person", Type = FieldType.Select, Lookup = Lookups.TopicProviderCandidates, Required = true }
            }
        }
    };
}
