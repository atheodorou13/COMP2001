USE [COMP2001_ATheodorou];


GO
IF OBJECT_ID(N'CW2.ACTIVITY_TYPE', N'U') IS NULL
    BEGIN
        CREATE TABLE CW2.ACTIVITY_TYPE (
            ActivityTypeID INT           IDENTITY (1, 1) NOT NULL,
            ActivityName   NVARCHAR (50) COLLATE Latin1_General_100_CI_AS_SC NOT NULL,
            CONSTRAINT PK_ACTIVITY_TYPE PRIMARY KEY (ActivityTypeID),
            CONSTRAINT UQ_ACTIVITY_TYPE_ActivityName UNIQUE (ActivityName),
            CONSTRAINT CK_ACTIVITY_TYPE_ActivityName_NotBlank CHECK (LEN(LTRIM(RTRIM(ActivityName))) > 0)
        );
    END


GO
INSERT INTO CW2.ACTIVITY_TYPE (
    ActivityName
)
SELECT seed.ActivityName
FROM   (VALUES (N'Walking'), (N'Running'), (N'Cycling'), (N'Hiking'), (N'Snow Skiing'), (N'Swimming')) AS seed(ActivityName)
WHERE  NOT EXISTS (SELECT 1
                   FROM   CW2.ACTIVITY_TYPE AS existing
                   WHERE  existing.ActivityName = seed.ActivityName);


GO
SELECT   ActivityTypeID,
         ActivityName
FROM     CW2.ACTIVITY_TYPE
ORDER BY ActivityTypeID;