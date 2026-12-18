USE [COMP2001_ATheodorou];


GO
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT  INTO CW2.USER_PROFILE (
        Username,
        AuthEmail,
        Email
    )
    VALUES                        (N'CW2_Trigger_Test_One', N'trigger.one@example.com', N'trigger.one@example.com'),
                                  (N'CW2_Trigger_Test_Two', N'trigger.two@example.com', N'trigger.two@example.com');
    SELECT   profile.UserID,
             profile.Username,
             log.UsernameAtCreation,
             log.EmailAtCreation,
             log.LoggedAt
    FROM     CW2.USER_PROFILE AS profile
             LEFT OUTER JOIN
             CW2.USER_CREATION_LOG AS log
             ON log.OriginalUserID = profile.UserID
    WHERE    profile.AuthEmail IN (N'trigger.one@example.com', N'trigger.two@example.com')
    ORDER BY profile.UserID;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK;
    THROW;
END CATCH


GO
SELECT (SELECT COUNT(*)
        FROM   CW2.USER_PROFILE
        WHERE  AuthEmail IN (N'trigger.one@example.com', N'trigger.two@example.com')) AS TestProfilesRemaining,
       (SELECT COUNT(*)
        FROM   CW2.USER_CREATION_LOG
        WHERE  UsernameAtCreation IN (N'CW2_Trigger_Test_One', N'CW2_Trigger_Test_Two')) AS TestLogsRemaining;