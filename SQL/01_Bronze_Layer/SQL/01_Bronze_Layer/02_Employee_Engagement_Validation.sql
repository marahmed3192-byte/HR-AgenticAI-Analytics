/*
    Project : HR AgenticAI – HR Analytics & Decision Support System
    Layer   : Bronze
    Dataset : Employee Engagement Survey
    Purpose : Data profiling and validation queries on Bronze-layer records.

    Notes:
    - These scripts inspect the raw Bronze tables; they do not perform data ingestion.
    - Review query results before applying any transformations in the Silver layer.
    - Run against the HR_AgenticAI database.
*/

USE HR_AgenticAI;
GO

SELECT * FROM bronze.employee_engagement_survey
---Task 1 – Record count and uniqueness
---Business scenario: HR wants to understand how many survey responses were received and how many unique employees participated in the engagement survey.

---Write a SQL query to identify:
---Total survey records.
---Total unique employees.

SELECT COUNT(*) AS TOTAL_RECORDS, COUNT(DISTINCT(Employee_ID)) AS TOTAL_EMPLOYEES
FROM bronze.employee_engagement_survey

---Task 2 – Referential integrity validation
---Business scenario: HR wants to ensure that every employee who participated in the engagement survey exists in the master employee dataset.
SELECT  * FROM bronze.employee_data
SELECT e.EmpID, es.Employee_ID from bronze.employee_engagement_survey es
left join bronze.employee_data e
on EmpID=Employee_ID
where EmpID is null

----Task 3 – Missing values validation
-- Business scenario: Before analysing employee engagement and satisfaction, HR wants to ensure that survey responses are complete.

-- Business question: Identify the number of missing values in each of the following columns:
-- - Survey_Date
-- - Engagement_Score
-- - Satisfaction_Score
-- - Work_Life_Balance_Score

use HR_AgenticAI

select * from bronze.employee_engagement_survey

SELECT 
    COUNT(*) - COUNT(Survey_Date) AS Missing_Survey_Date,
    COUNT(*) - COUNT(Engagement_Score) AS Missing_Engagement,
    COUNT(*) - COUNT(Satisfaction_Score) AS Missing_Satisfaction,
    COUNT(*) - COUNT(Work_Life_Balance_Score) AS Missing_Work_Life_Balance
FROM bronze.employee_engagement_survey;


---OR

SELECT
    SUM(CASE WHEN Survey_Date IS NULL THEN 1 ELSE 0 END)
        AS Missing_Survey_Date,
    SUM(CASE WHEN Engagement_Score IS NULL THEN 1 ELSE 0 END)
        AS Missing_Engagement
FROM bronze.employee_engagement_survey;

---Task 4 – Survey score validation
---Business scenario: HR wants to ensure that engagement, satisfaction and work-life balance scores fall within the expected scoring range before calculating KPIs.

---Business requirement: Identify the minimum and maximum scores for each of the following columns:
---Engagement_Score
---Satisfaction_Score
---Work_Life_Balance_Score
SELECT MAX(Engagement_Score) as Max_Engagement_Score, MIN(Engagement_Score) AS Min_Engagement_Score,
MAX(Satisfaction_Score) AS Max_Satisfaction_Score, MIN(Satisfaction_Score) AS Min_Satisfaction_Score,
Max(Work_Life_Balance_Score) AS MAX_Work_Life_Balance_Score, MIN(Work_Life_Balance_Score) AS Min_Work_Life_Balance_Score
FROM bronze.employee_engagement_survey

---Task 5 – Survey Date Validation
---Business scenario: HR wants to ensure that employees have not submitted surveys before joining the organisation or on a future date.

---Business requirement: Identify survey records where:
---Survey date is earlier than the employee's joining date.
---Survey date is later than today's date.

SELECT * FROM bronze.employee_data
SELECT * FROM bronze.employee_engagement_survey
SELECT ea.Employee_ID,
       ea.Survey_Date,
       TRY_CONVERT(DATE, e.StartDate, 106) AS StartDate
FROM bronze.employee_engagement_survey ea
LEFT JOIN bronze.employee_data e
ON ea.Employee_ID = e.EmpID
WHERE ea.Survey_Date < TRY_CONVERT(DATE, e.StartDate, 106)
OR ea.Survey_Date > CAST(GETDATE() AS DATE);
