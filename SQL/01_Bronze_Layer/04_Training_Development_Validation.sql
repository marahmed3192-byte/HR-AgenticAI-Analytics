/*
    Project : HR AgenticAI – HR Analytics & Decision Support System
    Layer   : Bronze
    Dataset : Training & Development
    Purpose : Data profiling and validation queries on Bronze-layer records.

    Notes:
    - These scripts inspect the raw Bronze tables; they do not perform data ingestion.
    - Review query results before applying any transformations in the Silver layer.
    - Run against the HR_AgenticAI database.
*/

USE HR_AgenticAI;
GO

SELECT * FROM bronze.training_and_development_data

SELECT COLUMN_NAME,
       DATA_TYPE,
       CHARACTER_MAXIMUM_LENGTH,
       IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bronze'
AND TABLE_NAME = 'training_and_development_data'
ORDER BY ORDINAL_POSITION;

---Task 1 – Record Uniqueness and Referential Integrity
---Business scenario: HR wants to understand training participation and ensure that all training records belong to employees registered in the organisation.

---Business requirements:
---Identify the total number of training records.
---Identify the number of unique employees who participated in training.
---Identify the number of missing employee IDs.
---Identify training records belonging to employees who do not exist in the employee master dataset.
SELECT 
    COUNT(*) AS Total_Training_Records,
    COUNT(DISTINCT Employee_ID) AS Unique_Employees,
    COUNT(*) - COUNT(Employee_ID) AS Missing_Employee_IDs
FROM bronze.training_and_development_data;

SELECT t.Employee_ID, e.EmpID 
FROM bronze.training_and_development_data t
LEFT JOIN bronze.employee_data e
on t.Employee_ID=e.EmpID
where e.EmpID is null

--Task 2 – Missing Values and Date Consistency
--Business scenario: HR wants to ensure that training records are complete and that employees attended training after joining the organisation.

--Part A – Missing values

--Calculate the missing-value count for each column:
--Column	Datatype
--Training_Date	DATE
--Training_Program_Name	NVARCHAR
--Training_Type	NVARCHAR
--Training_Outcome	NVARCHAR
--Location	NVARCHAR
--Trainer	NVARCHAR
--Training_Duration_Days	TINYINT
--Training_Cost	FLOAT

--Part B – Date consistency

--Identify training records where:
--- Training date is earlier than the employee's joining date.
--- Training date is in the future.
-- TASK 2 - PART A: Missing Values Validation

SELECT
    COUNT(*) - COUNT(Training_Date) 
        AS Missing_Training_Date,

    COUNT(*) - COUNT(Training_Duration_Days) 
        AS Missing_Training_Duration,

    COUNT(*) - COUNT(Training_Cost) 
        AS Missing_Training_Cost,

    SUM(CASE WHEN Training_Program_Name IS NULL 
        OR TRIM(Training_Program_Name) = ''
        THEN 1 ELSE 0 END) AS Missing_Training_Program_Name,

    SUM(CASE WHEN Training_Type IS NULL 
        OR TRIM(Training_Type) = ''
        THEN 1 ELSE 0 END) AS Missing_Training_Type,

    SUM(CASE WHEN Training_Outcome IS NULL 
        OR TRIM(Training_Outcome) = ''
        THEN 1 ELSE 0 END) AS Missing_Training_Outcome,

    SUM(CASE WHEN Location IS NULL 
        OR TRIM(Location) = ''
        THEN 1 ELSE 0 END) AS Missing_Location,

    SUM(CASE WHEN Trainer IS NULL 
        OR TRIM(Trainer) = ''
        THEN 1 ELSE 0 END) AS Missing_Trainer

FROM bronze.training_and_development_data;


-- TASK 2 - PART B: Date Consistency Validation

SELECT 
    t.Employee_ID,
    t.Training_Date,
    TRY_CONVERT(DATE, e.StartDate, 106) AS Joining_Date,
    CASE
        WHEN t.Training_Date < TRY_CONVERT(DATE, e.StartDate, 106)
            THEN 'Training Before Joining'
        WHEN t.Training_Date > CAST(GETDATE() AS DATE)
            THEN 'Future Training Date'
    END AS Data_Quality_Issue

FROM bronze.training_and_development_data t
LEFT JOIN bronze.employee_data e
    ON t.Employee_ID = e.EmpID

WHERE t.Training_Date < TRY_CONVERT(DATE, e.StartDate, 106)
   OR t.Training_Date > CAST(GETDATE() AS DATE);

--Task 3 – Training Cost, Duration and Outcome Validation
SELECT
    MIN(Training_Duration_Days) AS Min_Duration,
    MAX(Training_Duration_Days) AS Max_Duration,
    MIN(Training_Cost) AS Min_Cost,
    MAX(Training_Cost) AS Max_Cost,
    SUM(CASE WHEN Training_Duration_Days <= 0 
        THEN 1 ELSE 0 END) AS Invalid_Duration,
    SUM(CASE WHEN Training_Cost < 0 
        THEN 1 ELSE 0 END) AS Invalid_Cost
FROM bronze.training_and_development_data;

--Training outcome distribution:
SELECT Training_Outcome,
       COUNT(*) AS Total_Employees
FROM bronze.training_and_development_data
GROUP BY Training_Outcome
ORDER BY Total_Employees DESC;

-- Training duration and cost validation

SELECT
    MIN(Training_Duration_Days) AS Min_Duration,
    MAX(Training_Duration_Days) AS Max_Duration,
    MIN(Training_Cost) AS Min_Cost,
    MAX(Training_Cost) AS Max_Cost,
    SUM(CASE WHEN Training_Duration_Days <= 0
        THEN 1 ELSE 0 END) AS Invalid_Duration,
    SUM(CASE WHEN Training_Cost < 0
        THEN 1 ELSE 0 END) AS Invalid_Cost
FROM bronze.training_and_development_data;


-- Training outcome distribution

SELECT
    Training_Outcome,
    COUNT(*) AS Total_Employees
FROM bronze.training_and_development_data
GROUP BY Training_Outcome
ORDER BY Total_Employees DESC;


-- Training type distribution

SELECT
    Training_Type,
    COUNT(*) AS Total_Training_Records
FROM bronze.training_and_development_data
GROUP BY Training_Type
ORDER BY Total_Training_Records DESC;
