USE master;
GO
IF DB_ID('GIUConnect') IS NOT NULL
BEGIN
    ALTER DATABASE GIUConnect SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE GIUConnect;
END
GO
CREATE DATABASE GIUConnect;
GO
USE GIUConnect;
GO

CREATE TABLE faculty (
    faculty_id    INT IDENTITY(1,1) PRIMARY KEY,
    name          VARCHAR(150) NOT NULL UNIQUE,
    description   NVARCHAR(MAX)
);

CREATE TABLE department (
    dept_id       INT IDENTITY(1,1) PRIMARY KEY,
    name          VARCHAR(150) NOT NULL,
    description   NVARCHAR(MAX),
    faculty_id    INT NOT NULL REFERENCES faculty(faculty_id)
);

CREATE TABLE program (
    program_id          INT IDENTITY(1,1) PRIMARY KEY,
    name                VARCHAR(150) NOT NULL,
    degree_level        VARCHAR(30)  NOT NULL CHECK (degree_level IN ('Bachelor','Master','PhD')),
    total_credit_hours  INT CHECK (total_credit_hours > 0),
    description         NVARCHAR(MAX),
    dept_id             INT NOT NULL REFERENCES department(dept_id)
);

CREATE TABLE course (
    course_id     INT IDENTITY(1,1) PRIMARY KEY,
    course_code   VARCHAR(20)  NOT NULL UNIQUE,
    title         VARCHAR(150) NOT NULL,
    credit_hours  INT CHECK (credit_hours > 0),
    [level]         INT,
    program_id    INT NOT NULL REFERENCES program(program_id)
);

CREATE TABLE course_prerequisite (
    course_id         INT REFERENCES course(course_id),
    prereq_course_id  INT REFERENCES course(course_id),
    PRIMARY KEY (course_id, prereq_course_id),
    CHECK (course_id <> prereq_course_id)
);

CREATE TABLE field (
    field_id      INT IDENTITY(1,1) PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE,
    description   NVARCHAR(MAX)
);

CREATE TABLE research_area (
    area_id       INT IDENTITY(1,1) PRIMARY KEY,
    name          VARCHAR(150) NOT NULL,
    description   NVARCHAR(MAX),
    field_id      INT NOT NULL REFERENCES field(field_id)
);

CREATE TABLE skill (
    skill_id      INT IDENTITY(1,1) PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE,
    category      VARCHAR(50),
    description   NVARCHAR(MAX)
);

CREATE TABLE program_field (
    program_id  INT REFERENCES program(program_id) ON DELETE CASCADE,
    field_id    INT REFERENCES field(field_id)     ON DELETE CASCADE,
    PRIMARY KEY (program_id, field_id)
);

CREATE TABLE university (
    uni_id        INT IDENTITY(1,1) PRIMARY KEY,
    name          VARCHAR(150) NOT NULL,
    country       VARCHAR(60)  NOT NULL,
    city          VARCHAR(60),
    description   NVARCHAR(MAX),
    uni_type      VARCHAR(10)  NOT NULL CHECK (uni_type IN ('GIU','PARTNER'))
);

CREATE TABLE giu (
    uni_id  INT PRIMARY KEY REFERENCES university(uni_id) ON DELETE CASCADE
);

CREATE TABLE partner_university (
    uni_id              INT PRIMARY KEY REFERENCES university(uni_id) ON DELETE CASCADE,
    partnership_status  VARCHAR(30) NOT NULL DEFAULT 'Active',
    contact_info        NVARCHAR(MAX)
);

CREATE TABLE partner_department (
    pdept_id      INT IDENTITY(1,1) PRIMARY KEY,
    name          VARCHAR(150) NOT NULL,
    description   NVARCHAR(MAX),
    uni_id        INT NOT NULL REFERENCES partner_university(uni_id)
);

CREATE TABLE partner_program (
    pprog_id      INT IDENTITY(1,1) PRIMARY KEY,
    name          VARCHAR(150) NOT NULL,
    degree_level  VARCHAR(30),
    description   NVARCHAR(MAX),
    pdept_id      INT NOT NULL REFERENCES partner_department(pdept_id)
);

CREATE TABLE partner_program_field (
    pprog_id  INT REFERENCES partner_program(pprog_id) ON DELETE CASCADE,
    field_id  INT REFERENCES field(field_id)           ON DELETE CASCADE,
    PRIMARY KEY (pprog_id, field_id)
);

CREATE TABLE person (
    person_id       INT IDENTITY(1,1) PRIMARY KEY,
    full_name       VARCHAR(150) NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    phone           VARCHAR(30),
    account_status  VARCHAR(20)  NOT NULL DEFAULT 'Active'
                    CHECK (account_status IN ('Active','Inactive','Suspended','Pending')),
    person_type     VARCHAR(20)  NOT NULL
                    CHECK (person_type IN ('STUDENT','GIU_ACADEMIC','PARTNER_PROFESSOR','COMPANY_REP'))
);

CREATE TABLE giu_academic (
    person_id      INT PRIMARY KEY REFERENCES person(person_id) ON DELETE CASCADE,
    academic_rank  VARCHAR(50),
    dept_id        INT NOT NULL REFERENCES department(dept_id)
);

CREATE TABLE partner_professor (
    person_id  INT PRIMARY KEY REFERENCES person(person_id) ON DELETE CASCADE,
    title      VARCHAR(50),
    pdept_id   INT NOT NULL REFERENCES partner_department(pdept_id)
);

CREATE TABLE company_rep (
    person_id     INT PRIMARY KEY REFERENCES person(person_id) ON DELETE CASCADE,
    company_name  VARCHAR(150) NOT NULL,
    sector        VARCHAR(100),
    [position]    VARCHAR(100),
    location      VARCHAR(100)
);

CREATE TABLE topic_provider (
    person_id      INT PRIMARY KEY REFERENCES person(person_id) ON DELETE CASCADE,
    registered_on  DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE)
);

CREATE TABLE giu_academic_interest (
    person_id  INT REFERENCES giu_academic(person_id) ON DELETE CASCADE,
    area_id    INT REFERENCES research_area(area_id)  ON DELETE CASCADE,
    PRIMARY KEY (person_id, area_id)
);

CREATE TABLE partner_professor_interest (
    person_id  INT REFERENCES partner_professor(person_id) ON DELETE CASCADE,
    area_id    INT REFERENCES research_area(area_id)       ON DELETE CASCADE,
    PRIMARY KEY (person_id, area_id)
);

CREATE TABLE cooperation_agreement (
    agreement_id       INT IDENTITY(1,1) PRIMARY KEY,
    title              VARCHAR(200) NOT NULL,
    scope_description  NVARCHAR(MAX),
    start_date         DATE NOT NULL,
    end_date           DATE,
    status             VARCHAR(30) NOT NULL DEFAULT 'Active',
    agreement_type     VARCHAR(10) NOT NULL CHECK (agreement_type IN ('MOBILITY','RESEARCH','MOU')),
    partner_uni_id     INT NOT NULL REFERENCES partner_university(uni_id),
    coordinator_id     INT NOT NULL REFERENCES giu_academic(person_id),
    CHECK (end_date IS NULL OR end_date >= start_date)
);

CREATE TABLE mobility_agreement (
    agreement_id         INT PRIMARY KEY REFERENCES cooperation_agreement(agreement_id) ON DELETE CASCADE,
    exchange_terms       NVARCHAR(MAX),
    double_degree_terms  NVARCHAR(MAX),
    seat_quota           INT CHECK (seat_quota >= 0),
    tuition_arrangement  NVARCHAR(MAX)
);

CREATE TABLE mobility_agreement_semester (
    agreement_id  INT REFERENCES mobility_agreement(agreement_id) ON DELETE CASCADE,
    semester      VARCHAR(30),
    PRIMARY KEY (agreement_id, semester)
);

CREATE TABLE mobility_agreement_program (
    agreement_id  INT REFERENCES mobility_agreement(agreement_id) ON DELETE CASCADE,
    program_id    INT REFERENCES program(program_id)              ON DELETE CASCADE,
    PRIMARY KEY (agreement_id, program_id)
);

CREATE TABLE research_agreement (
    agreement_id       INT PRIMARY KEY REFERENCES cooperation_agreement(agreement_id) ON DELETE CASCADE,
    ip_terms           NVARCHAR(MAX),
    funding_framework  NVARCHAR(MAX)
);

CREATE TABLE research_agreement_area (
    agreement_id  INT REFERENCES research_agreement(agreement_id) ON DELETE CASCADE,
    area_id       INT REFERENCES research_area(area_id)           ON DELETE CASCADE,
    PRIMARY KEY (agreement_id, area_id)
);

CREATE TABLE general_mou (
    agreement_id         INT PRIMARY KEY REFERENCES cooperation_agreement(agreement_id) ON DELETE CASCADE,
    overall_intent       NVARCHAR(MAX),
    collaboration_scope  NVARCHAR(MAX),
    renewal_terms        NVARCHAR(MAX)
);

CREATE TABLE opportunity (
    opp_id                INT IDENTITY(1,1) PRIMARY KEY,
    title                 VARCHAR(200) NOT NULL,
    description           NVARCHAR(MAX),
    opp_type              VARCHAR(10) NOT NULL CHECK (opp_type IN ('THESIS','SHORT','MOBILITY')),
    status                VARCHAR(30) NOT NULL DEFAULT 'Open'
                          CHECK (status IN ('Draft','Open','Closed','Completed','Cancelled')),
    app_start             DATE,
    app_end               DATE,
    capacity              INT NOT NULL CHECK (capacity > 0),
    location_mode         VARCHAR(30) CHECK (location_mode IN ('Germany','Egypt','Hybrid','Online')),
    language_requirement  VARCHAR(50),
    agreement_id          INT REFERENCES cooperation_agreement(agreement_id),
    offered_by_rep        INT REFERENCES company_rep(person_id),
    CHECK (app_end IS NULL OR app_start IS NULL OR app_end >= app_start)
);

CREATE TABLE opportunity_relevant_date (
    opp_id         INT REFERENCES opportunity(opp_id) ON DELETE CASCADE,
    relevant_date  DATE,
    label          VARCHAR(60),
    PRIMARY KEY (opp_id, relevant_date)
);

CREATE TABLE opportunity_field (
    opp_id    INT REFERENCES opportunity(opp_id) ON DELETE CASCADE,
    field_id  INT REFERENCES field(field_id)     ON DELETE CASCADE,
    PRIMARY KEY (opp_id, field_id)
);
CREATE TABLE opportunity_program (
    opp_id      INT REFERENCES opportunity(opp_id)  ON DELETE CASCADE,
    program_id  INT REFERENCES program(program_id)  ON DELETE CASCADE,
    PRIMARY KEY (opp_id, program_id)
);
CREATE TABLE opportunity_course (
    opp_id     INT REFERENCES opportunity(opp_id) ON DELETE CASCADE,
    course_id  INT REFERENCES course(course_id)   ON DELETE CASCADE,
    PRIMARY KEY (opp_id, course_id)
);
CREATE TABLE opportunity_skill (
    opp_id    INT REFERENCES opportunity(opp_id) ON DELETE CASCADE,
    skill_id  INT REFERENCES skill(skill_id)     ON DELETE CASCADE,
    PRIMARY KEY (opp_id, skill_id)
);

CREATE TABLE thesis_topic (
    opp_id                  INT PRIMARY KEY REFERENCES opportunity(opp_id) ON DELETE CASCADE,
    expected_outcomes       NVARCHAR(MAX),
    funding_info            NVARCHAR(MAX),
    travel_info             NVARCHAR(MAX),
    accommodation_info      NVARCHAR(MAX),
    supervisor_id           INT NOT NULL REFERENCES giu_academic(person_id),
    co_supervisor_id        INT REFERENCES partner_professor(person_id),
    submitted_by_academic   INT REFERENCES giu_academic(person_id),
    submitted_by_professor  INT REFERENCES partner_professor(person_id),
    submitted_by_rep        INT REFERENCES company_rep(person_id),

    CHECK ( (CASE WHEN submitted_by_academic  IS NOT NULL THEN 1 ELSE 0 END)
          + (CASE WHEN submitted_by_professor IS NOT NULL THEN 1 ELSE 0 END)
          + (CASE WHEN submitted_by_rep       IS NOT NULL THEN 1 ELSE 0 END) = 1 )
);

CREATE TABLE thesis_research_area (
    opp_id   INT REFERENCES thesis_topic(opp_id)    ON DELETE CASCADE,
    area_id  INT REFERENCES research_area(area_id)  ON DELETE CASCADE,
    PRIMARY KEY (opp_id, area_id)
);

CREATE TABLE short_program (
    opp_id                INT PRIMARY KEY REFERENCES opportunity(opp_id) ON DELETE CASCADE,
    duration              VARCHAR(50),
    location              VARCHAR(100),
    hosting_arrangements  NVARCHAR(MAX),
    host_uni_id           INT NOT NULL REFERENCES university(uni_id)
);

CREATE TABLE mobility_program (
    opp_id          INT PRIMARY KEY REFERENCES opportunity(opp_id) ON DELETE CASCADE,
    mobility_type   VARCHAR(50) CHECK (mobility_type IN ('Exchange','Double Degree','Internship','Other')),
    duration        VARCHAR(50),
    sending_uni_id  INT NOT NULL REFERENCES university(uni_id),
    host_uni_id     INT NOT NULL REFERENCES university(uni_id),
    CHECK (sending_uni_id <> host_uni_id)
);

CREATE TABLE student (
    person_id           INT PRIMARY KEY REFERENCES person(person_id) ON DELETE CASCADE,
    student_no          VARCHAR(20) NOT NULL UNIQUE,
    current_semester    INT CHECK (current_semester BETWEEN 1 AND 12),
    gpa                 NUMERIC(3,2) CHECK (gpa BETWEEN 0 AND 5),
    language_level      VARCHAR(30),
    stored_cv           VARCHAR(300),
    program_id          INT NOT NULL REFERENCES program(program_id),
    accepted_thesis_id  INT REFERENCES thesis_topic(opp_id)
);

CREATE TABLE student_interest (
    person_id  INT REFERENCES student(person_id) ON DELETE CASCADE,
    interest   VARCHAR(100),
    PRIMARY KEY (person_id, interest)
);

CREATE TABLE student_course (
    person_id  INT REFERENCES student(person_id) ON DELETE CASCADE,
    course_id  INT REFERENCES course(course_id)  ON DELETE CASCADE,
    PRIMARY KEY (person_id, course_id)
);

CREATE TABLE student_skill (
    person_id  INT REFERENCES student(person_id) ON DELETE CASCADE,
    skill_id   INT REFERENCES skill(skill_id)    ON DELETE CASCADE,
    PRIMARY KEY (person_id, skill_id)
);

CREATE TABLE application (
    app_id             INT IDENTITY(1,1) PRIMARY KEY,
    app_date           DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    status             VARCHAR(20) NOT NULL DEFAULT 'Pending'
                       CHECK (status IN ('Pending','Accepted','Rejected','Withdrawn')),
    decision_date      DATE,
    app_specific_info  NVARCHAR(MAX),
    student_id         INT NOT NULL REFERENCES student(person_id),
    opp_id             INT NOT NULL REFERENCES opportunity(opp_id),
    UNIQUE (student_id, opp_id),
    CHECK (decision_date IS NULL OR decision_date >= app_date)
);

CREATE TABLE application_document (
    app_id          INT REFERENCES application(app_id) ON DELETE CASCADE,
    document_type   VARCHAR(50)
                    CHECK (document_type IN ('CV','Transcript','Motivation Letter','Language Certificate','Other')),
    file_reference  VARCHAR(300) NOT NULL,
    upload_date     DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    PRIMARY KEY (app_id, document_type)
);

CREATE TABLE interviewer (
    interviewer_id  INT IDENTITY(1,1) PRIMARY KEY,
    role_position   VARCHAR(100),
    person_id       INT NOT NULL UNIQUE REFERENCES person(person_id)
);

CREATE TABLE interview (
    interview_id    INT IDENTITY(1,1) PRIMARY KEY,
    interview_date  DATE NOT NULL,
    interview_time  TIME,
    location_mode   VARCHAR(30),
    outcome         VARCHAR(50),
    notes           NVARCHAR(MAX),
    app_id          INT NOT NULL REFERENCES application(app_id) ON DELETE CASCADE
);

CREATE TABLE interview_panel (
    interview_id    INT REFERENCES interview(interview_id)     ON DELETE CASCADE,
    interviewer_id  INT REFERENCES interviewer(interviewer_id) ON DELETE CASCADE,
    PRIMARY KEY (interview_id, interviewer_id)
);

CREATE TABLE participation (
    participation_id    INT IDENTITY(1,1) PRIMARY KEY,
    overall_status      VARCHAR(30) NOT NULL DEFAULT 'Planned',
    start_date          DATE,
    end_date            DATE,
    participation_type  VARCHAR(10) NOT NULL CHECK (participation_type IN ('MOBILITY','PROGRAM')),
    app_id              INT NOT NULL UNIQUE REFERENCES application(app_id),
    CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
);

CREATE TABLE mobility (
    participation_id  INT PRIMARY KEY REFERENCES participation(participation_id) ON DELETE CASCADE,
    status_before     VARCHAR(50),
    status_during     VARCHAR(50),
    status_after      VARCHAR(50),
    final_outcome     VARCHAR(300),
    host_uni_id       INT NOT NULL REFERENCES university(uni_id)
);

CREATE TABLE program_participation (
    participation_id  INT PRIMARY KEY REFERENCES participation(participation_id) ON DELETE CASCADE,
    payment_status    VARCHAR(30),
    visa_status       VARCHAR(30),
    travel_status     VARCHAR(30)
);

CREATE TABLE course_equivalency (
    participation_id     INT REFERENCES mobility(participation_id) ON DELETE CASCADE,
    host_course_title    VARCHAR(150) NOT NULL,
    host_credits         NUMERIC(4,1),
    transferred_credits  NUMERIC(4,1),
    approval_status      VARCHAR(30) NOT NULL DEFAULT 'Pending'
                         CHECK (approval_status IN ('Pending','Approved','Rejected')),
    giu_course_id        INT NOT NULL REFERENCES course(course_id),
    PRIMARY KEY (participation_id, host_course_title)
);

CREATE TABLE funding_opportunity (
    funding_id              INT IDENTITY(1,1) PRIMARY KEY,
    name                    VARCHAR(150) NOT NULL,
    agency                  VARCHAR(120),
    funding_type            VARCHAR(30) CHECK (funding_type IN ('Research Grant','Mobility Fund','Scholarship','Other')),
    amount                  NUMERIC(12,2) CHECK (amount >= 0),
    deadline                DATE,
    eligibility_conditions  NVARCHAR(MAX),
    status                  VARCHAR(30) NOT NULL DEFAULT 'Open'
);

CREATE TABLE funding_mobility (
    funding_id        INT REFERENCES funding_opportunity(funding_id)  ON DELETE CASCADE,
    participation_id  INT REFERENCES mobility(participation_id)       ON DELETE CASCADE,
    PRIMARY KEY (funding_id, participation_id)
);

CREATE TABLE research_project (
    project_id              INT IDENTITY(1,1) PRIMARY KEY,
    title                   VARCHAR(200) NOT NULL,
    description             NVARCHAR(MAX),
    status                  VARCHAR(30) NOT NULL DEFAULT 'Proposed',
    start_date              DATE,
    end_date                DATE,
    research_agreement_id   INT REFERENCES research_agreement(agreement_id),
    CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
);

CREATE TABLE project_deadline (
    project_id  INT REFERENCES research_project(project_id) ON DELETE CASCADE,
    deadline    DATE,
    label       VARCHAR(100),
    PRIMARY KEY (project_id, deadline)
);

CREATE TABLE project_area (
    project_id  INT REFERENCES research_project(project_id) ON DELETE CASCADE,
    area_id     INT REFERENCES research_area(area_id)       ON DELETE CASCADE,
    PRIMARY KEY (project_id, area_id)
);

CREATE TABLE project_funding (
    project_id  INT REFERENCES research_project(project_id)    ON DELETE CASCADE,
    funding_id  INT REFERENCES funding_opportunity(funding_id) ON DELETE CASCADE,
    PRIMARY KEY (project_id, funding_id)
);

