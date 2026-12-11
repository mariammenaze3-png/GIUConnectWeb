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
