# Problem Statement: Student Performance and Attendance Dashboard

## 1. Background & Business Problem

Colleges and academic departments regularly collect student examination scores and classroom attendance in separate spreadsheets or departmental registers. Because these records are often stored independently and contain data entry errors (such as missing marks for absent students, duplicate entries, out-of-range scores, or incomplete attendance counts), faculty and academic coordinators face several challenges:

1. **Delayed Identification of At-Risk Students:** Students falling below the mandatory `75%` attendance threshold or failing individual core subjects are often discovered too late for timely academic intervention.
2. **Manual Grade & Rank Computation:** Calculating aggregate percentages, applying multi-condition pass/fail criteria (overall average plus minimum subject score), assigning grades, and handling tied scores manually is error-prone.
3. **Lack of Subject-Wise & Class-Wise Visibility:** Without an integrated analytics layer, departments cannot easily compare performance across subjects (`Mathematics`, `Database Management`, `Python Programming`, `Data Visualization`, `Statistics`) or classes (`CS-A`, `CS-B`).

## 2. Project Objective

Design and implement an end-to-end **Student Performance and Attendance Analytics** solution using **Python (Pandas)**, **Oracle SQL & PL/SQL**, and **Power BI** to:

- Clean, validate, and merge raw student marks and attendance datasets.
- Standardize academic grading, pass/fail rules, and tie-aware student rankings consistently across Python and Oracle SQL.
- Automate grade calculation and performance table updates using a PL/SQL stored procedure and expose Power BI-ready SQL views.
- Provide an interactive dashboard specification with KPIs, subject/class breakdowns, attendance-vs-performance correlation views, and student-level drill-downs.

## 3. Target Users

- **Academic Coordinators & Faculty:** To monitor subject difficulty, exam absences, and class-wise pass rates.
- **Department Heads / Mentors:** To identify class toppers and proactively counsel students with low attendance (`< 75%`) or subject backlogs.
