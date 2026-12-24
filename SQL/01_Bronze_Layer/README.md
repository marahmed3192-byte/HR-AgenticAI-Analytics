# Bronze Layer – Data Profiling & Validation

This folder contains SQL scripts used to profile and validate the four Bronze-layer HR datasets in the `HR_AgenticAI` database.

## Scripts

| File | Dataset | Purpose |
|---|---|---|
| `01_Employee_Master_Validation.sql` | Employee Master | Record counts, uniqueness, missing values, date checks, employment-status consistency and department-level checks. |
| `02_Employee_Engagement_Validation.sql` | Employee Engagement Survey | Survey record counts, employee matching, missing scores, score ranges and survey-date checks. |
| `03_Recruitment_Validation.sql` | Recruitment | Applicant uniqueness, missing values, date consistency, salary/experience checks and status profiling. |
| `04_Training_Development_Validation.sql` | Training & Development | Training record counts, employee matching, missing values, date consistency, duration/cost checks and outcome/type profiling. |

## Important

These are **Bronze-layer profiling and validation scripts**. They query existing tables in the `bronze` schema; they are not the scripts that originally create or load those tables.

Run the scripts in SQL Server Management Studio after selecting or connecting to the `HR_AgenticAI` database. Review the results before proceeding with Silver-layer transformations.

## Data handling

Do not commit confidential employee-level records, credentials, API keys, or private connection details to this repository.
