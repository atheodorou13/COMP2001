USE [COMP2001_ATheodorou];


GO
CREATE TABLE CW2.USER_ACTIVITY_PREFERENCE (
    UserID         INT NOT NULL,
    ActivityTypeID INT NOT NULL,
    CONSTRAINT PK_USER_ACTIVITY_PREFERENCE PRIMARY KEY (UserID, ActivityTypeID),
    CONSTRAINT FK_USER_ACTIVITY_PREFERENCE_USER FOREIGN KEY (UserID) REFERENCES CW2.USER_PROFILE (UserID),
    CONSTRAINT FK_USER_ACTIVITY_PREFERENCE_ACTIVITY FOREIGN KEY (ActivityTypeID) REFERENCES CW2.ACTIVITY_TYPE (ActivityTypeID)
);


GO
INSERT INTO CW2.USER_ACTIVITY_PREFERENCE (
    UserID,
    ActivityTypeID
)
SELECT profile.UserID,
       activity.ActivityTypeID
FROM   (VALUES (N'grace@plymouth.ac.uk', N'Walking'), (N'grace@plymouth.ac.uk', N'Hiking'), (N'tim@plymouth.ac.uk', N'Running'), (N'tim@plymouth.ac.uk', N'Cycling'), (N'ada@plymouth.ac.uk', N'Walking'), (N'ada@plymouth.ac.uk', N'Swimming')) AS seed(AuthEmail, ActivityName)
       INNER JOIN
       CW2.USER_PROFILE AS profile
       ON profile.AuthEmail = seed.AuthEmail
       INNER JOIN
       CW2.ACTIVITY_TYPE AS activity
       ON activity.ActivityName = seed.ActivityName
WHERE  NOT EXISTS (SELECT 1
                   FROM   CW2.USER_ACTIVITY_PREFERENCE AS existing
                   WHERE  existing.UserID = profile.UserID
                          AND existing.ActivityTypeID = activity.ActivityTypeID);


GO
SELECT   preference.UserID,
         profile.Username,
         preference.ActivityTypeID,
         activity.ActivityName
FROM     CW2.USER_ACTIVITY_PREFERENCE AS preference
         INNER JOIN
         CW2.USER_PROFILE AS profile
         ON preference.UserID = profile.UserID
         INNER JOIN
         CW2.ACTIVITY_TYPE AS activity
         ON preference.ActivityTypeID = activity.ActivityTypeID
ORDER BY preference.UserID, preference.ActivityTypeID;