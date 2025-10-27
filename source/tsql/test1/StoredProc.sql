CREATE PROCEDURE [dbo].[sp_Load_Entity_Data]
  ( @job_id         bigint
    ,@effective_date datetime2
    ,@lastrun        datetime2 = NULL
    ,@IsFullSourceLoad tinyint = 0
  )
AS

DECLARE @PROCESS_ID bigint
DECLARE @CurrentDateTime datetime = GETDATE();

-- Log process start
EXEC [DataWarehouse].[dbo].[START_PROCESS] 
     @JOB_ID = @JOB_ID
   , @PROCESS_EFFECTIVE_DATE = @effective_date
   , @TASK_NAME = 'Task_loader'
   , @SCHEMA_REF = 'ETL'
   , @TABLE_REF = 'ENTITY'
   , @PROCESS_ID = @PROCESS_ID OUT;

EXEC [DataWarehouse].[dbo].[ADD_EVENT]  
     @PROCESS_ID = @PROCESS_ID
   , @EVENT_SEVERITY_CD = 'NOTE'
   , @EVENT_TYPE_CD = 'TASK_START'
   , @EVENT_MESSAGE = 'Start loading Entity table';

-- Merge data
MERGE [schema1].[Entity] AS target
USING (
    SELECT DISTINCT
        [EntityId]
        ,[RequestId]
        ,[EntityTypeId]
        ,[ReferenceNumber]
        ,[FirstName]
        ,[LastName]
        ,[Email]
        ,[StatusId]
        ,[CreatedDate]
        ,[ModifiedDate]
    FROM [schema1].[stg_Entity]
) AS source
ON target.[EntityId] = source.[EntityId]
   AND target.[DWPurgedDateTime] IS NULL

WHEN MATCHED AND EXISTS (
    SELECT 
        source.[EntityId]
        ,source.[RequestId]
        ,source.[EntityTypeId]
        ,source.[ReferenceNumber]
        ,source.[FirstName]
        ,source.[LastName]
        ,source.[Email]
        ,source.[StatusId]
        ,source.[CreatedDate]
        ,source.[ModifiedDate]
    EXCEPT
    SELECT 
        target.[EntityId]
        ,target.[RequestId]
        ,target.[EntityTypeId]
        ,target.[ReferenceNumber]
        ,target.[FirstName]
        ,target.[LastName]
        ,target.[Email]
        ,target.[StatusId]
        ,target.[CreatedDate]
        ,target.[ModifiedDate]
)
THEN UPDATE SET
    target.[RequestId] = source.[RequestId]
    ,target.[EntityTypeId] = source.[EntityTypeId]
    ,target.[ReferenceNumber] = source.[ReferenceNumber]
    ,target.[FirstName] = source.[FirstName]
    ,target.[LastName] = source.[LastName]
    ,target.[Email] = source.[Email]
    ,target.[StatusId] = source.[StatusId]
    ,target.[CreatedDate] = source.[CreatedDate]
    ,target.[ModifiedDate] = source.[ModifiedDate]
    ,target.[DWModifiedDateTime] = @CurrentDateTime

WHEN NOT MATCHED THEN
INSERT (
    [EntityId]
    ,[RequestId]
    ,[EntityTypeId]
    ,[ReferenceNumber]
    ,[FirstName]
    ,[LastName]
    ,[Email]
    ,[StatusId]
    ,[CreatedDate]
    ,[ModifiedDate]
    ,[DWCreatedDateTime]
)
VALUES (
    source.[EntityId]
    ,source.[RequestId]
    ,source.[EntityTypeId]
    ,source.[ReferenceNumber]
    ,source.[FirstName]
    ,source.[LastName]
    ,source.[Email]
    ,source.[StatusId]
    ,source.[CreatedDate]
    ,source.[ModifiedDate]
    ,@CurrentDateTime
)

WHEN NOT MATCHED BY SOURCE 
    AND @IsFullSourceLoad = 1 
    AND target.[DWPurgedDateTime] IS NULL
THEN UPDATE SET 
    target.[DWPurgedDateTime] = @CurrentDateTime;

GO