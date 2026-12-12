-- ============================================================================
-- Student Performance and Attendance Dashboard
-- File: 04_plsql_grade_procedure.sql
-- Purpose: PL/SQL Stored Procedure to calculate and update student grades,
--          pass/fail status, attendance status, and rankings from MARKS
--          and ATTENDANCE tables.
-- ============================================================================

SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE pr_calculate_student_grades (
    p_pass_pct_threshold     IN NUMBER DEFAULT 40,
    p_pass_subj_min_mark     IN NUMBER DEFAULT 35,
    p_low_att_threshold      IN NUMBER DEFAULT 75
)
IS
    v_percentage        NUMBER(5, 2);
    v_result_status     VARCHAR2(10);
    v_grade             VARCHAR2(5);
    v_att_status        VARCHAR2(20);
    v_processed_count   NUMBER := 0;

    -- Cursor joining STUDENTS, aggregated MARKS, and ATTENDANCE
    CURSOR cur_student_metrics IS
        SELECT
            s.student_id,
            SUM(m.marks)                AS total_marks,
            COUNT(m.subject) * 100      AS max_marks,
            MIN(m.marks)                AS min_subject_mark,
            a.attendance_percentage
        FROM students s
        JOIN marks m
          ON s.student_id = m.student_id
        JOIN attendance a
          ON s.student_id = a.student_id
        GROUP BY s.student_id, a.attendance_percentage;

BEGIN
    -- Step 1: Loop through each student to compute percentage, pass/fail, and grade
    FOR rec IN cur_student_metrics LOOP
        v_percentage := ROUND((rec.total_marks / rec.max_marks) * 100, 2);

        -- Pass requires overall percentage >= 40% AND every subject mark >= 35
        IF v_percentage >= p_pass_pct_threshold
           AND rec.min_subject_mark >= p_pass_subj_min_mark THEN
            v_result_status := 'Pass';
        ELSE
            v_result_status := 'Fail';
        END IF;

        -- Assign letter grade
        IF v_result_status = 'Fail' THEN
            v_grade := 'F';
        ELSIF v_percentage >= 90 THEN
            v_grade := 'A+';
        ELSIF v_percentage >= 80 THEN
            v_grade := 'A';
        ELSIF v_percentage >= 70 THEN
            v_grade := 'B+';
        ELSIF v_percentage >= 60 THEN
            v_grade := 'B';
        ELSIF v_percentage >= 50 THEN
            v_grade := 'C';
        ELSIF v_percentage >= 40 THEN
            v_grade := 'D';
        ELSE
            v_grade := 'F';
        END IF;

        -- Attendance classification
        IF rec.attendance_percentage < p_low_att_threshold THEN
            v_att_status := 'Low Attendance';
        ELSE
            v_att_status := 'Good Attendance';
        END IF;

        -- Upsert into STUDENT_PERFORMANCE
        MERGE INTO student_performance sp
        USING (SELECT rec.student_id AS student_id FROM DUAL) src
           ON (sp.student_id = src.student_id)
        WHEN MATCHED THEN
            UPDATE SET
                sp.total_marks           = rec.total_marks,
                sp.max_marks             = rec.max_marks,
                sp.percentage            = v_percentage,
                sp.min_subject_mark      = rec.min_subject_mark,
                sp.grade                 = v_grade,
                sp.result_status         = v_result_status,
                sp.attendance_percentage = rec.attendance_percentage,
                sp.attendance_status     = v_att_status,
                sp.last_updated          = SYSDATE
        WHEN NOT MATCHED THEN
            INSERT (
                student_id, total_marks, max_marks, percentage,
                min_subject_mark, grade, result_status,
                attendance_percentage, attendance_status, last_updated
            )
            VALUES (
                rec.student_id, rec.total_marks, rec.max_marks, v_percentage,
                rec.min_subject_mark, v_grade, v_result_status,
                rec.attendance_percentage, v_att_status, SYSDATE
            );

        v_processed_count := v_processed_count + 1;
    END LOOP;

    -- Step 2: Update Overall Rank and Class Rank (ties receive identical ranks via RANK())
    MERGE INTO student_performance sp
    USING (
        SELECT
            sp2.student_id,
            RANK() OVER (ORDER BY sp2.percentage DESC) AS calc_overall_rank,
            RANK() OVER (PARTITION BY s.class_name ORDER BY sp2.percentage DESC) AS calc_class_rank
        FROM student_performance sp2
        JOIN students s ON sp2.student_id = s.student_id
    ) rnk
       ON (sp.student_id = rnk.student_id)
    WHEN MATCHED THEN
        UPDATE SET
            sp.overall_rank = rnk.calc_overall_rank,
            sp.class_rank   = rnk.calc_class_rank;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Successfully calculated and updated grades/ranks for ' || v_processed_count || ' students.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error in pr_calculate_student_grades: ' || SQLERRM);
        RAISE;
END pr_calculate_student_grades;
/

-- Execute the stored procedure to populate STUDENT_PERFORMANCE
BEGIN
    pr_calculate_student_grades;
END;
/
