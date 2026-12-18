USE [COMP2001_ATheodorou];


GO
IF SCHEMA_ID(N'CW2') IS NULL
    EXECUTE (N'CREATE SCHEMA CW2');


GO
SELECT name AS SchemaName
FROM   sys.schemas
WHERE  name = 'CW2';