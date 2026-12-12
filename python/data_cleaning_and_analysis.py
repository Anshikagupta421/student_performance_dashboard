"""
Student Performance and Attendance Dashboard
Python Data Cleaning, Merging, and Analysis Script

This script loads raw marks and attendance CSV files, performs data quality
checks and cleaning, merges the datasets, calculates performance metrics,
assigns grades, determines pass/fail status, computes ranks (handling ties),
identifies class toppers and low-attendance students, and exports cleaned CSVs.
"""

from pathlib import Path
import pandas as pd

# Define project directories relative to this script
BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"

RAW_MARKS_PATH = DATA_DIR / "raw_marks.csv"
RAW_ATTENDANCE_PATH = DATA_DIR / "raw_attendance.csv"

CLEAN_MARKS_PATH = DATA_DIR / "cleaned_marks.csv"
CLEAN_ATTENDANCE_PATH = DATA_DIR / "cleaned_attendance.csv"
CLEAN_PERFORMANCE_PATH = DATA_DIR / "cleaned_student_performance.csv"
CLEAN_MERGED_SUBJECT_PATH = DATA_DIR / "cleaned_merged_subject_level.csv"

PASS_PERCENTAGE_THRESHOLD = 40.0
PASS_SUBJECT_MIN_MARK = 35.0
LOW_ATTENDANCE_THRESHOLD = 75.0


def assign_grade(percentage: float, result_status: str) -> str:
    """Assign letter grade based on percentage and overall pass/fail status."""
    if result_status == "Fail":
        return "F"
    if percentage >= 90:
        return "A+"
    if percentage >= 80:
        return "A"
    if percentage >= 70:
        return "B+"
    if percentage >= 60:
        return "B"
    if percentage >= 50:
        return "C"
    if percentage >= 40:
        return "D"
    return "F"


def clean_marks_data(marks_df: pd.DataFrame) -> pd.DataFrame:
    """Clean marks dataset: remove duplicates, handle absent marks, fix out-of-range marks."""
    print("=" * 60)
    print("1. CHECKING & CLEANING MARKS DATASET")
    print("=" * 60)
    print(f"Initial rows: {len(marks_df)}")
    print("Missing values per column:\n", marks_df.isna().sum())

    # Check and drop duplicate (student_id, subject) records
    dup_count = marks_df.duplicated(subset=["student_id", "subject"]).sum()
    print(f"Duplicate (student_id, subject) rows found: {dup_count}")
    marks_df = marks_df.drop_duplicates(subset=["student_id", "subject"], keep="first").copy()

    # Standardize text columns
    marks_df["student_id"] = marks_df["student_id"].str.strip()
    marks_df["student_name"] = marks_df["student_name"].str.strip()
    marks_df["class_name"] = marks_df["class_name"].str.strip()
    marks_df["subject"] = marks_df["subject"].str.strip()

    # Track exam absences (missing marks) before filling with 0
    marks_df["exam_status"] = marks_df["marks"].apply(
        lambda x: "Absent" if pd.isna(x) else "Present"
    )
    absent_count = (marks_df["exam_status"] == "Absent").sum()
    print(f"Exam absent records (missing marks -> set to 0): {absent_count}")
    marks_df["marks"] = pd.to_numeric(marks_df["marks"], errors="coerce").fillna(0)

    # Check and fix out-of-range marks (< 0 or > 100)
    invalid_low = marks_df[marks_df["marks"] < 0]
    invalid_high = marks_df[marks_df["marks"] > 100]
    if not invalid_low.empty:
        print("Invalid marks (< 0) corrected to 0:")
        print(invalid_low[["student_id", "student_name", "subject", "marks"]])
    if not invalid_high.empty:
        print("Invalid marks (> 100) capped to 100:")
        print(invalid_high[["student_id", "student_name", "subject", "marks"]])

    marks_df["marks"] = marks_df["marks"].clip(lower=0, upper=100).astype(int)
    print(f"Cleaned marks rows: {len(marks_df)}\n")
    return marks_df


