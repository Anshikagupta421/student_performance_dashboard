-- ============================================================================
-- Student Performance and Attendance Dashboard
-- File: 02_insert_data.sql
-- Purpose: Insert cleaned Students, Marks, and Attendance records.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Insert STUDENTS (25 students across CS-A and CS-B)
-- ----------------------------------------------------------------------------
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU101', 'Aarav Sharma', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU102', 'Priya Patel', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU103', 'Rohan Verma', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU104', 'Sneha Iyer', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU105', 'Kabir Nair', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU106', 'Ananya Gupta', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU107', 'Vikram Singh', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU108', 'Meera Joshi', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU109', 'Arjun Reddy', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU110', 'Divya Menon', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU111', 'Karan Malhotra', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU112', 'Pooja Kulkarni', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU113', 'Siddharth Rao', 'CS-A');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU114', 'Neha Deshmukh', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU115', 'Aditya Kumar', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU116', 'Ishita Roy', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU117', 'Rahul Chatterjee', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU118', 'Tanvi Bansal', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU119', 'Manish Tiwari', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU120', 'Kavya Krishnan', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU121', 'Harsh Vardhan', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU122', 'Riya Sen', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU123', 'Nikhil Kapoor', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU124', 'Shreya Das', 'CS-B');
INSERT INTO students (student_id, student_name, class_name) VALUES ('STU125', 'Pranav Kulkarni', 'CS-B');

-- ----------------------------------------------------------------------------
-- 2. Insert MARKS (125 subject records: 25 students x 5 subjects)
-- ----------------------------------------------------------------------------
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU101', 'Data Visualization', 91, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU101', 'Database Management', 92, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU101', 'Mathematics', 95, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU101', 'Python Programming', 96, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU101', 'Statistics', 94, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU102', 'Data Visualization', 85, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU102', 'Database Management', 86, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU102', 'Mathematics', 88, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU102', 'Python Programming', 90, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU102', 'Statistics', 86, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU103', 'Data Visualization', 88, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU103', 'Database Management', 89, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU103', 'Mathematics', 85, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU103', 'Python Programming', 84, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU103', 'Statistics', 89, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU104', 'Data Visualization', 100, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU104', 'Database Management', 80, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU104', 'Mathematics', 82, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU104', 'Python Programming', 84, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU104', 'Statistics', 79, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU105', 'Data Visualization', 75, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU105', 'Database Management', 74, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU105', 'Mathematics', 76, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU105', 'Python Programming', 78, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU105', 'Statistics', 72, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU106', 'Data Visualization', 74, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU106', 'Database Management', 68, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU106', 'Mathematics', 70, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU106', 'Python Programming', 72, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU106', 'Statistics', 66, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU107', 'Data Visualization', 64, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU107', 'Database Management', 65, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU107', 'Mathematics', 62, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU107', 'Python Programming', 60, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU107', 'Statistics', 59, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU108', 'Data Visualization', 66, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU108', 'Database Management', 72, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU108', 'Mathematics', 68, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU108', 'Python Programming', 70, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU108', 'Statistics', 0, 'Absent');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU109', 'Data Visualization', 56, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU109', 'Database Management', 58, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU109', 'Mathematics', 54, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU109', 'Python Programming', 52, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU109', 'Statistics', 55, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU110', 'Data Visualization', 47, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU110', 'Database Management', 45, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU110', 'Mathematics', 48, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU110', 'Python Programming', 50, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU110', 'Statistics', 45, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU111', 'Data Visualization', 40, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU111', 'Database Management', 38, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU111', 'Mathematics', 0, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU111', 'Python Programming', 42, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU111', 'Statistics', 36, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU112', 'Data Visualization', 46, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU112', 'Database Management', 44, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU112', 'Mathematics', 32, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU112', 'Python Programming', 40, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU112', 'Statistics', 43, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU113', 'Data Visualization', 79, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU113', 'Database Management', 78, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU113', 'Mathematics', 80, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU113', 'Python Programming', 82, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU113', 'Statistics', 81, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU114', 'Data Visualization', 55, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU114', 'Database Management', 50, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU114', 'Mathematics', 52, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU114', 'Python Programming', 48, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU114', 'Statistics', 50, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU115', 'Data Visualization', 79, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU115', 'Database Management', 80, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU115', 'Mathematics', 78, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU115', 'Python Programming', 76, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU115', 'Statistics', 77, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU116', 'Data Visualization', 76, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU116', 'Database Management', 82, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU116', 'Mathematics', 75, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU116', 'Python Programming', 78, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU116', 'Statistics', 79, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU117', 'Data Visualization', 92, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU117', 'Database Management', 93, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU117', 'Mathematics', 91, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU117', 'Python Programming', 90, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU117', 'Statistics', 94, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU118', 'Data Visualization', 83, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU118', 'Database Management', 86, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU118', 'Mathematics', 84, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU118', 'Python Programming', 85, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU118', 'Statistics', 82, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU119', 'Data Visualization', 52, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU119', 'Database Management', 55, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU119', 'Mathematics', 0, 'Absent');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU119', 'Python Programming', 0, 'Absent');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU119', 'Statistics', 48, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU120', 'Data Visualization', 64, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU120', 'Database Management', 62, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU120', 'Mathematics', 65, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU120', 'Python Programming', 68, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU120', 'Statistics', 66, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU121', 'Data Visualization', 45, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU121', 'Database Management', 44, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU121', 'Mathematics', 42, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU121', 'Python Programming', 41, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU121', 'Statistics', 43, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU122', 'Data Visualization', 62, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU122', 'Database Management', 60, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU122', 'Mathematics', 58, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU122', 'Python Programming', 56, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU122', 'Statistics', 59, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU123', 'Data Visualization', 70, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU123', 'Database Management', 71, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU123', 'Mathematics', 74, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU123', 'Python Programming', 73, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU123', 'Statistics', 72, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU124', 'Data Visualization', 38, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU124', 'Database Management', 35, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU124', 'Mathematics', 36, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU124', 'Python Programming', 34, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU124', 'Statistics', 37, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU125', 'Data Visualization', 90, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU125', 'Database Management', 91, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU125', 'Mathematics', 89, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU125', 'Python Programming', 88, 'Present');
INSERT INTO marks (student_id, subject, marks, exam_status) VALUES ('STU125', 'Statistics', 87, 'Present');

