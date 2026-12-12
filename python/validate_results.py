"""
Student Performance and Attendance Dashboard
Cross-Validation Script: Python Pandas vs Relational SQL Logic

Loads cleaned_marks.csv and cleaned_attendance.csv into an in-memory SQLite
database using the same relational tables and SQL calculation logic as Oracle
SQL/PL-SQL, then compares all 25 students row-by-row against
cleaned_student_performance.csv to guarantee 100% calculation consistency.
"""

import sqlite3
from pathlib import Path
import pandas as pd

BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"


def run_sql_engine(marks_df: pd.DataFrame, att_df: pd.DataFrame) -> tuple[pd.DataFrame, pd.DataFrame]:
    """Simulate the Oracle SQL tables and PL/SQL grade/rank calculation in SQLite."""
    conn = sqlite3.connect(":memory:")
    cur = conn.cursor()

    cur.executescript(
        """
        CREATE TABLE students (
            student_id   TEXT PRIMARY KEY,
            student_name TEXT NOT NULL,
            class_name   TEXT NOT NULL
        );

        CREATE TABLE marks (
            mark_id     INTEGER PRIMARY KEY AUTOINCREMENT,
            student_id  TEXT NOT NULL REFERENCES students(student_id),
            subject     TEXT NOT NULL,
            marks       REAL NOT NULL CHECK (marks BETWEEN 0 AND 100),
            exam_status TEXT NOT NULL,
            UNIQUE (student_id, subject)
        );

        CREATE TABLE attendance (
            attendance_id         INTEGER PRIMARY KEY AUTOINCREMENT,
            student_id            TEXT NOT NULL UNIQUE REFERENCES students(student_id),
            total_working_days    INTEGER NOT NULL,
            present_days          INTEGER NOT NULL,
            absent_days           INTEGER NOT NULL,
            attendance_percentage REAL NOT NULL,
            attendance_note       TEXT NOT NULL
        );

        CREATE TABLE student_performance (
            student_id            TEXT PRIMARY KEY REFERENCES students(student_id),
            total_marks           REAL NOT NULL,
            max_marks             REAL NOT NULL,
            percentage            REAL NOT NULL,
            min_subject_mark      REAL NOT NULL,
            grade                 TEXT NOT NULL,
            result_status         TEXT NOT NULL,
            attendance_percentage REAL NOT NULL,
            attendance_status     TEXT NOT NULL,
            overall_rank          INTEGER NOT NULL,
            class_rank            INTEGER NOT NULL
        );
        """
    )

    students_df = att_df[["student_id", "student_name", "class_name"]].drop_duplicates()
    students_df.to_sql("students", conn, if_exists="append", index=False)

    marks_df[["student_id", "subject", "marks", "exam_status"]].to_sql(
        "marks", conn, if_exists="append", index=False
    )

    att_df[
        [
            "student_id",
            "total_working_days",
            "present_days",
            "absent_days",
            "attendance_percentage",
            "attendance_note",
        ]
    ].to_sql("attendance", conn, if_exists="append", index=False)

    # Execute equivalent SQL logic to PR_CALCULATE_STUDENT_GRADES
    cur.executescript(
        """
        INSERT INTO student_performance (
            student_id, total_marks, max_marks, percentage, min_subject_mark,
            grade, result_status, attendance_percentage, attendance_status,
            overall_rank, class_rank
        )
        WITH base_metrics AS (
            SELECT
                s.student_id,
                s.class_name,
                SUM(m.marks) AS total_marks,
                COUNT(m.subject) * 100.0 AS max_marks,
                ROUND((SUM(m.marks) / (COUNT(m.subject) * 100.0)) * 100.0, 2) AS percentage,
                MIN(m.marks) AS min_subject_mark,
                a.attendance_percentage
            FROM students s
            JOIN marks m ON s.student_id = m.student_id
            JOIN attendance a ON s.student_id = a.student_id
            GROUP BY s.student_id, s.class_name, a.attendance_percentage
        ),
        graded AS (
            SELECT
                student_id,
                class_name,
                total_marks,
                max_marks,
                percentage,
                min_subject_mark,
                CASE
                    WHEN percentage >= 40.0 AND min_subject_mark >= 35.0 THEN 'Pass'
                    ELSE 'Fail'
                END AS result_status,
                attendance_percentage,
                CASE
                    WHEN attendance_percentage < 75.0 THEN 'Low Attendance'
                    ELSE 'Good Attendance'
                END AS attendance_status
            FROM base_metrics
        )
        SELECT
            student_id,
            total_marks,
            max_marks,
            percentage,
            min_subject_mark,
            CASE
                WHEN result_status = 'Fail' THEN 'F'
                WHEN percentage >= 90 THEN 'A+'
                WHEN percentage >= 80 THEN 'A'
                WHEN percentage >= 70 THEN 'B+'
                WHEN percentage >= 60 THEN 'B'
                WHEN percentage >= 50 THEN 'C'
                WHEN percentage >= 40 THEN 'D'
                ELSE 'F'
            END AS grade,
            result_status,
            attendance_percentage,
            attendance_status,
            RANK() OVER (ORDER BY percentage DESC) AS overall_rank,
            RANK() OVER (PARTITION BY class_name ORDER BY percentage DESC) AS class_rank
        FROM graded;
        """
    )

    sql_perf = pd.read_sql_query(
        """
        SELECT
            sp.overall_rank,
            sp.class_rank,
            s.student_id,
            s.student_name,
            s.class_name,
            CAST(sp.total_marks AS INTEGER) AS total_marks,
            CAST(sp.max_marks AS INTEGER) AS max_marks,
            sp.percentage,
            CAST(sp.min_subject_mark AS INTEGER) AS min_subject_mark,
            sp.grade,
            sp.result_status,
            sp.attendance_percentage,
            sp.attendance_status
        FROM student_performance sp
        JOIN students s ON sp.student_id = s.student_id
        ORDER BY sp.overall_rank, s.student_id
        """,
        conn,
    )

    sql_subjects = pd.read_sql_query(
        """
        SELECT
            subject,
            COUNT(*) AS total_records,
            ROUND(AVG(marks), 2) AS avg_marks,
            MIN(marks) AS min_marks,
            MAX(marks) AS max_marks,
            SUM(CASE WHEN exam_status = 'Absent' THEN 1 ELSE 0 END) AS exam_absences
        FROM marks
        GROUP BY subject
        ORDER BY avg_marks DESC
        """,
        conn,
    )

    conn.close()
    return sql_perf, sql_subjects


