USE [COMP2001_ATheodorou];


GO
CREATE TABLE CW2.LOCATION (
    LocationID INT            IDENTITY (1, 1) NOT NULL,
    City       NVARCHAR (100) NOT NULL,
    Region     NVARCHAR (100) NULL,
    Country    NVARCHAR (100) NOT NULL,
    CONSTRAINT PK_LOCATION PRIMARY KEY (LocationID),
    CONSTRAINT UQ_LOCATION_City_Region_Country UNIQUE (City, Region, Country),
    CONSTRAINT CK_LOCATION_City_NotBlank CHECK (LEN(LTRIM(RTRIM(City))) > 0),
    CONSTRAINT CK_LOCATION_Region_NotBlank CHECK (Region IS NULL
                                                  OR LEN(LTRIM(RTRIM(Region))) > 0),
    CONSTRAINT CK_LOCATION_Country_NotBlank CHECK (LEN(LTRIM(RTRIM(Country))) > 0)
);


GO
INSERT  INTO CW2.LOCATION (
    City,
    Region,
    Country
)
VALUES                    (N'Plymouth', N'Devon', N'United Kingdom'),
                          (N'Exeter', N'Devon', N'United Kingdom'),
                          (N'London', N'Greater London', N'United Kingdom');


GO
SELECT   *
FROM     CW2.LOCATION
ORDER BY LocationID;