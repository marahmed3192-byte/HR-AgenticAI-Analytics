from langchain_core.tools import tool

from hr_tools import (
    get_workforce_kpis,
    get_department_kpis,
    get_engagement_kpis,
    get_recruitment_kpis,
    get_training_kpis,
    get_data_quality_summary
)


@tool
def workforce_analysis() -> list:
    """Retrieve overall workforce KPIs including headcount,
    active employees, termination, leave and employee ratings."""
    return get_workforce_kpis()


@tool
def department_analysis() -> list:
    """Retrieve department-level headcount, employee status,
    performance ratings and termination inconsistencies."""
    return get_department_kpis()


@tool
def engagement_analysis() -> list:
    """Analyse employee engagement, satisfaction,
    work-life balance and valid survey counts by department."""
    return [
        row for row in get_engagement_kpis()
        if row["Valid_Surveys"] >= 10
    ]


@tool
def recruitment_analysis() -> dict:
    """Retrieve overall recruitment statistics including
    applicant counts and current application statuses.
    These are snapshot counts, not stage conversion rates."""

    records = get_recruitment_kpis()

    columns = [
        "Total_Applicants",
        "Applied",
        "In_Review",
        "Interviewing",
        "Offered",
        "Rejected"
    ]

    return {
        column: sum(row[column] for row in records)
        for column in columns
    }


@tool
def training_analysis() -> list:
    """Analyse department-level training participation,
    outcomes, duration, expenditure and passed record percentage.
    Training cost currency is unverified."""
    return [
        row for row in get_training_kpis()
        if row["Valid_Training_Records"] >= 10
    ]


@tool
def data_quality_analysis() -> list:
    """Retrieve data quality checks, flagged records
    and percentages across HR datasets.
    Quality flags may overlap and indicate potential issues."""
    return get_data_quality_summary()


hr_agent_tools = [
    workforce_analysis,
    department_analysis,
    engagement_analysis,
    recruitment_analysis,
    training_analysis,
    data_quality_analysis
]


if __name__ == "__main__":
    for hr_tool in hr_agent_tools:
        print(f"Registered Tool: {hr_tool.name}")
