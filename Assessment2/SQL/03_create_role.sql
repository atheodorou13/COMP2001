USE [COMP2001_ATheodorou];


GO
CREATE TABLE CW2.ROLE (
    RoleID   TINYINT       NOT NULL,
    RoleName NVARCHAR (30) COLLATE Latin1_General_100_CI_AS_SC NOT NULL,
    CONSTRAINT PK_ROLE PRIMARY KEY (RoleID),
    CONSTRAINT UQ_ROLE_RoleName UNIQUE (RoleName),
    CONSTRAINT CK_ROLE_RoleName_NotBlank CHECK (LEN(LTRIM(RTRIM(RoleName))) > 0)
);


GO
INSERT  INTO CW2.ROLE (
    RoleID,
    RoleName
)
VALUES                (1, N'General User'),
                      (2, N'Administrator');


GO
SELECT   RoleID,
         RoleName
FROM     CW2.ROLE
ORDER BY RoleID;