CREATE TABLE project_giu_academic (
    project_id  INT REFERENCES research_project(project_id) ON DELETE CASCADE,
    person_id   INT REFERENCES giu_academic(person_id)      ON DELETE CASCADE,
    [role]        VARCHAR(50) NOT NULL,
    PRIMARY KEY (project_id, person_id)
);

CREATE TABLE project_partner_professor (
    project_id  INT REFERENCES research_project(project_id)  ON DELETE CASCADE,
    person_id   INT REFERENCES partner_professor(person_id)  ON DELETE CASCADE,
    [role]        VARCHAR(50) NOT NULL,
    PRIMARY KEY (project_id, person_id)
);

CREATE TABLE research_output (
    output_id    INT IDENTITY(1,1) PRIMARY KEY,
    output_type  VARCHAR(30) NOT NULL CHECK (output_type IN ('Publication','Deliverable','Dataset','Report')),
    title        VARCHAR(200) NOT NULL,
    output_date  DATE,
    reference    VARCHAR(200),
    status       VARCHAR(30),
    project_id   INT NOT NULL REFERENCES research_project(project_id) ON DELETE CASCADE
);

CREATE TABLE professor_visit (
    visit_id                    INT IDENTITY(1,1) PRIMARY KEY,
    start_date                  DATE NOT NULL,
    end_date                    DATE NOT NULL,
    purpose                     NVARCHAR(MAX),
    travel_arrangements         NVARCHAR(MAX),
    accommodation_arrangements  NVARCHAR(MAX),
    status                      VARCHAR(30) NOT NULL DEFAULT 'Planned',
    followup_report             NVARCHAR(MAX),
    professor_id                INT NOT NULL REFERENCES partner_professor(person_id),
    faculty_id                  INT NOT NULL REFERENCES faculty(faculty_id),
    coordinator_id              INT NOT NULL REFERENCES giu_academic(person_id),
    agreement_id                INT REFERENCES cooperation_agreement(agreement_id),
    CHECK (end_date >= start_date)
);

CREATE TABLE visit_outcome (
    visit_id  INT REFERENCES professor_visit(visit_id) ON DELETE CASCADE,
    outcome   VARCHAR(200),
    PRIMARY KEY (visit_id, outcome)
);

CREATE TABLE agenda_item (
    visit_id           INT REFERENCES professor_visit(visit_id) ON DELETE CASCADE,
    seq_no             INT CHECK (seq_no > 0),
    activity_type      VARCHAR(30) CHECK (activity_type IN ('Lecture','Meeting','Workshop','Other')),
    title              VARCHAR(200) NOT NULL,
    item_datetime      DATETIME2,
    location           VARCHAR(100),
    intended_audience  VARCHAR(100),
    PRIMARY KEY (visit_id, seq_no)
);

CREATE TABLE notification (
    notification_id  INT IDENTITY(1,1) PRIMARY KEY,
    message          NVARCHAR(MAX) NOT NULL,
    created_at       DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    category         VARCHAR(30) CHECK (category IN ('Deadline','Status Change','Offer','Approval','Visit Agenda')),
    urgency          VARCHAR(20) CHECK (urgency IN ('Low','Medium','High')),
    read_status      BIT NOT NULL DEFAULT 0,
    person_id        INT NOT NULL REFERENCES person(person_id) ON DELETE CASCADE
);

GO

CREATE OR ALTER VIEW opportunity_accepted_count AS
SELECT o.opp_id, o.title, o.capacity,
       SUM(CASE WHEN a.status = 'Accepted' THEN 1 ELSE 0 END) AS no_accepted
FROM opportunity o
LEFT JOIN application a ON a.opp_id = o.opp_id
GROUP BY o.opp_id, o.title, o.capacity;
GO

CREATE OR ALTER TRIGGER trg_application_acceptance
ON application
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted WHERE status = 'Accepted')
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM opportunity o
        WHERE o.opp_id IN (SELECT opp_id FROM inserted WHERE status = 'Accepted')
          AND (SELECT COUNT(*) FROM application a
               WHERE a.opp_id = o.opp_id AND a.status = 'Accepted') > o.capacity
    )
    BEGIN
        RAISERROR ('Opportunity is full: accepted applications would exceed its capacity.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;

    IF EXISTS (
        SELECT a.student_id
        FROM application a
        JOIN opportunity o ON o.opp_id = a.opp_id
        WHERE a.status = 'Accepted'
          AND o.opp_type = 'THESIS'
          AND a.student_id IN (SELECT student_id FROM inserted WHERE status = 'Accepted')
        GROUP BY a.student_id
        HAVING COUNT(*) > 1
    )
    BEGIN
        RAISERROR ('A student may hold only one accepted thesis.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;

    UPDATE s
    SET    accepted_thesis_id = i.opp_id
    FROM   student s
    JOIN   inserted i    ON i.student_id = s.person_id
    JOIN   opportunity o ON o.opp_id = i.opp_id
    WHERE  i.status = 'Accepted' AND o.opp_type = 'THESIS';

    UPDATE a
    SET    decision_date = CAST(GETDATE() AS DATE)
    FROM   application a
    JOIN   inserted i ON i.app_id = a.app_id
    WHERE  i.status = 'Accepted' AND a.decision_date IS NULL;
END;
GO

CREATE OR ALTER TRIGGER trg_participation
ON participation
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN application a ON a.app_id = i.app_id
        WHERE a.status <> 'Accepted'
    )
    BEGIN
        RAISERROR ('A participation can only be created from an accepted application.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN application a ON a.app_id = i.app_id
        JOIN opportunity o ON o.opp_id = a.opp_id
        WHERE NOT (   (o.opp_type = 'MOBILITY' AND i.participation_type = 'MOBILITY')
                   OR (o.opp_type = 'SHORT'    AND i.participation_type = 'PROGRAM'))
    )
    BEGIN
        RAISERROR ('Participation type does not match the opportunity type.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
GO

USE GIUConnect;
GO

CREATE OR ALTER FUNCTION dbo.GetRemainingCapacity (@opp_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @capacity INT, @accepted INT;

    SELECT @capacity = capacity FROM dbo.opportunity WHERE opp_id = @opp_id;
    IF @capacity IS NULL
        RETURN NULL;

    SELECT @accepted = COUNT(*)
    FROM dbo.application
    WHERE opp_id = @opp_id AND status = 'Accepted';

    RETURN @capacity - @accepted;
END;
GO

CREATE OR ALTER FUNCTION dbo.CheckEligibility (@student_id INT, @opp_id INT)
RETURNS BIT
AS
BEGIN
    DECLARE @program_id INT;

    SELECT @program_id = program_id FROM dbo.student WHERE person_id = @student_id;
    IF @program_id IS NULL
        RETURN 0;
    IF NOT EXISTS (SELECT 1 FROM dbo.opportunity WHERE opp_id = @opp_id)
        RETURN 0;

    IF EXISTS (SELECT 1 FROM dbo.opportunity_program WHERE opp_id = @opp_id)
       AND NOT EXISTS (SELECT 1 FROM dbo.opportunity_program
                       WHERE opp_id = @opp_id AND program_id = @program_id)
        RETURN 0;

    IF EXISTS (SELECT 1
               FROM dbo.opportunity_course oc
               WHERE oc.opp_id = @opp_id
                 AND NOT EXISTS (SELECT 1 FROM dbo.student_course sc
                                 WHERE sc.person_id = @student_id
                                   AND sc.course_id = oc.course_id))
        RETURN 0;

    IF EXISTS (SELECT 1
               FROM dbo.opportunity_skill os
               WHERE os.opp_id = @opp_id
                 AND NOT EXISTS (SELECT 1 FROM dbo.student_skill ss
                                 WHERE ss.person_id = @student_id
                                   AND ss.skill_id = os.skill_id))
        RETURN 0;

    RETURN 1;
END;
GO

CREATE OR ALTER FUNCTION dbo.HasAcceptedThesis (@student_id INT)
RETURNS BIT
AS
BEGIN
    IF EXISTS (SELECT 1
               FROM dbo.application a
               JOIN dbo.opportunity o ON o.opp_id = a.opp_id
               WHERE a.student_id = @student_id
                 AND a.status = 'Accepted'
                 AND o.opp_type = 'THESIS')
        RETURN 1;
    RETURN 0;
END;
GO

CREATE OR ALTER VIEW dbo.vw_PartnerOpportunity
AS
SELECT ca.partner_uni_id AS uni_id, o.opp_id
FROM dbo.opportunity o
JOIN dbo.cooperation_agreement ca ON ca.agreement_id = o.agreement_id
UNION
SELECT sp.host_uni_id, sp.opp_id
FROM dbo.short_program sp
JOIN dbo.partner_university pu ON pu.uni_id = sp.host_uni_id
UNION
SELECT mp.host_uni_id, mp.opp_id
FROM dbo.mobility_program mp
JOIN dbo.partner_university pu ON pu.uni_id = mp.host_uni_id
UNION
SELECT mp.sending_uni_id, mp.opp_id
FROM dbo.mobility_program mp
JOIN dbo.partner_university pu ON pu.uni_id = mp.sending_uni_id;
GO

CREATE OR ALTER VIEW dbo.vw_PartnerProject
AS
SELECT ca.partner_uni_id AS uni_id, rp.project_id
FROM dbo.research_project rp
JOIN dbo.cooperation_agreement ca ON ca.agreement_id = rp.research_agreement_id
UNION
SELECT pd.uni_id, ppp.project_id
FROM dbo.project_partner_professor ppp
JOIN dbo.partner_professor pp ON pp.person_id = ppp.person_id
JOIN dbo.partner_department pd ON pd.pdept_id = pp.pdept_id;
GO

CREATE OR ALTER FUNCTION dbo.ViewPersonInfo (@person_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT p.person_id,
           p.full_name,
           p.email,
           p.phone,
           p.account_status,
           p.person_type            AS role,

           s.student_no,
           s.current_semester,
           s.gpa,
           s.language_level,
           s.stored_cv,
           sp.name                  AS student_program,

           ga.academic_rank,
           gd.name                  AS academic_department,

           pp.title                 AS professor_title,
           pd.name                  AS partner_department,
           pu.name                  AS partner_university,

           cr.company_name,
           cr.sector,
           cr.[position],
           cr.location              AS company_location,
           CASE WHEN tp.person_id IS NULL THEN 0 ELSE 1 END AS is_topic_provider
    FROM dbo.person p
    LEFT JOIN dbo.student s              ON s.person_id  = p.person_id
    LEFT JOIN dbo.program sp             ON sp.program_id = s.program_id
    LEFT JOIN dbo.giu_academic ga        ON ga.person_id = p.person_id
    LEFT JOIN dbo.department gd          ON gd.dept_id   = ga.dept_id
    LEFT JOIN dbo.partner_professor pp   ON pp.person_id = p.person_id
    LEFT JOIN dbo.partner_department pd  ON pd.pdept_id  = pp.pdept_id
    LEFT JOIN dbo.university pu          ON pu.uni_id    = pd.uni_id
    LEFT JOIN dbo.company_rep cr         ON cr.person_id = p.person_id
    LEFT JOIN dbo.topic_provider tp      ON tp.person_id = p.person_id
    WHERE p.person_id = @person_id
);
GO

CREATE OR ALTER PROCEDURE dbo.AddStudent
    @full_name        VARCHAR(150),
    @email            VARCHAR(150),
    @phone            VARCHAR(30),
    @student_no       VARCHAR(20),
    @current_semester INT,
    @gpa              DECIMAL(3,2),
    @language_level   VARCHAR(30),
    @cv               VARCHAR(300),
    @program_id       INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @person_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.program WHERE program_id = @program_id)
    BEGIN RAISERROR('Program %d does not exist.', 16, 1, @program_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.person WHERE email = @email)
    BEGIN RAISERROR('The email %s is already used.', 16, 1, @email); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.student WHERE student_no = @student_no)
    BEGIN RAISERROR('The student number %s is already used.', 16, 1, @student_no); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.person (full_name, email, phone, person_type)
        VALUES (@full_name, @email, @phone, 'STUDENT');
        SET @person_id = SCOPE_IDENTITY();

        INSERT INTO dbo.student (person_id, student_no, current_semester, gpa, language_level, stored_cv, program_id)
        VALUES (@person_id, @student_no, @current_semester, @gpa, @language_level, @cv, @program_id);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Student added successfully.';
    SELECT @person_id AS person_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddGIUAcademic
    @full_name     VARCHAR(150),
    @email         VARCHAR(150),
    @phone         VARCHAR(30),
    @academic_rank VARCHAR(50),
    @dept_id       INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @person_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.department WHERE dept_id = @dept_id)
    BEGIN RAISERROR('Department %d does not exist.', 16, 1, @dept_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.person WHERE email = @email)
    BEGIN RAISERROR('The email %s is already used.', 16, 1, @email); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.person (full_name, email, phone, person_type)
        VALUES (@full_name, @email, @phone, 'GIU_ACADEMIC');
        SET @person_id = SCOPE_IDENTITY();

        INSERT INTO dbo.giu_academic (person_id, academic_rank, dept_id)
        VALUES (@person_id, @academic_rank, @dept_id);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'GIU academic added successfully.';
    SELECT @person_id AS person_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddPartnerProfessor
    @full_name VARCHAR(150),
    @email     VARCHAR(150),
    @phone     VARCHAR(30),
    @title     VARCHAR(50),
    @pdept_id  INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @person_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.partner_department WHERE pdept_id = @pdept_id)
    BEGIN RAISERROR('Partner department %d does not exist.', 16, 1, @pdept_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.person WHERE email = @email)
    BEGIN RAISERROR('The email %s is already used.', 16, 1, @email); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.person (full_name, email, phone, person_type)
        VALUES (@full_name, @email, @phone, 'PARTNER_PROFESSOR');
        SET @person_id = SCOPE_IDENTITY();

        INSERT INTO dbo.partner_professor (person_id, title, pdept_id)
        VALUES (@person_id, @title, @pdept_id);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Partner professor added successfully.';
    SELECT @person_id AS person_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddCompanyRep
    @full_name    VARCHAR(150),
    @email        VARCHAR(150),
    @phone        VARCHAR(30),
    @company_name VARCHAR(150),
    @sector       VARCHAR(100),
    @position     VARCHAR(100),
    @location     VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @person_id INT;

    IF EXISTS (SELECT 1 FROM dbo.person WHERE email = @email)
    BEGIN RAISERROR('The email %s is already used.', 16, 1, @email); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.person (full_name, email, phone, person_type)
        VALUES (@full_name, @email, @phone, 'COMPANY_REP');
        SET @person_id = SCOPE_IDENTITY();

        INSERT INTO dbo.company_rep (person_id, company_name, sector, [position], location)
        VALUES (@person_id, @company_name, @sector, @position, @location);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Company representative added successfully.';
    SELECT @person_id AS person_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdatePersonContact
    @person_id INT,
    @email     VARCHAR(150),
    @phone     VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.person WHERE person_id = @person_id)
    BEGIN RAISERROR('Person %d does not exist.', 16, 1, @person_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.person WHERE email = @email AND person_id <> @person_id)
    BEGIN RAISERROR('The email %s is already used by another person.', 16, 1, @email); RETURN; END;

    UPDATE dbo.person
    SET email = ISNULL(@email, email),
        phone = ISNULL(@phone, phone)
    WHERE person_id = @person_id;

    PRINT 'Contact details updated successfully.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateAccountStatus
    @person_id      INT,
    @account_status VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.person WHERE person_id = @person_id)
    BEGIN RAISERROR('Person %d does not exist.', 16, 1, @person_id); RETURN; END;
    IF @account_status NOT IN ('Active', 'Inactive', 'Suspended', 'Pending')
    BEGIN RAISERROR('Account status must be Active, Inactive, Suspended or Pending.', 16, 1); RETURN; END;

    UPDATE dbo.person SET account_status = @account_status WHERE person_id = @person_id;

    PRINT 'Account status updated to ' + @account_status + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.RegisterTopicProvider
    @person_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.person
                   WHERE person_id = @person_id
                     AND person_type IN ('GIU_ACADEMIC', 'PARTNER_PROFESSOR', 'COMPANY_REP'))
    BEGIN RAISERROR('Person %d is not a GIU academic, partner professor or company representative.', 16, 1, @person_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.topic_provider WHERE person_id = @person_id)
    BEGIN RAISERROR('Person %d is already a topic provider.', 16, 1, @person_id); RETURN; END;

    INSERT INTO dbo.topic_provider (person_id) VALUES (@person_id);

    PRINT 'Person registered as a topic provider.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.RegisterInterviewer
    @person_id INT,
    @role      VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @interviewer_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.person
                   WHERE person_id = @person_id
                     AND person_type IN ('GIU_ACADEMIC', 'PARTNER_PROFESSOR', 'COMPANY_REP'))
    BEGIN RAISERROR('Person %d is not a GIU academic, partner professor or company representative.', 16, 1, @person_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.interviewer WHERE person_id = @person_id)
    BEGIN RAISERROR('Person %d is already registered as an interviewer.', 16, 1, @person_id); RETURN; END;

    INSERT INTO dbo.interviewer (role_position, person_id) VALUES (@role, @person_id);
    SET @interviewer_id = SCOPE_IDENTITY();

    PRINT 'Interviewer registered successfully.';
    SELECT @interviewer_id AS interviewer_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddFaculty
    @name        VARCHAR(150),
    @description VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @faculty_id INT;

    IF EXISTS (SELECT 1 FROM dbo.faculty WHERE name = @name)
    BEGIN RAISERROR('A faculty named %s already exists.', 16, 1, @name); RETURN; END;

    INSERT INTO dbo.faculty (name, description) VALUES (@name, @description);
    SET @faculty_id = SCOPE_IDENTITY();

    PRINT 'Faculty added successfully.';
    SELECT @faculty_id AS faculty_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddDepartment
    @name        VARCHAR(150),
    @description VARCHAR(500),
    @faculty_id  INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @dept_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.faculty WHERE faculty_id = @faculty_id)
    BEGIN RAISERROR('Faculty %d does not exist.', 16, 1, @faculty_id); RETURN; END;

    INSERT INTO dbo.department (name, description, faculty_id) VALUES (@name, @description, @faculty_id);
    SET @dept_id = SCOPE_IDENTITY();

    PRINT 'Department added successfully.';
    SELECT @dept_id AS dept_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddProgram
    @name               VARCHAR(150),
    @degree_level       VARCHAR(30),
    @total_credit_hours INT,
    @description        VARCHAR(500),
    @dept_id            INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @program_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.department WHERE dept_id = @dept_id)
    BEGIN RAISERROR('Department %d does not exist.', 16, 1, @dept_id); RETURN; END;
    IF @degree_level NOT IN ('Bachelor', 'Master', 'PhD')
    BEGIN RAISERROR('Degree level must be Bachelor, Master or PhD.', 16, 1); RETURN; END;

    INSERT INTO dbo.program (name, degree_level, total_credit_hours, description, dept_id)
    VALUES (@name, @degree_level, @total_credit_hours, @description, @dept_id);
    SET @program_id = SCOPE_IDENTITY();

    PRINT 'Program added successfully.';
    SELECT @program_id AS program_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.ClassifyProgram
    @program_id INT,
    @field_id   INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.program WHERE program_id = @program_id)
    BEGIN RAISERROR('Program %d does not exist.', 16, 1, @program_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.field WHERE field_id = @field_id)
    BEGIN RAISERROR('Field %d does not exist.', 16, 1, @field_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.program_field WHERE program_id = @program_id AND field_id = @field_id)
    BEGIN RAISERROR('The program is already classified under this field.', 16, 1); RETURN; END;

    INSERT INTO dbo.program_field (program_id, field_id) VALUES (@program_id, @field_id);

    PRINT 'Program classified successfully.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddCourse
    @code         VARCHAR(20),
    @title        VARCHAR(150),
    @credit_hours INT,
    @level        INT,
    @program_id   INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @course_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.program WHERE program_id = @program_id)
    BEGIN RAISERROR('Program %d does not exist.', 16, 1, @program_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.course WHERE course_code = @code)
    BEGIN RAISERROR('A course with code %s already exists.', 16, 1, @code); RETURN; END;

    INSERT INTO dbo.course (course_code, title, credit_hours, [level], program_id)
    VALUES (@code, @title, @credit_hours, @level, @program_id);
    SET @course_id = SCOPE_IDENTITY();

    PRINT 'Course added successfully.';
    SELECT @course_id AS course_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddPrerequisite
    @course_id        INT,
    @prereq_course_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.course WHERE course_id = @course_id)
    BEGIN RAISERROR('Course %d does not exist.', 16, 1, @course_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.course WHERE course_id = @prereq_course_id)
    BEGIN RAISERROR('Course %d does not exist.', 16, 1, @prereq_course_id); RETURN; END;
    IF @course_id = @prereq_course_id
    BEGIN RAISERROR('A course cannot be its own prerequisite.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.course_prerequisite
               WHERE course_id = @course_id AND prereq_course_id = @prereq_course_id)
    BEGIN RAISERROR('This prerequisite is already recorded.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.course_prerequisite
               WHERE course_id = @prereq_course_id AND prereq_course_id = @course_id)
    BEGIN RAISERROR('The two courses would require each other.', 16, 1); RETURN; END;

    INSERT INTO dbo.course_prerequisite (course_id, prereq_course_id) VALUES (@course_id, @prereq_course_id);

    PRINT 'Prerequisite recorded successfully.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddField
    @name        VARCHAR(100),
    @description VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @field_id INT;

    IF EXISTS (SELECT 1 FROM dbo.field WHERE name = @name)
    BEGIN RAISERROR('A field named %s already exists.', 16, 1, @name); RETURN; END;

    INSERT INTO dbo.field (name, description) VALUES (@name, @description);
    SET @field_id = SCOPE_IDENTITY();

    PRINT 'Field added successfully.';
    SELECT @field_id AS field_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddResearchArea
    @name        VARCHAR(150),
    @description VARCHAR(500),
    @field_id    INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @area_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.field WHERE field_id = @field_id)
    BEGIN RAISERROR('Field %d does not exist.', 16, 1, @field_id); RETURN; END;

    INSERT INTO dbo.research_area (name, description, field_id) VALUES (@name, @description, @field_id);
    SET @area_id = SCOPE_IDENTITY();

    PRINT 'Research area added successfully.';
    SELECT @area_id AS area_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddSkill
    @name        VARCHAR(100),
    @category    VARCHAR(50),
    @description VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @skill_id INT;

    IF EXISTS (SELECT 1 FROM dbo.skill WHERE name = @name)
    BEGIN RAISERROR('A skill named %s already exists.', 16, 1, @name); RETURN; END;

    INSERT INTO dbo.skill (name, category, description) VALUES (@name, @category, @description);
    SET @skill_id = SCOPE_IDENTITY();

    PRINT 'Skill added successfully.';
    SELECT @skill_id AS skill_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddPartnerUniversity
    @name               VARCHAR(150),
    @country            VARCHAR(60),
    @city               VARCHAR(60),
    @description        VARCHAR(500),
    @partnership_status VARCHAR(30),
    @contact_info       VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @uni_id INT;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.university (name, country, city, description, uni_type)
        VALUES (@name, @country, @city, @description, 'PARTNER');
        SET @uni_id = SCOPE_IDENTITY();

        INSERT INTO dbo.partner_university (uni_id, partnership_status, contact_info)
        VALUES (@uni_id, ISNULL(@partnership_status, 'Active'), @contact_info);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Partner university added successfully.';
    SELECT @uni_id AS uni_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddPartnerDepartment
    @name           VARCHAR(150),
    @description    VARCHAR(500),
    @partner_uni_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @pdept_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.partner_university WHERE uni_id = @partner_uni_id)
    BEGIN RAISERROR('Partner university %d does not exist.', 16, 1, @partner_uni_id); RETURN; END;

    INSERT INTO dbo.partner_department (name, description, uni_id) VALUES (@name, @description, @partner_uni_id);
    SET @pdept_id = SCOPE_IDENTITY();

    PRINT 'Partner department added successfully.';
    SELECT @pdept_id AS pdept_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddPartnerProgram
    @name         VARCHAR(150),
    @degree_level VARCHAR(30),
    @description  VARCHAR(500),
    @pdept_id     INT,
    @field_id     INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @pprog_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.partner_department WHERE pdept_id = @pdept_id)
    BEGIN RAISERROR('Partner department %d does not exist.', 16, 1, @pdept_id); RETURN; END;
    IF @field_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.field WHERE field_id = @field_id)
    BEGIN RAISERROR('Field %d does not exist.', 16, 1, @field_id); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.partner_program (name, degree_level, description, pdept_id)
        VALUES (@name, @degree_level, @description, @pdept_id);
        SET @pprog_id = SCOPE_IDENTITY();

        IF @field_id IS NOT NULL
            INSERT INTO dbo.partner_program_field (pprog_id, field_id) VALUES (@pprog_id, @field_id);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Partner program added successfully.';
    SELECT @pprog_id AS pprog_id;
