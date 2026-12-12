# Data Validation Report

## 1. Validation Scope & Methodology

This report verifies that all calculations produced by the Python pipeline (`python/data_cleaning_and_analysis.py`) match the relational SQL/PL-SQL business rules (`sql/03_queries.sql`, `sql/04_plsql_grade_procedure.sql`) across all **25 students** and **125 subject mark records**.

Cross-validation was executed via `python/validate_results.py`, which loads `data/cleaned_marks.csv` and `data/cleaned_attendance.csv` into a relational SQL database, executes the equivalent SQL/PL-SQL grading and ranking logic (`RANK() OVER`), and compares **325 fields** (`13 metrics x 25 students`) row-by-row against `data/cleaned_student_performance.csv`.

- **Total Students Verified:** `25`
- **Total Fields Compared:** `325`
- **Mismatches Found:** `0` (`100%` consistency)

---

## 2. Business Rules Verified

| Metric | Rule / Formula | Python Implementation | Oracle SQL / PL-SQL |
| :--- | :--- | :--- | :--- |
| **Total Marks** | Sum of 5 subject marks (max 500) | `marks.sum()` | `SUM(m.marks)` |
| **Academic Percentage** | `(total_marks / max_marks) * 100` | `round(..., 2)` | `ROUND((SUM(m.marks) / max_marks) * 100, 2)` |
| **Attendance Percentage** | `(present_days / total_working_days) * 100` | `round(..., 2)` | `ROUND((present_days / total_working_days) * 100, 2)` |
| **Pass / Fail Status** | `percentage >= 40.0` AND `min_subject_mark >= 35` | `apply(...)` | `IF percentage >= 40 AND min_subject_mark >= 35` |
| **Grade Scale** | Fail -> `F`; `>=90` `A+`, `>=80` `A`, `>=70` `B+`, `>=60` `B`, `>=50` `C`, `>=40` `D` | `assign_grade()` | `IF / ELSIF` block in `PR_CALCULATE_STUDENT_GRADES` |
| **Attendance Flag** | `attendance_percentage < 75.0` -> `Low Attendance` | `apply(...)` | `IF attendance_percentage < 75` |
| **Student Rankings** | Competition ranking (ties share same rank) | `rank(method="min", ascending=False)` | `RANK() OVER (ORDER BY percentage DESC)` |

---

## 3. Special Edge Cases Checked Manually

### A. Absent Students in Exams
1. **`STU108` (Meera Joshi, CS-A):**
   - Raw `Statistics` mark was missing (`NaN` / exam absent).
   - Handled as `marks = 0`, `exam_status = 'Absent'`.
   - Total = `68 + 72 + 70 + 66 + 0 = 276 / 500 = 55.20%`.
   - Even though `55.20% >= 40%`, `min_subject_mark = 0 < 35`, so `result_status = 'Fail'` and `grade = 'F'`. Verified identical in Python and SQL.
2. **`STU119` (Manish Tiwari, CS-B):**
   - Absent in `Mathematics` and `Python Programming` (`marks = 0`, `exam_status = 'Absent'`).
   - Total = `0 + 55 + 0 + 52 + 48 = 155 / 500 = 31.00%`, `result_status = 'Fail'`, `grade = 'F'`, Rank `25`. Verified identical.

### B. Missing & Out-of-Range Attendance Records
1. **`STU105` (Kabir Nair, CS-A):** Missing `absent_days` imputed as `90 - 78 = 12` (`86.67%`).
2. **`STU114` (Neha Deshmukh, CS-B):** Missing `present_days` imputed as `90 - 27 = 63` (`70.00%`, `Low Attendance`).
3. **`STU122` (Riya Sen, CS-B):** Both `present_days` and `absent_days` were missing in raw data. Handled conservatively by setting `present_days = 0`, `absent_days = 90` (`0.00%`, flagged as `Missing Attendance Record` and `Low Attendance`) so the missing record triggers administrative follow-up.
4. **`STU110` (Divya Menon, CS-A):** Raw `present_days = 95` exceeded `total_working_days = 90`. Clamped to `90` present, `0` absent (`100.00%`).

### C. Out-of-Range Marks & Duplicate Removal
1. **Duplicates removed:** 1 duplicate `(STU101, Mathematics)` row in `raw_marks.csv` (`126 -> 125` rows) and 1 duplicate `STU101` row in `raw_attendance.csv` (`26 -> 25` rows).
2. **`STU104` (Sneha Iyer, CS-A):** Raw `Data Visualization` mark `106` (> 100) capped to `100`, yielding `425 / 500 = 85.00%` (`A`, Rank `6`).
3. **`STU111` (Karan Malhotra, CS-A):** Raw `Mathematics` mark `-5` (< 0) corrected to `0`, yielding `156 / 500 = 31.20%` (`F`, Rank `24`).
4. **`STU112` (Pooja Kulkarni, CS-A):** Scored `41.00%` overall (`205 / 500`) but `32` in `Mathematics` (`< 35`), correctly classified as `Fail` / `F`.