-- ----------------------------------------------------------------------------
-- 3. Insert ATTENDANCE (25 student attendance records)
-- ----------------------------------------------------------------------------
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU101', 90, 88, 2, 97.78, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU102', 90, 84, 6, 93.33, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU103', 90, 81, 9, 90.00, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU104', 90, 79, 11, 87.78, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU105', 90, 78, 12, 86.67, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU106', 90, 75, 15, 83.33, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU107', 90, 72, 18, 80.00, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU108', 90, 60, 30, 66.67, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU109', 90, 70, 20, 77.78, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU110', 90, 90, 0, 100.00, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU111', 90, 54, 36, 60.00, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU112', 90, 68, 22, 75.56, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU113', 90, 82, 8, 91.11, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU114', 90, 63, 27, 70.00, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU115', 90, 83, 7, 92.22, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU116', 90, 80, 10, 88.89, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU117', 90, 87, 3, 96.67, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU118', 90, 85, 5, 94.44, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU119', 90, 45, 45, 50.00, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU120', 90, 76, 14, 84.44, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU121', 90, 71, 19, 78.89, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU122', 90, 0, 90, 0.00, 'Missing Attendance Record');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU123', 90, 77, 13, 85.56, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU124', 90, 58, 32, 64.44, 'Complete');
INSERT INTO attendance (student_id, total_working_days, present_days, absent_days, attendance_percentage, attendance_note) VALUES ('STU125', 90, 86, 4, 95.56, 'Complete');

COMMIT;

-- Note: Run 04_plsql_grade_procedure.sql next to calculate and populate
--       the STUDENT_PERFORMANCE table (grades, pass/fail, and ranks).
