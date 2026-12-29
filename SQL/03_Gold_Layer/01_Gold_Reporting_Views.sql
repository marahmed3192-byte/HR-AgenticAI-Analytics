USE HR_AgenticAI;
GO

/* =========================================================
   1. DATA QUALITY SUMMARY
   ========================================================= */
CREATE OR ALTER VIEW gold.vw_Data_Quality_Summary
AS
WITH Quality_Summary AS
(
    -- EMPLOYEE MASTER
    SELECT
        'Employee Master' AS Dataset,
        'Active Employees With Historical Exit Date' AS Quality_Check,
        COUNT(*) AS Total_Records,
        SUM(Flag_Active_With_Exit_Date) AS Flagged_Records
    FROM silver.employee_data

    UNION ALL
    SELECT 'Employee Master', 'Invalid Employment Dates',
           COUNT(*), SUM(Flag_Invalid_Employment_Dates)
    FROM silver.employee_data

    UNION ALL
    SELECT 'Employee Master', 'Termination Inconsistency',
           COUNT(*), SUM(Flag_Termination_Inconsistency)
    FROM silver.employee_data

    -- EMPLOYEE ENGAGEMENT
    UNION ALL
    SELECT 'Employee Engagement', 'Missing Values',
           COUNT(*), SUM(Flag_Missing_Values)
    FROM silver.employee_engagement_survey

    UNION ALL
    SELECT 'Employee Engagement', 'Invalid Scores',
           COUNT(*), SUM(Flag_Invalid_Scores)
    FROM silver.employee_engagement_survey

    UNION ALL
    SELECT 'Employee Engagement', 'Survey Before Joining',
           COUNT(*), SUM(Flag_Survey_Before_Joining)
    FROM silver.employee_engagement_survey

    UNION ALL
    SELECT 'Employee Engagement', 'Future Survey Date',
           COUNT(*), SUM(Flag_Future_Survey_Date)
    FROM silver.employee_engagement_survey

    UNION ALL
    SELECT 'Employee Engagement', 'Unmatched Employee',
           COUNT(*), SUM(Flag_Unmatched_Employee)
    FROM silver.employee_engagement_survey

    -- RECRUITMENT
    UNION ALL
    SELECT 'Recruitment', 'Missing Values',
           COUNT(*), SUM(Flag_Missing_Values)
    FROM silver.recruitment_data

    UNION ALL
    SELECT 'Recruitment', 'Invalid Dates',
           COUNT(*), SUM(Flag_Invalid_Dates)
    FROM silver.recruitment_data

    UNION ALL
    SELECT 'Recruitment', 'Invalid Salary',
           COUNT(*), SUM(Flag_Invalid_Salary)
    FROM silver.recruitment_data

    UNION ALL
    SELECT 'Recruitment', 'Unexpected Status',
           COUNT(*), SUM(Flag_Unexpected_Status)
    FROM silver.recruitment_data

    -- TRAINING AND DEVELOPMENT
    UNION ALL
    SELECT 'Training and Development', 'Missing Values',
           COUNT(*), SUM(Flag_Missing_Values)
    FROM silver.training_and_development_data

    UNION ALL
    SELECT 'Training and Development', 'Training Before Joining',
           COUNT(*), SUM(Flag_Training_Before_Joining)
    FROM silver.training_and_development_data

    UNION ALL
    SELECT 'Training and Development', 'Future Training Date',
           COUNT(*), SUM(Flag_Future_Training_Date)
    FROM silver.training_and_development_data

    UNION ALL
    SELECT 'Training and Development', 'Invalid Duration',
           COUNT(*), SUM(Flag_Invalid_Duration)
    FROM silver.training_and_development_data

    UNION ALL
    SELECT 'Training and Development', 'Invalid Cost',
           COUNT(*), SUM(Flag_Invalid_Cost)
    FROM silver.training_and_development_data

    UNION ALL
    SELECT 'Training and Development', 'Unmatched Employee',
           COUNT(*), SUM(Flag_Unmatched_Employee)
    FROM silver.training_and_development_data

    UNION ALL
    SELECT 'Training and Development', 'Unexpected Outcome',
           COUNT(*), SUM(Flag_Unexpected_Outcome)
    FROM silver.training_and_development_data
)
SELECT
    Dataset,
    Quality_Check,
    Total_Records,
    COALESCE(Flagged_Records, 0) AS Flagged_Records,
    CAST(
        COALESCE(Flagged_Records, 0) * 100.0 / NULLIF(Total_Records, 0)
        AS DECIMAL(10,2)
    ) AS Flagged_Percentage
FROM Quality_Summary;
GO

/* =========================================================
   2. WORKFORCE KPIs
   ========================================================= */
