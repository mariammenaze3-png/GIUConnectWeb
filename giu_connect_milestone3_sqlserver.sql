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
