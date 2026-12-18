USE [COMP2001_ATheodorou];


GO
INSERT INTO CW2.USER_PROFILE (
    Username,
    AuthEmail,
    FirstName,
    LastName,
    Email,
    LocationID,
    RoleID
)
SELECT seed.Username,
       seed.AuthEmail,
       seed.FirstName,
       seed.LastName,
       seed.AuthEmail,
       location.LocationID,
       seed.RoleID
FROM   (VALUES (N'Grace Hopper', N'grace@plymouth.ac.uk', N'Grace', N'Hopper', N'Plymouth', N'Devon', 1), (N'Tim Berners-Lee', N'tim@plymouth.ac.uk', N'Tim', N'Berners-Lee', N'London', N'Greater London', 2), (N'Ada Lovelace', N'ada@plymouth.ac.uk', N'Ada', N'Lovelace', N'Exeter', N'Devon', 1)) AS seed(Username, AuthEmail, FirstName, LastName, City, Region, RoleID)
       INNER JOIN
       CW2.LOCATION AS location
       ON location.City = seed.City
          AND location.Region = seed.Region
          AND location.Country = N'United Kingdom'
WHERE  NOT EXISTS (SELECT 1
                   FROM   CW2.USER_PROFILE AS existing
                   WHERE  existing.AuthEmail = seed.AuthEmail);


GO
SELECT   profile.UserID,
         profile.Username,
         profile.AuthEmail,
         role.RoleName,
         location.City
FROM     CW2.USER_PROFILE AS profile
         INNER JOIN
         CW2.ROLE AS role
         ON profile.RoleID = role.RoleID
         LEFT OUTER JOIN
         CW2.LOCATION AS location
         ON profile.LocationID = location.LocationID
ORDER BY profile.UserID;