/*
    Project : HR AgenticAI – HR Analytics & Decision Support System
    Layer   : Bronze
    Dataset : Employee Master
    Purpose : Data profiling and validation queries on Bronze-layer records.

    Notes:
    - These scripts inspect the raw Bronze tables; they do not perform data ingestion.
    - Review query results before applying any transformations in the Silver layer.
    - Run against the HR_AgenticAI database.
*/

USE HR_AgenticAI;
GO

select* from bronze.employee_data
---Your first validation should check:
---1. Total number of records.
select count(*) as total_records from bronze.employee_data ;
---Number of unique employee IDs.
select count(distinct EmpID) as unique_employees from bronze.employee_data 
---Number of duplicate employee IDs.
select count(*) as duplicates, EmpID from bronze.employee_data
group by EmpID
having count(*) > 1;
---Number of missing employee IDs.
select count(*) as missing_value from bronze.employee_data where EmpID is null;

---Task 2: Validate missing values
---Business scenario: The HR Data Quality team wants to identify incomplete employee records
---before moving data into the Silver layer.
Select 
Sum (
case when 
	FirstName is null or TRIM(FirstName)='' then 1 else 0
END
	) 
	as missing_FirstName,
SUM(
case when
	LastName is null or Trim(LastName)='' then 1 else 0
	END
	) 
	as missing_LastName,
SUM(
case when
	ADEmail is null or Trim(ADEmail)='' then 1 else 0
END
	) 
	as missing_Email,
SUM(
case when
	StartDate is null or Trim(StartDate)='' then 1 else 0
END
	) 
	as missing_Startdate,
SUM(
case when
	EmployeeStatus is null or Trim(EmployeeStatus)='' then 1 else 0
END
	) 
	as missing_Status,
Sum(
case when
	DepartmentType is null or Trim(DepartmentType)='' then 1 else 0
END
	) 
	as missing_DepartmentType from bronze.employee_data
---Business scenario: The HR team wants to ensure that employee joining dates are valid before loading them into the Silver layer.

---Remember, we imported StartDate, ExitDate, and DOB as NVARCHAR(50).
---Question 1: Invalid StartDate
---Write a SQL query to identify records where StartDate contains a value that cannot be converted into a valid SQL DATE.
Select EmpID,StartDate from bronze.employee_data where TRY_CONVERT(Date,StartDate,106)is null;

---Business requirement: HR wants to identify invalid employee termination dates.

---ember:
---xitDate is stored as NVARCHAR(50).
---ome employees have blank ExitDates because they are still employed.
--Blank ExitDates are not necessarily errors.
---Your challenge: Write a SQL query that identifies only non-blank ExitDate values that fail date conversion.
SELECT EmpID, ExitDate FROM bronze.employee_data where TRY_CONVERT(Date, ExitDate,106) is null and TRIM(ExitDate)<>''

---Business scenario:

---HR wants to identify employees whose ExitDate is earlier than their StartDate.

---These records could indicate incorrect employee lifecycle information.

---Your challenge: Write a SQL query to identify such employees.
with total_invalidrecords AS
(
SELECT EmpID, StartDate, ExitDate
FROM bronze.employee_data
WHERE TRY_CONVERT(DATE, ExitDate, 106)
    < TRY_CONVERT(DATE, StartDate, 106)
AND TRIM(ExitDate) <> ''
)
select count(*) from total_invalidrecords

---Here's a realistic HR business rule:
---An employee marked as Active should generally not have a historical ExitDate.

---Your dataset contains employees with different statuses, including Active and Terminated.

---Your next SQL challenge:

---Write a query to find employees where:
---EmployeeStatus = 'Active'
---ExitDate is not blank.
WITH CTE AS
(
SELECT EmpID, StartDate, ExitDate, EmployeeStatus from bronze.employee_data
where EmployeeStatus='Active' and TRIM(ExitDate)<>'' and TRY_CONVERT(Date,ExitDate,106)<GETDATE()
)
Select count(*), min(TRY_CONVERT(Date,ExitDate,106)),max(TRY_CONVERT(Date,ExitDate,106)) From CTE

---HR Data Quality Challenge: Department-Level Analysis
---Business Scenario:

---The HR Manager wants to know:

---"Which departments have the highest number of Active employees with historical ExitDates?"

---Write your SQL query and share the results.

WIth CTE AS
(
SELECT EmpID,StartDate,ExitDate, EmployeeStatus, DepartmentType FROM bronze.employee_data 
WHERE
EmployeeStatus ='Active' and TRIM(ExitDate)<>'' and TRY_CONVERT(Date, ExitDate,106)<GETDATE()
)
Select DepartmentType,Count(EmployeeStatus) as total_employees from CTE
group by DepartmentType
order by count(EmployeeStatus) DESC
---
------
---The HR Manager asks:

---"How many Active employees are there in each department, regardless of whether they have an ExitDate?"
Select DepartmentType,count(EmployeeStatus)as total_employees From bronze.employee_data
where EmployeeStatus ='Active'
group by DepartmentType
order by count(EmployeeStatus) DESC
---------
---Your next HR Analytics Challenge
---Business Scenario:

---The HR Manager asks:

---"Production has 582 affected employees, but is its data-quality issue actually worse than other departments?"

---Your task: Calculate the percentage of Active employees with historical ExitDates in each department, and identify which department has the highest percentage.

---Write your SQL query independently and share your results.
With CTE AS
(
Select DepartmentType,count(EmployeeStatus)as total_employees From bronze.employee_data
where EmployeeStatus ='Active'
group by DepartmentType
),
ah_emp as(
select count(EmployeeStatus) as affected_employees ,DepartmentType from bronze.employee_data
where EmployeeStatus='Active' and TRIM(ExitDate)<>'' and TRY_CONVERT(Date, ExitDate,106)<GETDATE()
group by DepartmentType
)
Select t.DepartmentType,t.total_employees, a.affected_employees,CAST(a.affected_employees AS DECIMAL(10,2)) / t.total_employees * 100 as issue_percentage from CTE t
 
left join ah_emp a 
on t.DepartmentType=a.DepartmentType
order by issue_percentage desc;

---Next HR Analytics Challenge
---Business scenario: Employee Attrition Analysis

---The HR Director wants to identify which departments have experienced the highest employee attrition.

---Your task: Calculate the number of terminated employees in each department, ranked from highest to lowest.
Select DepartmentType, Count(EmployeeStatus) as Terminated_employees from bronze.employee_data
where EmployeeStatus = 'Terminated for Cause' or EmployeeStatus ='Voluntarily Terminated'	
group by DepartmentType
order by Terminated_employees Desc;

----Business scenario: The HR Manager wants to verify whether employee statuses are consistent with their termination types.
----Your task: Identify the number of employees for each combination of EmployeeStatus and TerminationType.
SELECT  * FROM bronze.employee_data

SELECT EmployeeStatus,count(*) as employee_count,TerminationType from bronze.employee_data
group by TerminationType, EmployeeStatus

----Business scenario: The HR team wants to ensure employee dates of birth are valid before calculating employee age and workforce demographics.

----Your task: Identify employees with invalid, missing or future dates of birth in the DOB column.
select EmpID,DOB from bronze.employee_data
where DOB is Null or DOB ='' or DOB>GETDATE()
