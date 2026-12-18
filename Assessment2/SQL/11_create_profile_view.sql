USE [COMP2001_ATheodorou];


GO
CREATE OR ALTER VIEW CW2.vw_UserProfile
AS
SELECT profile.UserID,
       profile.Username,
       profile.AuthEmail,
       profile.FirstName,
       profile.LastName,
       profile.AboutMe,
       profile.LocationID,
       location.City,
       location.Region,
       location.Country,
       profile.Email,
       profile.PhoneNumber,
       profile.HeightCm,
       profile.WeightKg,
       profile.DateOfBirth,
       profile.UnitPreference,
       profile.ActivityTimePreference,
       profile.RoleID,
       role.RoleName,
       activity.ActivityTypeID,
       activity.ActivityName
FROM   CW2.USER_PROFILE AS profile
       INNER JOIN
       CW2.ROLE AS role
       ON profile.RoleID = role.RoleID
       LEFT OUTER JOIN
       CW2.LOCATION AS location
       ON profile.LocationID = location.LocationID
       LEFT OUTER JOIN
       CW2.USER_ACTIVITY_PREFERENCE AS preference
       ON profile.UserID = preference.UserID
       LEFT OUTER JOIN
       CW2.ACTIVITY_TYPE AS activity
       ON preference.ActivityTypeID = activity.ActivityTypeID;


GO
SELECT   UserID,
         Username,
         City,
         RoleName,
         ActivityName
FROM     CW2.vw_UserProfile
ORDER BY UserID, ActivityTypeID;

SELECT   UserID,
         Username,
         City,
         ActivityName
FROM     CW2.vw_UserProfile
WHERE    AuthEmail = N'grace@plymouth.ac.uk'
ORDER BY ActivityTypeID;