CREATE OR ALTER VIEW gold.vw_Workforce_KPIs
AS
SELECT
    COUNT(*) AS Total_Employees,
    SUM(CASE WHEN EmployeeStatus = 'Active' THEN 1 ELSE 0 END) AS Active_Employees,
    SUM(CASE WHEN EmployeeStatus IN ('Voluntarily Terminated', 'Terminated for Cause')
             THEN 1 ELSE 0 END) AS Terminated_Employees,
    SUM(CASE WHEN EmployeeStatus = 'Voluntarily Terminated' THEN 1 ELSE 0 END) AS Voluntary_Terminations,
    SUM(CASE WHEN EmployeeStatus = 'Terminated for Cause' THEN 1 ELSE 0 END) AS Terminated_For_Cause,
    SUM(CASE WHEN EmployeeStatus = 'Leave of Absence' THEN 1 ELSE 0 END) AS Employees_On_Leave,
    SUM(CASE WHEN EmployeeStatus = 'Future Start' THEN 1 ELSE 0 END) AS Future_Employees,
    CAST(AVG(CASE WHEN EmployeeStatus = 'Active'
                  THEN CAST(Current_Employee_Rating AS DECIMAL(10,2)) END)
         AS DECIMAL(10,2)) AS Avg_Active_Employee_Rating
FROM silver.employee_data;
GO

/* =========================================================
   3. DEPARTMENT KPIs
   ========================================================= */
