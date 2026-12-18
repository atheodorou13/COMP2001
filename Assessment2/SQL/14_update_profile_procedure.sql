USE [COMP2001_ATheodorou];


GO
CREATE OR ALTER PROCEDURE CW2.usp_UpdateUserProfile
@UserID INT, @Username NVARCHAR (50), @FirstName NVARCHAR (100)=NULL, @LastName NVARCHAR (100)=NULL, @AboutMe NVARCHAR (1000)=NULL, @LocationID INT=NULL, @Email NVARCHAR (254)=NULL, @PhoneNumber NVARCHAR (25)=NULL, @HeightCm DECIMAL (5, 2)=NULL, @WeightKg DECIMAL (6, 2)=NULL, @DateOfBirth DATE=NULL, @UnitPreference NVARCHAR (8)=NULL, @ActivityTimePreference NVARCHAR (5)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE CW2.USER_PROFILE
    SET    Username               = @Username,
           FirstName              = @FirstName,
           LastName               = @LastName,
           AboutMe                = @AboutMe,
           LocationID             = @LocationID,
           Email                  = @Email,
           PhoneNumber            = @PhoneNumber,
           HeightCm               = @HeightCm,
           WeightKg               = @WeightKg,
           DateOfBirth            = @DateOfBirth,
           UnitPreference         = @UnitPreference,
           ActivityTimePreference = @ActivityTimePreference
    WHERE  UserID = @UserID;
    IF @@ROWCOUNT = 0
        THROW 50001, 'Profile not found.', 1;
END


GO
-- Test: show the original profile.
SELECT N'Before' AS TestStage,
       Username,
       LocationID,
       UnitPreference
FROM   CW2.USER_PROFILE
WHERE  UserID = 1;

BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @ExeterLocationID AS INT = (SELECT LocationID
                                        FROM   CW2.LOCATION
                                        WHERE  City = N'Exeter'
                                               AND Region = N'Devon'
                                               AND Country = N'United Kingdom');
    EXECUTE CW2.usp_UpdateUserProfile @UserID = 1, @Username = N'Grace_Update_Test', @FirstName = N'Grace', @LastName = N'Hopper', @LocationID = @ExeterLocationID, @Email = N'grace@plymouth.ac.uk', @UnitPreference = N'Metric', @ActivityTimePreference = N'Pace';
    SELECT N'After update' AS TestStage,
           Username,
           LocationID,
           UnitPreference
    FROM   CW2.USER_PROFILE
    WHERE  UserID = 1;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK;
    THROW;
END CATCH


GO
SELECT N'After rollback' AS TestStage,
       Username,
       LocationID,
       UnitPreference
FROM   CW2.USER_PROFILE
WHERE  UserID = 1;