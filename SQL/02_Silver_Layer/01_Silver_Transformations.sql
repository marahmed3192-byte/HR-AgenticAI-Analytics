/*
    Project : HR AgenticAI – HR Analytics & Decision Support System
    Layer   : Silver
    Purpose : Clean and standardise Bronze HR datasets, create validation
              flags, and add processing timestamps.

    Execution order:
      1. Employee Master
      2. Employee Engagement Survey
      3. Recruitment
      4. Training & Development

    Important:
    - Run against the HR_AgenticAI database.
    - This script uses SELECT INTO to create tables. It is intended for
      initial table creation; rerunning it will fail if the Silver tables
      already exist. Do not drop existing tables without checking dependencies.
    - Review validation results after each section.
*/

USE HR_AgenticAI;
GO

IF SCHEMA_ID('silver') IS NULL
    EXEC('CREATE SCHEMA silver');
GO

/* =========================================================
   1. EMPLOYEE MASTER TRANSFORMATION
   Source: bronze.employee_data
   Target: silver.employee_data
   ========================================================= */
DROP TABLE IF EXISTS silver.employee_data;

SELECT
    EmpID,
    NULLIF(TRIM(FirstName), '') AS FirstName,
    NULLIF(TRIM(LastName), '') AS LastName,

    TRY_CONVERT(DATE, NULLIF(TRIM(StartDate), ''), 106) AS StartDate,
    TRY_CONVERT(DATE, NULLIF(TRIM(ExitDate), ''), 106) AS ExitDate,

    NULLIF(TRIM(Title), '') AS Title,
    NULLIF(TRIM(Supervisor), '') AS Supervisor,
    NULLIF(TRIM(ADEmail), '') AS ADEmail,
    NULLIF(TRIM(BusinessUnit), '') AS BusinessUnit,
    NULLIF(TRIM(EmployeeStatus), '') AS EmployeeStatus,
    NULLIF(TRIM(EmployeeType), '') AS EmployeeType,
    NULLIF(TRIM(PayZone), '') AS PayZone,
    NULLIF(TRIM(EmployeeClassificationType), '') AS EmployeeClassificationType,
    NULLIF(TRIM(TerminationType), '') AS TerminationType,
    NULLIF(TRIM(TerminationDescription), '') AS TerminationDescription,
    NULLIF(TRIM(DepartmentType), '') AS DepartmentType,
    NULLIF(TRIM(Division), '') AS Division,

    TRY_CONVERT(DATE, NULLIF(TRIM(DOB), ''), 105) AS DOB,

    NULLIF(TRIM(State), '') AS State,
    NULLIF(TRIM(JobFunctionDescription), '') AS JobFunctionDescription,
    NULLIF(TRIM(GenderCode), '') AS GenderCode,
    LocationCode,
    NULLIF(TRIM(RaceDesc), '') AS RaceDesc,
    NULLIF(TRIM(MaritalDesc), '') AS MaritalDesc,
    NULLIF(TRIM([Performance Score]), '') AS Performance_Score,
    [Current Employee Rating] AS Current_Employee_Rating,

    -- Data Quality Flag 1: Active employee with historical exit date
    CASE
        WHEN TRIM(EmployeeStatus) = 'Active'
         AND TRY_CONVERT(DATE, NULLIF(TRIM(ExitDate), ''), 106)
             <= CAST(GETDATE() AS DATE)
        THEN 1 ELSE 0
    END AS Flag_Active_With_Exit_Date,

    -- Data Quality Flag 2: Exit date earlier than start date
    CASE
        WHEN TRY_CONVERT(DATE, NULLIF(TRIM(ExitDate), ''), 106)
           < TRY_CONVERT(DATE, NULLIF(TRIM(StartDate), ''), 106)
        THEN 1 ELSE 0
    END AS Flag_Invalid_Employment_Dates,

    -- Data Quality Flag 3: Termination status/type inconsistency
    CASE
        WHEN TRIM(EmployeeStatus) IN
             ('Active', 'Future Start', 'Leave of Absence')
         AND TRIM(TerminationType) IN
             ('Involuntary', 'Resignation', 'Retirement', 'Voluntary')
        THEN 1

        WHEN TRIM(EmployeeStatus) = 'Voluntarily Terminated'
         AND TRIM(TerminationType) = 'Involuntary'
        THEN 1

        WHEN TRIM(EmployeeStatus) = 'Terminated for Cause'
         AND TRIM(TerminationType) IN
             ('Resignation', 'Retirement', 'Voluntary')
        THEN 1

        ELSE 0
    END AS Flag_Termination_Inconsistency,

    GETDATE() AS Processed_At

INTO silver.employee_data
FROM bronze.employee_data;
GO

-- Validate Silver Employee Master

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT EmpID) AS Unique_Employees,
    SUM(Flag_Active_With_Exit_Date) AS Active_With_Exit_Date,
    SUM(Flag_Invalid_Employment_Dates) AS Invalid_Dates,
    SUM(Flag_Termination_Inconsistency) AS Termination_Issues