END;
GO

CREATE OR ALTER FUNCTION dbo.GetUserStatsByRole ()
RETURNS TABLE
AS
RETURN
(
    SELECT p.person_type                                              AS role,
           COUNT(*)                                                   AS number_of_persons,
           SUM(CASE WHEN p.account_status = 'Active' THEN 1 ELSE 0 END) AS active_accounts
    FROM dbo.person p
    GROUP BY p.person_type
);
GO

CREATE OR ALTER PROCEDURE dbo.SendNotification
    @recipient_id INT,
    @message      VARCHAR(500),
    @category     VARCHAR(30),
    @urgency      VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.person WHERE person_id = @recipient_id)
    BEGIN RAISERROR('Person %d does not exist.', 16, 1, @recipient_id); RETURN; END;
    IF @category NOT IN ('Deadline', 'Status Change', 'Offer', 'Approval', 'Visit Agenda')
    BEGIN RAISERROR('Category must be Deadline, Status Change, Offer, Approval or Visit Agenda.', 16, 1); RETURN; END;
    IF @urgency NOT IN ('Low', 'Medium', 'High')
    BEGIN RAISERROR('Urgency must be Low, Medium or High.', 16, 1); RETURN; END;

    INSERT INTO dbo.notification (message, category, urgency, person_id)
    VALUES (@message, @category, @urgency, @recipient_id);

    PRINT 'Notification sent.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.CreateMobilityAgreement
    @title               VARCHAR(200),
    @scope               VARCHAR(500),
    @start_date          DATE,
    @end_date            DATE,
    @partner_uni_id      INT,
    @coordinator_id      INT,
    @exchange_terms      VARCHAR(500),
    @double_degree_terms VARCHAR(500),
    @seat_quota          INT,
    @tuition_arrangement VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @agreement_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.partner_university WHERE uni_id = @partner_uni_id)
    BEGIN RAISERROR('Partner university %d does not exist.', 16, 1, @partner_uni_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.giu_academic WHERE person_id = @coordinator_id)
    BEGIN RAISERROR('Coordinator %d is not a GIU academic.', 16, 1, @coordinator_id); RETURN; END;
    IF @end_date IS NOT NULL AND @end_date < @start_date
    BEGIN RAISERROR('The end date cannot be before the start date.', 16, 1); RETURN; END;
    IF @seat_quota < 0
    BEGIN RAISERROR('The seat quota cannot be negative.', 16, 1); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.cooperation_agreement (title, scope_description, start_date, end_date, status,
                                               agreement_type, partner_uni_id, coordinator_id)
        VALUES (@title, @scope, @start_date, @end_date, 'Active', 'MOBILITY', @partner_uni_id, @coordinator_id);
        SET @agreement_id = SCOPE_IDENTITY();

        INSERT INTO dbo.mobility_agreement (agreement_id, exchange_terms, double_degree_terms, seat_quota, tuition_arrangement)
        VALUES (@agreement_id, @exchange_terms, @double_degree_terms, @seat_quota, @tuition_arrangement);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Mobility agreement created successfully.';
    SELECT @agreement_id AS agreement_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.CreateResearchAgreement
    @title             VARCHAR(200),
    @scope             VARCHAR(500),
    @start_date        DATE,
    @end_date          DATE,
    @partner_uni_id    INT,
    @coordinator_id    INT,
    @ip_terms          VARCHAR(500),
    @funding_framework VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @agreement_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.partner_university WHERE uni_id = @partner_uni_id)
    BEGIN RAISERROR('Partner university %d does not exist.', 16, 1, @partner_uni_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.giu_academic WHERE person_id = @coordinator_id)
    BEGIN RAISERROR('Coordinator %d is not a GIU academic.', 16, 1, @coordinator_id); RETURN; END;
    IF @end_date IS NOT NULL AND @end_date < @start_date
    BEGIN RAISERROR('The end date cannot be before the start date.', 16, 1); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.cooperation_agreement (title, scope_description, start_date, end_date, status,
                                               agreement_type, partner_uni_id, coordinator_id)
        VALUES (@title, @scope, @start_date, @end_date, 'Active', 'RESEARCH', @partner_uni_id, @coordinator_id);
        SET @agreement_id = SCOPE_IDENTITY();

        INSERT INTO dbo.research_agreement (agreement_id, ip_terms, funding_framework)
        VALUES (@agreement_id, @ip_terms, @funding_framework);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Research agreement created successfully.';
    SELECT @agreement_id AS agreement_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.CreateGeneralMoU
    @title          VARCHAR(200),
    @scope          VARCHAR(500),
    @start_date     DATE,
    @end_date       DATE,
    @partner_uni_id INT,
    @coordinator_id INT,
    @intent         VARCHAR(500),
    @collab_scope   VARCHAR(500),
    @renewal_terms  VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @agreement_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.partner_university WHERE uni_id = @partner_uni_id)
    BEGIN RAISERROR('Partner university %d does not exist.', 16, 1, @partner_uni_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.giu_academic WHERE person_id = @coordinator_id)
    BEGIN RAISERROR('Coordinator %d is not a GIU academic.', 16, 1, @coordinator_id); RETURN; END;
    IF @end_date IS NOT NULL AND @end_date < @start_date
    BEGIN RAISERROR('The end date cannot be before the start date.', 16, 1); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.cooperation_agreement (title, scope_description, start_date, end_date, status,
                                               agreement_type, partner_uni_id, coordinator_id)
        VALUES (@title, @scope, @start_date, @end_date, 'Active', 'MOU', @partner_uni_id, @coordinator_id);
        SET @agreement_id = SCOPE_IDENTITY();

        INSERT INTO dbo.general_mou (agreement_id, overall_intent, collaboration_scope, renewal_terms)
        VALUES (@agreement_id, @intent, @collab_scope, @renewal_terms);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'General MoU created successfully.';
    SELECT @agreement_id AS agreement_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddAgreementProgram
    @agreement_id INT,
    @program_id   INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.mobility_agreement WHERE agreement_id = @agreement_id)
    BEGIN RAISERROR('Agreement %d is not a mobility agreement.', 16, 1, @agreement_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.program WHERE program_id = @program_id)
    BEGIN RAISERROR('Program %d does not exist.', 16, 1, @program_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.mobility_agreement_program WHERE agreement_id = @agreement_id AND program_id = @program_id)
    BEGIN RAISERROR('The program is already eligible under this agreement.', 16, 1); RETURN; END;

    INSERT INTO dbo.mobility_agreement_program (agreement_id, program_id) VALUES (@agreement_id, @program_id);

    PRINT 'Program added to the mobility agreement.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddAgreementSemester
    @agreement_id INT,
    @semester     VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.mobility_agreement WHERE agreement_id = @agreement_id)
    BEGIN RAISERROR('Agreement %d is not a mobility agreement.', 16, 1, @agreement_id); RETURN; END;
    IF @semester IS NULL OR LTRIM(RTRIM(@semester)) = ''
    BEGIN RAISERROR('The semester cannot be empty.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.mobility_agreement_semester WHERE agreement_id = @agreement_id AND semester = @semester)
    BEGIN RAISERROR('This semester is already eligible under the agreement.', 16, 1); RETURN; END;

    INSERT INTO dbo.mobility_agreement_semester (agreement_id, semester) VALUES (@agreement_id, @semester);

    PRINT 'Semester added to the mobility agreement.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddAgreementResearchArea
    @agreement_id INT,
    @area_id      INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.research_agreement WHERE agreement_id = @agreement_id)
    BEGIN RAISERROR('Agreement %d is not a research agreement.', 16, 1, @agreement_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.research_area WHERE area_id = @area_id)
    BEGIN RAISERROR('Research area %d does not exist.', 16, 1, @area_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.research_agreement_area WHERE agreement_id = @agreement_id AND area_id = @area_id)
    BEGIN RAISERROR('The research area is already covered by this agreement.', 16, 1); RETURN; END;

    INSERT INTO dbo.research_agreement_area (agreement_id, area_id) VALUES (@agreement_id, @area_id);

    PRINT 'Research area added to the research agreement.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateAgreementStatus
    @agreement_id INT,
    @status       VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.cooperation_agreement WHERE agreement_id = @agreement_id)
    BEGIN RAISERROR('Agreement %d does not exist.', 16, 1, @agreement_id); RETURN; END;
    IF @status NOT IN ('Pending', 'Active', 'Suspended', 'Expired', 'Terminated')
    BEGIN RAISERROR('Status must be Pending, Active, Suspended, Expired or Terminated.', 16, 1); RETURN; END;

    UPDATE dbo.cooperation_agreement SET status = @status WHERE agreement_id = @agreement_id;

    PRINT 'Agreement status updated to ' + @status + '.';
END;
GO

CREATE OR ALTER FUNCTION dbo.GetExpiringAgreements (@days_ahead INT)
RETURNS TABLE
AS
RETURN
(
    SELECT ca.agreement_id,
           ca.title                                                   AS agreement,
           u.name                                                     AS partner_university,
           ca.agreement_type                                          AS type,
           ca.end_date,
           DATEDIFF(DAY, CAST(GETDATE() AS DATE), ca.end_date)        AS days_remaining
    FROM dbo.cooperation_agreement ca
    JOIN dbo.university u ON u.uni_id = ca.partner_uni_id
    WHERE ca.end_date BETWEEN CAST(GETDATE() AS DATE)
                          AND DATEADD(DAY, @days_ahead, CAST(GETDATE() AS DATE))
      AND ca.status NOT IN ('Expired', 'Terminated')
);
GO

CREATE OR ALTER FUNCTION dbo.ViewPartnerHistory (@partner_uni_id INT)
RETURNS TABLE
AS
RETURN
(

    SELECT ca.agreement_id,
           ca.title                      AS agreement,
           'Agreement (' + ca.agreement_type + ')' AS record_type,
           ca.agreement_id               AS record_id,
           ca.title                      AS title,
           ca.start_date,
           ca.end_date,
           ca.status
    FROM dbo.cooperation_agreement ca
    WHERE ca.partner_uni_id = @partner_uni_id

    UNION ALL

    SELECT ca.agreement_id, ca.title,
           CASE o.opp_type WHEN 'THESIS' THEN 'Thesis Topic'
                           WHEN 'SHORT'  THEN 'Short Program'
                           ELSE 'Mobility Program' END,
           o.opp_id, o.title, o.app_start, o.app_end, o.status
    FROM dbo.cooperation_agreement ca
    JOIN dbo.opportunity o ON o.agreement_id = ca.agreement_id
    WHERE ca.partner_uni_id = @partner_uni_id

    UNION ALL

    SELECT ca.agreement_id, ca.title, 'Professor Visit',
           pv.visit_id, 'Visit by ' + p.full_name, pv.start_date, pv.end_date, pv.status
    FROM dbo.cooperation_agreement ca
    JOIN dbo.professor_visit pv ON pv.agreement_id = ca.agreement_id
    JOIN dbo.person p           ON p.person_id = pv.professor_id
    WHERE ca.partner_uni_id = @partner_uni_id

    UNION ALL

    SELECT ca.agreement_id, ca.title, 'Research Project',
           rp.project_id, rp.title, rp.start_date, rp.end_date, rp.status
    FROM dbo.cooperation_agreement ca
    JOIN dbo.research_project rp ON rp.research_agreement_id = ca.agreement_id
    WHERE ca.partner_uni_id = @partner_uni_id
);
GO

CREATE OR ALTER FUNCTION dbo.GetAgreementSeatUsage (@agreement_id INT)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @quota INT, @used INT;

    SELECT @quota = seat_quota FROM dbo.mobility_agreement WHERE agreement_id = @agreement_id;
    IF @quota IS NULL OR @quota = 0
        RETURN 0;

    SELECT @used = COUNT(*)
    FROM dbo.application a
    JOIN dbo.opportunity o ON o.opp_id = a.opp_id
    WHERE o.agreement_id = @agreement_id AND a.status = 'Accepted';

    RETURN CAST(@used * 100.0 / @quota AS DECIMAL(5,2));
END;
GO

CREATE OR ALTER PROCEDURE dbo.ScheduleProfessorVisit
    @partner_prof_id   INT,
    @host_faculty_id   INT,
    @coordinator_id    INT,
    @agreement_id      INT,
    @start_date        DATE,
    @end_date          DATE,
    @purpose           VARCHAR(300),
    @travel_arr        VARCHAR(300),
    @accommodation_arr VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @visit_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.partner_professor WHERE person_id = @partner_prof_id)
    BEGIN RAISERROR('Person %d is not a partner professor.', 16, 1, @partner_prof_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.faculty WHERE faculty_id = @host_faculty_id)
    BEGIN RAISERROR('Faculty %d does not exist.', 16, 1, @host_faculty_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.giu_academic WHERE person_id = @coordinator_id)
    BEGIN RAISERROR('Coordinator %d is not a GIU academic.', 16, 1, @coordinator_id); RETURN; END;
    IF @agreement_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.cooperation_agreement WHERE agreement_id = @agreement_id)
    BEGIN RAISERROR('Agreement %d does not exist.', 16, 1, @agreement_id); RETURN; END;
    IF @start_date IS NULL OR @end_date IS NULL OR @end_date < @start_date
    BEGIN RAISERROR('Please give a valid start and end date.', 16, 1); RETURN; END;

    INSERT INTO dbo.professor_visit (start_date, end_date, purpose, travel_arrangements, accommodation_arrangements,
                                     status, professor_id, faculty_id, coordinator_id, agreement_id)
    VALUES (@start_date, @end_date, @purpose, @travel_arr, @accommodation_arr,
            'Scheduled', @partner_prof_id, @host_faculty_id, @coordinator_id, @agreement_id);
    SET @visit_id = SCOPE_IDENTITY();

    PRINT 'Professor visit scheduled successfully.';
    SELECT @visit_id AS visit_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddAgendaItem
    @visit_id      INT,
    @activity_type VARCHAR(30),
    @title         VARCHAR(200),
    @date_time     DATETIME,
    @location      VARCHAR(100),
    @audience      VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @seq_no INT, @visit_start DATE, @visit_end DATE;

    SELECT @visit_start = start_date, @visit_end = end_date FROM dbo.professor_visit WHERE visit_id = @visit_id;
    IF @visit_start IS NULL
    BEGIN RAISERROR('Visit %d does not exist.', 16, 1, @visit_id); RETURN; END;
    IF @activity_type NOT IN ('Lecture', 'Meeting', 'Workshop', 'Other')
    BEGIN RAISERROR('Activity type must be Lecture, Meeting, Workshop or Other.', 16, 1); RETURN; END;
    IF @date_time IS NOT NULL AND CAST(@date_time AS DATE) NOT BETWEEN @visit_start AND @visit_end
    BEGIN RAISERROR('The activity must take place during the visit.', 16, 1); RETURN; END;

    SELECT @seq_no = ISNULL(MAX(seq_no), 0) + 1 FROM dbo.agenda_item WHERE visit_id = @visit_id;

    INSERT INTO dbo.agenda_item (visit_id, seq_no, activity_type, title, item_datetime, location, intended_audience)
    VALUES (@visit_id, @seq_no, @activity_type, @title, @date_time, @location, @audience);

    PRINT 'Agenda item added with sequence number ' + CAST(@seq_no AS VARCHAR(10)) + '.';
    SELECT @seq_no AS seq_no;
END;
GO

