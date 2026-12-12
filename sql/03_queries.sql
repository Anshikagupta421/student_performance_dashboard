-- ============================================================================
-- Student Performance and Attendance Dashboard
-- File: 03_queries.sql
-- Purpose: Analytical Oracle SQL queries for student performance, subject-wise
--          marks, grade distribution, pass/fail, attendance, and toppers.
-- ============================================================================

-- 1. Complete Student Performance Summary (Ordered by Overall Rank)
SELECT
    sp.overall_rank,
    sp.class_rank,
    s.student_id,
    s.student_name,
    s.class_name,
    sp.total_marks,
    sp.max_marks,
    sp.percentage,
    sp.grade,
    sp.result_status,
    a.present_days,
    a.total_working_days,
    sp.attendance_percentage,
    sp.attendance_status
FROM student_performance sp
JOIN students s   ON sp.student_id = s.student_id
JOIN attendance a ON sp.student_id = a.student_id
ORDER BY sp.overall_rank, s.student_id;

-- 2. Overall Executive KPIs
SELECT
    COUNT(*) AS total_students,
    ROUND(AVG(percentage), 2) AS avg_percentage,
    ROUND(AVG(attendance_percentage), 2) AS avg_attendance_pct,
    SUM(CASE WHEN result_status = 'Pass' THEN 1 ELSE 0 END) AS passed_students,
    SUM(CASE WHEN result_status = 'Fail' THEN 1 ELSE 0 END) AS failed_students,
    ROUND(
        (SUM(CASE WHEN result_status = 'Pass' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2
    ) AS pass_percentage,
    SUM(CASE WHEN attendance_status = 'Low Attendance' THEN 1 ELSE 0 END) AS low_attendance_students
FROM student_performance;

-- 3. Subject-wise Marks Analysis (Average, Minimum, Maximum, Absentees)
SELECT
    m.subject,
    COUNT(*) AS total_records,
    ROUND(AVG(m.marks), 2) AS avg_marks,
    MIN(m.marks) AS min_marks,
    MAX(m.marks) AS max_marks,
    SUM(CASE WHEN m.exam_status = 'Absent' THEN 1 ELSE 0 END) AS exam_absences,
    SUM(CASE WHEN m.marks < 35 THEN 1 ELSE 0 END) AS subject_failures
FROM marks m
GROUP BY m.subject
ORDER BY avg_marks DESC;

-- 4. Class-wise and Subject-wise Average Marks
SELECT
    s.class_name,
    m.subject,
    ROUND(AVG(m.marks), 2) AS avg_marks
FROM marks m
JOIN students s ON m.student_id = s.student_id
GROUP BY s.class_name, m.subject
ORDER BY s.class_name, avg_marks DESC;

-- 5. Grade Distribution
SELECT
    grade,
    COUNT(*) AS student_count,
    ROUND((COUNT(*) / SUM(COUNT(*)) OVER ()) * 100, 2) AS pct_of_students
FROM student_performance
GROUP BY grade
ORDER BY CASE grade
    WHEN 'A+' THEN 1
    WHEN 'A'  THEN 2
    WHEN 'B+' THEN 3
    WHEN 'B'  THEN 4
    WHEN 'C'  THEN 5
    WHEN 'D'  THEN 6
    WHEN 'F'  THEN 7
    ELSE 8
END;

-- 6. Pass / Fail Analysis (Overall and by Class)
SELECT
    s.class_name,
    COUNT(*) AS total_students,
    SUM(CASE WHEN sp.result_status = 'Pass' THEN 1 ELSE 0 END) AS pass_count,
    SUM(CASE WHEN sp.result_status = 'Fail' THEN 1 ELSE 0 END) AS fail_count,
    ROUND(
        (SUM(CASE WHEN sp.result_status = 'Pass' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2
    ) AS pass_percentage
FROM student_performance sp
JOIN students s ON sp.student_id = s.student_id
GROUP BY s.class_name
ORDER BY s.class_name;

-- 7. Attendance Analysis & Low-Attendance Student List (< 75%)
SELECT
    s.student_id,
    s.student_name,
    s.class_name,
    a.total_working_days,
    a.present_days,
    a.absent_days,
    a.attendance_percentage,
    a.attendance_note,
    sp.percentage AS academic_percentage,
    sp.result_status
FROM attendance a
JOIN students s            ON a.student_id = s.student_id
JOIN student_performance sp ON a.student_id = sp.student_id
WHERE a.attendance_percentage < 75
ORDER BY a.attendance_percentage ASC, s.student_id;

-- 8. Class Toppers Identification (Rank 1 per Class, supports ties)
SELECT
    s.class_name,
    sp.class_rank,
    s.student_id,
    s.student_name,
    sp.total_marks,
    sp.percentage,
    sp.grade
FROM student_performance sp
JOIN students s ON sp.student_id = s.student_id
WHERE sp.class_rank = 1
ORDER BY s.class_name;

-- 9. Top 10 Students Overall (including ties)
SELECT
    sp.overall_rank,
    s.student_id,
    s.student_name,
    s.class_name,
    sp.total_marks,
    sp.percentage,
    sp.grade,
    sp.attendance_percentage
FROM student_performance sp
JOIN students s ON sp.student_id = s.student_id
WHERE sp.overall_rank <= 10
ORDER BY sp.overall_rank, s.student_id;

-- 10. Tied Marks Verification Query
SELECT
    sp.percentage,
    sp.overall_rank,
    COUNT(*) AS tied_student_count,
    LISTAGG(s.student_id || ' (' || s.student_name || ')', ', ')
        WITHIN GROUP (ORDER BY s.student_id) AS tied_students
FROM student_performance sp
JOIN students s ON sp.student_id = s.student_id
GROUP BY sp.percentage, sp.overall_rank
HAVING COUNT(*) > 1
ORDER BY sp.percentage DESC;
