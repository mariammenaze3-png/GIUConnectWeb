namespace GIUConnectWeb.Features;

public static class Component4_InterviewsAndParticipations
{
    private const string Component = "Component 4";

    public static readonly List<Feature> Features = new()
    {

        new Feature
        {
            Key = "opportunity-applications", Title = "Applications of an opportunity", Component = Component, Section = "Selection",
            Icon = "bi-people", Roles = new[] { Roles.Academic },
            Description = "All applications to one opportunity, with the applicant's program, GPA and documents.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewOpportunityApplications", ButtonText = "Show applications",
            EmptyMessage = "Nobody has applied to this opportunity yet.",
            Fields = new()
            {
                new() { Name = "opp_id", Label = "Opportunity", Type = FieldType.Select, Lookup = Lookups.Opportunities, Required = true }
            },
            RowActions = new()
            {
                new() { Label = "Interview", Feature = "schedule-interview", Column = "app_id", Field = "app_id" },
                new() { Label = "Decide", Feature = "decide-application", Column = "app_id", Field = "app_id" },
                new() { Label = "Participation", Feature = "create-participation", Column = "app_id", Field = "app_id" }
            }
        },
        new Feature
        {
            Key = "schedule-interview", Title = "Schedule an interview", Component = Component, Section = "Selection",
            Icon = "bi-camera-video", Roles = new[] { Roles.Academic },
            Description = "Interviews can only be scheduled for pending applications.",
            Kind = FeatureKind.Procedure, DbObject = "ScheduleInterview", ButtonText = "Schedule interview",
            Fields = new()
            {
                new() { Name = "app_id", Label = "Application", Type = FieldType.Select, Lookup = Lookups.PendingApplications, Required = true },
                new() { Name = "date", Label = "Date", Type = FieldType.Date, Required = true },
                new() { Name = "time", Label = "Time", Type = FieldType.Time },
                new() { Name = "location_mode", Label = "Mode", Type = FieldType.Select, Options = new[] { "Online", "On campus", "Phone" } }
            }
        },
        new Feature
        {
            Key = "decide-application", Title = "Accept or reject an application", Component = Component, Section = "Selection",
            Icon = "bi-hand-thumbs-up", Roles = new[] { Roles.Academic },
            Description = "An acceptance is refused when the opportunity is full or the student already holds an accepted thesis. The student is notified automatically.",
            Kind = FeatureKind.Procedure, DbObject = "DecideApplication", ButtonText = "Save decision",
            AfterProcedure = "NotifyApplicationStatus", AfterParameters = new[] { "app_id" },
            Fields = new()
            {
                new() { Name = "app_id", Label = "Application", Type = FieldType.Select, Lookup = Lookups.PendingApplications, Required = true },
                new() { Name = "status", Label = "Decision", Type = FieldType.Select, Options = new[] { "Accepted", "Rejected" }, Required = true }
            }
        },
        new Feature
        {
            Key = "my-interviews", Title = "My interviews", Component = Component, Section = "Interviews & Participations",
            Icon = "bi-calendar-check", Roles = new[] { Roles.Student },
            Description = "Your upcoming and past interviews.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewMyInterviews",
            EmptyMessage = "You have no interviews.",
            Fields = new() { new() { Name = "student_id", CurrentUser = true } }
        },

        new Feature
        {
            Key = "create-participation", Title = "Create a participation record", Component = Component, Section = "Participations",
            Icon = "bi-clipboard-plus", Roles = new[] { Roles.Academic },
            Description = "For an accepted application to a short program or mobility program.",
            Kind = FeatureKind.Procedure, DbObject = "CreateParticipation", ButtonText = "Create participation",
            Fields = new()
            {
                new() { Name = "app_id", Label = "Accepted application", Type = FieldType.Select, Lookup = Lookups.AcceptedApplicationsWithoutParticipation, Required = true },
                new() { Name = "start_date", Label = "Start date", Type = FieldType.Date },
                new() { Name = "end_date", Label = "End date", Type = FieldType.Date }
            }
        },
        new Feature
        {
            Key = "my-participations", Title = "My participations", Component = Component, Section = "Interviews & Participations",
            Icon = "bi-globe-europe-africa", Roles = new[] { Roles.Student },
            Description = "Your participations in short programs and mobilities.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewMyParticipations",
            EmptyMessage = "You have no participations yet.",
            Fields = new() { new() { Name = "student_id", CurrentUser = true } }
        }
    };
}