FROM silver.employee_data;
GO

/* =========================================================
   2. EMPLOYEE ENGAGEMENT SURVEY TRANSFORMATION
   Source: bronze.employee_engagement_survey
   Target: silver.employee_engagement_survey
   ========================================================= */
DROP TABLE IF EXISTS silver.employee_engagement_survey;

SELECT
    CAST(s.Employee_ID AS INT) AS Employee_ID,
    s.Survey_Date,
    s.Engagement_Score,
    s.Satisfaction_Score,
    s.Work_Life_Balance_Score,

    -- Flag 1: Missing values
    CASE
        WHEN s.Employee_ID IS NULL
          OR s.Survey_Date IS NULL
          OR s.Engagement_Score IS NULL
          OR s.Satisfaction_Score IS NULL
          OR s.Work_Life_Balance_Score IS NULL
        THEN 1 ELSE 0
    END AS Flag_Missing_Values,

    -- Flag 2: Invalid scores
    CASE
        WHEN s.Engagement_Score NOT BETWEEN 1 AND 5
          OR s.Satisfaction_Score NOT BETWEEN 1 AND 5
          OR s.Work_Life_Balance_Score NOT BETWEEN 1 AND 5
        THEN 1 ELSE 0
    END AS Flag_Invalid_Scores,

    -- Flag 3: Survey before joining
    CASE
        WHEN s.Survey_Date < e.StartDate
        THEN 1 ELSE 0
    END AS Flag_Survey_Before_Joining,

    -- Flag 4: Future survey date
    CASE
        WHEN s.Survey_Date > CAST(GETDATE() AS DATE)
        THEN 1 ELSE 0
    END AS Flag_Future_Survey_Date,

    -- Flag 5: Unmatched employee
    CASE
        WHEN e.EmpID IS NULL
        THEN 1 ELSE 0
    END AS Flag_Unmatched_Employee,

    GETDATE() AS Processed_At

INTO silver.employee_engagement_survey
FROM bronze.employee_engagement_survey s
LEFT JOIN silver.employee_data e
    ON s.Employee_ID = e.EmpID;
GO

-- Validate Silver Employee Engagement Survey
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT Employee_ID) AS Unique_Employees,
    SUM(Flag_Missing_Values) AS Missing_Value_Records,
    SUM(Flag_Invalid_Scores) AS Invalid_Scores,
    SUM(Flag_Survey_Before_Joining) AS Surveys_Before_Joining,
    SUM(Flag_Future_Survey_Date) AS Future_Surveys,
    SUM(Flag_Unmatched_Employee) AS Unmatched_Employees
FROM silver.employee_engagement_survey;
GO

/* =========================================================
   3. RECRUITMENT DATA TRANSFORMATION
   Source: bronze.recruitment_data
   Target: silver.recruitment_data
   ========================================================= */
DROP TABLE IF EXISTS silver.recruitment_data;

SELECT
    CAST(Applicant_ID AS INT) AS Applicant_ID,
    Application_Date,

    NULLIF(TRIM(First_Name), '') AS First_Name,
    NULLIF(TRIM(Last_Name), '') AS Last_Name,
    NULLIF(TRIM(Gender), '') AS Gender,

    Date_of_Birth,

    NULLIF(TRIM(Phone_Number), '') AS Phone_Number,
    CAST(NULLIF(TRIM(Email), '') AS NVARCHAR(255)) AS Email,

    NULLIF(TRIM(Address), '') AS Address,
    NULLIF(TRIM(City), '') AS City,
    NULLIF(TRIM(State), '') AS State,

    CAST(Zip_Code AS NVARCHAR(20)) AS Zip_Code,

    NULLIF(TRIM(Country), '') AS Country,
    NULLIF(TRIM(Education_Level), '') AS Education_Level,

    Years_of_Experience,

    CAST(Desired_Salary AS DECIMAL(18,2)) AS Desired_Salary,

    NULLIF(TRIM(Job_Title), '') AS Job_Title,
    NULLIF(TRIM(Status), '') AS Status,

    -- Flag 1: Missing critical values
    CASE
        WHEN Applicant_ID IS NULL
          OR Application_Date IS NULL
          OR Date_of_Birth IS NULL
          OR NULLIF(TRIM(Education_Level), '') IS NULL
          OR Years_of_Experience IS NULL
          OR Desired_Salary IS NULL
          OR NULLIF(TRIM(Job_Title), '') IS NULL
          OR NULLIF(TRIM(Status), '') IS NULL
        THEN 1 ELSE 0
    END AS Flag_Missing_Values,

    -- Flag 2: Invalid dates
    CASE
        WHEN Application_Date > CAST(GETDATE() AS DATE)
          OR Date_of_Birth > CAST(GETDATE() AS DATE)
          OR Date_of_Birth >= Application_Date
        THEN 1 ELSE 0
    END AS Flag_Invalid_Dates,

    -- Flag 3: Invalid salary
    CASE
        WHEN Desired_Salary <= 0
        THEN 1 ELSE 0
    END AS Flag_Invalid_Salary,

    -- Flag 4: Unexpected recruitment status
    CASE
        WHEN TRIM(Status) NOT IN
        (
            'Applied',
            'In Review',
            'Interviewing',
            'Offered',
            'Rejected'
        )
        THEN 1 ELSE 0
    END AS Flag_Unexpected_Status,

    GETDATE() AS Processed_At