CREATE OR ALTER PROCEDURE dbo.NotifyVisitAgenda
    @visit_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @professor_id INT, @coordinator_id INT, @message NVARCHAR(MAX), @visit_start DATE, @visit_end DATE;

    SELECT @professor_id = professor_id, @coordinator_id = coordinator_id, @visit_start = start_date, @visit_end = end_date
    FROM dbo.professor_visit WHERE visit_id = @visit_id;
    IF @professor_id IS NULL
    BEGIN RAISERROR('Visit %d does not exist.', 16, 1, @visit_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.agenda_item WHERE visit_id = @visit_id)
    BEGIN RAISERROR('Visit %d has no agenda items yet.', 16, 1, @visit_id); RETURN; END;

    SELECT @message = 'Agenda for visit ' + CAST(@visit_id AS VARCHAR(10))
                    + ' (' + CONVERT(VARCHAR(10), @visit_start, 23) + ' to ' + CONVERT(VARCHAR(10), @visit_end, 23) + '): '
                    + STRING_AGG(CAST(CAST(ai.seq_no AS VARCHAR(10)) + '. ' + ai.activity_type + ' - ' + ai.title
                                      + ISNULL(' on ' + CONVERT(VARCHAR(16), ai.item_datetime, 120), '')
                                      + ISNULL(' at ' + ai.location, '') AS NVARCHAR(MAX)), '; ')
                      WITHIN GROUP (ORDER BY ai.seq_no)
    FROM dbo.agenda_item ai
    WHERE ai.visit_id = @visit_id;

    INSERT INTO dbo.notification (message, category, urgency, person_id)
    VALUES (@message, 'Visit Agenda', 'Medium', @professor_id),
           (@message, 'Visit Agenda', 'Medium', @coordinator_id);

    PRINT @message;
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateVisitStatus
    @visit_id INT,
    @status   VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.professor_visit WHERE visit_id = @visit_id)
    BEGIN RAISERROR('Visit %d does not exist.', 16, 1, @visit_id); RETURN; END;
    IF @status NOT IN ('Requested', 'Scheduled', 'Confirmed', 'Ongoing', 'Completed', 'Cancelled')
    BEGIN RAISERROR('Status must be Requested, Scheduled, Confirmed, Ongoing, Completed or Cancelled.', 16, 1); RETURN; END;

    UPDATE dbo.professor_visit SET status = @status WHERE visit_id = @visit_id;

    PRINT 'Visit status updated to ' + @status + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.CompleteProfessorVisit
    @visit_id         INT,
    @follow_up_report VARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @status VARCHAR(30);

    SELECT @status = status FROM dbo.professor_visit WHERE visit_id = @visit_id;
    IF @status IS NULL
    BEGIN RAISERROR('Visit %d does not exist.', 16, 1, @visit_id); RETURN; END;
    IF @status = 'Cancelled'
    BEGIN RAISERROR('A cancelled visit cannot be completed.', 16, 1); RETURN; END;

    UPDATE dbo.professor_visit
    SET status = 'Completed', followup_report = @follow_up_report
    WHERE visit_id = @visit_id;

    PRINT 'Visit closed as Completed with its follow-up report.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddVisitOutcome
    @visit_id INT,
    @outcome  VARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.professor_visit WHERE visit_id = @visit_id)
    BEGIN RAISERROR('Visit %d does not exist.', 16, 1, @visit_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.visit_outcome WHERE visit_id = @visit_id AND outcome = @outcome)
    BEGIN RAISERROR('This outcome is already recorded for the visit.', 16, 1); RETURN; END;

    INSERT INTO dbo.visit_outcome (visit_id, outcome) VALUES (@visit_id, @outcome);

    PRINT 'Visit outcome recorded.';
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewVisitsInPeriod (@start_date DATE, @end_date DATE)
RETURNS TABLE
AS
RETURN
(
    SELECT pv.visit_id,
           p.full_name    AS professor,
           u.name         AS university,
           f.name         AS host_faculty,
           pv.start_date,
           pv.end_date,
           pv.status,
           (SELECT COUNT(*) FROM dbo.agenda_item ai WHERE ai.visit_id = pv.visit_id) AS agenda_items
    FROM dbo.professor_visit pv
    JOIN dbo.person p              ON p.person_id = pv.professor_id
    JOIN dbo.partner_professor pp  ON pp.person_id = pv.professor_id
    JOIN dbo.partner_department pd ON pd.pdept_id = pp.pdept_id
    JOIN dbo.university u          ON u.uni_id = pd.uni_id
    JOIN dbo.faculty f             ON f.faculty_id = pv.faculty_id
    WHERE pv.start_date <= @end_date
      AND pv.end_date   >= @start_date
);
GO

CREATE OR ALTER FUNCTION dbo.GetFacultyDashboard (@faculty_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT f.faculty_id,
           f.name AS faculty,
           (SELECT COUNT(*)
            FROM dbo.student s
            JOIN dbo.program pr    ON pr.program_id = s.program_id
            JOIN dbo.department d  ON d.dept_id = pr.dept_id
            WHERE d.faculty_id = f.faculty_id)                                   AS students,
           (SELECT COUNT(*)
            FROM dbo.application a
            JOIN dbo.student s     ON s.person_id = a.student_id
            JOIN dbo.program pr    ON pr.program_id = s.program_id
            JOIN dbo.department d  ON d.dept_id = pr.dept_id
            WHERE d.faculty_id = f.faculty_id)                                   AS applications,
           (SELECT COUNT(*)
            FROM dbo.application a
            JOIN dbo.student s     ON s.person_id = a.student_id
            JOIN dbo.program pr    ON pr.program_id = s.program_id
            JOIN dbo.department d  ON d.dept_id = pr.dept_id
            WHERE d.faculty_id = f.faculty_id AND a.status = 'Accepted')         AS accepted_applications,
           (SELECT COUNT(*)
            FROM dbo.participation pa
            JOIN dbo.application a ON a.app_id = pa.app_id
            JOIN dbo.student s     ON s.person_id = a.student_id
            JOIN dbo.program pr    ON pr.program_id = s.program_id
            JOIN dbo.department d  ON d.dept_id = pr.dept_id
            WHERE d.faculty_id = f.faculty_id
              AND pa.overall_status NOT IN ('Completed', 'Cancelled'))           AS active_participations,
           (SELECT COUNT(*)
            FROM dbo.professor_visit pv
            WHERE pv.faculty_id = f.faculty_id)                                  AS professor_visits,
           (SELECT COUNT(DISTINCT pga.project_id)
            FROM dbo.project_giu_academic pga
            JOIN dbo.giu_academic ga ON ga.person_id = pga.person_id
            JOIN dbo.department d    ON d.dept_id = ga.dept_id
            WHERE d.faculty_id = f.faculty_id)                                   AS research_projects
    FROM dbo.faculty f
    WHERE f.faculty_id = @faculty_id
);
GO

CREATE OR ALTER FUNCTION dbo.GetPartnerDashboard ()
RETURNS TABLE
AS
RETURN
(
    SELECT u.uni_id,
           u.name AS partner_university,
           (SELECT COUNT(*) FROM dbo.cooperation_agreement ca
            WHERE ca.partner_uni_id = u.uni_id AND ca.status = 'Active')         AS active_agreements,
           (SELECT COUNT(*) FROM dbo.vw_PartnerOpportunity po
            WHERE po.uni_id = u.uni_id)                                          AS opportunities,
           (SELECT COUNT(*) FROM dbo.vw_PartnerOpportunity po
            JOIN dbo.application a ON a.opp_id = po.opp_id
            WHERE po.uni_id = u.uni_id AND a.status = 'Accepted')                AS accepted_students,
           (SELECT COUNT(*) FROM dbo.professor_visit pv
            JOIN dbo.partner_professor pp  ON pp.person_id = pv.professor_id
            JOIN dbo.partner_department pd ON pd.pdept_id = pp.pdept_id
            WHERE pd.uni_id = u.uni_id)                                          AS visits,
           (SELECT COUNT(*) FROM dbo.vw_PartnerProject pj
            WHERE pj.uni_id = u.uni_id)                                          AS research_projects
    FROM dbo.partner_university pu
    JOIN dbo.university u ON u.uni_id = pu.uni_id
);
GO

CREATE OR ALTER FUNCTION dbo.GetTopPartners (@top_n INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (@top_n)
           d.uni_id,
           d.partner_university,
           d.accepted_students
    FROM dbo.GetPartnerDashboard() d
    ORDER BY d.accepted_students DESC, d.partner_university
);
GO

CREATE OR ALTER FUNCTION dbo.RankPartnersByActivity ()
RETURNS TABLE
AS
RETURN
(
    SELECT x.uni_id,
           x.partner_university,
           x.total_activities,
           RANK() OVER (ORDER BY x.total_activities DESC) AS activity_rank
    FROM (
        SELECT d.uni_id,
               d.partner_university,
               (SELECT COUNT(*) FROM dbo.cooperation_agreement ca WHERE ca.partner_uni_id = d.uni_id)
               + d.opportunities + d.visits + d.research_projects AS total_activities
        FROM dbo.GetPartnerDashboard() d
    ) x
);
GO

CREATE OR ALTER FUNCTION dbo.GetMobilityTrend ()
RETURNS TABLE
AS
RETURN
(
    SELECT y.[year],
           y.mobilities,
           y.mobilities - LAG(y.mobilities) OVER (ORDER BY y.[year]) AS change_from_previous_year
    FROM (
        SELECT YEAR(pa.start_date) AS [year],
               COUNT(*)            AS mobilities
        FROM dbo.mobility m
        JOIN dbo.participation pa ON pa.participation_id = m.participation_id
        WHERE pa.start_date IS NOT NULL
        GROUP BY YEAR(pa.start_date)
    ) y
);
GO

CREATE OR ALTER PROCEDURE dbo.CreateShortProgram
    @title                VARCHAR(200),
    @description          VARCHAR(1000),
    @app_open_date        DATE,
    @app_close_date       DATE,
    @capacity             INT,
    @location_mode        VARCHAR(30),
    @agreement_id         INT,
    @duration             VARCHAR(50),
    @location             VARCHAR(100),
    @hosting_arrangements VARCHAR(300),
    @host_uni_id          INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @opp_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.university WHERE uni_id = @host_uni_id)
    BEGIN RAISERROR('University %d does not exist.', 16, 1, @host_uni_id); RETURN; END;
    IF @agreement_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.cooperation_agreement WHERE agreement_id = @agreement_id)
    BEGIN RAISERROR('Agreement %d does not exist.', 16, 1, @agreement_id); RETURN; END;
    IF @capacity IS NULL OR @capacity <= 0
    BEGIN RAISERROR('Capacity must be greater than 0.', 16, 1); RETURN; END;
    IF @app_close_date < @app_open_date
    BEGIN RAISERROR('The closing date cannot be before the opening date.', 16, 1); RETURN; END;
    IF @location_mode IS NOT NULL AND @location_mode NOT IN ('Germany', 'Egypt', 'Hybrid', 'Online')
    BEGIN RAISERROR('Location mode must be Germany, Egypt, Hybrid or Online.', 16, 1); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.opportunity (title, description, opp_type, status, app_start, app_end, capacity, location_mode, agreement_id)
        VALUES (@title, @description, 'SHORT', 'Open', @app_open_date, @app_close_date, @capacity, @location_mode, @agreement_id);
        SET @opp_id = SCOPE_IDENTITY();

        INSERT INTO dbo.short_program (opp_id, duration, location, hosting_arrangements, host_uni_id)
        VALUES (@opp_id, @duration, @location, @hosting_arrangements, @host_uni_id);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Short program created successfully.';
    SELECT @opp_id AS opp_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.CreateMobilityProgram
    @title          VARCHAR(200),
    @description    VARCHAR(1000),
    @app_open_date  DATE,
    @app_close_date DATE,
    @capacity       INT,
    @location_mode  VARCHAR(30),
    @agreement_id   INT,
    @mobility_type  VARCHAR(50),
    @duration       VARCHAR(50),
    @sending_uni_id INT,
    @host_uni_id    INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @opp_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.university WHERE uni_id = @sending_uni_id)
    BEGIN RAISERROR('Sending university %d does not exist.', 16, 1, @sending_uni_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.university WHERE uni_id = @host_uni_id)
    BEGIN RAISERROR('Host university %d does not exist.', 16, 1, @host_uni_id); RETURN; END;
    IF @sending_uni_id = @host_uni_id
    BEGIN RAISERROR('The sending and host universities must be different.', 16, 1); RETURN; END;
    IF @agreement_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.cooperation_agreement WHERE agreement_id = @agreement_id)
    BEGIN RAISERROR('Agreement %d does not exist.', 16, 1, @agreement_id); RETURN; END;
    IF @capacity IS NULL OR @capacity <= 0
    BEGIN RAISERROR('Capacity must be greater than 0.', 16, 1); RETURN; END;
    IF @app_close_date < @app_open_date
    BEGIN RAISERROR('The closing date cannot be before the opening date.', 16, 1); RETURN; END;
    IF @location_mode IS NOT NULL AND @location_mode NOT IN ('Germany', 'Egypt', 'Hybrid', 'Online')
    BEGIN RAISERROR('Location mode must be Germany, Egypt, Hybrid or Online.', 16, 1); RETURN; END;
    IF @mobility_type IS NOT NULL AND @mobility_type NOT IN ('Exchange', 'Double Degree', 'Internship', 'Other')
    BEGIN RAISERROR('Mobility type must be Exchange, Double Degree, Internship or Other.', 16, 1); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.opportunity (title, description, opp_type, status, app_start, app_end, capacity, location_mode, agreement_id)
        VALUES (@title, @description, 'MOBILITY', 'Open', @app_open_date, @app_close_date, @capacity, @location_mode, @agreement_id);
        SET @opp_id = SCOPE_IDENTITY();

        INSERT INTO dbo.mobility_program (opp_id, mobility_type, duration, sending_uni_id, host_uni_id)
        VALUES (@opp_id, @mobility_type, @duration, @sending_uni_id, @host_uni_id);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Mobility program created successfully.';
    SELECT @opp_id AS opp_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddOpportunityField
    @opp_id   INT,
    @field_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.opportunity WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d does not exist.', 16, 1, @opp_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.field WHERE field_id = @field_id)
    BEGIN RAISERROR('Field %d does not exist.', 16, 1, @field_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.opportunity_field WHERE opp_id = @opp_id AND field_id = @field_id)
    BEGIN RAISERROR('The opportunity is already classified under this field.', 16, 1); RETURN; END;

    INSERT INTO dbo.opportunity_field (opp_id, field_id) VALUES (@opp_id, @field_id);

    PRINT 'Opportunity classified successfully.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddEligibleProgram
    @opp_id     INT,
    @program_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.opportunity WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d does not exist.', 16, 1, @opp_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.program WHERE program_id = @program_id)
    BEGIN RAISERROR('Program %d does not exist.', 16, 1, @program_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.opportunity_program WHERE opp_id = @opp_id AND program_id = @program_id)
    BEGIN RAISERROR('The program is already eligible for this opportunity.', 16, 1); RETURN; END;

    INSERT INTO dbo.opportunity_program (opp_id, program_id) VALUES (@opp_id, @program_id);

    PRINT 'Eligible program added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddOpportunityPrerequisite
    @opp_id    INT,
    @course_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.opportunity WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d does not exist.', 16, 1, @opp_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.course WHERE course_id = @course_id)
    BEGIN RAISERROR('Course %d does not exist.', 16, 1, @course_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.opportunity_course WHERE opp_id = @opp_id AND course_id = @course_id)
    BEGIN RAISERROR('The course is already a prerequisite of this opportunity.', 16, 1); RETURN; END;

    INSERT INTO dbo.opportunity_course (opp_id, course_id) VALUES (@opp_id, @course_id);

    PRINT 'Prerequisite course added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddRequiredSkill
    @opp_id   INT,
    @skill_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.opportunity WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d does not exist.', 16, 1, @opp_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.skill WHERE skill_id = @skill_id)
    BEGIN RAISERROR('Skill %d does not exist.', 16, 1, @skill_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.opportunity_skill WHERE opp_id = @opp_id AND skill_id = @skill_id)
    BEGIN RAISERROR('The skill is already required for this opportunity.', 16, 1); RETURN; END;

    INSERT INTO dbo.opportunity_skill (opp_id, skill_id) VALUES (@opp_id, @skill_id);

    PRINT 'Required skill added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddLanguageRequirement
    @opp_id       INT,
    @language_req VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.opportunity WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d does not exist.', 16, 1, @opp_id); RETURN; END;

    UPDATE dbo.opportunity SET language_requirement = @language_req WHERE opp_id = @opp_id;

    PRINT 'Language requirement set.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddRelevantDate
    @opp_id        INT,
    @relevant_date DATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.opportunity WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d does not exist.', 16, 1, @opp_id); RETURN; END;
    IF @relevant_date IS NULL
    BEGIN RAISERROR('The date cannot be empty.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.opportunity_relevant_date WHERE opp_id = @opp_id AND relevant_date = @relevant_date)
    BEGIN RAISERROR('This date is already recorded for the opportunity.', 16, 1); RETURN; END;

    INSERT INTO dbo.opportunity_relevant_date (opp_id, relevant_date) VALUES (@opp_id, @relevant_date);

    PRINT 'Relevant date added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateOpportunityStatus
    @opp_id INT,
    @status VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.opportunity WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d does not exist.', 16, 1, @opp_id); RETURN; END;
    IF @status NOT IN ('Draft', 'Open', 'Closed', 'Completed', 'Cancelled')
    BEGIN RAISERROR('Status must be Draft, Open, Closed, Completed or Cancelled.', 16, 1); RETURN; END;

    UPDATE dbo.opportunity SET status = @status WHERE opp_id = @opp_id;

    PRINT 'Opportunity status updated to ' + @status + '.';
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewOpportunityApplications (@opp_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT a.app_id,
           p.full_name   AS student_name,
           pr.name       AS program,
           s.gpa,
           a.app_date,
           a.status,
           (SELECT COUNT(*) FROM dbo.application_document ad WHERE ad.app_id = a.app_id) AS uploaded_documents
    FROM dbo.application a
    JOIN dbo.student s  ON s.person_id = a.student_id
    JOIN dbo.person p   ON p.person_id = a.student_id
    JOIN dbo.program pr ON pr.program_id = s.program_id
    WHERE a.opp_id = @opp_id
);
GO

CREATE OR ALTER PROCEDURE dbo.ScheduleInterview
    @app_id        INT,
    @date          DATE,
    @time          TIME,
    @location_mode VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @interview_id INT, @status VARCHAR(20);

    SELECT @status = status FROM dbo.application WHERE app_id = @app_id;
    IF @status IS NULL
    BEGIN RAISERROR('Application %d does not exist.', 16, 1, @app_id); RETURN; END;
    IF @status <> 'Pending'
    BEGIN RAISERROR('Interviews can only be scheduled for pending applications.', 16, 1); RETURN; END;
    IF @date IS NULL
    BEGIN RAISERROR('The interview date cannot be empty.', 16, 1); RETURN; END;

    INSERT INTO dbo.interview (interview_date, interview_time, location_mode, app_id)
    VALUES (@date, @time, @location_mode, @app_id);
    SET @interview_id = SCOPE_IDENTITY();

    PRINT 'Interview scheduled successfully.';
    SELECT @interview_id AS interview_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AssignInterviewer
    @interview_id   INT,
    @interviewer_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.interview WHERE interview_id = @interview_id)
    BEGIN RAISERROR('Interview %d does not exist.', 16, 1, @interview_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.interviewer WHERE interviewer_id = @interviewer_id)
    BEGIN RAISERROR('Interviewer %d does not exist.', 16, 1, @interviewer_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.interview_panel WHERE interview_id = @interview_id AND interviewer_id = @interviewer_id)
    BEGIN RAISERROR('The interviewer is already assigned to this interview.', 16, 1); RETURN; END;

    INSERT INTO dbo.interview_panel (interview_id, interviewer_id) VALUES (@interview_id, @interviewer_id);

    PRINT 'Interviewer assigned.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.DecideApplication
    @app_id INT,
    @status VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @current VARCHAR(20), @opp_id INT, @student_id INT, @opp_type VARCHAR(10);

    SELECT @current = a.status, @opp_id = a.opp_id, @student_id = a.student_id, @opp_type = o.opp_type
    FROM dbo.application a
    JOIN dbo.opportunity o ON o.opp_id = a.opp_id
    WHERE a.app_id = @app_id;

    IF @current IS NULL
    BEGIN RAISERROR('Application %d does not exist.', 16, 1, @app_id); RETURN; END;
    IF @status NOT IN ('Accepted', 'Rejected')
    BEGIN RAISERROR('The decision must be Accepted or Rejected.', 16, 1); RETURN; END;
    IF @current <> 'Pending'
    BEGIN RAISERROR('Only pending applications can be decided.', 16, 1); RETURN; END;

    IF @status = 'Accepted'
    BEGIN
        IF dbo.GetRemainingCapacity(@opp_id) <= 0
        BEGIN RAISERROR('Acceptance refused: the opportunity is full.', 16, 1); RETURN; END;
        IF @opp_type = 'THESIS' AND dbo.HasAcceptedThesis(@student_id) = 1
        BEGIN RAISERROR('Acceptance refused: the student already holds an accepted thesis.', 16, 1); RETURN; END;
    END;

    UPDATE dbo.application
    SET status = @status, decision_date = CAST(GETDATE() AS DATE)
    WHERE app_id = @app_id;

    PRINT 'Application ' + CAST(@app_id AS VARCHAR(10)) + ' ' + LOWER(@status) + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.CreateParticipation
    @app_id     INT,
    @start_date DATE,
    @end_date   DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @part_id INT, @status VARCHAR(20), @opp_id INT, @opp_type VARCHAR(10), @host_uni_id INT;

    SELECT @status = a.status, @opp_id = a.opp_id, @opp_type = o.opp_type
    FROM dbo.application a
    JOIN dbo.opportunity o ON o.opp_id = a.opp_id
    WHERE a.app_id = @app_id;

    IF @status IS NULL
    BEGIN RAISERROR('Application %d does not exist.', 16, 1, @app_id); RETURN; END;
    IF @status <> 'Accepted'
    BEGIN RAISERROR('A participation can only be created for an accepted application.', 16, 1); RETURN; END;
    IF @opp_type = 'THESIS'
    BEGIN RAISERROR('Thesis topics do not have participation records.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.participation WHERE app_id = @app_id)
    BEGIN RAISERROR('A participation already exists for this application.', 16, 1); RETURN; END;
    IF @end_date < @start_date
    BEGIN RAISERROR('The end date cannot be before the start date.', 16, 1); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        IF @opp_type = 'MOBILITY'
        BEGIN
            SELECT @host_uni_id = host_uni_id FROM dbo.mobility_program WHERE opp_id = @opp_id;

            INSERT INTO dbo.participation (overall_status, start_date, end_date, participation_type, app_id)
            VALUES ('Planned', @start_date, @end_date, 'MOBILITY', @app_id);
            SET @part_id = SCOPE_IDENTITY();

            INSERT INTO dbo.mobility (participation_id, host_uni_id) VALUES (@part_id, @host_uni_id);
        END
        ELSE
        BEGIN
            INSERT INTO dbo.participation (overall_status, start_date, end_date, participation_type, app_id)
            VALUES ('Planned', @start_date, @end_date, 'PROGRAM', @app_id);
            SET @part_id = SCOPE_IDENTITY();

            INSERT INTO dbo.program_participation (participation_id) VALUES (@part_id);
        END;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Participation created successfully.';
    SELECT @part_id AS part_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateMobilityStatus
    @part_id           INT,
    @pre_travel_status VARCHAR(50),
    @during_status     VARCHAR(50),
    @post_status       VARCHAR(50),
    @final_outcome     VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.mobility WHERE participation_id = @part_id)
    BEGIN RAISERROR('Participation %d is not a mobility.', 16, 1, @part_id); RETURN; END;

    UPDATE dbo.mobility
    SET status_before = ISNULL(@pre_travel_status, status_before),
        status_during = ISNULL(@during_status, status_during),
        status_after  = ISNULL(@post_status, status_after),
        final_outcome = ISNULL(@final_outcome, final_outcome)
    WHERE participation_id = @part_id;

    PRINT 'Mobility status updated.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateProgramParticipation
    @part_id        INT,
    @payment_status VARCHAR(30),
    @visa_status    VARCHAR(30),
    @travel_status  VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.program_participation WHERE participation_id = @part_id)
    BEGIN RAISERROR('Participation %d is not a program participation.', 16, 1, @part_id); RETURN; END;

    UPDATE dbo.program_participation
    SET payment_status = ISNULL(@payment_status, payment_status),
        visa_status    = ISNULL(@visa_status, visa_status),
        travel_status  = ISNULL(@travel_status, travel_status)
    WHERE participation_id = @part_id;

    PRINT 'Program participation updated.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.RecordCourseEquivalency
    @part_id             INT,
    @host_course_title   VARCHAR(150),
    @host_credits        DECIMAL(4,1),
    @transferred_credits DECIMAL(4,1),
    @giu_course_id       INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.mobility WHERE participation_id = @part_id)
    BEGIN RAISERROR('Participation %d is not a mobility.', 16, 1, @part_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.course WHERE course_id = @giu_course_id)
    BEGIN RAISERROR('GIU course %d does not exist.', 16, 1, @giu_course_id); RETURN; END;
    IF @host_course_title IS NULL OR LTRIM(RTRIM(@host_course_title)) = ''
    BEGIN RAISERROR('The host course title cannot be empty.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.course_equivalency WHERE participation_id = @part_id AND host_course_title = @host_course_title)
    BEGIN RAISERROR('This host course is already recorded for the mobility.', 16, 1); RETURN; END;
    IF @host_credits < 0 OR @transferred_credits < 0
    BEGIN RAISERROR('Credits cannot be negative.', 16, 1); RETURN; END;

    INSERT INTO dbo.course_equivalency (participation_id, host_course_title, host_credits, transferred_credits,
                                        approval_status, giu_course_id)
    VALUES (@part_id, @host_course_title, @host_credits, @transferred_credits, 'Pending', @giu_course_id);

    PRINT 'Course equivalency recorded (pending approval).';
END;
GO

CREATE OR ALTER PROCEDURE dbo.DecideCourseEquivalency
    @part_id           INT,
    @host_course_title VARCHAR(150),
    @approval_status   VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.course_equivalency WHERE participation_id = @part_id AND host_course_title = @host_course_title)
    BEGIN RAISERROR('This course equivalency does not exist.', 16, 1); RETURN; END;
    IF @approval_status NOT IN ('Approved', 'Rejected', 'Pending')
    BEGIN RAISERROR('Approval status must be Approved, Rejected or Pending.', 16, 1); RETURN; END;

    UPDATE dbo.course_equivalency
    SET approval_status = @approval_status
    WHERE participation_id = @part_id AND host_course_title = @host_course_title;

    PRINT 'Course equivalency marked as ' + @approval_status + '.';
