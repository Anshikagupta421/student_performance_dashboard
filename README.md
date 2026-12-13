# Student Performance and Attendance Dashboard

A practical, end-to-end **Data Analytics Portfolio Project** built with **Python (Pandas)**, **Oracle SQL & PL/SQL**, **Power BI (DAX)**, and a zero-setup **Live Interactive Web Dashboard**. It cleans and merges raw student marks and attendance datasets, standardizes grading and ranking rules, automates grade calculation in Oracle PL/SQL, validates Python vs SQL consistency across all 25 students, and provides an interactive dashboard ready for browser deployment.

> **Live Demo:** `[https://github.com/Anshikagupta421/student_performance_dashboard.git / https://student-performance-dashboard-ashen-one.vercel.app]`

---

## Tech Stack

- **Data Cleaning & Analysis:** Python 3, Pandas, NumPy, Jupyter Notebook
- **Database & Logic:** Oracle SQL (DDL, DML, Views, Window Functions), PL/SQL Stored Procedures
- **BI & Visualization:** Power BI Desktop (DAX Measures & Star Schema), HTML5 / CSS3 / Vanilla JavaScript (SVG Charts)
- **Documentation & Modeling:** Mermaid ER Diagram, Markdown Reports

---

## Project Objective

Analyze student examination marks and term attendance to:
- Clean noisy raw academic records (duplicates, exam absences, out-of-range marks, missing attendance).
- Calculate student percentages, attendance percentages, letter grades, pass/fail status, and tie-aware ranks.
- Identify overall and class toppers as well as low-attendance (`< 75%`) at-risk students.
- Maintain 100% calculation consistency between Python Pandas and Oracle SQL/PL-SQL.

---

## Folder Structure

```text
Student-Performance-Attendance-Dashboard/
├── index.html                              # Live interactive web dashboard entry point (Go Live)
├── dashboard/
│   ├── styles.css                          # Responsive dashboard & modal styling
│   └── app.js                              # CSV data loader, filters, SVG charts & drill-down logic
├── data/
│   ├── raw_marks.csv                       # Raw subject marks (126 rows incl. dirty data)
│   ├── raw_attendance.csv                  # Raw attendance records (26 rows incl. dirty data)
│   ├── cleaned_marks.csv                   # Cleaned subject marks (125 rows)
│   ├── cleaned_attendance.csv              # Cleaned attendance records (25 rows)
│   ├── cleaned_student_performance.csv     # Merged & ranked student summary (25 rows)
│   └── cleaned_merged_subject_level.csv    # Subject-level merged file for Power BI
├── notebooks/
│   └── data_cleaning_and_analysis.ipynb    # Executed Jupyter notebook walkthrough
├── python/
│   ├── data_cleaning_and_analysis.py       # Python cleaning, merging, & analysis script
│   └── validate_results.py                 # Cross-validation script (Python vs SQL)
├── sql/
│   ├── 01_create_tables.sql                # Oracle DDL (STUDENTS, MARKS, ATTENDANCE, STUDENT_PERFORMANCE)
│   ├── 02_insert_data.sql                  # Oracle DML inserts for cleaned records
│   ├── 03_queries.sql                      # Analytical SQL queries (KPIs, toppers, ties, subjects)
│   ├── 04_plsql_grade_procedure.sql        # PL/SQL procedure PR_CALCULATE_STUDENT_GRADES
│   └── 05_views.sql                        # Power BI-ready Oracle SQL views
├── powerbi/
│   ├── dax_measures.md                     # Documented DAX measures
│   └── dashboard_design_guide.md           # Complete Power BI layout, visuals & drill-down guide
├── diagrams/
│   └── er_diagram.md                       # Mermaid ER diagram & schema relationships
├── reports/
│   ├── problem_statement.md                # Business & academic problem statement
│   ├── data_validation_report.md           # 25-student Python vs SQL validation report
│   └── business_insights_report.md         # Key findings & recommendations
├── README.md
└── requirements.txt
```

---

## Business Rules Implemented (Consistent Across Python, SQL & DAX)