INTO silver.recruitment_data
FROM bronze.recruitment_data;
GO

-- Validate Silver Recruitment
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT Applicant_ID) AS Unique_Applicants,
    SUM(Flag_Missing_Values) AS Missing_Value_Records,
    SUM(Flag_Invalid_Dates) AS Invalid_Dates,
    SUM(Flag_Invalid_Salary) AS Invalid_Salaries,
    SUM(Flag_Unexpected_Status) AS Unexpected_Statuses
FROM silver.recruitment_data;
GO

/* =========================================================
   4. TRAINING AND DEVELOPMENT TRANSFORMATION
   Source: bronze.training_and_development_data
   Target: silver.training_and_development_data
   ========================================================= */
DROP TABLE IF EXISTS silver.training_and_development_data;

SELECT
    CAST(t.Employee_ID AS INT) AS Employee_ID,
    t.Training_Date,

    NULLIF(TRIM(t.Training_Program_Name), '') AS Training_Program_Name,
    NULLIF(TRIM(t.Training_Type), '') AS Training_Type,
    NULLIF(TRIM(t.Training_Outcome), '') AS Training_Outcome,
    NULLIF(TRIM(t.Location), '') AS Location,
    NULLIF(TRIM(t.Trainer), '') AS Trainer,

    t.Training_Duration_Days,

    CAST(t.Training_Cost AS DECIMAL(18,2)) AS Training_Cost,

    -- Flag 1: Missing values
    CASE
        WHEN t.Employee_ID IS NULL
          OR t.Training_Date IS NULL
          OR NULLIF(TRIM(t.Training_Program_Name), '') IS NULL
          OR NULLIF(TRIM(t.Training_Type), '') IS NULL
          OR NULLIF(TRIM(t.Training_Outcome), '') IS NULL
          OR NULLIF(TRIM(t.Location), '') IS NULL
          OR NULLIF(TRIM(t.Trainer), '') IS NULL
          OR t.Training_Duration_Days IS NULL
          OR t.Training_Cost IS NULL
        THEN 1 ELSE 0
    END AS Flag_Missing_Values,

    -- Flag 2: Training before joining
    CASE
        WHEN t.Training_Date < e.StartDate
        THEN 1 ELSE 0
    END AS Flag_Training_Before_Joining,

    -- Flag 3: Future training date
    CASE
        WHEN t.Training_Date > CAST(GETDATE() AS DATE)
        THEN 1 ELSE 0
    END AS Flag_Future_Training_Date,

    -- Flag 4: Invalid duration
    CASE
        WHEN t.Training_Duration_Days <= 0
        THEN 1 ELSE 0
    END AS Flag_Invalid_Duration,

    -- Flag 5: Invalid training cost
    CASE
        WHEN t.Training_Cost < 0
        THEN 1 ELSE 0
    END AS Flag_Invalid_Cost,

    -- Flag 6: Unmatched employee
    CASE
        WHEN e.EmpID IS NULL
        THEN 1 ELSE 0
    END AS Flag_Unmatched_Employee,

    -- Flag 7: Unexpected training outcome
    CASE
        WHEN TRIM(t.Training_Outcome) NOT IN
             ('Completed', 'Passed', 'Failed', 'Incomplete')
        THEN 1 ELSE 0
    END AS Flag_Unexpected_Outcome,

    GETDATE() AS Processed_At

INTO silver.training_and_development_data
FROM bronze.training_and_development_data t
LEFT JOIN silver.employee_data e
    ON t.Employee_ID = e.EmpID;
GO

-- Validate Silver Training & Development
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT Employee_ID) AS Unique_Employees,
    SUM(Flag_Missing_Values) AS Missing_Value_Records,
    SUM(Flag_Training_Before_Joining) AS Training_Before_Joining,
    SUM(Flag_Future_Training_Date) AS Future_Training,
    SUM(Flag_Invalid_Duration) AS Invalid_Duration,
    SUM(Flag_Invalid_Cost) AS Invalid_Cost,
    SUM(Flag_Unmatched_Employee) AS Unmatched_Employees,
    SUM(Flag_Unexpected_Outcome) AS Unexpected_Outcomes
FROM silver.training_and_development_data;
GO