END;
GO

CREATE OR ALTER FUNCTION dbo.GetTransferredCredits (@part_id INT)
RETURNS DECIMAL(5,1)
AS
BEGIN
    DECLARE @total DECIMAL(5,1);

    SELECT @total = ISNULL(SUM(transferred_credits), 0)
    FROM dbo.course_equivalency
    WHERE participation_id = @part_id AND approval_status = 'Approved';

    RETURN @total;
END;
GO

CREATE OR ALTER PROCEDURE dbo.LinkFundingToMobility
    @fund_id INT,
    @part_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.funding_opportunity WHERE funding_id = @fund_id)
    BEGIN RAISERROR('Funding opportunity %d does not exist.', 16, 1, @fund_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.mobility WHERE participation_id = @part_id)
    BEGIN RAISERROR('Participation %d is not a mobility.', 16, 1, @part_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.funding_mobility WHERE funding_id = @fund_id AND participation_id = @part_id)
    BEGIN RAISERROR('This funding is already linked to the mobility.', 16, 1); RETURN; END;

    INSERT INTO dbo.funding_mobility (funding_id, participation_id) VALUES (@fund_id, @part_id);

    PRINT 'Funding linked to the mobility.';
END;
GO

CREATE OR ALTER FUNCTION dbo.GetOpportunityFillRates ()
RETURNS TABLE
AS
RETURN
(
    SELECT o.opp_id,
           o.title                                                AS opportunity,
           o.opp_type                                             AS type,
           o.capacity,
           x.accepted                                             AS accepted_applications,
           CAST(x.accepted * 100.0 / o.capacity AS DECIMAL(5,2))  AS fill_percentage
    FROM dbo.opportunity o
    CROSS APPLY (SELECT COUNT(*) AS accepted
                 FROM dbo.application a
                 WHERE a.opp_id = o.opp_id AND a.status = 'Accepted') x
    WHERE o.status = 'Open'
);
GO

CREATE OR ALTER FUNCTION dbo.GetApplicationStatsByType ()
RETURNS TABLE
AS
RETURN
(
    SELECT o.opp_type                                              AS opportunity_type,
           SUM(CASE WHEN a.status = 'Pending'  THEN 1 ELSE 0 END)  AS pending,
           SUM(CASE WHEN a.status = 'Accepted' THEN 1 ELSE 0 END)  AS accepted,
           SUM(CASE WHEN a.status = 'Rejected' THEN 1 ELSE 0 END)  AS rejected
    FROM dbo.opportunity o
    LEFT JOIN dbo.application a ON a.opp_id = o.opp_id
    GROUP BY o.opp_type
);
GO

CREATE OR ALTER PROCEDURE dbo.NotifyUpcomingDeadlines
    @days_ahead INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sent INT;

    IF @days_ahead IS NULL OR @days_ahead < 0
    BEGIN RAISERROR('Days ahead must be 0 or more.', 16, 1); RETURN; END;

    INSERT INTO dbo.notification (message, category, urgency, person_id)
    SELECT 'Reminder: applications for "' + o.title + '" close on '
           + CONVERT(VARCHAR(10), o.app_end, 23) + '.',
           'Deadline',
           CASE WHEN DATEDIFF(DAY, CAST(GETDATE() AS DATE), o.app_end) <= 2 THEN 'High' ELSE 'Medium' END,
           s.person_id
    FROM dbo.opportunity o
    CROSS JOIN dbo.student s
    JOIN dbo.person p ON p.person_id = s.person_id
    WHERE o.status = 'Open'
      AND o.app_end BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, @days_ahead, CAST(GETDATE() AS DATE))
      AND p.account_status = 'Active'
      AND dbo.CheckEligibility(s.person_id, o.opp_id) = 1
      AND NOT EXISTS (SELECT 1 FROM dbo.application a
                      WHERE a.opp_id = o.opp_id AND a.student_id = s.person_id);

    SET @sent = @@ROWCOUNT;

    PRINT CAST(@sent AS VARCHAR(10)) + ' deadline notification(s) sent.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.DeclareResearchInterest
    @academic_id INT,
    @area_id     INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.giu_academic WHERE person_id = @academic_id)
    BEGIN RAISERROR('Person %d is not a GIU academic.', 16, 1, @academic_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.research_area WHERE area_id = @area_id)
    BEGIN RAISERROR('Research area %d does not exist.', 16, 1, @area_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.giu_academic_interest WHERE person_id = @academic_id AND area_id = @area_id)
    BEGIN RAISERROR('This research interest is already declared.', 16, 1); RETURN; END;

    INSERT INTO dbo.giu_academic_interest (person_id, area_id) VALUES (@academic_id, @area_id);

    PRINT 'Research interest declared.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.RemoveResearchInterest
    @academic_id INT,
    @area_id     INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.giu_academic_interest WHERE person_id = @academic_id AND area_id = @area_id)
    BEGIN RAISERROR('This research interest is not declared.', 16, 1); RETURN; END;

    DELETE FROM dbo.giu_academic_interest WHERE person_id = @academic_id AND area_id = @area_id;

    PRINT 'Research interest removed.';
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewSupervisedTopics (@supervisor_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT o.opp_id,
           o.title        AS topic,
           cp.full_name   AS co_supervisor,
           o.capacity,
           (SELECT COUNT(*) FROM dbo.application a WHERE a.opp_id = o.opp_id)                            AS applications,
           (SELECT COUNT(*) FROM dbo.application a WHERE a.opp_id = o.opp_id AND a.status = 'Accepted')  AS accepted_students
    FROM dbo.thesis_topic t
    JOIN dbo.opportunity o  ON o.opp_id = t.opp_id
    LEFT JOIN dbo.person cp ON cp.person_id = t.co_supervisor_id
    WHERE t.supervisor_id = @supervisor_id
);
GO

CREATE OR ALTER FUNCTION dbo.FindPartnerCollaborators (@academic_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT pp.person_id   AS partner_prof_id,
           p.full_name    AS partner_professor,
           u.name         AS partner_university,
           COUNT(*)       AS shared_research_areas
    FROM dbo.giu_academic_interest gi
    JOIN dbo.partner_professor_interest ppi ON ppi.area_id = gi.area_id
    JOIN dbo.partner_professor pp           ON pp.person_id = ppi.person_id
    JOIN dbo.person p                       ON p.person_id = pp.person_id
    JOIN dbo.partner_department pd          ON pd.pdept_id = pp.pdept_id
    JOIN dbo.university u                   ON u.uni_id = pd.uni_id
    WHERE gi.person_id = @academic_id
    GROUP BY pp.person_id, p.full_name, u.name
);
GO

CREATE OR ALTER FUNCTION dbo.FindCoSupervisors (@opp_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (2147483647)
           pp.person_id   AS partner_prof_id,
           p.full_name    AS partner_professor,
           u.name         AS partner_university,
           COUNT(*)       AS shared_research_areas,
           RANK() OVER (ORDER BY COUNT(*) DESC) AS suitability_rank
    FROM dbo.thesis_research_area tra
    JOIN dbo.partner_professor_interest ppi ON ppi.area_id = tra.area_id
    JOIN dbo.partner_professor pp           ON pp.person_id = ppi.person_id
    JOIN dbo.person p                       ON p.person_id = pp.person_id
    JOIN dbo.partner_department pd          ON pd.pdept_id = pp.pdept_id
    JOIN dbo.university u                   ON u.uni_id = pd.uni_id
    WHERE tra.opp_id = @opp_id
    GROUP BY pp.person_id, p.full_name, u.name
    ORDER BY shared_research_areas DESC, p.full_name
);
GO

CREATE OR ALTER FUNCTION dbo.ViewTopicApplicants (@opp_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT a.app_id,
           p.full_name       AS applicant,
           pr.name           AS program,
           s.gpa,
           s.language_level,
           a.status          AS application_status,
           (SELECT COUNT(*)
            FROM dbo.opportunity_skill os
            JOIN dbo.student_skill ss ON ss.skill_id = os.skill_id AND ss.person_id = a.student_id
            WHERE os.opp_id = a.opp_id)  AS required_skills_held
    FROM dbo.application a
    JOIN dbo.thesis_topic t ON t.opp_id = a.opp_id
    JOIN dbo.student s      ON s.person_id = a.student_id
    JOIN dbo.person p       ON p.person_id = a.student_id
    JOIN dbo.program pr     ON pr.program_id = s.program_id
    WHERE a.opp_id = @opp_id
);
GO

CREATE OR ALTER PROCEDURE dbo.EvaluateInterview
    @interview_id INT,
    @outcome      VARCHAR(50),
    @notes        VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.interview WHERE interview_id = @interview_id)
    BEGIN RAISERROR('Interview %d does not exist.', 16, 1, @interview_id); RETURN; END;

    UPDATE dbo.interview
    SET outcome = @outcome, notes = @notes
    WHERE interview_id = @interview_id;

    PRINT 'Interview outcome recorded.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.CreateResearchProject
    @title            VARCHAR(200),
    @description      VARCHAR(1000),
    @start_date       DATE,
    @end_date         DATE,
    @res_agreement_id INT,
    @academic_id      INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @project_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.giu_academic WHERE person_id = @academic_id)
    BEGIN RAISERROR('Person %d is not a GIU academic.', 16, 1, @academic_id); RETURN; END;
    IF @res_agreement_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.research_agreement WHERE agreement_id = @res_agreement_id)
    BEGIN RAISERROR('Agreement %d is not a research agreement.', 16, 1, @res_agreement_id); RETURN; END;
    IF @end_date < @start_date
    BEGIN RAISERROR('The end date cannot be before the start date.', 16, 1); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.research_project (title, description, status, start_date, end_date, research_agreement_id)
        VALUES (@title, @description, 'Active', @start_date, @end_date, @res_agreement_id);
        SET @project_id = SCOPE_IDENTITY();

        INSERT INTO dbo.project_giu_academic (project_id, person_id, [role])
        VALUES (@project_id, @academic_id, 'Principal Investigator');
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Research project created; you are registered as principal investigator.';
    SELECT @project_id AS project_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddProjectArea
    @project_id INT,
    @area_id    INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.research_project WHERE project_id = @project_id)
    BEGIN RAISERROR('Research project %d does not exist.', 16, 1, @project_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.research_area WHERE area_id = @area_id)
    BEGIN RAISERROR('Research area %d does not exist.', 16, 1, @area_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.project_area WHERE project_id = @project_id AND area_id = @area_id)
    BEGIN RAISERROR('The research area is already linked to this project.', 16, 1); RETURN; END;

    INSERT INTO dbo.project_area (project_id, area_id) VALUES (@project_id, @area_id);

    PRINT 'Research area added to the project.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddGIUParticipant
    @academic_id INT,
    @project_id  INT,
    @role        VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.giu_academic WHERE person_id = @academic_id)
    BEGIN RAISERROR('Person %d is not a GIU academic.', 16, 1, @academic_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.research_project WHERE project_id = @project_id)
    BEGIN RAISERROR('Research project %d does not exist.', 16, 1, @project_id); RETURN; END;
    IF @role IS NULL OR LTRIM(RTRIM(@role)) = ''
    BEGIN RAISERROR('The role cannot be empty.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.project_giu_academic WHERE project_id = @project_id AND person_id = @academic_id)
    BEGIN RAISERROR('This academic already takes part in the project.', 16, 1); RETURN; END;

    INSERT INTO dbo.project_giu_academic (project_id, person_id, [role]) VALUES (@project_id, @academic_id, @role);

    PRINT 'GIU academic added to the project.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddProjectDeadline
    @project_id INT,
    @deadline   DATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.research_project WHERE project_id = @project_id)
    BEGIN RAISERROR('Research project %d does not exist.', 16, 1, @project_id); RETURN; END;
    IF @deadline IS NULL
    BEGIN RAISERROR('The deadline cannot be empty.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.project_deadline WHERE project_id = @project_id AND deadline = @deadline)
    BEGIN RAISERROR('This deadline is already recorded.', 16, 1); RETURN; END;

    INSERT INTO dbo.project_deadline (project_id, deadline) VALUES (@project_id, @deadline);

    PRINT 'Project deadline added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.RecordResearchOutput
    @project_id INT,
    @type       VARCHAR(30),
    @title      VARCHAR(200),
    @date       DATE,
    @reference  VARCHAR(200),
    @status     VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @output_id INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.research_project WHERE project_id = @project_id)
    BEGIN RAISERROR('Research project %d does not exist.', 16, 1, @project_id); RETURN; END;
    IF @type NOT IN ('Publication', 'Deliverable', 'Dataset', 'Report')
    BEGIN RAISERROR('Output type must be Publication, Deliverable, Dataset or Report.', 16, 1); RETURN; END;

    INSERT INTO dbo.research_output (output_type, title, output_date, reference, status, project_id)
    VALUES (@type, @title, @date, @reference, @status, @project_id);
    SET @output_id = SCOPE_IDENTITY();

    PRINT 'Research output recorded.';
    SELECT @output_id AS output_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.LinkProjectToFunding
    @project_id INT,
    @fund_id    INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.research_project WHERE project_id = @project_id)
    BEGIN RAISERROR('Research project %d does not exist.', 16, 1, @project_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.funding_opportunity WHERE funding_id = @fund_id)
    BEGIN RAISERROR('Funding opportunity %d does not exist.', 16, 1, @fund_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.project_funding WHERE project_id = @project_id AND funding_id = @fund_id)
    BEGIN RAISERROR('The project already targets this funding opportunity.', 16, 1); RETURN; END;

    INSERT INTO dbo.project_funding (project_id, funding_id) VALUES (@project_id, @fund_id);

    PRINT 'Project linked to the funding opportunity.';
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewProjectOutputs (@project_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (2147483647)
           ro.output_id,
           ro.output_type,
           ro.title,
           ro.output_date,
           ro.reference,
           ro.status
    FROM dbo.research_output ro
    WHERE ro.project_id = @project_id
    ORDER BY ro.output_date, ro.output_id
);
GO

