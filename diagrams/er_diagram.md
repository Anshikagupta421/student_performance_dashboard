# Entity-Relationship (ER) Diagram

This ER diagram models the relational database schema implemented in Oracle SQL (`sql/01_create_tables.sql`).

## Mermaid ER Diagram

```mermaid
erDiagram
    STUDENTS ||--|{ MARKS : "earns"
    STUDENTS ||--|| ATTENDANCE : "records"
    STUDENTS ||--|| STUDENT_PERFORMANCE : "achieves"

    STUDENTS {
        VARCHAR2 student_id PK
        VARCHAR2 student_name
        VARCHAR2 class_name
    }

    MARKS {
        NUMBER mark_id PK
        VARCHAR2 student_id FK
        VARCHAR2 subject
        NUMBER marks
        VARCHAR2 exam_status
    }

    ATTENDANCE {
        NUMBER attendance_id PK
        VARCHAR2 student_id FK
        NUMBER total_working_days
        NUMBER present_days
        NUMBER absent_days
        NUMBER attendance_percentage
        VARCHAR2 attendance_note
    }

    STUDENT_PERFORMANCE {
        VARCHAR2 student_id PK_FK
        NUMBER total_marks
        NUMBER max_marks
        NUMBER percentage
        NUMBER min_subject_mark
        VARCHAR2 grade
        VARCHAR2 result_status
        NUMBER attendance_percentage
        VARCHAR2 attendance_status
        NUMBER overall_rank
        NUMBER class_rank
        DATE last_updated
    }
```

## Relationships & Cardinality Summary

| Relationship | Cardinality | Key Mapping | Integrity Rule |
| :--- | :--- | :--- | :--- |
| `STUDENTS` -> `MARKS` | One-to-Many (`1:N`) | `STUDENTS.student_id` -> `MARKS.student_id` | Each student has 5 subject mark rows; `(student_id, subject)` is `UNIQUE`. |
| `STUDENTS` -> `ATTENDANCE` | One-to-One (`1:1`) | `STUDENTS.student_id` -> `ATTENDANCE.student_id` | Each student has 1 term attendance record; `present_days + absent_days = total_working_days`. |
| `STUDENTS` -> `STUDENT_PERFORMANCE` | One-to-One (`1:1`) | `STUDENTS.student_id` -> `STUDENT_PERFORMANCE.student_id` | Calculated and updated by PL/SQL procedure `PR_CALCULATE_STUDENT_GRADES`. |
