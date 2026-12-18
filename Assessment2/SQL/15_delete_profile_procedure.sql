USE [COMP2001_ATheodorou];


GO
CREATE OR ALTER PROCEDURE CW2.usp_DeleteUserProfile
@UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE CW2.USER_ACTIVITY_PREFERENCE
        WHERE  UserID = @UserID;
        DELETE CW2.USER_SAVED_TRAIL
        WHERE  UserID = @UserID;
        DELETE CW2.USER_CREATION_LOG
        WHERE  OriginalUserID = @UserID;
        DELETE CW2.USER_PROFILE
        WHERE  UserID = @UserID;
        IF @@ROWCOUNT = 0
            THROW 50001, 'Profile not found.', 1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END


GO
-- Test using a temporary profile and associated records.
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT  INTO CW2.USER_PROFILE (
        Username,
        AuthEmail
    )
    VALUES                        (N'CW2_Delete_Test', N'cw2.delete.test@example.com');
    DECLARE @TestUserID AS INT = CAST (SCOPE_IDENTITY() AS INT);
    INSERT INTO CW2.USER_ACTIVITY_PREFERENCE (
        UserID,
        ActivityTypeID
    )
    SELECT @TestUserID,
           ActivityTypeID
    FROM   CW2.ACTIVITY_TYPE
    WHERE  ActivityName = N'Walking';
    INSERT  INTO CW2.USER_SAVED_TRAIL (
        UserID,
        TrailID
    )
    VALUES                            (@TestUserID, 101);
    SELECT N'Before delete' AS TestStage,
           (SELECT COUNT(*)
            FROM   CW2.USER_PROFILE
            WHERE  UserID = @TestUserID) AS Profiles,
           (SELECT COUNT(*)
            FROM   CW2.USER_ACTIVITY_PREFERENCE
            WHERE  UserID = @TestUserID) AS Preferences,
           (SELECT COUNT(*)
            FROM   CW2.USER_SAVED_TRAIL
            WHERE  UserID = @TestUserID) AS SavedTrails,
           (SELECT COUNT(*)
            FROM   CW2.USER_CREATION_LOG
            WHERE  OriginalUserID = @TestUserID) AS LogEntries;
    EXECUTE CW2.usp_DeleteUserProfile @UserID = @TestUserID;
    SELECT N'After delete' AS TestStage,
           (SELECT COUNT(*)
            FROM   CW2.USER_PROFILE
            WHERE  UserID = @TestUserID) AS Profiles,
           (SELECT COUNT(*)
            FROM   CW2.USER_ACTIVITY_PREFERENCE
            WHERE  UserID = @TestUserID) AS Preferences,
           (SELECT COUNT(*)
            FROM   CW2.USER_SAVED_TRAIL
            WHERE  UserID = @TestUserID) AS SavedTrails,
           (SELECT COUNT(*)
            FROM   CW2.USER_CREATION_LOG
            WHERE  OriginalUserID = @TestUserID) AS LogEntries;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK;
    THROW;
END CATCH