- **Pass / Fail Rule:** `Pass` requires **overall percentage `>= 40%`** AND **every subject mark `>= 35`**. Exam absences are recorded as `0` (`exam_status = 'Absent'`), which triggers a `Fail`.
- **Grading Scale:** `Fail` -> `F`; `>= 90%` -> `A+`; `>= 80%` -> `A`; `>= 70%` -> `B+`; `>= 60%` -> `B`; `>= 50%` -> `C`; `>= 40%` -> `D`.
- **Low Attendance Threshold:** `attendance_percentage < 75.0%` is flagged as `Low Attendance`.
- **Ranking:** Standard competition ranking (`RANK() OVER (ORDER BY percentage DESC)` in SQL and `rank(method='min', ascending=False)` in Pandas) so tied students share the same rank.

---

## Key Results Summary

| KPI | Value |
| :--- | :--- |
| **Total Students** | `25` (`CS-A`: 13, `CS-B`: 12) |
| **Average Academic Percentage** | `65.88%` |
| **Average Attendance** | `79.64%` |
| **Pass Percentage** | `80.00%` (`20` Pass / `5` Fail) |
| **Low-Attendance Students (`< 75%`)** | `6` |
| **Overall & CS-A Topper** | `STU101` Aarav Sharma (`93.60%`, Grade `A+`) |
| **CS-B Topper** | `STU117` Rahul Chatterjee (`92.00%`, Grade `A+`) |

---

## How to Run the Project

### 1. Python Pipeline & Cross-Validation
```bash
pip install -r requirements.txt
python python/data_cleaning_and_analysis.py
python python/validate_results.py
```
You can also open and run `notebooks/data_cleaning_and_analysis.ipynb` in Jupyter Notebook or VS Code.

### 2. Oracle SQL & PL/SQL Execution
Run the SQL scripts in order inside Oracle SQL*Plus or Oracle SQL Developer:
1. `sql/01_create_tables.sql` — Creates `STUDENTS`, `MARKS`, `ATTENDANCE`, and `STUDENT_PERFORMANCE` tables with PK/FK/CHECK constraints.
2. `sql/02_insert_data.sql` — Inserts the 25 students, 125 marks, and 25 attendance rows.
3. `sql/04_plsql_grade_procedure.sql` — Creates and executes `PR_CALCULATE_STUDENT_GRADES` to compute grades, pass/fail status, and ranks.
4. `sql/03_queries.sql` — Runs analytical queries (subject averages, grade distribution, toppers, ties, low attendance).
5. `sql/05_views.sql` — Creates reporting views (`VW_STUDENT_PERFORMANCE_SUMMARY`, `VW_SUBJECT_WISE_PERFORMANCE`, etc.) for Power BI.

### 3. Live Interactive Web Dashboard (VS Code "Go Live" — Zero Setup)
Since Oracle Database and Power BI Desktop may not be installed on every machine, a full interactive web dashboard is included at the project root:
- [index.html](./index.html)
- [dashboard/styles.css](./dashboard/styles.css)
- [dashboard/app.js](./dashboard/app.js)

**How to view it:**
1. Open this folder in VS Code and click **"Go Live"** (Live Server extension) on `index.html` — or run `python -m http.server 8000` and open `http://127.0.0.1:8000`.
2. It reads `data/cleaned_student_performance.csv` and `data/cleaned_marks.csv` directly and provides all 6 KPIs, interactive Class/Subject/Student ID/Student Name/Grade/Attendance/Search filters, all 8 charts (including scatter plot and attendance bars), sortable student table, and click-to-open **Student Report Card** drill-down dialogs.

### 4. Power BI Desktop (Optional)
Follow [powerbi/dashboard_design_guide.md](./powerbi/dashboard_design_guide.md) and [powerbi/dax_measures.md](./powerbi/dax_measures.md) if you later open Power BI Desktop on another machine.

---

## Architecture & Project Reports

- **ER Diagram:** [diagrams/er_diagram.md](./diagrams/er_diagram.md)
- **Problem Statement:** [reports/problem_statement.md](./reports/problem_statement.md)
- **Data Validation Report:** [reports/data_validation_report.md](./reports/data_validation_report.md)
- **Business Insights Report:** [reports/business_insights_report.md](./reports/business_insights_report.md)
