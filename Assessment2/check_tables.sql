USE [COMP2001_ATheodorou];
GO

SELECT
    s.name AS SchemaName,
    t.name AS TableName
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
WHERE s.name IN ('CW1', 'CW2')
ORDER BY s.name, t.name;