namespace GIUConnectWeb.Features;

public static class Component5_ResearchNotificationsDashboards
{
    private const string Component = "Component 5";

    private static readonly string[] AllPersons =
        { Roles.Student, Roles.Academic, Roles.Professor, Roles.CompanyRep };

    public static readonly List<Feature> Features = new()
    {

        new Feature
        {
            Key = "create-research-project", Title = "Create a research project", Component = Component, Section = "Research",
            Icon = "bi-lightbulb", Roles = new[] { Roles.Academic },
            Description = "You are registered as the principal investigator.",
            Kind = FeatureKind.Procedure, DbObject = "CreateResearchProject", ButtonText = "Create project",
            Fields = new()
            {
                new() { Name = "title", Label = "Title", Required = true },
                new() { Name = "description", Label = "Description", Type = FieldType.TextArea },
                new() { Name = "start_date", Label = "Start date", Type = FieldType.Date },
                new() { Name = "end_date", Label = "End date", Type = FieldType.Date },
                new() { Name = "res_agreement_id", Label = "Research agreement (optional)", Type = FieldType.Select, Lookup = Lookups.ResearchAgreements },
                new() { Name = "academic_id", CurrentUser = true }
            }
        },
        new Feature
        {
            Key = "join-project", Title = "Join a research project", Component = Component, Section = "Research",
            Icon = "bi-people-fill", Roles = new[] { Roles.Professor },
            Description = "Join a project with a role.",
            Kind = FeatureKind.Procedure, DbObject = "JoinResearchProject", ButtonText = "Join project",
            Fields = new()
            {
                new() { Name = "partner_prof_id", CurrentUser = true },
                new() { Name = "project_id", Label = "Research project", Type = FieldType.Select, Lookup = Lookups.ProjectsIAmNotIn, Required = true },
                new() { Name = "role", Label = "My role", Required = true, Placeholder = "Co-investigator" }
            }
        },
        new Feature
        {
            Key = "my-research-projects", Title = "My research projects", Component = Component, Section = "Research",
            Icon = "bi-folder2-open", Roles = new[] { Roles.Professor },
            Description = "The research projects you take part in.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewMyResearchProjects",
            EmptyMessage = "You do not take part in any project yet. Use 'Join a research project'.",
            Fields = new() { new() { Name = "partner_prof_id", CurrentUser = true } }
        },

        new Feature
        {
            Key = "send-notification", Title = "Send a notification", Component = Component, Section = "Notifications",
            Icon = "bi-megaphone", Roles = new[] { Roles.Admin },
            Description = "Sends a notification to a person.",
            Kind = FeatureKind.Procedure, DbObject = "SendNotification", ButtonText = "Send",
            Fields = new()
            {
                new() { Name = "recipient_id", Label = "Recipient", Type = FieldType.Select, Lookup = Lookups.Persons, Required = true },
                new() { Name = "message", Label = "Message", Type = FieldType.TextArea, Required = true },
                new() { Name = "category", Label = "Category", Type = FieldType.Select, Options = new[] { "Deadline", "Status Change", "Offer", "Approval", "Visit Agenda" }, Required = true },
                new() { Name = "urgency", Label = "Urgency", Type = FieldType.Select, Options = new[] { "Low", "Medium", "High" }, Required = true }
            }
        },
        new Feature
        {
            Key = "my-notifications", Title = "My notifications", Component = Component, Section = "Notifications",
            Icon = "bi-bell", Roles = AllPersons,
            Description = "Newest first. Mark a notification as read from its row.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewMyNotifications", ButtonText = "Show",
            EmptyMessage = "You have no notifications here.",
            Fields = new()
            {
                new() { Name = "recipient_id", CurrentUser = true },
                new() { Name = "unread_only", Label = "Show", Type = FieldType.Select, Options = new[] { "0|All notifications", "1|Unread only" } }
            },
            RowActions = new()
            {
                new() { Label = "Mark as read", Feature = "mark-read", Column = "notification_id", Field = "notif_id" }
            }
        },
        new Feature
        {
            Key = "mark-read", Title = "Mark a notification as read", Component = Component, Section = "Notifications",
            Icon = "bi-envelope-open", Roles = AllPersons,
            Description = "Choose one of your unread notifications.",
            Kind = FeatureKind.Procedure, DbObject = "MarkNotificationRead", ButtonText = "Mark as read",
            Fields = new()
            {
                new() { Name = "notif_id", Label = "Notification", Type = FieldType.Select, Lookup = Lookups.MyUnreadNotifications, Required = true },
                new() { Name = "recipient_id", CurrentUser = true }
            }
        },

        new Feature
        {
            Key = "partner-dashboard", Title = "Partner universities dashboard", Component = Component, Section = "Dashboards",
            Icon = "bi-speedometer2", Roles = new[] { Roles.Academic },
            Description = "Active agreements, opportunities, accepted students, visits and research projects per partner university.",
            Kind = FeatureKind.TableFunction, DbObject = "GetPartnerDashboard",
            EmptyMessage = "There are no partner universities yet."
        },
        new Feature
        {
            Key = "fill-rates", Title = "Fill rate of open opportunities", Component = Component, Section = "Dashboards",
            Icon = "bi-bar-chart", Roles = new[] { Roles.Academic },
            Description = "How many seats of every open opportunity are taken by accepted students.",
            Kind = FeatureKind.TableFunction, DbObject = "GetOpportunityFillRates",
            EmptyMessage = "There are no open opportunities."
        }
    };
}
