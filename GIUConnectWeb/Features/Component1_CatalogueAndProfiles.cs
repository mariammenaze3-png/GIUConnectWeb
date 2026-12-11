namespace GIUConnectWeb.Features;

public static class Component1_CatalogueAndProfiles
{
    private const string Component = "Component 1";

    public static readonly List<Feature> Features = new()
    {

        new Feature
        {
            Key = "add-program", Title = "Add a degree program", Component = Component, Section = "Academic Catalogue",
            Icon = "bi-mortarboard", Roles = new[] { Roles.Admin },
            Description = "Adds a new degree program to a department.",
            Kind = FeatureKind.Procedure, DbObject = "AddProgram", ButtonText = "Add program",
            Fields = new()
            {
                new() { Name = "name", Label = "Program name", Required = true },
                new() { Name = "degree_level", Label = "Degree level", Type = FieldType.Select, Options = new[] { "Bachelor", "Master", "PhD" }, Required = true },
                new() { Name = "total_credit_hours", Label = "Total credit hours", Type = FieldType.Int },
                new() { Name = "description", Label = "Description", Type = FieldType.TextArea },
                new() { Name = "dept_id", Label = "Department", Type = FieldType.Select, Lookup = Lookups.Departments, Required = true }
            }
        },
        new Feature
        {
            Key = "add-course", Title = "Add a course", Component = Component, Section = "Academic Catalogue",
            Icon = "bi-book", Roles = new[] { Roles.Admin },
            Description = "Adds a new course to a program.",
            Kind = FeatureKind.Procedure, DbObject = "AddCourse", ButtonText = "Add course",
            Fields = new()
            {
                new() { Name = "code", Label = "Course code", Required = true, Placeholder = "CSEN501" },
                new() { Name = "title", Label = "Title", Required = true },
                new() { Name = "credit_hours", Label = "Credit hours", Type = FieldType.Int },
                new() { Name = "level", Label = "Level (semester)", Type = FieldType.Int },
                new() { Name = "program_id", Label = "Program", Type = FieldType.Select, Lookup = Lookups.Programs, Required = true }
            }
        },
        new Feature
        {
            Key = "add-partner-university", Title = "Add a partner university", Component = Component, Section = "Academic Catalogue",
            Icon = "bi-bank", Roles = new[] { Roles.Admin },
            Description = "Adds a new partner university.",
            Kind = FeatureKind.Procedure, DbObject = "AddPartnerUniversity", ButtonText = "Add university",
            Fields = new()
            {
                new() { Name = "name", Label = "Name", Required = true },
                new() { Name = "country", Label = "Country", Required = true, Placeholder = "Germany" },
                new() { Name = "city", Label = "City" },
                new() { Name = "description", Label = "Description", Type = FieldType.TextArea },
                new() { Name = "partnership_status", Label = "Partnership status", Type = FieldType.Select, Options = new[] { "Active", "Pending", "Suspended", "Ended" } },
                new() { Name = "contact_info", Label = "Contact information", Placeholder = "international@uni.de" }
            }
        },
        new Feature
        {
            Key = "add-partner-department", Title = "Add a partner department", Component = Component, Section = "Academic Catalogue",
            Icon = "bi-diagram-3", Roles = new[] { Roles.Admin },
            Description = "Adds a department to a partner university (needed before adding its professors).",
            Kind = FeatureKind.Procedure, DbObject = "AddPartnerDepartment", ButtonText = "Add department",
            Fields = new()
            {
                new() { Name = "name", Label = "Department name", Required = true },
                new() { Name = "description", Label = "Description", Type = FieldType.TextArea },
                new() { Name = "partner_uni_id", Label = "Partner university", Type = FieldType.Select, Lookup = Lookups.PartnerUniversities, Required = true }
            }
        },
        new Feature
        {
            Key = "add-skill", Title = "Add a skill", Component = Component, Section = "Academic Catalogue",
            Icon = "bi-stars", Roles = new[] { Roles.Admin },
            Description = "Adds a skill that students can record and opportunities can require.",
            Kind = FeatureKind.Procedure, DbObject = "AddSkill", ButtonText = "Add skill",
            Fields = new()
            {
                new() { Name = "name", Label = "Skill", Required = true },
                new() { Name = "category", Label = "Category", Placeholder = "Programming" },
                new() { Name = "description", Label = "Description" }
            }
        },

        new Feature
        {
            Key = "my-profile", Title = "My profile", Component = Component, Section = "My Profile",
            Icon = "bi-person-circle", Roles = new[] { Roles.Student },
            Description = "Your profile, with your program, department and faculty.",
            Kind = FeatureKind.TableFunction, DbObject = "ViewMyProfile",
            Fields = new() { new() { Name = "person_id", CurrentUser = true } }
        },
        new Feature
        {
            Key = "update-profile", Title = "Update my profile", Component = Component, Section = "My Profile",
            Icon = "bi-pencil-square", Roles = new[] { Roles.Student },
            Description = "Leave a box empty to keep its current value.",
            Kind = FeatureKind.Procedure, DbObject = "UpdateStudentProfile", ButtonText = "Save changes",
            Fields = new()
            {
                new() { Name = "person_id", CurrentUser = true },
                new() { Name = "current_semester", Label = "Current semester", Type = FieldType.Int, Help = "1 to 12" },
                new() { Name = "language_level", Label = "German language level", Type = FieldType.Select, Options = new[] { "|Keep current", "A1", "A2", "B1", "B2", "C1", "C2" } },
                new() { Name = "cv", Label = "CV file reference", Placeholder = "cv/my_cv.pdf" }
            }
        },
        new Feature
        {
            Key = "add-completed-course", Title = "Record a completed course", Component = Component, Section = "My Profile",
            Icon = "bi-check2-square", Roles = new[] { Roles.Student },
            Description = "Completed courses count towards the prerequisites of opportunities.",
            Kind = FeatureKind.Procedure, DbObject = "AddCompletedCourse", ButtonText = "Record course",
            Fields = new()
            {
                new() { Name = "student_id", CurrentUser = true },
                new() { Name = "course_id", Label = "Course", Type = FieldType.Select, Lookup = Lookups.CoursesNotCompletedByMe, Required = true }
            }
        },
        new Feature
        {
            Key = "add-my-skill", Title = "Record a skill", Component = Component, Section = "My Profile",
            Icon = "bi-lightning", Roles = new[] { Roles.Student },
            Description = "Skills count towards the requirements of opportunities.",
            Kind = FeatureKind.Procedure, DbObject = "AddMySkill", ButtonText = "Record skill",
            Fields = new()
            {
                new() { Name = "student_id", CurrentUser = true },
                new() { Name = "skill_id", Label = "Skill", Type = FieldType.Select, Lookup = Lookups.SkillsNotMine, Required = true }
            }
        }
    };
}