CREATE OR ALTER FUNCTION dbo.GetMyProjectDeadlines (@academic_id INT, @days_ahead INT)
RETURNS TABLE
AS
RETURN
(
    SELECT rp.project_id,
           rp.title                                                AS project,
           pd.deadline,
           DATEDIFF(DAY, CAST(GETDATE() AS DATE), pd.deadline)     AS days_remaining
    FROM dbo.project_giu_academic pga
    JOIN dbo.research_project rp ON rp.project_id = pga.project_id
    JOIN dbo.project_deadline pd ON pd.project_id = rp.project_id
    WHERE pga.person_id = @academic_id
      AND pd.deadline BETWEEN CAST(GETDATE() AS DATE)
                          AND DATEADD(DAY, @days_ahead, CAST(GETDATE() AS DATE))
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyCoordinatedVisits (@coordinator_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT pv.visit_id,
           p.full_name    AS visiting_professor,
           pv.start_date,
           pv.end_date,
           pv.status,
           (SELECT COUNT(*) FROM dbo.agenda_item ai WHERE ai.visit_id = pv.visit_id) AS agenda_items
    FROM dbo.professor_visit pv
    JOIN dbo.person p ON p.person_id = pv.professor_id
    WHERE pv.coordinator_id = @coordinator_id
);
GO

CREATE OR ALTER PROCEDURE dbo.DeclarePartnerInterest
    @partner_prof_id INT,
    @area_id         INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.partner_professor WHERE person_id = @partner_prof_id)
    BEGIN RAISERROR('Person %d is not a partner professor.', 16, 1, @partner_prof_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.research_area WHERE area_id = @area_id)
    BEGIN RAISERROR('Research area %d does not exist.', 16, 1, @area_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.partner_professor_interest WHERE person_id = @partner_prof_id AND area_id = @area_id)
    BEGIN RAISERROR('This research interest is already declared.', 16, 1); RETURN; END;

    INSERT INTO dbo.partner_professor_interest (person_id, area_id) VALUES (@partner_prof_id, @area_id);

    PRINT 'Research interest declared.';
END;
GO

CREATE OR ALTER FUNCTION dbo.FindGIUCollaborators (@partner_prof_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT ga.person_id   AS academic_id,
           p.full_name    AS giu_academic,
           d.name         AS department,
           COUNT(*)       AS shared_research_areas
    FROM dbo.partner_professor_interest ppi
    JOIN dbo.giu_academic_interest gi ON gi.area_id = ppi.area_id
    JOIN dbo.giu_academic ga          ON ga.person_id = gi.person_id
    JOIN dbo.person p                 ON p.person_id = ga.person_id
    JOIN dbo.department d             ON d.dept_id = ga.dept_id
    WHERE ppi.person_id = @partner_prof_id
    GROUP BY ga.person_id, p.full_name, d.name
);
GO

CREATE OR ALTER PROCEDURE dbo.AcceptCoSupervision
    @opp_id           INT,
    @co_supervisor_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @current INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.thesis_topic WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d is not a thesis topic.', 16, 1, @opp_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.partner_professor WHERE person_id = @co_supervisor_id)
    BEGIN RAISERROR('Person %d is not a partner professor.', 16, 1, @co_supervisor_id); RETURN; END;

    SELECT @current = co_supervisor_id FROM dbo.thesis_topic WHERE opp_id = @opp_id;
    IF @current = @co_supervisor_id
    BEGIN RAISERROR('You already co-supervise this thesis topic.', 16, 1); RETURN; END;
    IF @current IS NOT NULL
    BEGIN RAISERROR('This thesis topic already has a co-supervisor.', 16, 1); RETURN; END;

    UPDATE dbo.thesis_topic SET co_supervisor_id = @co_supervisor_id WHERE opp_id = @opp_id;

    PRINT 'Co-supervision accepted.';
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewCoSupervisedTopics (@co_supervisor_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT o.opp_id,
           o.title         AS topic,
           sp.full_name    AS giu_supervisor,
           (SELECT STRING_AGG(sn.full_name, ', ') WITHIN GROUP (ORDER BY sn.full_name)
            FROM dbo.application a
            JOIN dbo.person sn ON sn.person_id = a.student_id
            WHERE a.opp_id = o.opp_id AND a.status = 'Accepted')   AS accepted_students
    FROM dbo.thesis_topic t
    JOIN dbo.opportunity o ON o.opp_id = t.opp_id
    JOIN dbo.person sp     ON sp.person_id = t.supervisor_id
    WHERE t.co_supervisor_id = @co_supervisor_id
);
GO

CREATE OR ALTER PROCEDURE dbo.RequestVisit
    @partner_prof_id INT,
    @agreement_id    INT,
    @host_faculty_id INT,
    @start_date      DATE,
    @end_date        DATE,
    @purpose         VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @visit_id INT, @coordinator_id INT, @agreement_uni INT, @prof_uni INT;

    SELECT @prof_uni = pd.uni_id
    FROM dbo.partner_professor pp
    JOIN dbo.partner_department pd ON pd.pdept_id = pp.pdept_id
    WHERE pp.person_id = @partner_prof_id;
    IF @prof_uni IS NULL
    BEGIN RAISERROR('Person %d is not a partner professor.', 16, 1, @partner_prof_id); RETURN; END;

    SELECT @coordinator_id = coordinator_id, @agreement_uni = partner_uni_id
    FROM dbo.cooperation_agreement WHERE agreement_id = @agreement_id;
    IF @coordinator_id IS NULL
    BEGIN RAISERROR('Agreement %d does not exist.', 16, 1, @agreement_id); RETURN; END;
    IF @agreement_uni <> @prof_uni
    BEGIN RAISERROR('The agreement is not with your university.', 16, 1); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.faculty WHERE faculty_id = @host_faculty_id)
    BEGIN RAISERROR('Faculty %d does not exist.', 16, 1, @host_faculty_id); RETURN; END;
    IF @start_date IS NULL OR @end_date IS NULL OR @end_date < @start_date
    BEGIN RAISERROR('Please give a valid start and end date.', 16, 1); RETURN; END;

    INSERT INTO dbo.professor_visit (start_date, end_date, purpose, status, professor_id, faculty_id,
                                     coordinator_id, agreement_id)
    VALUES (@start_date, @end_date, @purpose, 'Requested', @partner_prof_id, @host_faculty_id,
            @coordinator_id, @agreement_id);
    SET @visit_id = SCOPE_IDENTITY();

    PRINT 'Visit requested; the agreement coordinator will coordinate it.';
    SELECT @visit_id AS visit_id;
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewVisitAgenda (@visit_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (2147483647)
           ai.seq_no,
           ai.activity_type,
           ai.title,
           ai.item_datetime,
           ai.location,
           ai.intended_audience
    FROM dbo.agenda_item ai
    WHERE ai.visit_id = @visit_id
    ORDER BY ai.seq_no
);
GO

CREATE OR ALTER PROCEDURE dbo.JoinResearchProject
    @partner_prof_id INT,
    @project_id      INT,
    @role            VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.partner_professor WHERE person_id = @partner_prof_id)
    BEGIN RAISERROR('Person %d is not a partner professor.', 16, 1, @partner_prof_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.research_project WHERE project_id = @project_id)
    BEGIN RAISERROR('Research project %d does not exist.', 16, 1, @project_id); RETURN; END;
    IF @role IS NULL OR LTRIM(RTRIM(@role)) = ''
    BEGIN RAISERROR('The role cannot be empty.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.project_partner_professor WHERE project_id = @project_id AND person_id = @partner_prof_id)
    BEGIN RAISERROR('You already take part in this project.', 16, 1); RETURN; END;

    INSERT INTO dbo.project_partner_professor (project_id, person_id, [role]) VALUES (@project_id, @partner_prof_id, @role);

    PRINT 'You joined the research project.';
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewMyResearchProjects (@partner_prof_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT rp.project_id,
           rp.title       AS project,
           ppp.[role]     AS my_role,
           rp.status,
           (SELECT STRING_AGG(ra.name, ', ') WITHIN GROUP (ORDER BY ra.name)
            FROM dbo.project_area pa
            JOIN dbo.research_area ra ON ra.area_id = pa.area_id
            WHERE pa.project_id = rp.project_id)                                         AS research_areas,
           (SELECT COUNT(*) FROM dbo.research_output ro WHERE ro.project_id = rp.project_id) AS outputs
    FROM dbo.project_partner_professor ppp
    JOIN dbo.research_project rp ON rp.project_id = ppp.project_id
    WHERE ppp.person_id = @partner_prof_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyUniversityPrograms (@partner_prof_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT d.name          AS department,
           prg.name        AS program,
           prg.degree_level,
           (SELECT STRING_AGG(f.name, ', ') WITHIN GROUP (ORDER BY f.name)
            FROM dbo.partner_program_field ppf
            JOIN dbo.field f ON f.field_id = ppf.field_id
            WHERE ppf.pprog_id = prg.pprog_id)  AS fields
    FROM dbo.partner_professor me
    JOIN dbo.partner_department my_dept ON my_dept.pdept_id = me.pdept_id
    JOIN dbo.partner_department d       ON d.uni_id = my_dept.uni_id
    JOIN dbo.partner_program prg        ON prg.pdept_id = d.pdept_id
    WHERE me.person_id = @partner_prof_id
);
GO

CREATE OR ALTER PROCEDURE dbo.UpdateCompanyProfile
    @person_id    INT,
    @company_name VARCHAR(150),
    @sector       VARCHAR(100),
    @position     VARCHAR(100),
    @location     VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.company_rep WHERE person_id = @person_id)
    BEGIN RAISERROR('Person %d is not a company representative.', 16, 1, @person_id); RETURN; END;

    UPDATE dbo.company_rep
    SET company_name = ISNULL(@company_name, company_name),
        sector       = ISNULL(@sector, sector),
        [position]   = ISNULL(@position, [position]),
        location     = ISNULL(@location, location)
    WHERE person_id = @person_id;

    PRINT 'Company details updated.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.OfferPlacement
    @opp_id            INT,
    @offered_by_rep_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @current INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.opportunity WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d does not exist.', 16, 1, @opp_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.company_rep WHERE person_id = @offered_by_rep_id)
    BEGIN RAISERROR('Person %d is not a company representative.', 16, 1, @offered_by_rep_id); RETURN; END;

    SELECT @current = offered_by_rep FROM dbo.opportunity WHERE opp_id = @opp_id;
    IF @current = @offered_by_rep_id
    BEGIN RAISERROR('You already offer this opportunity as a placement.', 16, 1); RETURN; END;
    IF @current IS NOT NULL
    BEGIN RAISERROR('This opportunity is already offered by another company representative.', 16, 1); RETURN; END;

    UPDATE dbo.opportunity SET offered_by_rep = @offered_by_rep_id WHERE opp_id = @opp_id;

    PRINT 'Opportunity offered as an industry placement.';
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewMyPlacements (@offered_by_rep_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT o.opp_id,
           o.title      AS opportunity,
           o.status,
           o.capacity,
           (SELECT COUNT(*) FROM dbo.application a WHERE a.opp_id = o.opp_id)                            AS applications,
           (SELECT COUNT(*) FROM dbo.application a WHERE a.opp_id = o.opp_id AND a.status = 'Accepted')  AS accepted_students
    FROM dbo.opportunity o
    WHERE o.offered_by_rep = @offered_by_rep_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewPlacementApplicants (@opp_id INT, @offered_by_rep_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT a.app_id,
           p.full_name   AS applicant,
           pr.name       AS program,
           s.gpa,
           (SELECT STRING_AGG(sk.name, ', ') WITHIN GROUP (ORDER BY sk.name)
            FROM dbo.student_skill ss
            JOIN dbo.skill sk ON sk.skill_id = ss.skill_id
            WHERE ss.person_id = a.student_id)   AS skills,
           a.status      AS application_status
    FROM dbo.opportunity o
    JOIN dbo.application a ON a.opp_id = o.opp_id
    JOIN dbo.student s     ON s.person_id = a.student_id
    JOIN dbo.person p      ON p.person_id = a.student_id
    JOIN dbo.program pr    ON pr.program_id = s.program_id
    WHERE o.opp_id = @opp_id
      AND o.offered_by_rep = @offered_by_rep_id
);
GO

CREATE OR ALTER FUNCTION dbo.GetSkillMatch (@student_id INT, @opp_id INT)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @required INT, @held INT;

    SELECT @required = COUNT(*) FROM dbo.opportunity_skill WHERE opp_id = @opp_id;
    IF @required = 0
        RETURN 100.00;

    SELECT @held = COUNT(*)
    FROM dbo.opportunity_skill os
    JOIN dbo.student_skill ss ON ss.skill_id = os.skill_id
    WHERE os.opp_id = @opp_id AND ss.person_id = @student_id;

    RETURN CAST(@held * 100.0 / @required AS DECIMAL(5,2));
END;
GO

CREATE OR ALTER PROCEDURE dbo.ClosePlacement
    @opp_id            INT,
    @offered_by_rep_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.opportunity WHERE opp_id = @opp_id AND offered_by_rep = @offered_by_rep_id)
    BEGIN RAISERROR('Opportunity %d is not one of your placements.', 16, 1, @opp_id); RETURN; END;

    UPDATE dbo.opportunity SET status = 'Closed' WHERE opp_id = @opp_id;

    PRINT 'Placement closed to new applications.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.SubmitThesisTopic
    @provider_id        INT,
    @title              VARCHAR(200),
    @description        VARCHAR(1000),
    @app_open_date      DATE,
    @app_close_date     DATE,
    @capacity           INT,
    @location_mode      VARCHAR(30),
    @agreement_id       INT,
    @expected_outcomes  VARCHAR(500),
    @funding_info       VARCHAR(300),
    @travel_info        VARCHAR(300),
    @accommodation_info VARCHAR(300),
    @supervisor_id      INT,
    @co_supervisor_id   INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @opp_id INT, @provider_type VARCHAR(20);

    SELECT @provider_type = p.person_type
    FROM dbo.topic_provider tp
    JOIN dbo.person p ON p.person_id = tp.person_id
    WHERE tp.person_id = @provider_id;
    IF @provider_type IS NULL
    BEGIN RAISERROR('Person %d is not registered as a topic provider.', 16, 1, @provider_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.giu_academic WHERE person_id = @supervisor_id)
    BEGIN RAISERROR('The supervisor %d must be a GIU academic.', 16, 1, @supervisor_id); RETURN; END;
    IF @co_supervisor_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.partner_professor WHERE person_id = @co_supervisor_id)
    BEGIN RAISERROR('The co-supervisor %d must be a partner professor.', 16, 1, @co_supervisor_id); RETURN; END;
    IF @agreement_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.cooperation_agreement WHERE agreement_id = @agreement_id)
    BEGIN RAISERROR('Agreement %d does not exist.', 16, 1, @agreement_id); RETURN; END;
    IF @capacity IS NULL OR @capacity <= 0
    BEGIN RAISERROR('Capacity must be greater than 0.', 16, 1); RETURN; END;
    IF @app_close_date < @app_open_date
    BEGIN RAISERROR('The closing date cannot be before the opening date.', 16, 1); RETURN; END;
    IF @location_mode IS NOT NULL AND @location_mode NOT IN ('Germany', 'Egypt', 'Hybrid', 'Online')
    BEGIN RAISERROR('Location mode must be Germany, Egypt, Hybrid or Online.', 16, 1); RETURN; END;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.opportunity (title, description, opp_type, status, app_start, app_end, capacity, location_mode, agreement_id)
        VALUES (@title, @description, 'THESIS', 'Open', @app_open_date, @app_close_date, @capacity, @location_mode, @agreement_id);
        SET @opp_id = SCOPE_IDENTITY();

        INSERT INTO dbo.thesis_topic (opp_id, expected_outcomes, funding_info, travel_info, accommodation_info,
                                      supervisor_id, co_supervisor_id,
                                      submitted_by_academic, submitted_by_professor, submitted_by_rep)
        VALUES (@opp_id, @expected_outcomes, @funding_info, @travel_info, @accommodation_info,
                @supervisor_id, @co_supervisor_id,
                CASE WHEN @provider_type = 'GIU_ACADEMIC'      THEN @provider_id END,
                CASE WHEN @provider_type = 'PARTNER_PROFESSOR' THEN @provider_id END,
                CASE WHEN @provider_type = 'COMPANY_REP'       THEN @provider_id END);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    PRINT 'Thesis topic submitted successfully.';
    SELECT @opp_id AS opp_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddThesisArea
    @opp_id  INT,
    @area_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.thesis_topic WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d is not a thesis topic.', 16, 1, @opp_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.research_area WHERE area_id = @area_id)
    BEGIN RAISERROR('Research area %d does not exist.', 16, 1, @area_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.thesis_research_area WHERE opp_id = @opp_id AND area_id = @area_id)
    BEGIN RAISERROR('The thesis topic is already classified under this research area.', 16, 1); RETURN; END;

    INSERT INTO dbo.thesis_research_area (opp_id, area_id) VALUES (@opp_id, @area_id);

    PRINT 'Thesis topic classified under the research area.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateThesisTopic
    @opp_id         INT,
    @description    VARCHAR(1000),
    @capacity       INT,
    @app_close_date DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @accepted INT, @open_date DATE;

    IF NOT EXISTS (SELECT 1 FROM dbo.thesis_topic WHERE opp_id = @opp_id)
    BEGIN RAISERROR('Opportunity %d is not a thesis topic.', 16, 1, @opp_id); RETURN; END;

    SELECT @accepted = COUNT(*) FROM dbo.application WHERE opp_id = @opp_id AND status = 'Accepted';
    IF @capacity IS NOT NULL AND (@capacity <= 0 OR @capacity < @accepted)
    BEGIN RAISERROR('Capacity must be greater than 0 and not below the %d accepted students.', 16, 1, @accepted); RETURN; END;

    SELECT @open_date = app_start FROM dbo.opportunity WHERE opp_id = @opp_id;
    IF @app_close_date IS NOT NULL AND @app_close_date < @open_date
    BEGIN RAISERROR('The closing date cannot be before the opening date.', 16, 1); RETURN; END;

    UPDATE dbo.opportunity
    SET description = ISNULL(@description, description),
        capacity    = ISNULL(@capacity, capacity),
        app_end     = ISNULL(@app_close_date, app_end)
    WHERE opp_id = @opp_id;

    PRINT 'Thesis topic updated.';
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewMySubmittedTopics (@provider_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT o.opp_id,
           o.title        AS topic,
           o.status,
           sp.full_name   AS supervisor,
           cp.full_name   AS co_supervisor,
           (SELECT COUNT(*) FROM dbo.application a WHERE a.opp_id = o.opp_id)                            AS applications,
           (SELECT COUNT(*) FROM dbo.application a WHERE a.opp_id = o.opp_id AND a.status = 'Accepted')  AS accepted_students
    FROM dbo.thesis_topic t
    JOIN dbo.opportunity o  ON o.opp_id = t.opp_id
    JOIN dbo.person sp      ON sp.person_id = t.supervisor_id
    LEFT JOIN dbo.person cp ON cp.person_id = t.co_supervisor_id
    WHERE @provider_id IN (t.submitted_by_academic, t.submitted_by_professor, t.submitted_by_rep)
);
GO

