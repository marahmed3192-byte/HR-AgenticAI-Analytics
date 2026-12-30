# HR AgenticAI – HR Analytics & Decision Support System

## Project Overview

HR AgenticAI is an end-to-end HR analytics and decision support project that combines SQL Server, Power BI, Python and Generative AI.

The project transforms raw HR data into structured analytical datasets, interactive dashboards and an AI-powered assistant that can answer HR business questions using approved SQL-based analytical tools.

The objective is to help HR teams understand workforce trends, employee engagement, recruitment, training outcomes and data quality through data-driven insights.

## Technologies Used

- **SQL Server:** Data storage, transformation and analytical views.
- **Power BI:** Interactive dashboards and HR KPI reporting.
- **Python:** Database connectivity and analytical functions.
- **LangChain:** AI tool integration.
- **LangGraph:** Agent workflow orchestration.
- **Google Gemini:** Natural-language HR question answering.

## Project Architecture

The project follows a layered data architecture:

1. **Bronze Layer:** Raw HR data validation and initial checks.
2. **Silver Layer:** Data cleaning and transformation.
3. **Gold Layer:** Business-ready analytical views and KPIs.
4. **Power BI:** Interactive HR dashboards.
5. **Agentic AI:** LangGraph-based assistant that selects approved analytical tools to retrieve HR metrics and provide insights.

## Power BI Dashboards

The project includes five analytical dashboard pages:

1. Executive Workforce Overview
2. Employee Engagement & Satisfaction Analytics
3. Recruitment Analytics
4. Training & Development Analytics
5. HR Data Quality & Governance

## Agentic AI Capabilities

The HR assistant uses Google Gemini with LangGraph and six registered analytical tools:

- Workforce Analysis
- Department Analysis
- Engagement Analysis
- Recruitment Analysis
- Training Analysis
- Data Quality Analysis

Users can ask natural-language HR questions. The agent selects the appropriate tool, retrieves results from SQL Server and generates a concise business-oriented response.

The assistant is designed to avoid inventing metrics, distinguish recorded termination information from attrition rates, and highlight relevant data quality limitations.

## Repository Structure

```text
HR-AgenticAI-Analytics/
│
├── SQL/
│   ├── 01_Bronze_Layer/
│   ├── 02_Silver_Layer/
│   └── 03_Gold_Layer/
│
├── PowerBI/
│   ├── HR_AgenticAI_Dashboard.pbix
│   └── Screenshots/
│
├── Python/
│   ├── main.py
│   ├── database_connection.py
│   ├── hr_tools.py
│   ├── agent_tools.py
│   ├── requirements.txt
│   └── .env.example
│
├── Documentation/
│
├── .gitignore
└── README.md
```

## Setup and Execution

### Prerequisites

- Microsoft SQL Server
- Power BI Desktop
- Python 3.10 or compatible version
- Google Gemini API key
- Microsoft ODBC Driver 18 for SQL Server

### Python Setup

Install the required dependencies:

```bash
pip install -r Python/requirements.txt
```

Create a local `.env` file inside the Python folder:

```env
GEMINI_API_KEY=your_api_key_here
```

Configure the SQL Server instance in `database_connection.py` to match your environment.

Run the HR AgenticAI assistant from the Python folder:

```bash
python main.py
```

## Data Security

- API keys and local environment files are excluded from version control.
- No actual employee-level HR records or private credentials should be published.
- Database connectivity must be configured locally.

## Project Objective

This project demonstrates practical skills in SQL-based data transformation, HR analytics, Power BI dashboard development, Python integration and AI-assisted business decision support.

---

**Project:** HR AgenticAI – HR Analytics & Decision Support System
