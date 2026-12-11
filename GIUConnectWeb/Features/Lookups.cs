namespace GIUConnectWeb.Features;

public static class Lookups
{
    public const string Faculties =
        "SELECT faculty_id, name FROM dbo.faculty ORDER BY name";

    public const string Departments =
        "SELECT d.dept_id, d.name + ' (' + f.name + ')' FROM dbo.department d " +
        "JOIN dbo.faculty f ON f.faculty_id = d.faculty_id ORDER BY d.name";

    public const string Programs =
        "SELECT program_id, name + ' (' + degree_level + ')' FROM dbo.program ORDER BY name";

    public const string Courses =
        "SELECT course_id, course_code + ' - ' + title FROM dbo.course ORDER BY course_code";

    public const string CoursesNotCompletedByMe =
        "SELECT c.course_id, c.course_code + ' - ' + c.title FROM dbo.course c " +
        "WHERE c.course_id NOT IN (SELECT sc.course_id FROM dbo.student_course sc WHERE sc.person_id = @me) " +
        "ORDER BY c.course_code";

    public const string SkillsNotMine =
        "SELECT s.skill_id, s.name + ISNULL(' (' + s.category + ')', '') FROM dbo.skill s " +
        "WHERE s.skill_id NOT IN (SELECT ss.skill_id FROM dbo.student_skill ss WHERE ss.person_id = @me) " +
        "ORDER BY s.name";

    public const string Universities =
        "SELECT uni_id, name + ' (' + country + ')' FROM dbo.university ORDER BY name";

    public const string PartnerUniversities =
        "SELECT u.uni_id, u.name + ' (' + u.country + ')' FROM dbo.partner_university pu " +
        "JOIN dbo.university u ON u.uni_id = pu.uni_id ORDER BY u.name";

    public const string PartnerDepartments =
        "SELECT pd.pdept_id, pd.name + ' - ' + u.name FROM dbo.partner_department pd " +
        "JOIN dbo.university u ON u.uni_id = pd.uni_id ORDER BY u.name, pd.name";

    public const string Persons =
        "SELECT person_id, full_name + ' - ' + email + ' (' + person_type + ', ' + account_status + ')' " +
        "FROM dbo.person ORDER BY full_name";

    public const string TopicProviderCandidates =
        "SELECT p.person_id, p.full_name + ' - ' + p.email + ' (' + p.person_type + ')' FROM dbo.person p " +
        "WHERE p.person_type IN ('GIU_ACADEMIC', 'PARTNER_PROFESSOR', 'COMPANY_REP') " +
        "AND NOT EXISTS (SELECT 1 FROM dbo.topic_provider tp WHERE tp.person_id = p.person_id) " +
        "ORDER BY p.full_name";

    public const string GiuAcademics =
        "SELECT ga.person_id, p.full_name + ISNULL(' (' + ga.academic_rank + ')', '') FROM dbo.giu_academic ga " +
        "JOIN dbo.person p ON p.person_id = ga.person_id ORDER BY p.full_name";

    public const string PartnerProfessors =
        "SELECT pp.person_id, p.full_name + ' - ' + u.name FROM dbo.partner_professor pp " +
        "JOIN dbo.person p ON p.person_id = pp.person_id " +
        "JOIN dbo.partner_department pd ON pd.pdept_id = pp.pdept_id " +
        "JOIN dbo.university u ON u.uni_id = pd.uni_id ORDER BY p.full_name";

    public const string Agreements =
        "SELECT ca.agreement_id, ca.title + ' - ' + u.name + ' [' + ca.agreement_type + ', ' + ca.status + ']' " +
        "FROM dbo.cooperation_agreement ca JOIN dbo.university u ON u.uni_id = ca.partner_uni_id ORDER BY ca.title";

    public const string ResearchAgreements =
        "SELECT ca.agreement_id, ca.title + ' - ' + u.name FROM dbo.research_agreement ra " +
        "JOIN dbo.cooperation_agreement ca ON ca.agreement_id = ra.agreement_id " +
        "JOIN dbo.university u ON u.uni_id = ca.partner_uni_id ORDER BY ca.title";