CREATE OR ALTER FUNCTION dbo.ViewTopicsWithoutCoSupervisor ()
RETURNS TABLE
AS
RETURN
(
    SELECT o.opp_id,
           o.title        AS topic,
           pv.full_name   AS provider,
           sp.full_name   AS supervisor,
           (SELECT STRING_AGG(ra.name, ', ') WITHIN GROUP (ORDER BY ra.name)
            FROM dbo.thesis_research_area tra
            JOIN dbo.research_area ra ON ra.area_id = tra.area_id
            WHERE tra.opp_id = t.opp_id)   AS research_areas
    FROM dbo.thesis_topic t
    JOIN dbo.opportunity o  ON o.opp_id = t.opp_id
    JOIN dbo.person sp      ON sp.person_id = t.supervisor_id
    LEFT JOIN dbo.person pv ON pv.person_id = COALESCE(t.submitted_by_academic, t.submitted_by_professor, t.submitted_by_rep)
    WHERE t.co_supervisor_id IS NULL
      AND o.status <> 'Cancelled'
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyProfile (@person_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT p.person_id,
           p.full_name,
           p.email,
           p.phone,
           p.account_status,
           s.student_no,
           s.current_semester,
           s.gpa,
           s.language_level,
           s.stored_cv,
           pr.name         AS program,
           pr.degree_level,
           d.name          AS department,
           f.name          AS faculty
    FROM dbo.student s
    JOIN dbo.person p     ON p.person_id = s.person_id
    JOIN dbo.program pr   ON pr.program_id = s.program_id
    JOIN dbo.department d ON d.dept_id = pr.dept_id
    JOIN dbo.faculty f    ON f.faculty_id = d.faculty_id
    WHERE s.person_id = @person_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyFields (@person_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT f.field_id,
           f.name         AS field,
           f.description
    FROM dbo.student s
    JOIN dbo.program_field pf ON pf.program_id = s.program_id
    JOIN dbo.field f          ON f.field_id = pf.field_id
    WHERE s.person_id = @person_id
);
GO

CREATE OR ALTER PROCEDURE dbo.UpdateStudentProfile
    @person_id        INT,
    @current_semester INT,
    @language_level   VARCHAR(30),
    @cv               VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.student WHERE person_id = @person_id)
    BEGIN RAISERROR('Person %d is not a student.', 16, 1, @person_id); RETURN; END;
    IF @current_semester IS NOT NULL AND @current_semester NOT BETWEEN 1 AND 12
    BEGIN RAISERROR('The current semester must be between 1 and 12.', 16, 1); RETURN; END;

    UPDATE dbo.student
    SET current_semester = ISNULL(@current_semester, current_semester),
        language_level   = ISNULL(@language_level, language_level),
        stored_cv        = ISNULL(@cv, stored_cv)
    WHERE person_id = @person_id;

    PRINT 'Profile updated.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddInterest
    @person_id INT,
    @interest  VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.student WHERE person_id = @person_id)
    BEGIN RAISERROR('Person %d is not a student.', 16, 1, @person_id); RETURN; END;
    IF @interest IS NULL OR LTRIM(RTRIM(@interest)) = ''
    BEGIN RAISERROR('The interest cannot be empty.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.student_interest WHERE person_id = @person_id AND interest = @interest)
    BEGIN RAISERROR('This interest is already recorded.', 16, 1); RETURN; END;

    INSERT INTO dbo.student_interest (person_id, interest) VALUES (@person_id, @interest);

    PRINT 'Interest added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddCompletedCourse
    @student_id INT,
    @course_id  INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.student WHERE person_id = @student_id)
    BEGIN RAISERROR('Person %d is not a student.', 16, 1, @student_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.course WHERE course_id = @course_id)
    BEGIN RAISERROR('Course %d does not exist.', 16, 1, @course_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.student_course WHERE person_id = @student_id AND course_id = @course_id)
    BEGIN RAISERROR('This course is already recorded as completed.', 16, 1); RETURN; END;

    INSERT INTO dbo.student_course (person_id, course_id) VALUES (@student_id, @course_id);

    PRINT 'Completed course recorded.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddMySkill
    @student_id INT,
    @skill_id   INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.student WHERE person_id = @student_id)
    BEGIN RAISERROR('Person %d is not a student.', 16, 1, @student_id); RETURN; END;
    IF NOT EXISTS (SELECT 1 FROM dbo.skill WHERE skill_id = @skill_id)
    BEGIN RAISERROR('Skill %d does not exist.', 16, 1, @skill_id); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.student_skill WHERE person_id = @student_id AND skill_id = @skill_id)
    BEGIN RAISERROR('This skill is already recorded.', 16, 1); RETURN; END;

    INSERT INTO dbo.student_skill (person_id, skill_id) VALUES (@student_id, @skill_id);

    PRINT 'Skill recorded.';
END;
GO

CREATE OR ALTER FUNCTION dbo.BrowseOpenOpportunities (@type VARCHAR(30))
RETURNS TABLE
AS
RETURN
(
    SELECT o.opp_id,
           o.title                              AS opportunity,
           o.opp_type                           AS type,
           o.location_mode,
           o.app_end                            AS closing_date,
           dbo.GetRemainingCapacity(o.opp_id)   AS remaining_seats
    FROM dbo.opportunity o
    WHERE o.status = 'Open'
      AND (o.app_end IS NULL OR o.app_end >= CAST(GETDATE() AS DATE))
      AND (@type IS NULL
           OR o.opp_type = CASE UPPER(@type)
                               WHEN 'THESIS TOPIC'     THEN 'THESIS'
                               WHEN 'SHORT PROGRAM'    THEN 'SHORT'
                               WHEN 'MOBILITY PROGRAM' THEN 'MOBILITY'
                               ELSE UPPER(@type)
                           END)
);
GO

CREATE OR ALTER FUNCTION dbo.ViewOpportunityDetails (@opp_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT o.opp_id,
           o.title,
           o.description,
           o.opp_type,
           o.status,
           o.app_start,
           o.app_end,
           o.capacity,
           dbo.GetRemainingCapacity(o.opp_id) AS remaining_seats,
           o.location_mode,
           o.language_requirement,
           ca.title                            AS agreement,

           t.expected_outcomes,
           t.funding_info,
           t.travel_info,
           t.accommodation_info,
           sup.full_name                       AS supervisor,
           cosup.full_name                     AS co_supervisor,

           sp.duration                         AS short_program_duration,
           sp.location                         AS short_program_location,
           sp.hosting_arrangements,
           spu.name                            AS short_program_host,

           mp.mobility_type,
           mp.duration                         AS mobility_duration,
           msu.name                            AS sending_university,
           mhu.name                            AS host_university,

           (SELECT STRING_AGG(f.name, ', ') WITHIN GROUP (ORDER BY f.name)
            FROM dbo.opportunity_field ofl JOIN dbo.field f ON f.field_id = ofl.field_id
            WHERE ofl.opp_id = o.opp_id)                                   AS fields,
           (SELECT STRING_AGG(pr.name, ', ') WITHIN GROUP (ORDER BY pr.name)
            FROM dbo.opportunity_program op JOIN dbo.program pr ON pr.program_id = op.program_id
            WHERE op.opp_id = o.opp_id)                                    AS eligible_programs,
           (SELECT STRING_AGG(c.course_code + ' ' + c.title, ', ') WITHIN GROUP (ORDER BY c.course_code)
            FROM dbo.opportunity_course oc JOIN dbo.course c ON c.course_id = oc.course_id
            WHERE oc.opp_id = o.opp_id)                                    AS prerequisite_courses,
           (SELECT STRING_AGG(sk.name, ', ') WITHIN GROUP (ORDER BY sk.name)
            FROM dbo.opportunity_skill os JOIN dbo.skill sk ON sk.skill_id = os.skill_id
            WHERE os.opp_id = o.opp_id)                                    AS required_skills
    FROM dbo.opportunity o
    LEFT JOIN dbo.cooperation_agreement ca ON ca.agreement_id = o.agreement_id
    LEFT JOIN dbo.thesis_topic t           ON t.opp_id = o.opp_id
    LEFT JOIN dbo.person sup               ON sup.person_id = t.supervisor_id
    LEFT JOIN dbo.person cosup             ON cosup.person_id = t.co_supervisor_id
    LEFT JOIN dbo.short_program sp         ON sp.opp_id = o.opp_id
    LEFT JOIN dbo.university spu           ON spu.uni_id = sp.host_uni_id
    LEFT JOIN dbo.mobility_program mp      ON mp.opp_id = o.opp_id
    LEFT JOIN dbo.university msu           ON msu.uni_id = mp.sending_uni_id
    LEFT JOIN dbo.university mhu           ON mhu.uni_id = mp.host_uni_id
    WHERE o.opp_id = @opp_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewEligibleOpportunities (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT o.opp_id,
           o.title                              AS opportunity,
           o.opp_type                           AS type,
           o.location_mode,
           o.app_end                            AS closing_date,
           dbo.GetRemainingCapacity(o.opp_id)   AS remaining_seats
    FROM dbo.opportunity o
    WHERE o.status = 'Open'
      AND (o.app_end IS NULL OR o.app_end >= CAST(GETDATE() AS DATE))
      AND dbo.CheckEligibility(@student_id, o.opp_id) = 1
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMissingRequirements (@student_id INT, @opp_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT 'Course'                         AS requirement_type,
           c.course_code + ' ' + c.title    AS missing_requirement
    FROM dbo.opportunity_course oc
    JOIN dbo.course c ON c.course_id = oc.course_id
    WHERE oc.opp_id = @opp_id
      AND NOT EXISTS (SELECT 1 FROM dbo.student_course sc
                      WHERE sc.person_id = @student_id AND sc.course_id = oc.course_id)
    UNION ALL
    SELECT 'Skill', sk.name
    FROM dbo.opportunity_skill os
    JOIN dbo.skill sk ON sk.skill_id = os.skill_id
    WHERE os.opp_id = @opp_id
      AND NOT EXISTS (SELECT 1 FROM dbo.student_skill ss
                      WHERE ss.person_id = @student_id AND ss.skill_id = os.skill_id)
);
GO

CREATE OR ALTER FUNCTION dbo.RecommendThesisTopics (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (2147483647)
           x.opp_id,
           x.topic,
           x.matching_fields,
           x.matching_skills,
           x.matching_fields + x.matching_skills                         AS match_score,
           RANK() OVER (ORDER BY x.matching_fields + x.matching_skills DESC) AS recommendation_rank
    FROM (
        SELECT o.opp_id,
               o.title AS topic,
               (SELECT COUNT(*)
                FROM (SELECT ofl.field_id FROM dbo.opportunity_field ofl WHERE ofl.opp_id = o.opp_id
                      UNION
                      SELECT ra.field_id FROM dbo.thesis_research_area tra
                      JOIN dbo.research_area ra ON ra.area_id = tra.area_id
                      WHERE tra.opp_id = o.opp_id) tf
                WHERE tf.field_id IN (SELECT pf.field_id
                                      FROM dbo.student s
                                      JOIN dbo.program_field pf ON pf.program_id = s.program_id
                                      WHERE s.person_id = @student_id))    AS matching_fields,
               (SELECT COUNT(*)
                FROM dbo.opportunity_skill os
                JOIN dbo.student_skill ss ON ss.skill_id = os.skill_id AND ss.person_id = @student_id
                WHERE os.opp_id = o.opp_id)                                AS matching_skills
        FROM dbo.opportunity o
        JOIN dbo.thesis_topic t ON t.opp_id = o.opp_id
        WHERE o.status = 'Open'
          AND (o.app_end IS NULL OR o.app_end >= CAST(GETDATE() AS DATE))
    ) x
    WHERE x.matching_fields + x.matching_skills > 0
    ORDER BY match_score DESC, x.topic
);
GO

CREATE OR ALTER PROCEDURE dbo.SubmitApplication
    @student_id INT,
    @opp_id     INT,
    @info       VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @app_id INT, @status VARCHAR(30), @open DATE, @close DATE;

    IF NOT EXISTS (SELECT 1 FROM dbo.student s JOIN dbo.person p ON p.person_id = s.person_id
                   WHERE s.person_id = @student_id AND p.account_status = 'Active')
    BEGIN RAISERROR('Person %d is not an active student.', 16, 1, @student_id); RETURN; END;

    SELECT @status = status, @open = app_start, @close = app_end FROM dbo.opportunity WHERE opp_id = @opp_id;
    IF @status IS NULL
    BEGIN RAISERROR('Opportunity %d does not exist.', 16, 1, @opp_id); RETURN; END;
    IF @status <> 'Open'
       OR (@open  IS NOT NULL AND CAST(GETDATE() AS DATE) < @open)
       OR (@close IS NOT NULL AND CAST(GETDATE() AS DATE) > @close)
    BEGIN RAISERROR('This opportunity is not open for applications.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.application WHERE student_id = @student_id AND opp_id = @opp_id)
    BEGIN RAISERROR('You have already applied to this opportunity.', 16, 1); RETURN; END;
    IF dbo.CheckEligibility(@student_id, @opp_id) = 0
    BEGIN RAISERROR('You do not meet the eligibility requirements of this opportunity.', 16, 1); RETURN; END;

    INSERT INTO dbo.application (app_date, status, app_specific_info, student_id, opp_id)
    VALUES (CAST(GETDATE() AS DATE), 'Pending', @info, @student_id, @opp_id);
    SET @app_id = SCOPE_IDENTITY();

    PRINT 'Application submitted successfully.';
    SELECT @app_id AS app_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.UploadApplicationDocument
    @app_id   INT,
    @doc_type VARCHAR(50),
    @file_ref VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.application WHERE app_id = @app_id)
    BEGIN RAISERROR('Application %d does not exist.', 16, 1, @app_id); RETURN; END;
    IF @doc_type NOT IN ('CV', 'Transcript', 'Motivation Letter', 'Language Certificate', 'Other')
    BEGIN RAISERROR('Document type must be CV, Transcript, Motivation Letter, Language Certificate or Other.', 16, 1); RETURN; END;
    IF @file_ref IS NULL OR LTRIM(RTRIM(@file_ref)) = ''
    BEGIN RAISERROR('The file reference cannot be empty.', 16, 1); RETURN; END;

    IF EXISTS (SELECT 1 FROM dbo.application_document WHERE app_id = @app_id AND document_type = @doc_type)
    BEGIN
        UPDATE dbo.application_document
        SET file_reference = @file_ref, upload_date = CAST(GETDATE() AS DATE)
        WHERE app_id = @app_id AND document_type = @doc_type;
        PRINT 'Document replaced.';
    END
    ELSE
    BEGIN
        INSERT INTO dbo.application_document (app_id, document_type, file_reference, upload_date)
        VALUES (@app_id, @doc_type, @file_ref, CAST(GETDATE() AS DATE));
        PRINT 'Document uploaded.';
    END;
END;
GO

CREATE OR ALTER PROCEDURE dbo.WithdrawApplication
    @app_id     INT,
    @student_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @status VARCHAR(20);

    SELECT @status = status FROM dbo.application WHERE app_id = @app_id AND student_id = @student_id;
    IF @status IS NULL
    BEGIN RAISERROR('Application %d is not one of your applications.', 16, 1, @app_id); RETURN; END;
    IF @status <> 'Pending'
    BEGIN RAISERROR('Only pending applications can be withdrawn.', 16, 1); RETURN; END;

    UPDATE dbo.application
    SET status = 'Withdrawn', decision_date = CAST(GETDATE() AS DATE)
    WHERE app_id = @app_id;

    PRINT 'Application withdrawn.';
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewMyApplications (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT a.app_id,
           o.title        AS opportunity,
           o.opp_type     AS type,
           a.app_date,
           a.status,
           a.decision_date,
           (SELECT MIN(i.interview_date)
            FROM dbo.interview i
            WHERE i.app_id = a.app_id
              AND i.interview_date >= CAST(GETDATE() AS DATE))   AS next_interview
    FROM dbo.application a
    JOIN dbo.opportunity o ON o.opp_id = a.opp_id
    WHERE a.student_id = @student_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyInterviews (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT i.interview_id,
           o.title          AS opportunity,
           i.interview_date,
           i.interview_time,
           i.location_mode  AS mode,
           i.outcome,
           CASE WHEN i.interview_date >= CAST(GETDATE() AS DATE) THEN 'Upcoming' ELSE 'Past' END AS timing
    FROM dbo.interview i
    JOIN dbo.application a ON a.app_id = i.app_id
    JOIN dbo.opportunity o ON o.opp_id = a.opp_id
    WHERE a.student_id = @student_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyParticipations (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT pa.participation_id,
           o.title                 AS opportunity,
           pa.participation_type,
           pa.start_date,
           pa.end_date,
           pa.overall_status       AS current_status
    FROM dbo.participation pa
    JOIN dbo.application a ON a.app_id = pa.app_id
    JOIN dbo.opportunity o ON o.opp_id = a.opp_id
    WHERE a.student_id = @student_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyCourseEquivalencies (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT ce.participation_id,
           ce.host_course_title          AS host_course,
           ce.host_credits,
           c.course_code + ' ' + c.title AS giu_course,
           ce.transferred_credits,
           ce.approval_status
    FROM dbo.course_equivalency ce
    JOIN dbo.participation pa ON pa.participation_id = ce.participation_id
    JOIN dbo.application a    ON a.app_id = pa.app_id
    JOIN dbo.course c         ON c.course_id = ce.giu_course_id
    WHERE a.student_id = @student_id
);
GO

CREATE OR ALTER FUNCTION dbo.BrowseFunding (@type VARCHAR(30))
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (2147483647)
           fo.funding_id,
           fo.name,
           fo.agency,
           fo.funding_type,
           fo.amount,
           fo.deadline,
           fo.eligibility_conditions
    FROM dbo.funding_opportunity fo
    WHERE fo.status = 'Open'
      AND (fo.deadline IS NULL OR fo.deadline >= CAST(GETDATE() AS DATE))
      AND (@type IS NULL OR fo.funding_type = @type)
    ORDER BY CASE WHEN fo.deadline IS NULL THEN 1 ELSE 0 END, fo.deadline
);
GO

CREATE OR ALTER PROCEDURE dbo.NotifyApplicationStatus
    @app_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @student_id INT, @status VARCHAR(20), @title VARCHAR(200), @message VARCHAR(500);

    SELECT @student_id = a.student_id, @status = a.status, @title = o.title
    FROM dbo.application a
    JOIN dbo.opportunity o ON o.opp_id = a.opp_id
    WHERE a.app_id = @app_id;
    IF @student_id IS NULL
    BEGIN RAISERROR('Application %d does not exist.', 16, 1, @app_id); RETURN; END;

    SET @message = 'Your application ' + CAST(@app_id AS VARCHAR(10)) + ' for "' + @title
                 + '" is now ' + @status + '.';

    INSERT INTO dbo.notification (message, category, urgency, person_id)
    VALUES (@message, 'Status Change',
            CASE WHEN @status IN ('Accepted', 'Rejected') THEN 'High' ELSE 'Medium' END,
            @student_id);

    PRINT @message;
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewMyNotifications (@recipient_id INT, @unread_only BIT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (2147483647)
           n.notification_id,
           n.created_at   AS [timestamp],
           n.category,
           n.urgency,
           n.message,
           n.read_status
    FROM dbo.notification n
    WHERE n.person_id = @recipient_id
      AND (ISNULL(@unread_only, 0) = 0 OR n.read_status = 0)
    ORDER BY n.created_at DESC, n.notification_id DESC
);
GO

CREATE OR ALTER FUNCTION dbo.GetUnreadCount (@recipient_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @unread INT;

    SELECT @unread = COUNT(*)
    FROM dbo.notification
    WHERE person_id = @recipient_id AND read_status = 0;

    RETURN @unread;
END;
GO

CREATE OR ALTER PROCEDURE dbo.MarkNotificationRead
    @notif_id     INT,
    @recipient_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.notification WHERE notification_id = @notif_id AND person_id = @recipient_id)
    BEGIN RAISERROR('Notification %d is not one of your notifications.', 16, 1, @notif_id); RETURN; END;

    UPDATE dbo.notification SET read_status = 1 WHERE notification_id = @notif_id;

    PRINT 'Notification marked as read.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.MarkAllNotificationsRead
    @recipient_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @updated INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.person WHERE person_id = @recipient_id)
    BEGIN RAISERROR('Person %d does not exist.', 16, 1, @recipient_id); RETURN; END;

    UPDATE dbo.notification SET read_status = 1 WHERE person_id = @recipient_id AND read_status = 0;
    SET @updated = @@ROWCOUNT;

    PRINT CAST(@updated AS VARCHAR(10)) + ' notification(s) marked as read.';
END;
GO

USE GIUConnect;
GO

IF OBJECT_ID('dbo.system_admin', 'U') IS NULL
CREATE TABLE dbo.system_admin (
    admin_id         INT IDENTITY(1,1) PRIMARY KEY,
    full_name        VARCHAR(150) NOT NULL,
    email            VARCHAR(150) NOT NULL UNIQUE,
    phone            VARCHAR(30),
    job_title        VARCHAR(100),
    password_hash    VARCHAR(200) NOT NULL,
    profile_picture  VARCHAR(300),
    created_at       DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

IF OBJECT_ID('dbo.user_account', 'U') IS NULL
CREATE TABLE dbo.user_account (
    person_id        INT PRIMARY KEY REFERENCES dbo.person(person_id) ON DELETE CASCADE,
    password_hash    VARCHAR(200) NOT NULL,
    profile_picture  VARCHAR(300)
);
GO

CREATE OR ALTER PROCEDURE dbo.RegisterSystemAdmin
    @full_name     VARCHAR(150),
    @email         VARCHAR(150),
    @phone         VARCHAR(30),
    @job_title     VARCHAR(100),
    @password_hash VARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @admin_id INT;

    IF @full_name IS NULL OR LTRIM(RTRIM(@full_name)) = ''
    BEGIN RAISERROR('The full name cannot be empty.', 16, 1); RETURN; END;
    IF @email IS NULL OR @email NOT LIKE '%_@_%._%'
    BEGIN RAISERROR('Please enter a valid email address.', 16, 1); RETURN; END;
    IF EXISTS (SELECT 1 FROM dbo.system_admin WHERE email = @email)
       OR EXISTS (SELECT 1 FROM dbo.person WHERE email = @email)
    BEGIN RAISERROR('The email %s is already used by another account.', 16, 1, @email); RETURN; END;
    IF @password_hash IS NULL OR @password_hash = ''
    BEGIN RAISERROR('The password cannot be empty.', 16, 1); RETURN; END;

    INSERT INTO dbo.system_admin (full_name, email, phone, job_title, password_hash)
    VALUES (@full_name, @email, @phone, @job_title, @password_hash);
    SET @admin_id = SCOPE_IDENTITY();

    PRINT 'System Admin account registered successfully.';
    SELECT @admin_id AS admin_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.GetLoginInfo
    @email VARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM dbo.system_admin WHERE email = @email)
        SELECT 'ADMIN'              AS account_kind,
               admin_id             AS account_id,
               full_name,
               password_hash,
               'Active'             AS account_status,
               'SYSTEM_ADMIN'       AS person_type,
               CAST(0 AS BIT)       AS is_topic_provider,
               profile_picture
        FROM dbo.system_admin
        WHERE email = @email;
    ELSE
        SELECT 'PERSON'             AS account_kind,
               p.person_id          AS account_id,
               p.full_name,
               ua.password_hash,
               p.account_status,
               p.person_type,
               CAST(CASE WHEN tp.person_id IS NULL THEN 0 ELSE 1 END AS BIT) AS is_topic_provider,
               ua.profile_picture
        FROM dbo.person p
        LEFT JOIN dbo.user_account ua   ON ua.person_id = p.person_id
        LEFT JOIN dbo.topic_provider tp ON tp.person_id = p.person_id
        WHERE p.email = @email;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SetAccountPassword
    @person_id     INT,
    @password_hash VARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.person WHERE person_id = @person_id)
    BEGIN RAISERROR('Person %d does not exist.', 16, 1, @person_id); RETURN; END;
    IF @password_hash IS NULL OR @password_hash = ''
    BEGIN RAISERROR('The password cannot be empty.', 16, 1); RETURN; END;

    IF EXISTS (SELECT 1 FROM dbo.user_account WHERE person_id = @person_id)
        UPDATE dbo.user_account SET password_hash = @password_hash WHERE person_id = @person_id;
    ELSE
        INSERT INTO dbo.user_account (person_id, password_hash) VALUES (@person_id, @password_hash);

    PRINT 'Login password saved.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.SetProfilePicture
    @account_kind VARCHAR(10),
    @account_id   INT,
    @picture_path VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;

    IF @account_kind = 'ADMIN'
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.system_admin WHERE admin_id = @account_id)
        BEGIN RAISERROR('Admin account %d does not exist.', 16, 1, @account_id); RETURN; END;
        UPDATE dbo.system_admin SET profile_picture = @picture_path WHERE admin_id = @account_id;
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.user_account WHERE person_id = @account_id)
        BEGIN RAISERROR('Person %d has no login account.', 16, 1, @account_id); RETURN; END;
        UPDATE dbo.user_account SET profile_picture = @picture_path WHERE person_id = @account_id;
    END;

    PRINT 'Profile picture updated.';
