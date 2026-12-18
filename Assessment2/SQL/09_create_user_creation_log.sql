USE [COMP2001_ATheodorou];


GO
CREATE TABLE CW2.USER_CREATION_LOG (
    LogID              BIGINT         IDENTITY (1, 1) NOT NULL,
    OriginalUserID     INT            NOT NULL,
    UsernameAtCreation NVARCHAR (50)  NOT NULL,
    EmailAtCreation    NVARCHAR (254) NULL,
    LoggedAt           DATETIME2 (3)  CONSTRAINT DF_USER_CREATION_LOG_LoggedAt DEFAULT SYSUTCDATETIME() NOT NULL,
    CONSTRAINT PK_USER_CREATION_LOG PRIMARY KEY (LogID),
    CONSTRAINT CK_USER_CREATION_LOG_OriginalUserID CHECK (OriginalUserID > 0)
);


GO
CREATE OR ALTER TRIGGER CW2.trg_LogUserCreation
    ON CW2.USER_PROFILE
    AFTER INSERT
    AS BEGIN
           SET NOCOUNT ON;
           INSERT INTO CW2.USER_CREATION_LOG (
               OriginalUserID,
               UsernameAtCreation,
               EmailAtCreation
           )
           SELECT inserted.UserID,
                  inserted.Username,
                  inserted.Email
           FROM   inserted;
       END


GO
SELECT   *
FROM     CW2.USER_CREATION_LOG
ORDER BY LogID;