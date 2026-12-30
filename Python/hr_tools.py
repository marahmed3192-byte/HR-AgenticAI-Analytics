from database_connection import execute_query


def get_workforce_kpis():
    query = "SELECT * FROM gold.vw_Workforce_KPIs"
    return execute_query(query)


def get_department_kpis():
    query = "SELECT * FROM gold.vw_Department_KPIs"
    return execute_query(query)


def get_engagement_kpis():
    query = "SELECT * FROM gold.vw_Employee_Engagement_KPIs"
    return execute_query(query)


def get_recruitment_kpis():
    query = "SELECT * FROM gold.vw_Recruitment_KPIs"
    return execute_query(query)


def get_training_kpis():
    query = "SELECT * FROM gold.vw_Training_KPIs"
    return execute_query(query)


def get_data_quality_summary():
    query = "SELECT * FROM gold.vw_Data_Quality_Summary"
    return execute_query(query)


if __name__ == "__main__":

    tools = {
        "Workforce": get_workforce_kpis,
        "Department": get_department_kpis,
        "Engagement": get_engagement_kpis,
        "Recruitment": get_recruitment_kpis,
        "Training": get_training_kpis,
        "Data Quality": get_data_quality_summary
    }

    for name, function in tools.items():

        try:
            results = function()
            print(f"{name}: SUCCESS | {len(results)} rows")

        except Exception as e:
            print(f"{name}: FAILED | {e}")