def clean_attendance_data(att_df: pd.DataFrame) -> pd.DataFrame:
    """Clean attendance dataset: remove duplicates, impute missing values, fix invalid days."""
    print("=" * 60)
    print("2. CHECKING & CLEANING ATTENDANCE DATASET")
    print("=" * 60)
    print(f"Initial rows: {len(att_df)}")
    print("Missing values per column:\n", att_df.isna().sum())

    # Check and drop duplicate student_id rows
    dup_count = att_df.duplicated(subset=["student_id"]).sum()
    print(f"Duplicate student_id rows found: {dup_count}")
    att_df = att_df.drop_duplicates(subset=["student_id"], keep="first").copy()

    # Standardize text columns
    att_df["student_id"] = att_df["student_id"].str.strip()
    att_df["student_name"] = att_df["student_name"].str.strip()
    att_df["class_name"] = att_df["class_name"].str.strip()

    # Convert numeric columns
    for col in ["total_working_days", "present_days", "absent_days"]:
        att_df[col] = pd.to_numeric(att_df[col], errors="coerce")

    # Track attendance data note before imputation
    att_df["attendance_note"] = "Complete"

    # Case 1: Both present_days and absent_days missing
    both_missing = att_df["present_days"].isna() & att_df["absent_days"].isna()
    if both_missing.any():
        print("Records with completely missing attendance (set present_days=0):")
        print(att_df.loc[both_missing, ["student_id", "student_name", "total_working_days"]])
        att_df.loc[both_missing, "attendance_note"] = "Missing Attendance Record"
        att_df.loc[both_missing, "present_days"] = 0
        att_df.loc[both_missing, "absent_days"] = att_df.loc[both_missing, "total_working_days"]

    # Case 2: Only absent_days missing -> total_working_days - present_days
    only_absent_missing = att_df["absent_days"].isna() & att_df["present_days"].notna()
    if only_absent_missing.any():
        att_df.loc[only_absent_missing, "absent_days"] = (
            att_df.loc[only_absent_missing, "total_working_days"]
            - att_df.loc[only_absent_missing, "present_days"]
        )

    # Case 3: Only present_days missing -> total_working_days - absent_days
    only_present_missing = att_df["present_days"].isna() & att_df["absent_days"].notna()
    if only_present_missing.any():
        att_df.loc[only_present_missing, "present_days"] = (
            att_df.loc[only_present_missing, "total_working_days"]
            - att_df.loc[only_present_missing, "absent_days"]
        )

    # Fix out-of-range present_days (> total_working_days or < 0)
    invalid_present = (att_df["present_days"] > att_df["total_working_days"]) | (
        att_df["present_days"] < 0
    )
    if invalid_present.any():
        print("Invalid present_days corrected to [0, total_working_days]:")
        print(att_df.loc[invalid_present, ["student_id", "student_name", "total_working_days", "present_days"]])

    att_df["present_days"] = att_df["present_days"].clip(lower=0)
    att_df["present_days"] = att_df[["present_days", "total_working_days"]].min(axis=1)

    # Recalculate absent_days so present_days + absent_days == total_working_days
    att_df["absent_days"] = att_df["total_working_days"] - att_df["present_days"]

    for col in ["total_working_days", "present_days", "absent_days"]:
        att_df[col] = att_df[col].astype(int)

    att_df["attendance_percentage"] = (
        (att_df["present_days"] / att_df["total_working_days"]) * 100
    ).round(2)

    print(f"Cleaned attendance rows: {len(att_df)}\n")
    return att_df


def build_student_performance(marks_df: pd.DataFrame, att_df: pd.DataFrame) -> tuple[pd.DataFrame, pd.DataFrame]:
    """Merge marks and attendance datasets and compute student-level KPIs, grades, and ranks."""
    print("=" * 60)
    print("3. MERGING & CALCULATING PERFORMANCE METRICS")
    print("=" * 60)

    # Aggregate subject marks per student
    marks_summary = (
        marks_df.groupby(["student_id", "student_name", "class_name"], as_index=False)
        .agg(
            subjects_count=("subject", "count"),
            total_marks=("marks", "sum"),
            min_subject_mark=("marks", "min"),
            max_subject_mark=("marks", "max"),
            absent_exams=("exam_status", lambda s: (s == "Absent").sum()),
        )
    )
    marks_summary["max_marks"] = marks_summary["subjects_count"] * 100
    marks_summary["percentage"] = (
        (marks_summary["total_marks"] / marks_summary["max_marks"]) * 100
    ).round(2)

    # Merge student marks summary with cleaned attendance on student_id
    performance_df = pd.merge(
        marks_summary,
        att_df[
            [
                "student_id",
                "total_working_days",
                "present_days",
                "absent_days",
                "attendance_percentage",
                "attendance_note",
            ]
        ],
        on="student_id",
        how="inner",
        validate="one_to_one",
    )

    # Pass/Fail: requires overall percentage >= 40 AND every subject >= 35
    performance_df["result_status"] = performance_df.apply(
        lambda row: "Pass"
        if (
            row["percentage"] >= PASS_PERCENTAGE_THRESHOLD
            and row["min_subject_mark"] >= PASS_SUBJECT_MIN_MARK
        )
        else "Fail",
        axis=1,
    )

    # Assign grade
    performance_df["grade"] = performance_df.apply(
        lambda row: assign_grade(row["percentage"], row["result_status"]), axis=1
    )

    # Attendance category (< 75% is Low Attendance)
    performance_df["attendance_status"] = performance_df["attendance_percentage"].apply(
        lambda x: "Low Attendance" if x < LOW_ATTENDANCE_THRESHOLD else "Good Attendance"
    )

    # Overall and Class-wise ranks (competition ranking: tied marks get same rank)
    performance_df["overall_rank"] = (
        performance_df["percentage"].rank(method="min", ascending=False).astype(int)
    )
    performance_df["class_rank"] = (
        performance_df.groupby("class_name")["percentage"]
        .rank(method="min", ascending=False)
        .astype(int)
    )

    performance_df = performance_df.sort_values(
        by=["overall_rank", "student_id"]
    ).reset_index(drop=True)

    # Also build merged subject-level dataset for Power BI drill-down
    merged_subject_df = pd.merge(
        marks_df,
        performance_df[
            [
                "student_id",
                "total_marks",
                "max_marks",
                "percentage",
                "grade",
                "result_status",
                "total_working_days",
                "present_days",
                "absent_days",
                "attendance_percentage",
                "attendance_status",
                "overall_rank",
                "class_rank",
            ]
        ],
        on="student_id",
        how="inner",
        validate="many_to_one",
    )

    return performance_df, merged_subject_df


