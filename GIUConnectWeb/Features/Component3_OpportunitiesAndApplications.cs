namespace GIUConnectWeb.Features;

public static class Component3_OpportunitiesAndApplications
{
    private const string Component = "Component 3";

    private static readonly string[] LocationModes = { "|Not specified", "Germany", "Egypt", "Hybrid", "Online" };

    private static List<RowAction> OpportunityActions() => new()
    {
        new() { Label = "Details", Feature = "opportunity-details", Column = "opp_id", Field = "opp_id" },
        new() { Label = "Apply", Feature = "apply", Column = "opp_id", Field = "opp_id" }
    };

    public static readonly List<Feature> Features = new()
    {

        new Feature
        {
            Key = "create-short-program", Title = "Create a short program", Component = Component, Section = "Opportunities",
            Icon = "bi-sun", Roles = new[] { Roles.Academic },
            Description = "A workshop, summer school or winter school hosted by GIU or a partner university. It opens for applications immediately.",
            Kind = FeatureKind.Procedure, DbObject = "CreateShortProgram", ButtonText = "Create short program",
            Fields = new()
            {
                new() { Name = "title", Label = "Title", Required = true },
                new() { Name = "description", Label = "Description", Type = FieldType.TextArea },
                new() { Name = "app_open_date", Label = "Applications open", Type = FieldType.Date },
                new() { Name = "app_close_date", Label = "Applications close", Type = FieldType.Date },
                new() { Name = "capacity", Label = "Capacity (seats)", Type = FieldType.Int, Required = true },
                new() { Name = "location_mode", Label = "Location mode", Type = FieldType.Select, Options = LocationModes },
                new() { Name = "agreement_id", Label = "Under agreement (optional)", Type = FieldType.Select, Lookup = Lookups.Agreements },
                new() { Name = "duration", Label = "Duration", Placeholder = "2 weeks" },
                new() { Name = "location", Label = "Location", Placeholder = "Ulm" },
                new() { Name = "hosting_arrangements", Label = "Hosting arrangements" },
                new() { Name = "host_uni_id", Label = "Host university", Type = FieldType.Select, Lookup = Lookups.Universities, Required = true }
            }
        },
        new Feature
        {
            Key = "add-eligible-program", Title = "Add an eligible program to an opportunity", Component = Component, Section = "Opportunities",
            Icon = "bi-funnel", Roles = new[] { Roles.Academic },
            Description = "Once an opportunity lists eligible programs, only students of those programs can apply.",
            Kind = FeatureKind.Procedure, DbObject = "AddEligibleProgram", ButtonText = "Add program",
            Fields = new()
            {
                new() { Name = "opp_id", Label = "Opportunity", Type = FieldType.Select, Lookup = Lookups.Opportunities, Required = true },
                new() { Name = "program_id", Label = "Program", Type = FieldType.Select, Lookup = Lookups.Programs, Required = true }
            }
        },
        new Feature
        {
            Key = "submit-thesis", Title = "Submit a thesis topic", Component = Component, Section = "Thesis Topics",
            Icon = "bi-journal-text", Roles = new[] { Roles.TopicProvider },
            Description = "Submits a new thesis topic with its GIU supervisor and, if any, a partner co-supervisor.",
            Kind = FeatureKind.Procedure, DbObject = "SubmitThesisTopic", ButtonText = "Submit topic",
            Fields = new()
            {
                new() { Name = "provider_id", CurrentUser = true },
                new() { Name = "title", Label = "Title", Required = true },
                new() { Name = "description", Label = "Description", Type = FieldType.TextArea },
                new() { Name = "app_open_date", Label = "Applications open", Type = FieldType.Date },
                new() { Name = "app_close_date", Label = "Applications close", Type = FieldType.Date },
                new() { Name = "capacity", Label = "Number of students", Type = FieldType.Int, Required = true },
                new() { Name = "location_mode", Label = "Location mode", Type = FieldType.Select, Options = LocationModes },
                new() { Name = "agreement_id", Label = "Under agreement (optional)", Type = FieldType.Select, Lookup = Lookups.Agreements },
                new() { Name = "expected_outcomes", Label = "Expected outcomes", Type = FieldType.TextArea },
                new() { Name = "funding_info", Label = "Funding information" },
                new() { Name = "travel_info", Label = "Travel information" },
                new() { Name = "accommodation_info", Label = "Accommodation information" },
                new() { Name = "supervisor_id", Label = "GIU supervisor", Type = FieldType.Select, Lookup = Lookups.GiuAcademics, Required = true },
                new() { Name = "co_supervisor_id", Label = "Partner co-supervisor (optional)", Type = FieldType.Select, Lookup = Lookups.PartnerProfessors }
            }
        },

        new Feature
        {
            Key = "browse-opportunities", Title = "Browse open opportunities", Component = Component, Section = "Opportunities & Applications",
            Icon = "bi-search", Roles = new[] { Roles.Student },
            Description = "Open opportunities of the type you choose.",
            Kind = FeatureKind.TableFunction, DbObject = "BrowseOpenOpportunities", ButtonText = "Browse",
            EmptyMessage = "There is no open opportunity of this type right now.",
            Fields = new()
            {
                new() { Name = "type", Label = "Type", Type = FieldType.Select,
                        Options = new[] { "|All types", "THESIS|Thesis topics", "SHORT|Short programs", "MOBILITY|Mobility programs" } }
            },
            RowActions = OpportunityActions()
        },
        new Feature
        {
            Key = "opportunity-details", Title = "Opportunity details", Component = Component, Section = "Opportunities & Applications",
            Icon = "bi-info-circle", Roles = new[] { Roles.Student, Roles.Academic },
            Description = "Everything about one opportunity, including its requirements.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewOpportunityDetails", ButtonText = "Show details",
            Fields = new()
            {
                new() { Name = "opp_id", Label = "Opportunity", Type = FieldType.Select, Lookup = Lookups.Opportunities, Required = true }
            },
            RowActions = new()
            {
                new() { Label = "Apply to this opportunity", Feature = "apply", Column = "opp_id", Field = "opp_id" }
            }
        },
        new Feature
        {
            Key = "eligible-opportunities", Title = "Opportunities I am eligible for", Component = Component, Section = "Opportunities & Applications",
            Icon = "bi-patch-check", Roles = new[] { Roles.Student },
            Description = "Only the open opportunities whose program, course and skill requirements you meet.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewEligibleOpportunities",
            EmptyMessage = "You are not eligible for any open opportunity yet. Record your completed courses and skills in My Profile.",
            Fields = new() { new() { Name = "student_id", CurrentUser = true } },
            RowActions = OpportunityActions()
        },
        new Feature
        {
            Key = "apply", Title = "Apply to an opportunity", Component = Component, Section = "Opportunities & Applications",
            Icon = "bi-send", Roles = new[] { Roles.Student },
            Description = "You can apply while the opportunity is open, if you are eligible and have not applied before.",
            Kind = FeatureKind.Procedure, DbObject = "SubmitApplication", ButtonText = "Submit application",
            Fields = new()
            {
                new() { Name = "student_id", CurrentUser = true },
                new() { Name = "opp_id", Label = "Opportunity", Type = FieldType.Select, Lookup = Lookups.OpenOpportunities, Required = true },
                new() { Name = "info", Label = "Motivation / additional information", Type = FieldType.TextArea }
            }
        },
        new Feature
        {
            Key = "withdraw-application", Title = "Withdraw an application", Component = Component, Section = "Opportunities & Applications",
            Icon = "bi-x-circle", Roles = new[] { Roles.Student },
            Description = "Only applications that are still pending can be withdrawn.",
            Kind = FeatureKind.Procedure, DbObject = "WithdrawApplication", ButtonText = "Withdraw",
            Fields = new()
            {
                new() { Name = "app_id", Label = "Application", Type = FieldType.Select, Lookup = Lookups.MyPendingApplications, Required = true },
                new() { Name = "student_id", CurrentUser = true }
            }
        },
        new Feature
        {
            Key = "my-applications", Title = "My applications", Component = Component, Section = "Opportunities & Applications",
            Icon = "bi-inboxes", Roles = new[] { Roles.Student },
            Description = "All your applications and their status.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewMyApplications",
            EmptyMessage = "You have not applied to anything yet. Browse the open opportunities.",
            Fields = new() { new() { Name = "student_id", CurrentUser = true } },
            RowActions = new()
            {
                new() { Label = "Withdraw", Feature = "withdraw-application", Column = "app_id", Field = "app_id" }
            }
        }
    };
}
