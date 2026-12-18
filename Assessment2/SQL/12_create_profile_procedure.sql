USE [COMP2001_ATheodorou];


GO
CREATE OR ALTER PROCEDURE CW2.usp_CreateUserProfile
@Username NVARCHAR (50), @AuthEmail NVARCHAR (254)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    INSERT  INTO CW2.USER_PROFILE (
        Username,
        AuthEmail
    )
    VALUES                        (@Username, @AuthEmail);
    SELECT CAST (SCOPE_IDENTITY() AS INT) AS NewUserID;
END


GO
-- Test with a temporary profile.
BEGIN TRY
    BEGIN TRANSACTION;
    EXECUTE CW2.usp_CreateUserProfile @Username = N'CW2_Create_Test', @AuthEmail = N'cw2.create.test@example.com';
    SELECT UserID,
           Username,
           RoleName,
           City,
           ActivityName
    FROM   CW2.vw_UserProfile
    WHERE  AuthEmail = N'cw2.create.test@example.com';
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK;
    THROW;
END CATCH


GO
SELECT COUNT(*) AS TestProfilesRemaining
FROM   CW2.USER_PROFILE
WHERE  AuthEmail = N'cw2.create.test@example.com';