def print_analysis_summary(marks_df: pd.DataFrame, performance_df: pd.DataFrame) -> None:
    """Print key analytics findings to console."""
    total_students = len(performance_df)
    avg_marks = performance_df["percentage"].mean()
    avg_attendance = performance_df["attendance_percentage"].mean()
    passed = (performance_df["result_status"] == "Pass").sum()
    failed = (performance_df["result_status"] == "Fail").sum()
    pass_pct = (passed / total_students) * 100
    low_att_df = performance_df[performance_df["attendance_status"] == "Low Attendance"]

    print(f"Total Students        : {total_students}")
    print(f"Average Percentage    : {avg_marks:.2f}%")
    print(f"Average Attendance    : {avg_attendance:.2f}%")
    print(f"Passed / Failed       : {passed} / {failed} (Pass Rate: {pass_pct:.2f}%)")
    print(f"Low Attendance (<75%) : {len(low_att_df)} students")

    print("\n--- Grade Distribution ---")
    print(performance_df["grade"].value_counts().sort_index())

    print("\n--- Subject-wise Average Marks ---")
    print(marks_df.groupby("subject")["marks"].agg(["mean", "min", "max"]).round(2))

    print("\n--- Class Toppers (Rank 1 per Class) ---")
    toppers = performance_df[performance_df["class_rank"] == 1]
    print(toppers[["class_name", "student_id", "student_name", "total_marks", "percentage", "grade"]])

    print("\n--- Top 5 Students Overall ---")
    print(
        performance_df.head(5)[
            ["overall_rank", "student_id", "student_name", "class_name", "total_marks", "percentage", "grade"]
        ]
    )

    print("\n--- Low Attendance Students (<75%) ---")
    print(
        low_att_df[
            ["student_id", "student_name", "class_name", "present_days", "total_working_days", "attendance_percentage", "percentage", "result_status"]
        ].sort_values("attendance_percentage")
    )


def main() -> None:
    raw_marks = pd.read_csv(RAW_MARKS_PATH)
    raw_attendance = pd.read_csv(RAW_ATTENDANCE_PATH)

    cleaned_marks = clean_marks_data(raw_marks)
    cleaned_attendance = clean_attendance_data(raw_attendance)
    performance_df, merged_subject_df = build_student_performance(cleaned_marks, cleaned_attendance)

    # Save cleaned datasets
    cleaned_marks.to_csv(CLEAN_MARKS_PATH, index=False)
    cleaned_attendance.to_csv(CLEAN_ATTENDANCE_PATH, index=False)
    performance_df.to_csv(CLEAN_PERFORMANCE_PATH, index=False)
    merged_subject_df.to_csv(CLEAN_MERGED_SUBJECT_PATH, index=False)

    print_analysis_summary(cleaned_marks, performance_df)
    print("\nExported cleaned files successfully:")
    print(f" - {CLEAN_MARKS_PATH}")
    print(f" - {CLEAN_ATTENDANCE_PATH}")
    print(f" - {CLEAN_PERFORMANCE_PATH}")
    print(f" - {CLEAN_MERGED_SUBJECT_PATH}")


if __name__ == "__main__":
    main()