    public const string AgreementsWithMyUniversity =
        "SELECT ca.agreement_id, ca.title + ' [' + ca.agreement_type + ', ' + ca.status + ']' " +
        "FROM dbo.cooperation_agreement ca " +
        "JOIN dbo.partner_department pd ON pd.uni_id = ca.partner_uni_id " +
        "JOIN dbo.partner_professor pp ON pp.pdept_id = pd.pdept_id " +
        "WHERE pp.person_id = @me ORDER BY ca.title";

    public const string MyCoordinatedVisits =
        "SELECT pv.visit_id, 'Visit ' + CAST(pv.visit_id AS VARCHAR(10)) + ' - ' + p.full_name + ' (' + " +
        "CONVERT(VARCHAR(10), pv.start_date, 23) + ' to ' + CONVERT(VARCHAR(10), pv.end_date, 23) + ', ' + pv.status + ')' " +
        "FROM dbo.professor_visit pv JOIN dbo.person p ON p.person_id = pv.professor_id " +
        "WHERE pv.coordinator_id = @me ORDER BY pv.start_date DESC";

    public const string MyVisitsAsProfessor =
        "SELECT pv.visit_id, 'Visit ' + CAST(pv.visit_id AS VARCHAR(10)) + ' - ' + f.name + ' (' + " +
        "CONVERT(VARCHAR(10), pv.start_date, 23) + ' to ' + CONVERT(VARCHAR(10), pv.end_date, 23) + ', ' + pv.status + ')' " +
        "FROM dbo.professor_visit pv JOIN dbo.faculty f ON f.faculty_id = pv.faculty_id " +
        "WHERE pv.professor_id = @me ORDER BY pv.start_date DESC";

    public const string Opportunities =
        "SELECT opp_id, title + ' (' + opp_type + ', ' + status + ')' FROM dbo.opportunity ORDER BY title";

    public const string OpenOpportunities =
        "SELECT opp_id, title + ' (' + opp_type + ')' FROM dbo.opportunity WHERE status = 'Open' ORDER BY title";

    public const string MyPendingApplications =
        "SELECT a.app_id, o.title + ' (applied ' + CONVERT(VARCHAR(10), a.app_date, 23) + ')' " +
        "FROM dbo.application a JOIN dbo.opportunity o ON o.opp_id = a.opp_id " +
        "WHERE a.student_id = @me AND a.status = 'Pending' ORDER BY a.app_date DESC";

    public const string PendingApplications =
        "SELECT a.app_id, 'Application ' + CAST(a.app_id AS VARCHAR(10)) + ' - ' + p.full_name + ' for ' + o.title " +
        "FROM dbo.application a JOIN dbo.person p ON p.person_id = a.student_id " +
        "JOIN dbo.opportunity o ON o.opp_id = a.opp_id WHERE a.status = 'Pending' ORDER BY a.app_id";

    public const string AcceptedApplicationsWithoutParticipation =
        "SELECT a.app_id, 'Application ' + CAST(a.app_id AS VARCHAR(10)) + ' - ' + p.full_name + ' for ' + o.title " +
        "FROM dbo.application a JOIN dbo.person p ON p.person_id = a.student_id " +
        "JOIN dbo.opportunity o ON o.opp_id = a.opp_id " +
        "WHERE a.status = 'Accepted' AND o.opp_type IN ('SHORT', 'MOBILITY') " +
        "AND NOT EXISTS (SELECT 1 FROM dbo.participation pa WHERE pa.app_id = a.app_id) ORDER BY a.app_id";

    public const string ProjectsIAmNotIn =
        "SELECT rp.project_id, rp.title + ' [' + rp.status + ']' FROM dbo.research_project rp " +
        "WHERE NOT EXISTS (SELECT 1 FROM dbo.project_partner_professor ppp " +
        "WHERE ppp.project_id = rp.project_id AND ppp.person_id = @me) ORDER BY rp.title";

    public const string MyUnreadNotifications =
        "SELECT notification_id, CONVERT(VARCHAR(16), created_at, 120) + ' - ' + " +
        "LEFT(CAST(message AS NVARCHAR(MAX)), 90) FROM dbo.notification " +
        "WHERE person_id = @me AND read_status = 0 ORDER BY created_at DESC";
}