def main() -> None:
    marks_df = pd.read_csv(DATA_DIR / "cleaned_marks.csv")
    att_df = pd.read_csv(DATA_DIR / "cleaned_attendance.csv")
    py_perf = pd.read_csv(DATA_DIR / "cleaned_student_performance.csv")

    sql_perf, sql_subjects = run_sql_engine(marks_df, att_df)

    # Align columns and sort order for exact row-by-row comparison
    compare_cols = [
        "overall_rank",
        "class_rank",
        "student_id",
        "student_name",
        "class_name",
        "total_marks",
        "max_marks",
        "percentage",
        "min_subject_mark",
        "grade",
        "result_status",
        "attendance_percentage",
        "attendance_status",
    ]

    py_cmp = py_perf[compare_cols].sort_values(["overall_rank", "student_id"]).reset_index(drop=True)
    sql_cmp = sql_perf[compare_cols].sort_values(["overall_rank", "student_id"]).reset_index(drop=True)

    mismatches = []
    for idx in range(len(py_cmp)):
        for col in compare_cols:
            if py_cmp.loc[idx, col] != sql_cmp.loc[idx, col]:
                mismatches.append((py_cmp.loc[idx, "student_id"], col, py_cmp.loc[idx, col], sql_cmp.loc[idx, col]))

    print("=" * 70)
    print("PYTHON vs SQL CROSS-VALIDATION REPORT")
    print("=" * 70)
    print(f"Total Students Validated : {len(py_cmp)}")
    print(f"Total Fields Compared    : {len(py_cmp) * len(compare_cols)}")
    print(f"Total Mismatches Found   : {len(mismatches)}")

    if mismatches:
        print("MISMATCH DETAILS:", mismatches)
        raise AssertionError(f"Found {len(mismatches)} mismatches between Python and SQL!")

    print("\nSTATUS: 100% MATCH ACROSS ALL 25 STUDENTS AND ALL METRICS!\n")
    print("--- Full 25-Student Validated Table ---")
    print(py_cmp.to_string(index=False))

    print("\n--- Subject-wise Summary (SQL Engine) ---")
    print(sql_subjects.to_string(index=False))


if __name__ == "__main__":
    main()
