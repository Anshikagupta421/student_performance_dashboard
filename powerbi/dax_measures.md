# Power BI DAX Measures Documentation

This document defines the simple, production-ready DAX measures used in the **Student Performance and Attendance Dashboard**.

## Recommended Data Model

Connect Power BI to either the Oracle Views (`VW_STUDENT_PERFORMANCE_SUMMARY`, `VW_SUBJECT_WISE_PERFORMANCE`) or the cleaned CSV files (`cleaned_student_performance.csv` and `cleaned_merged_subject_level.csv` / `cleaned_marks.csv` + `cleaned_attendance.csv`).

Recommended Star Schema tables:
- `Students` (`student_id` PK, `student_name`, `class_name`)
- `Student_Performance` (`student_id` FK/PK, `total_marks`, `max_marks`, `percentage`, `grade`, `result_status`, `attendance_percentage`, `attendance_status`, `overall_rank`, `class_rank`)
- `Marks` (`student_id` FK, `subject`, `marks`, `exam_status`)
- `Attendance` (`student_id` FK, `total_working_days`, `present_days`, `absent_days`, `attendance_percentage`, `attendance_note`)

Relationships (1-to-1 or 1-to-Many from `Students` with single cross-filter direction):
- `Students[student_id]` (1) -> `Student_Performance[student_id]` (1)
- `Students[student_id]` (1) -> `Attendance[student_id]` (1)
- `Students[student_id]` (1) -> `Marks[student_id]` (*)

---

## 1. Core KPI Measures

```dax
Total Students =
DISTINCTCOUNT ( Students[student_id] )
```

```dax
Average Marks (%) =
AVERAGE ( Student_Performance[percentage] )
```

```dax
Average Subject Score =
AVERAGE ( Marks[marks] )
```

```dax
Average Attendance (%) =
AVERAGE ( Attendance[attendance_percentage] )
```

```dax
Passed Students =
CALCULATE (
    DISTINCTCOUNT ( Student_Performance[student_id] ),
    Student_Performance[result_status] = "Pass"
)
```

```dax
Total Failed Students =
CALCULATE (
    DISTINCTCOUNT ( Student_Performance[student_id] ),
    Student_Performance[result_status] = "Fail"
)
```

```dax
Pass Percentage =
DIVIDE ( [Passed Students], [Total Students], 0 ) * 100
```

```dax
Low-Attendance Students =
CALCULATE (
    DISTINCTCOUNT ( Student_Performance[student_id] ),
    Student_Performance[attendance_percentage] < 75
)
```

---

## 2. Subject & Exam Absence Measures

```dax
Total Subject Marks =
SUM ( Marks[marks] )
```

```dax
Subject Pass Rate (%) =
VAR TotalSubjectEntries = COUNTROWS ( Marks )
VAR PassedSubjectEntries =
    CALCULATE (
        COUNTROWS ( Marks ),
        Marks[marks] >= 35
    )
RETURN
DIVIDE ( PassedSubjectEntries, TotalSubjectEntries, 0 ) * 100
```

```dax
Exam Absences Count =
CALCULATE (
    COUNTROWS ( Marks ),
    Marks[exam_status] = "Absent"
)
```

---

## 3. Ranking & Topper Measures

```dax
Student Rank =
RANKX (
    ALLSELECTED ( Students[student_id], Students[student_name] ),
    CALCULATE ( AVERAGE ( Student_Performance[percentage] ) ),
    ,
    DESC,
    SKIP
)
```

```dax
Topper Name =
VAR TopRank = MIN ( Student_Performance[overall_rank] )
RETURN
CALCULATE (
    CONCATENATEX (
        VALUES ( Students[student_name] ),
        Students[student_name],
        ", "
    ),
    Student_Performance[overall_rank] = TopRank
)
```

```dax
Topper Percentage =
MAX ( Student_Performance[percentage] )
```

---

## 4. Attendance vs Academic Performance Helper Measures

```dax
Pass vs Fail Label =
SELECTEDVALUE ( Student_Performance[result_status], "Mixed" )
```

```dax
Low Attendance Flag =
IF ( [Average Attendance (%)] < 75, "Low Attendance (<75%)", "Good Attendance (>=75%)" )
```

```dax
Attendance Gap to 75% =
MAX ( 0, 75 - [Average Attendance (%)] )
```

---

## 5. Formatting Notes

- Format `[Average Marks (%)]`, `[Average Attendance (%)]`, and `[Pass Percentage]` as `0.00` (or append `%` if using `DIVIDE` without `* 100` and Power BI percentage formatting).
- Set `Student_Performance[grade]` custom sort order using a helper `Grade Order` column (`A+ = 1`, `A = 2`, `B+ = 3`, `B = 4`, `C = 5`, `D = 6`, `F = 7`) so charts display grades from highest to lowest instead of alphabetically.