END;
GO

USE GIUConnect;
GO

SET NOCOUNT ON;

DECLARE @today DATE = CAST(GETDATE() AS DATE);
DECLARE @ago30 DATE = DATEADD(DAY, -30, @today),
        @in10  DATE = DATEADD(DAY, 10, @today),
        @in30  DATE = DATEADD(DAY, 30, @today),
        @in60  DATE = DATEADD(DAY, 60, @today),
        @in365 DATE = DATEADD(DAY, 365, @today);
DECLARE @lecture_time DATETIME = DATEADD(HOUR, 10, CAST(DATEADD(DAY, 11, @today) AS DATETIME));

DECLARE @fac INT, @dept INT, @prog INT, @fcs INT, @ml INT, @dbarea INT, @py INT, @sqlskill INT,
        @c1 INT, @c2 INT, @giu INT, @ulm INT, @ulm_dept INT, @acad INT, @prof INT, @rep INT,
        @s1 INT, @s2 INT, @interviewer INT, @mob INT, @res INT, @short INT, @mprog INT, @thesis INT,
        @app1 INT, @app2 INT, @app3 INT, @app4 INT, @intv INT, @part2 INT, @part4 INT,
        @fund INT, @visit INT, @proj INT, @notif INT;

PRINT '=== 1. System Admin ===';

EXEC dbo.AddFaculty 'Informatics and Computer Science', 'Faculty of Informatics and Computer Science';
SELECT @fac = faculty_id FROM dbo.faculty WHERE name = 'Informatics and Computer Science';

EXEC dbo.AddDepartment 'Computer Science', 'Computer Science department', @fac;
SELECT @dept = dept_id FROM dbo.department WHERE name = 'Computer Science';

EXEC dbo.AddProgram 'Business Informatics', 'Bachelor', 140, 'Bachelor in Business Informatics', @dept;
SELECT @prog = program_id FROM dbo.program WHERE name = 'Business Informatics';

EXEC dbo.AddField 'Computer Science', 'Computing and information systems';
SELECT @fcs = field_id FROM dbo.field WHERE name = 'Computer Science';
EXEC dbo.ClassifyProgram @prog, @fcs;

EXEC dbo.AddResearchArea 'Machine Learning', 'Learning from data', @fcs;
EXEC dbo.AddResearchArea 'Databases', 'Data management', @fcs;
SELECT @ml = area_id FROM dbo.research_area WHERE name = 'Machine Learning';
SELECT @dbarea = area_id FROM dbo.research_area WHERE name = 'Databases';

EXEC dbo.AddSkill 'Python', 'Programming', 'Python programming';
EXEC dbo.AddSkill 'SQL', 'Data', 'Relational databases and SQL';
SELECT @py = skill_id FROM dbo.skill WHERE name = 'Python';
SELECT @sqlskill = skill_id FROM dbo.skill WHERE name = 'SQL';

EXEC dbo.AddCourse 'CSEN501', 'Databases I', 6, 5, @prog;
EXEC dbo.AddCourse 'CSEN601', 'Databases II', 6, 6, @prog;
SELECT @c1 = course_id FROM dbo.course WHERE course_code = 'CSEN501';
SELECT @c2 = course_id FROM dbo.course WHERE course_code = 'CSEN601';
EXEC dbo.AddPrerequisite @c2, @c1;

INSERT INTO dbo.university (name, country, city, description, uni_type)
VALUES ('German International University', 'Egypt', 'New Administrative Capital', 'Home university', 'GIU');
SET @giu = SCOPE_IDENTITY();
INSERT INTO dbo.giu (uni_id) VALUES (@giu);

EXEC dbo.AddPartnerUniversity 'Ulm University', 'Germany', 'Ulm', 'Partner in Baden-Wuerttemberg', 'Active', 'international@uni-ulm.de';
SELECT @ulm = uni_id FROM dbo.university WHERE name = 'Ulm University';
EXEC dbo.AddPartnerDepartment 'Institute of Databases', 'Databases and information systems', @ulm;
SELECT @ulm_dept = pdept_id FROM dbo.partner_department WHERE name = 'Institute of Databases';
EXEC dbo.AddPartnerProgram 'MSc Computer Science', 'Master', 'Master programme', @ulm_dept, @fcs;

EXEC dbo.AddGIUAcademic 'Dr. Mona Hassan', 'mona.hassan@giu-uni.de', '01000000001', 'Associate Professor', @dept;
EXEC dbo.AddPartnerProfessor 'Prof. Klaus Weber', 'k.weber@uni-ulm.de', '+49 731 500', 'Prof. Dr.', @ulm_dept;
EXEC dbo.AddCompanyRep 'Sara Adel', 'sara.adel@acme.com', '01000000002', 'ACME Software', 'IT', 'HR Manager', 'Cairo';
EXEC dbo.AddStudent 'Omar Ali', 'omar.ali@student.giu-uni.de', '01000000003', '10001', 5, 1.30, 'B2', 'cv/omar.pdf', @prog;
EXEC dbo.AddStudent 'Nour Samir', 'nour.samir@student.giu-uni.de', '01000000004', '10002', 5, 2.10, 'B1', 'cv/nour.pdf', @prog;
SELECT @acad = person_id FROM dbo.person WHERE email = 'mona.hassan@giu-uni.de';
SELECT @prof = person_id FROM dbo.person WHERE email = 'k.weber@uni-ulm.de';
SELECT @rep  = person_id FROM dbo.person WHERE email = 'sara.adel@acme.com';
SELECT @s1   = person_id FROM dbo.person WHERE email = 'omar.ali@student.giu-uni.de';
SELECT @s2   = person_id FROM dbo.person WHERE email = 'nour.samir@student.giu-uni.de';

EXEC dbo.UpdatePersonContact @s1, 'omar.ali@student.giu-uni.de', '01000000099';
EXEC dbo.UpdateAccountStatus @s2, 'Active';
EXEC dbo.RegisterTopicProvider @acad;
EXEC dbo.RegisterInterviewer @acad, 'Thesis committee member';
SELECT @interviewer = interviewer_id FROM dbo.interviewer WHERE person_id = @acad;
EXEC dbo.SendNotification @s1, 'Welcome to GIU Germany Connect!', 'Approval', 'Low';

PRINT '=== 2. Cooperation Coordinator ===';

EXEC dbo.CreateMobilityAgreement 'GIU-Ulm Exchange', 'Student exchange', @ago30, @in365, @ulm, @acad,
     'One semester exchange', 'Not offered', 4, 'Tuition waived at host';
SELECT @mob = agreement_id FROM dbo.cooperation_agreement WHERE title = 'GIU-Ulm Exchange';
EXEC dbo.AddAgreementProgram @mob, @prog;
EXEC dbo.AddAgreementSemester @mob, 'Winter semester';

EXEC dbo.CreateResearchAgreement 'GIU-Ulm Research', 'Joint research in data science', @ago30, @in365, @ulm, @acad,
     'Shared intellectual property', 'DAAD funding';
SELECT @res = agreement_id FROM dbo.cooperation_agreement WHERE title = 'GIU-Ulm Research';
EXEC dbo.AddAgreementResearchArea @res, @ml;

EXEC dbo.CreateGeneralMoU 'GIU-Ulm MoU', 'General cooperation', @ago30, @in10, @ulm, @acad,
     'Long-term cooperation', 'Teaching and research', 'Renewed automatically for 2 years';
EXEC dbo.UpdateAgreementStatus @mob, 'Active';

PRINT '=== 3. Program Coordinator, 7. Topic Provider ===';

EXEC dbo.CreateShortProgram 'Ulm Summer School', 'Two-week summer school on data science', @ago30, @in30, 10,
     'Germany', @mob, '2 weeks', 'Ulm', 'Student dormitory', @ulm;
SELECT @short = opp_id FROM dbo.opportunity WHERE title = 'Ulm Summer School';

EXEC dbo.CreateMobilityProgram 'Ulm Exchange Semester', 'Winter exchange semester in Ulm', @ago30, @in10, 2,
     'Germany', @mob, 'Exchange', '1 semester', @giu, @ulm;
SELECT @mprog = opp_id FROM dbo.opportunity WHERE title = 'Ulm Exchange Semester';

EXEC dbo.AddOpportunityField @short, @fcs;
EXEC dbo.AddEligibleProgram @mprog, @prog;
EXEC dbo.AddOpportunityPrerequisite @mprog, @c1;
EXEC dbo.AddRequiredSkill @short, @py;
EXEC dbo.AddLanguageRequirement @short, 'English B2';
EXEC dbo.AddRelevantDate @short, @in60;
EXEC dbo.UpdateOpportunityStatus @short, 'Open';

EXEC dbo.SubmitThesisTopic @acad, 'ML for Course Recommendation', 'Recommend courses with machine learning',
     @ago30, @in30, 1, 'Hybrid', @res, 'Working prototype', 'DAAD scholarship', 'Travel covered',
     'Dormitory in Ulm', @acad, NULL;
SELECT @thesis = opp_id FROM dbo.opportunity WHERE title = 'ML for Course Recommendation';
EXEC dbo.AddThesisArea @thesis, @ml;
EXEC dbo.AddRequiredSkill @thesis, @py;
EXEC dbo.UpdateThesisTopic @thesis, NULL, 1, @in30;

PRINT '=== 4./5. GIU Academic and Partner Professor ===';

EXEC dbo.DeclareResearchInterest @acad, @ml;
EXEC dbo.DeclareResearchInterest @acad, @dbarea;
EXEC dbo.RemoveResearchInterest @acad, @dbarea;
EXEC dbo.DeclarePartnerInterest @prof, @ml;
EXEC dbo.AcceptCoSupervision @thesis, @prof;

PRINT '=== 8. Student ===';

EXEC dbo.AddCompletedCourse @s1, @c1;
EXEC dbo.AddMySkill @s1, @py;
EXEC dbo.AddMySkill @s1, @sqlskill;
EXEC dbo.AddMySkill @s2, @py;
EXEC dbo.AddInterest @s1, 'Artificial Intelligence';
EXEC dbo.UpdateStudentProfile @s1, 6, 'C1', NULL;

EXEC dbo.SubmitApplication @s1, @thesis, 'Very motivated for this topic';
EXEC dbo.SubmitApplication @s1, @short, 'I would like to join the summer school';
EXEC dbo.SubmitApplication @s2, @thesis, 'Interested in machine learning';
EXEC dbo.SubmitApplication @s1, @mprog, 'Exchange semester application';
SELECT @app1 = app_id FROM dbo.application WHERE student_id = @s1 AND opp_id = @thesis;
SELECT @app2 = app_id FROM dbo.application WHERE student_id = @s1 AND opp_id = @short;
SELECT @app3 = app_id FROM dbo.application WHERE student_id = @s2 AND opp_id = @thesis;
SELECT @app4 = app_id FROM dbo.application WHERE student_id = @s1 AND opp_id = @mprog;

EXEC dbo.UploadApplicationDocument @app1, 'CV', 'docs/omar_cv.pdf';
EXEC dbo.UploadApplicationDocument @app1, 'Transcript', 'docs/omar_transcript.pdf';

PRINT '=== Interviews, decisions and participations ===';

EXEC dbo.ScheduleInterview @app1, @in10, '10:00', 'Online';
SELECT @intv = MAX(interview_id) FROM dbo.interview WHERE app_id = @app1;
EXEC dbo.AssignInterviewer @intv, @interviewer;
EXEC dbo.EvaluateInterview @intv, 'Passed', 'Strong candidate';

EXEC dbo.DecideApplication @app1, 'Accepted';
EXEC dbo.NotifyApplicationStatus @app1;

EXEC dbo.DecideApplication @app2, 'Accepted';
EXEC dbo.CreateParticipation @app2, @in30, @in60;
SELECT @part2 = participation_id FROM dbo.participation WHERE app_id = @app2;
EXEC dbo.UpdateProgramParticipation @part2, 'Paid', 'Approved', 'Booked';

EXEC dbo.DecideApplication @app4, 'Accepted';
EXEC dbo.CreateParticipation @app4, @in60, @in365;
SELECT @part4 = participation_id FROM dbo.participation WHERE app_id = @app4;
EXEC dbo.UpdateMobilityStatus @part4, 'Visa approved', NULL, NULL, NULL;
EXEC dbo.RecordCourseEquivalency @part4, 'Datenbanksysteme', 6.0, 6.0, @c2;
EXEC dbo.DecideCourseEquivalency @part4, 'Datenbanksysteme', 'Approved';

INSERT INTO dbo.funding_opportunity (name, agency, funding_type, amount, deadline, eligibility_conditions, status)
VALUES ('DAAD Exchange Scholarship', 'DAAD', 'Scholarship', 1200.00, @in30, 'GIU students with GPA <= 2.0', 'Open');
SET @fund = SCOPE_IDENTITY();
EXEC dbo.LinkFundingToMobility @fund, @part4;

PRINT '=== Visits and research ===';

EXEC dbo.ScheduleProfessorVisit @prof, @fac, @acad, @mob, @in10, @in30, 'Guest lectures', 'Flight booked', 'Hotel near campus';
SELECT @visit = MAX(visit_id) FROM dbo.professor_visit WHERE professor_id = @prof;
EXEC dbo.AddAgendaItem @visit, 'Lecture', 'Guest lecture on query optimisation', @lecture_time, 'Room A1', 'Students';
EXEC dbo.AddAgendaItem @visit, 'Meeting', 'Meeting with the thesis committee', NULL, 'Office 201', 'Academics';
EXEC dbo.NotifyVisitAgenda @visit;
EXEC dbo.UpdateVisitStatus @visit, 'Confirmed';
EXEC dbo.AddVisitOutcome @visit, 'Joint paper planned';
EXEC dbo.RequestVisit @prof, @res, @fac, @in30, @in60, 'Research stay';

EXEC dbo.CreateResearchProject 'Joint ML Lab', 'Joint machine learning lab', @today, @in365, @res, @acad;
SELECT @proj = project_id FROM dbo.research_project WHERE title = 'Joint ML Lab';
EXEC dbo.AddProjectArea @proj, @ml;
EXEC dbo.AddProjectDeadline @proj, @in10;
EXEC dbo.JoinResearchProject @prof, @proj, 'Co-investigator';
EXEC dbo.AddGIUAcademic 'Dr. Youssef Kamal', 'youssef.kamal@giu-uni.de', '01000000005', 'Assistant Professor', @dept;
DECLARE @acad2 INT;
SELECT @acad2 = person_id FROM dbo.person WHERE email = 'youssef.kamal@giu-uni.de';
EXEC dbo.AddGIUParticipant @acad2, @proj, 'Researcher';
EXEC dbo.RecordResearchOutput @proj, 'Publication', 'Course recommendation with ML', @today, 'doi:10.0000/demo', 'Submitted';
EXEC dbo.LinkProjectToFunding @proj, @fund;

PRINT '=== 6. Company Representative, 9. Notifications ===';

EXEC dbo.OfferPlacement @short, @rep;
EXEC dbo.UpdateCompanyProfile @rep, NULL, NULL, 'Talent Lead', NULL;
EXEC dbo.NotifyUpcomingDeadlines 30;
SELECT @notif = MIN(notification_id) FROM dbo.notification WHERE person_id = @s1;
EXEC dbo.MarkNotificationRead @notif, @s1;
EXEC dbo.MarkAllNotificationsRead @s2;

PRINT '=== Milestone 3 logins ===';

EXEC dbo.RegisterSystemAdmin 'Portal Admin', 'admin@giu-uni.de', '01000000000', 'System Administrator',
     'PBKDF2$100000$Z2l1LWFkbWluLXNhbHQxNg==$eUT4jQ+bvjNO7AvJt/Og+585SFlGRBJ2jUQVNpIVVLk=';
EXEC dbo.RegisterTopicProvider @rep;
INSERT INTO dbo.user_account (person_id, password_hash)
SELECT p.person_id, 'PBKDF2$100000$Z2l1LXBlcnNvbi1zYWx0MQ==$4r4SbcZfXKSUl00uaPVvxtlq2KVWvQcqG5C4fn9F9Q4='
FROM dbo.person p
WHERE NOT EXISTS (SELECT 1 FROM dbo.user_account ua WHERE ua.person_id = p.person_id);
PRINT '=== Sample data finished ===';
GO