### D. Students with Equal Marks (Tie Handling)
1. **Tie at 87.00% (435/500) in `CS-A`:**
   - `STU102` (Priya Patel) and `STU103` (Rohan Verma) both share **Overall Rank 4** and **Class Rank 2**.
   - Next student `STU104` (85.00%) receives **Overall Rank 6** and **Class Rank 4**.
2. **Tie at 78.00% (390/500) in `CS-B`:**
   - `STU115` (Aditya Kumar) and `STU116` (Ishita Roy) both share **Overall Rank 9** and **Class Rank 4**.
   - Next student `STU105` (75.00%) receives **Overall Rank 11**; next `CS-B` student `STU123` (72.00%) receives **Class Rank 6**.

---

## 4. Full 25-Student Validated Results Table

| Overall Rank | Class Rank | Student ID | Student Name | Class | Total Marks | % | Min Subject | Grade | Result | Attendance % | Attendance Status |
| :---: | :---: | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| 1 | 1 | `STU101` | Aarav Sharma | CS-A | 468 | 93.60 | 91 | A+ | Pass | 97.78 | Good Attendance |
| 2 | 1 | `STU117` | Rahul Chatterjee | CS-B | 460 | 92.00 | 90 | A+ | Pass | 96.67 | Good Attendance |
| 3 | 2 | `STU125` | Pranav Kulkarni | CS-B | 445 | 89.00 | 87 | A | Pass | 95.56 | Good Attendance |
| 4 | 2 | `STU102` | Priya Patel | CS-A | 435 | 87.00 | 85 | A | Pass | 93.33 | Good Attendance |
| 4 | 2 | `STU103` | Rohan Verma | CS-A | 435 | 87.00 | 84 | A | Pass | 90.00 | Good Attendance |
| 6 | 4 | `STU104` | Sneha Iyer | CS-A | 425 | 85.00 | 79 | A | Pass | 87.78 | Good Attendance |
| 7 | 3 | `STU118` | Tanvi Bansal | CS-B | 420 | 84.00 | 82 | A | Pass | 94.44 | Good Attendance |
| 8 | 5 | `STU113` | Siddharth Rao | CS-A | 400 | 80.00 | 78 | A | Pass | 91.11 | Good Attendance |
| 9 | 4 | `STU115` | Aditya Kumar | CS-B | 390 | 78.00 | 76 | B+ | Pass | 92.22 | Good Attendance |
| 9 | 4 | `STU116` | Ishita Roy | CS-B | 390 | 78.00 | 75 | B+ | Pass | 88.89 | Good Attendance |
| 11 | 6 | `STU105` | Kabir Nair | CS-A | 375 | 75.00 | 72 | B+ | Pass | 86.67 | Good Attendance |
| 12 | 6 | `STU123` | Nikhil Kapoor | CS-B | 360 | 72.00 | 70 | B+ | Pass | 85.56 | Good Attendance |
| 13 | 7 | `STU106` | Ananya Gupta | CS-A | 350 | 70.00 | 66 | B+ | Pass | 83.33 | Good Attendance |
| 14 | 7 | `STU120` | Kavya Krishnan | CS-B | 325 | 65.00 | 62 | B | Pass | 84.44 | Good Attendance |
| 15 | 8 | `STU107` | Vikram Singh | CS-A | 310 | 62.00 | 59 | B | Pass | 80.00 | Good Attendance |
| 16 | 8 | `STU122` | Riya Sen | CS-B | 295 | 59.00 | 56 | C | Pass | 0.00 | Low Attendance |
| 17 | 9 | `STU108` | Meera Joshi | CS-A | 276 | 55.20 | 0 | F | Fail | 66.67 | Low Attendance |
| 18 | 10 | `STU109` | Arjun Reddy | CS-A | 275 | 55.00 | 52 | C | Pass | 77.78 | Good Attendance |
| 19 | 9 | `STU114` | Neha Deshmukh | CS-B | 255 | 51.00 | 48 | C | Pass | 70.00 | Low Attendance |
| 20 | 11 | `STU110` | Divya Menon | CS-A | 235 | 47.00 | 45 | D | Pass | 100.00 | Good Attendance |
| 21 | 10 | `STU121` | Harsh Vardhan | CS-B | 215 | 43.00 | 41 | D | Pass | 78.89 | Good Attendance |
| 22 | 12 | `STU112` | Pooja Kulkarni | CS-A | 205 | 41.00 | 32 | F | Fail | 75.56 | Good Attendance |
| 23 | 11 | `STU124` | Shreya Das | CS-B | 180 | 36.00 | 34 | F | Fail | 64.44 | Low Attendance |
| 24 | 13 | `STU111` | Karan Malhotra | CS-A | 156 | 31.20 | 0 | F | Fail | 60.00 | Low Attendance |
| 25 | 12 | `STU119` | Manish Tiwari | CS-B | 155 | 31.00 | 0 | F | Fail | 50.00 | Low Attendance |
