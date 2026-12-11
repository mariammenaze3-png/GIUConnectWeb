namespace GIUConnectWeb.Features;

public static class Component2_AgreementsAndVisits
{
    private const string Component = "Component 2";

    public static readonly List<Feature> Features = new()
    {

        new Feature
        {
            Key = "create-mobility-agreement", Title = "Create a mobility agreement", Component = Component, Section = "Cooperation Agreements",
            Icon = "bi-file-earmark-text", Roles = new[] { Roles.Academic },
            Description = "Creates a mobility agreement with a partner university. You are recorded as its coordinator.",
            Kind = FeatureKind.Procedure, DbObject = "CreateMobilityAgreement", ButtonText = "Create agreement",
            Fields = new()
            {
                new() { Name = "title", Label = "Title", Required = true },
                new() { Name = "scope", Label = "Scope", Type = FieldType.TextArea },
                new() { Name = "start_date", Label = "Start date", Type = FieldType.Date, Required = true },
                new() { Name = "end_date", Label = "End date", Type = FieldType.Date },
                new() { Name = "partner_uni_id", Label = "Partner university", Type = FieldType.Select, Lookup = Lookups.PartnerUniversities, Required = true },
                new() { Name = "coordinator_id", CurrentUser = true },
                new() { Name = "exchange_terms", Label = "Exchange terms", Type = FieldType.TextArea },
                new() { Name = "double_degree_terms", Label = "Double-degree terms", Type = FieldType.TextArea },
                new() { Name = "seat_quota", Label = "Seat quota", Type = FieldType.Int },
                new() { Name = "tuition_arrangement", Label = "Tuition arrangement" }
            }
        },
        new Feature
        {
            Key = "agreement-status", Title = "Update an agreement's status", Component = Component, Section = "Cooperation Agreements",
            Icon = "bi-arrow-repeat", Roles = new[] { Roles.Academic },
            Description = "For example Active, Expired or Terminated.",
            Kind = FeatureKind.Procedure, DbObject = "UpdateAgreementStatus", ButtonText = "Update status",
            Fields = new()
            {
                new() { Name = "agreement_id", Label = "Agreement", Type = FieldType.Select, Lookup = Lookups.Agreements, Required = true },
                new() { Name = "status", Label = "New status", Type = FieldType.Select, Options = new[] { "Pending", "Active", "Suspended", "Expired", "Terminated" }, Required = true }
            }
        },
        new Feature
        {
            Key = "expiring-agreements", Title = "Agreements expiring soon", Component = Component, Section = "Cooperation Agreements",
            Icon = "bi-hourglass-split", Roles = new[] { Roles.Academic },
            Description = "Agreements that end within the number of days you choose.",
            Kind = FeatureKind.TableFunction, DbObject = "GetExpiringAgreements", ButtonText = "Show agreements",
            EmptyMessage = "No agreement expires in this period. Try a larger number of days.",
            Fields = new()
            {
                new() { Name = "days_ahead", Label = "Within how many days", Type = FieldType.Int, Required = true, Placeholder = "30" }
            },
            RowActions = new()
            {
                new() { Label = "Change status", Feature = "agreement-status", Column = "agreement_id", Field = "agreement_id" }
            }
        },
        new Feature
        {
            Key = "partner-history", Title = "Cooperation history with a partner", Component = Component, Section = "Cooperation Agreements",
            Icon = "bi-clock-history", Roles = new[] { Roles.Academic },
            Description = "Agreements, opportunities, visits and research projects with a partner university.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewPartnerHistory", ButtonText = "Show history",
            EmptyMessage = "There is no cooperation with this university yet.",
            Fields = new()
            {
                new() { Name = "partner_uni_id", Label = "Partner university", Type = FieldType.Select, Lookup = Lookups.PartnerUniversities, Required = true }
            }
        },

        new Feature
        {
            Key = "schedule-visit", Title = "Schedule a professor visit", Component = Component, Section = "Professor Visits",
            Icon = "bi-calendar-plus", Roles = new[] { Roles.Academic },
            Description = "Schedules a visit by a partner professor to a GIU faculty. You coordinate the visit.",
            Kind = FeatureKind.Procedure, DbObject = "ScheduleProfessorVisit", ButtonText = "Schedule visit",
            Fields = new()
            {
                new() { Name = "partner_prof_id", Label = "Partner professor", Type = FieldType.Select, Lookup = Lookups.PartnerProfessors, Required = true },
                new() { Name = "host_faculty_id", Label = "Host faculty", Type = FieldType.Select, Lookup = Lookups.Faculties, Required = true },
                new() { Name = "coordinator_id", CurrentUser = true },
                new() { Name = "agreement_id", Label = "Under agreement (optional)", Type = FieldType.Select, Lookup = Lookups.Agreements },
                new() { Name = "start_date", Label = "Start date", Type = FieldType.Date, Required = true },
                new() { Name = "end_date", Label = "End date", Type = FieldType.Date, Required = true },
                new() { Name = "purpose", Label = "Purpose", Type = FieldType.TextArea },
                new() { Name = "travel_arr", Label = "Travel arrangements" },
                new() { Name = "accommodation_arr", Label = "Accommodation arrangements" }
            }
        },
        new Feature
        {
            Key = "my-coordinated-visits", Title = "Visits I coordinate", Component = Component, Section = "Professor Visits",
            Icon = "bi-calendar-week", Roles = new[] { Roles.Academic },
            Description = "The professor visits you coordinate, with their number of agenda items.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewMyCoordinatedVisits",
            EmptyMessage = "You do not coordinate any visit yet. Use 'Schedule a professor visit'.",
            Fields = new() { new() { Name = "coordinator_id", CurrentUser = true } },
            RowActions = new()
            {
                new() { Label = "Add activity", Feature = "add-agenda-item", Column = "visit_id", Field = "visit_id" }
            }
        },
        new Feature
        {
            Key = "add-agenda-item", Title = "Add an activity to a visit's agenda", Component = Component, Section = "Professor Visits",
            Icon = "bi-list-check", Roles = new[] { Roles.Academic },
            Description = "The sequence number is given automatically. The date must be within the visit.",
            Kind = FeatureKind.Procedure, DbObject = "AddAgendaItem", ButtonText = "Add activity",
            Fields = new()
            {
                new() { Name = "visit_id", Label = "Visit", Type = FieldType.Select, Lookup = Lookups.MyCoordinatedVisits, Required = true },
                new() { Name = "activity_type", Label = "Activity type", Type = FieldType.Select, Options = new[] { "Lecture", "Meeting", "Workshop", "Other" }, Required = true },
                new() { Name = "title", Label = "Title", Required = true },
                new() { Name = "date_time", Label = "Date and time", Type = FieldType.DateTime },
                new() { Name = "location", Label = "Location", Placeholder = "Room A1" },
                new() { Name = "audience", Label = "Intended audience", Placeholder = "Students" }
            }
        },
        new Feature
        {
            Key = "request-visit", Title = "Request a visit to GIU", Component = Component, Section = "My Visits",
            Icon = "bi-airplane", Roles = new[] { Roles.Professor },
            Description = "Requests a visit under an agreement with your university. The agreement's coordinator will coordinate it.",
            Kind = FeatureKind.Procedure, DbObject = "RequestVisit", ButtonText = "Send request",
            Fields = new()
            {
                new() { Name = "partner_prof_id", CurrentUser = true },
                new() { Name = "agreement_id", Label = "Agreement", Type = FieldType.Select, Lookup = Lookups.AgreementsWithMyUniversity, Required = true },
                new() { Name = "host_faculty_id", Label = "Host faculty", Type = FieldType.Select, Lookup = Lookups.Faculties, Required = true },
                new() { Name = "start_date", Label = "Start date", Type = FieldType.Date, Required = true },
                new() { Name = "end_date", Label = "End date", Type = FieldType.Date, Required = true },
                new() { Name = "purpose", Label = "Purpose", Type = FieldType.TextArea }
            }
        },
        new Feature
        {
            Key = "visit-agenda", Title = "Agenda of my visits", Component = Component, Section = "My Visits",
            Icon = "bi-calendar-event", Roles = new[] { Roles.Professor },
            Description = "The activities planned for one of your visits, in order.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewVisitAgenda", ButtonText = "Show agenda",
            EmptyMessage = "This visit has no activities on its agenda yet.",
            Fields = new()
            {
                new() { Name = "visit_id", Label = "Visit", Type = FieldType.Select, Lookup = Lookups.MyVisitsAsProfessor, Required = true }
            }
        }
    };
}
