USE [COMP2001_ATheodorou];


GO
CREATE TABLE CW2.USER_SAVED_TRAIL (
    UserID  INT           NOT NULL,
    TrailID INT           NOT NULL,
    SavedAt DATETIME2 (3) CONSTRAINT DF_USER_SAVED_TRAIL_SavedAt DEFAULT SYSUTCDATETIME() NOT NULL,
    CONSTRAINT PK_USER_SAVED_TRAIL PRIMARY KEY (UserID, TrailID),
    CONSTRAINT FK_USER_SAVED_TRAIL_USER FOREIGN KEY (UserID) REFERENCES CW2.USER_PROFILE (UserID),
    CONSTRAINT CK_USER_SAVED_TRAIL_TrailID CHECK (TrailID > 0)
);


GO
INSERT INTO CW2.USER_SAVED_TRAIL (
    UserID,
    TrailID
)
SELECT profile.UserID,
       seed.TrailID
FROM   (VALUES (N'grace@plymouth.ac.uk', 101), (N'grace@plymouth.ac.uk', 102), (N'tim@plymouth.ac.uk', 102), (N'tim@plymouth.ac.uk', 103), (N'ada@plymouth.ac.uk', 101), (N'ada@plymouth.ac.uk', 103)) AS seed(AuthEmail, TrailID)
       INNER JOIN
       CW2.USER_PROFILE AS profile
       ON profile.AuthEmail = seed.AuthEmail
WHERE  NOT EXISTS (SELECT 1
                   FROM   CW2.USER_SAVED_TRAIL AS existing
                   WHERE  existing.UserID = profile.UserID
                          AND existing.TrailID = seed.TrailID);


GO
SELECT   saved.UserID,
         profile.Username,
         saved.TrailID,
         saved.SavedAt
FROM     CW2.USER_SAVED_TRAIL AS saved
         INNER JOIN
         CW2.USER_PROFILE AS profile
         ON saved.UserID = profile.UserID
ORDER BY saved.UserID, saved.TrailID;