CREATE OR ALTER VIEW gold.vw_Department_KPIs
AS
SELECT
    DepartmentType AS Department,
    COUNT(*) AS Total_Employees,
    SUM(CASE WHEN EmployeeStatus = 'Active' THEN 1 ELSE 0 END) AS Active_Employees,
    SUM(CASE WHEN EmployeeStatus IN ('Voluntarily Terminated', 'Terminated for Cause')
             THEN 1 ELSE 0 END) AS Terminated_Employees,
    SUM(CASE WHEN EmployeeStatus = 'Voluntarily Terminated' THEN 1 ELSE 0 END) AS Voluntarily_Terminated,
    SUM(CASE WHEN EmployeeStatus = 'Terminated for Cause' THEN 1 ELSE 0 END) AS Terminated_For_Cause,
    SUM(CASE WHEN EmployeeStatus = 'Leave of Absence' THEN 1 ELSE 0 END) AS Employees_On_Leave,
    SUM(CASE WHEN EmployeeStatus = 'Future Start' THEN 1 ELSE 0 END) AS Future_Employees,

    -- Used for weighted average rating
    SUM(CASE WHEN EmployeeStatus = 'Active'
             THEN CAST(Current_Employee_Rating AS DECIMAL(18,2)) ELSE 0 END) AS Total_Active_Rating_Score,
    COUNT(CASE WHEN EmployeeStatus = 'Active'
               THEN Current_Employee_Rating END) AS Rated_Active_Employees,

    CAST(
        SUM(CASE WHEN EmployeeStatus IN ('Voluntarily Terminated', 'Terminated for Cause')
                 THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Terminated_Record_Percentage,

    CAST(AVG(CASE WHEN EmployeeStatus = 'Active'
                  THEN CAST(Current_Employee_Rating AS DECIMAL(10,2)) END)
         AS DECIMAL(10,2)) AS Avg_Active_Employee_Rating,

    SUM(Flag_Active_With_Exit_Date) AS Active_With_Exit_Date,
    SUM(Flag_Termination_Inconsistency) AS Termination_Inconsistencies
FROM silver.employee_data
GROUP BY DepartmentType;
GO

/* =========================================================
   4. EMPLOYEE ENGAGEMENT KPIs
   ========================================================= */
CREATE OR ALTER VIEW gold.vw_Employee_Engagement_KPIs
AS
WITH Survey_Validation AS
(
    SELECT
        e.DepartmentType AS Department,
        s.Engagement_Score,
        s.Satisfaction_Score,
        s.Work_Life_Balance_Score,
        CASE
            WHEN s.Flag_Missing_Values = 0
             AND s.Flag_Invalid_Scores = 0
             AND s.Flag_Survey_Before_Joining = 0
             AND s.Flag_Future_Survey_Date = 0
             AND s.Flag_Unmatched_Employee = 0
             AND e.StartDate IS NOT NULL
            THEN 1 ELSE 0
        END AS Is_Valid
    FROM silver.employee_engagement_survey s
    LEFT JOIN silver.employee_data e
        ON s.Employee_ID = e.EmpID
)
SELECT
    Department,
    COUNT(*) AS Total_Surveys,
    SUM(Is_Valid) AS Valid_Surveys,
    SUM(CASE WHEN Is_Valid = 0 THEN 1 ELSE 0 END) AS Excluded_Surveys,

    CAST(AVG(CASE WHEN Is_Valid = 1 THEN CAST(Engagement_Score AS DECIMAL(10,2)) END)
         AS DECIMAL(10,2)) AS Avg_Engagement_Score,
    CAST(AVG(CASE WHEN Is_Valid = 1 THEN CAST(Satisfaction_Score AS DECIMAL(10,2)) END)
         AS DECIMAL(10,2)) AS Avg_Satisfaction_Score,
    CAST(AVG(CASE WHEN Is_Valid = 1 THEN CAST(Work_Life_Balance_Score AS DECIMAL(10,2)) END)
         AS DECIMAL(10,2)) AS Avg_Work_Life_Balance_Score,

    -- Used for correct overall averages in Power BI
    SUM(CASE WHEN Is_Valid = 1 THEN CAST(Engagement_Score AS DECIMAL(10,2)) END)
        AS Total_Engagement_Score,
    SUM(CASE WHEN Is_Valid = 1 THEN CAST(Satisfaction_Score AS DECIMAL(10,2)) END)
        AS Total_Satisfaction_Score,
    SUM(CASE WHEN Is_Valid = 1 THEN CAST(Work_Life_Balance_Score AS DECIMAL(10,2)) END)
        AS Total_WLB_Score
FROM Survey_Validation
GROUP BY Department;
GO

/* =========================================================
   5. RECRUITMENT KPIs
   ========================================================= */
CREATE OR ALTER VIEW gold.vw_Recruitment_KPIs
AS
SELECT
    Job_Title,
    COUNT(*) AS Total_Applicants,
    SUM(CASE WHEN Status = 'Applied' THEN 1 ELSE 0 END) AS Applied,
    SUM(CASE WHEN Status = 'In Review' THEN 1 ELSE 0 END) AS In_Review,
    SUM(CASE WHEN Status = 'Interviewing' THEN 1 ELSE 0 END) AS Interviewing,
    SUM(CASE WHEN Status = 'Offered' THEN 1 ELSE 0 END) AS Offered,
    SUM(CASE WHEN Status = 'Rejected' THEN 1 ELSE 0 END) AS Rejected,
    CAST(
        SUM(CASE WHEN Status = 'Offered' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Offer_Percentage,
    CAST(AVG(CAST(Years_of_Experience AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS Avg_Experience,
    CAST(AVG(Desired_Salary) AS DECIMAL(18,2)) AS Avg_Desired_Salary
FROM silver.recruitment_data
WHERE Flag_Missing_Values = 0
  AND Flag_Invalid_Dates = 0
  AND Flag_Invalid_Salary = 0
  AND Flag_Unexpected_Status = 0
GROUP BY Job_Title;
GO

/* =========================================================
   6. TRAINING AND DEVELOPMENT KPIs
   ========================================================= */
CREATE OR ALTER VIEW gold.vw_Training_KPIs
AS
WITH Training_Validation AS
(
    SELECT
        e.DepartmentType AS Department,
        t.Training_Outcome,
        t.Training_Type,
        t.Training_Cost,
        t.Training_Duration_Days,
        CASE
            WHEN t.Flag_Missing_Values = 0
             AND t.Flag_Training_Before_Joining = 0
             AND t.Flag_Future_Training_Date = 0
             AND t.Flag_Invalid_Duration = 0
             AND t.Flag_Invalid_Cost = 0
             AND t.Flag_Unmatched_Employee = 0
             AND t.Flag_Unexpected_Outcome = 0
             AND e.StartDate IS NOT NULL
            THEN 1 ELSE 0
        END AS Is_Valid
    FROM silver.training_and_development_data t
    LEFT JOIN silver.employee_data e
        ON t.Employee_ID = e.EmpID
)
SELECT
    Department,
    COUNT(*) AS Total_Training_Records,
    SUM(Is_Valid) AS Valid_Training_Records,
    SUM(CASE WHEN Is_Valid = 0 THEN 1 ELSE 0 END) AS Excluded_Records,
    SUM(CASE WHEN Is_Valid = 1 AND Training_Outcome = 'Completed' THEN 1 ELSE 0 END) AS Completed,
    SUM(CASE WHEN Is_Valid = 1 AND Training_Outcome = 'Passed' THEN 1 ELSE 0 END) AS Passed,
    SUM(CASE WHEN Is_Valid = 1 AND Training_Outcome = 'Failed' THEN 1 ELSE 0 END) AS Failed,
    SUM(CASE WHEN Is_Valid = 1 AND Training_Outcome = 'Incomplete' THEN 1 ELSE 0 END) AS Incomplete,
    SUM(CASE WHEN Is_Valid = 1 AND Training_Type = 'Internal' THEN 1 ELSE 0 END) AS Internal_Training,
    SUM(CASE WHEN Is_Valid = 1 AND Training_Type = 'External' THEN 1 ELSE 0 END) AS External_Training,
    SUM(CASE WHEN Is_Valid = 1 THEN Training_Cost ELSE 0 END) AS Total_Training_Cost,
    CAST(AVG(CASE WHEN Is_Valid = 1 THEN Training_Cost END) AS DECIMAL(18,2)) AS Avg_Training_Cost,
    CAST(AVG(CASE WHEN Is_Valid = 1 THEN CAST(Training_Duration_Days AS DECIMAL(10,2)) END)
         AS DECIMAL(10,2)) AS Avg_Training_Duration,
    CAST(
        SUM(CASE WHEN Is_Valid = 1 AND Training_Outcome = 'Passed' THEN 1 ELSE 0 END) * 100.0
        / NULLIF(SUM(Is_Valid), 0)
        AS DECIMAL(10,2)
    ) AS Passed_Record_Percentage
FROM Training_Validation
GROUP BY Department;
GO
