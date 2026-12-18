USE [COMP2001_ATheodorou];


GO
CREATE OR ALTER PROCEDURE CW2.usp_ReadUserProfile
@UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1
                   FROM   CW2.USER_PROFILE
                   WHERE  UserID = @UserID)
        THROW 50001, 'Profile not found.', 1;
    SELECT   *
    FROM     CW2.vw_UserProfile
    WHERE    UserID = @UserID
    ORDER BY ActivityTypeID;
    SELECT   TrailID,
             SavedAt
    FROM     CW2.USER_SAVED_TRAIL
    WHERE    UserID = @UserID
    ORDER BY TrailID;
END


GO
EXECUTE CW2.usp_ReadUserProfile @UserID = 1;