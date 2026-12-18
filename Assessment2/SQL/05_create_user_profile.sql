USE [COMP2001_ATheodorou];


GO
CREATE TABLE CW2.USER_PROFILE (
    UserID                 INT             IDENTITY (1, 1) NOT NULL,
    Username               NVARCHAR (50)   COLLATE Latin1_General_100_CI_AS_SC NOT NULL,
    AuthEmail              NVARCHAR (254)  COLLATE Latin1_General_100_CI_AS_SC NOT NULL,
    FirstName              NVARCHAR (100)  NULL,
    LastName               NVARCHAR (100)  NULL,
    AboutMe                NVARCHAR (1000) NULL,
    LocationID             INT             NULL,
    Email                  NVARCHAR (254)  COLLATE Latin1_General_100_CI_AS_SC NULL,
    PhoneNumber            NVARCHAR (25)   NULL,
    HeightCm               DECIMAL (5, 2)  NULL,
    WeightKg               DECIMAL (6, 2)  NULL,
    DateOfBirth            DATE            NULL,
    UnitPreference         NVARCHAR (8)    NULL,
    ActivityTimePreference NVARCHAR (5)    NULL,
    RoleID                 TINYINT         CONSTRAINT DF_USER_PROFILE_RoleID DEFAULT (1) NOT NULL,
    CONSTRAINT PK_USER_PROFILE PRIMARY KEY (UserID),
    CONSTRAINT UQ_USER_PROFILE_Username UNIQUE (Username),
    CONSTRAINT UQ_USER_PROFILE_AuthEmail UNIQUE (AuthEmail),
    CONSTRAINT FK_USER_PROFILE_LOCATION FOREIGN KEY (LocationID) REFERENCES CW2.LOCATION (LocationID),
    CONSTRAINT FK_USER_PROFILE_ROLE FOREIGN KEY (RoleID) REFERENCES CW2.ROLE (RoleID),
    CONSTRAINT CK_USER_PROFILE_Username_NotBlank CHECK (LEN(LTRIM(RTRIM(Username))) > 0),
    CONSTRAINT CK_USER_PROFILE_AuthEmail_NotBlank CHECK (LEN(LTRIM(RTRIM(AuthEmail))) > 0),
    CONSTRAINT CK_USER_PROFILE_HeightCm CHECK (HeightCm > 0),
    CONSTRAINT CK_USER_PROFILE_WeightKg CHECK (WeightKg > 0),
    CONSTRAINT CK_USER_PROFILE_DateOfBirth CHECK (DateOfBirth <= CONVERT (DATE, SYSUTCDATETIME())),
    CONSTRAINT CK_USER_PROFILE_UnitPreference CHECK (UnitPreference IN (N'Metric', N'Imperial')),
    CONSTRAINT CK_USER_PROFILE_ActivityTimePreference CHECK (ActivityTimePreference IN (N'Speed', N'Pace'))
);


GO
CREATE UNIQUE INDEX UX_USER_PROFILE_Email
    ON CW2.USER_PROFILE(Email) WHERE Email IS NOT NULL;


GO
SELECT *
FROM   CW2.USER_PROFILE;