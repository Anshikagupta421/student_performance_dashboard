-- ============================================================================
-- Student Performance and Attendance Dashboard
-- File: 05_views.sql
-- Purpose: Oracle SQL Views designed for direct consumption by Power BI.
-- ============================================================================

-- 1. Main Student Performance View (Student-level fact + dimension attributes)
CREATE OR REPLACE VIEW vw_student_performance_summary AS
SELECT
    s.student_id,
    s.student_name,
    s.class_name,
    sp.total_marks,
    sp.max_marks,
    sp.percentage,
    sp.min_subject_mark,
    sp.grade,
    sp.result_status,
    a.total_working_days,
    a.present_days,
    a.absent_days,
    sp.attendance_percentage,
    sp.attendance_status,
    a.attendance_note,
    sp.overall_rank,
    sp.class_rank
FROM students s
JOIN student_performance sp ON s.student_id = sp.student_id
JOIN attendance a           ON s.student_id = a.student_id;

-- 2. Subject-wise Performance View (For Subject Slicers and Drill-Downs)
CREATE OR REPLACE VIEW vw_subject_wise_performance AS
SELECT
    s.student_id,
    s.student_name,
    s.class_name,
    m.subject,
    m.marks,
    m.exam_status,
    CASE WHEN m.marks >= 35 THEN 'Pass' ELSE 'Fail' END AS subject_result,
    sp.percentage          AS overall_percentage,
    sp.grade               AS overall_grade,
    sp.result_status       AS overall_result_status,
    sp.attendance_percentage,
    sp.attendance_status,
    sp.overall_rank,
    sp.class_rank
FROM marks m
JOIN students s             ON m.student_id = s.student_id
JOIN student_performance sp ON m.student_id = sp.student_id;

-- 3. Class-wise Summary KPIs View
CREATE OR REPLACE VIEW vw_class_summary_kpis AS
SELECT
    s.class_name,
    COUNT(*) AS total_students,
    ROUND(AVG(sp.percentage), 2) AS avg_percentage,
    ROUND(AVG(sp.attendance_percentage), 2) AS avg_attendance_pct,
    SUM(CASE WHEN sp.result_status = 'Pass' THEN 1 ELSE 0 END) AS passed_students,
    SUM(CASE WHEN sp.result_status = 'Fail' THEN 1 ELSE 0 END) AS failed_students,
    ROUND((SUM(CASE WHEN sp.result_status = 'Pass' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS pass_percentage,
    SUM(CASE WHEN sp.attendance_status = 'Low Attendance' THEN 1 ELSE 0 END) AS low_attendance_count
FROM student_performance sp
JOIN students s ON sp.student_id = s.student_id
GROUP BY s.class_name;

-- 4. Low-Attendance Alerts View (< 75%)
CREATE OR REPLACE VIEW vw_low_attendance_alerts AS
SELECT
    s.student_id,
    s.student_name,
    s.class_name,
    a.present_days,
    a.absent_days,
    a.total_working_days,
    a.attendance_percentage,
    a.attendance_note,
    sp.percentage AS academic_percentage,
    sp.grade,
    sp.result_status
FROM attendance a
JOIN students s             ON a.student_id = s.student_id
JOIN student_performance sp ON a.student_id = sp.student_id
WHERE a.attendance_percentage < 75;

-- 5. Top 10 Students View
CREATE OR REPLACE VIEW vw_top_students AS
SELECT
    sp.overall_rank,
    sp.class_rank,
    s.student_id,
    s.student_name,
    s.class_name,
    sp.total_marks,
    sp.percentage,
    sp.grade,
    sp.attendance_percentage
FROM student_performance sp
JOIN students s ON sp.student_id = s.student_id
WHERE sp.overall_rank <= 10;
