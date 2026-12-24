/*
    Project : HR AgenticAI – HR Analytics & Decision Support System
    Layer   : Bronze
    Dataset : Recruitment
    Purpose : Data profiling and validation queries on Bronze-layer records.

    Notes:
    - These scripts inspect the raw Bronze tables; they do not perform data ingestion.
    - Review query results before applying any transformations in the Silver layer.
    - Run against the HR_AgenticAI database.
*/

USE HR_AgenticAI;
GO

SELECT * FROM bronze.recruitment_data
SELECT COLUMN_NAME,
       DATA_TYPE,
       CHARACTER_MAXIMUM_LENGTH,
       IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bronze'
AND TABLE_NAME = 'recruitment_data'
ORDER BY ORDINAL_POSITION;


---Task 1 – Applicant ID validation
---Business scenario: The HR recruitment team wants to ensure that applicant records are uniquely identifiable before analysing the recruitment pipeline.

---Business requirement: Write a single SQL query to identify:
---Total applicant records.
---Unique applicant IDs.
---Missing applicant IDs.
---Excess records with repeated applicant IDs.
SELECT 
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT Applicant_ID) AS Unique_Applicants,
    COUNT(*) - COUNT(Applicant_ID) AS Missing_Applicant_IDs,
    COUNT(Applicant_ID) - COUNT(DISTINCT Applicant_ID) AS Duplicate_Records
FROM bronze.recruitment_data;

---Task 2 – Missing values validation
---Business scenario: HR wants to ensure that critical applicant information is available for recruitment analysis.

---Business requirement: Calculate the missing-value count for each of the following columns in a single query:
---Application_Date
---Date_of_Birth
---Education_Level
---Years_of_Experience
---Desired_Salary
---Job_Title
---Status
---Consider the respective datatypes when defining missing values.

SELECT 
COUNT(*)-COUNT(Application_Date) AS MISSING_APPLICATION_DATE, 
COUNT(*)-COUNT(Date_of_Birth) as missing_Date_of_Birth, 
COUNT(*)-COUNT(Years_of_Experience) as missing_years_of_missing,
count(*)-count(Desired_Salary) as missing_Desired_Salary,
SUM(CASE 
    WHEN Education_Level IS NULL 
      OR TRIM(Education_Level) = ''
    THEN 1 
    ELSE 0 
END) AS Missing_Education_Level,
SUM(CASE 
    WHEN Job_Title IS NULL 
      OR TRIM(Job_Title) = ''
    THEN 1 
    ELSE 0 
END) AS Missing_Job_Title,
SUM(CASE 
    WHEN Status IS NULL 
      OR TRIM(Status) = ''
    THEN 1 
    ELSE 0 
END) AS Missing_Status
FROM bronze.recruitment_data

---Task 3 – Date Consistency Validation
---Business requirement: Identify applicants who have any of the following date inconsistencies:
---Application date is in the future.
---Date of birth is in the future.
---Date of birth is on or after the application date.
SELECT Applicant_ID,
       Application_Date,
       Date_of_Birth
FROM bronze.recruitment_data
WHERE Application_Date > CAST(GETDATE() AS DATE)
   OR Date_of_Birth > CAST(GETDATE() AS DATE)
   OR Date_of_Birth >= Application_Date;

---Task 4 – Experience and Salary Validation
---Business scenario: HR wants to ensure that applicants' experience and salary expectations are reasonable before conducting recruitment and compensation analysis.

---Business requirement: Write a single SQL query to identify:
---Minimum and maximum years of experience.
---Minimum and maximum desired salary.
---Number of applicants with zero or negative desired salary.
SELECT 
    MAX(Years_of_Experience) AS Max_Years_of_Experience,
    MIN(Years_of_Experience) AS Min_Years_of_Experience,
    MAX(Desired_Salary) AS Max_Desired_Salary,
    MIN(Desired_Salary) AS Min_Desired_Salary,
    SUM(CASE WHEN Desired_Salary <= 0 THEN 1 ELSE 0 END) 
        AS Invalid_Salary_Count
FROM bronze.recruitment_data;


---Task 5 – Recruitment Status Profiling
---Business scenario: HR management wants to understand the distribution of applicants across different recruitment statuses.

---Business requirement: Identify all recruitment statuses and the number of applicants under each status.
SELECT COUNT(Status) AS Number_of_applicants, Status FROM bronze.recruitment_data
GROUP BY Status
ORDER BY Status DESC;
