# Power BI Interactive Dashboard Design Guide

> **Note:** Power BI Desktop is not installed in the current environment, so this guide provides the exact data connections, star schema setup, visual specifications, slicers, and drill-down interactions to build the `.pbix` report cleanly without creating a placeholder/fake `.pbix` file.

---

## 1. Data Source Setup

You can load data into Power BI Desktop using either:

1. **Oracle Database (Recommended for Production):**
   - `Get Data` -> `Database` -> `Oracle database`
   - Import tables `STUDENTS`, `MARKS`, `ATTENDANCE`, and `STUDENT_PERFORMANCE` (or import the pre-joined views `VW_STUDENT_PERFORMANCE_SUMMARY` and `VW_SUBJECT_WISE_PERFORMANCE`).
2. **Cleaned CSV Files (Quick Local Setup):**
   - `Get Data` -> `Text/CSV`
   - Import `data/cleaned_attendance.csv`, `data/cleaned_marks.csv`, and `data/cleaned_student_performance.csv`.
   - Create a `Students` dimension table by referencing `cleaned_attendance.csv` and keeping distinct `student_id`, `student_name`, `class_name`.

---

## 2. Report Pages & Layout Structure

Organize the dashboard into **3 clean pages** (16:9 canvas, `1280 x 720`, clean light theme with `#1E3A5F` navy primary, `#2B7A78` teal pass/good accent, `#D9534F` red alert/fail accent, and `#F4F6F9` card background):

### Page 1: Executive Overview (`Academic & Attendance Summary`)

1. **Top Header & Slicers Bar:**
   - Title: *Student Performance & Attendance Dashboard*
   - Slicers: `Class Name` (`CS-A`, `CS-B`), `Subject` (from `Marks[subject]`), `Grade` (`A+` to `F`), `Attendance Status` (`Good Attendance`, `Low Attendance`)
2. **KPI Card Row (6 Cards):**
   - **Total Students** -> `[Total Students]` (`25`)
   - **Average Marks** -> `[Average Marks (%)]` (`65.88%`)
   - **Average Attendance** -> `[Average Attendance (%)]` (`79.64%`)
   - **Pass Percentage** -> `[Pass Percentage]` (`80.00%`)
   - **Total Failed Students** -> `[Total Failed Students]` (`5`)
   - **Low-Attendance Students** -> `[Low-Attendance Students]` (`6`)
3. **Middle Row Visuals:**
   - **Grade Distribution** (Clustered Column Chart): Axis = `Student_Performance[grade]`, Values = `[Total Students]`
   - **Pass vs Fail Students** (Donut Chart): Legend = `Student_Performance[result_status]`, Values = `[Total Students]`
   - **Subject-wise Average Marks** (Clustered Bar Chart): Axis = `Marks[subject]`, Values = `[Average Subject Score]`
4. **Bottom Row Visuals:**
   - **Top 10 Students** (Horizontal Bar Chart / Table): Axis = `Students[student_name]`, Values = `Student_Performance[percentage]`, Visual-level filter `overall_rank <= 10`
   - **Student-wise Marks** (Clustered Column Chart with Scrollbar): Axis = `Students[student_name]`, Values = `Student_Performance[total_marks]`, Color-coded by `result_status`

### Page 2: Attendance & Risk Analysis

1. **Slicers:** `Class Name`, `Result Status`, `Attendance Status`
2. **Visuals:**
   - **Student Attendance Percentage** (Clustered Bar Chart sorted descending): Axis = `Students[student_name]`, Values = `[Average Attendance (%)]`, Constant reference line at `75%`
   - **Attendance vs Academic Performance** (Scatter Chart):
     - X-Axis = `Student_Performance[attendance_percentage]`
     - Y-Axis = `Student_Performance[percentage]`
     - Details = `Students[student_name]`
     - Legend = `Student_Performance[result_status]`
     - Size = `Student_Performance[total_marks]`
     - Add constant lines at `X = 75` (Attendance Threshold) and `Y = 40` (Pass Threshold) to highlight the 4 quadrants.
   - **Low-Attendance Student List** (Table Visual):
     - Filter: `attendance_percentage < 75`
     - Columns: `student_id`, `student_name`, `class_name`, `present_days`, `total_working_days`, `attendance_percentage`, `percentage`, `grade`, `result_status`, `attendance_note`

### Page 3: Student-Level Drillthrough (`Student Report Card`)

- Configure as a **Drillthrough Page** with `Students[student_id]` and `Students[student_name]` as Drillthrough fields.
- Displays:
  - Student Card (Name, ID, Class, Overall Rank, Class Rank, Grade, Result Status)
  - Attendance Gauge (`attendance_percentage` with target `75%`)
  - Subject-wise Marks Bar Chart (`Marks[subject]` vs `Marks[marks]`, showing `Absent` status if `marks = 0`)
  - Subject Marks Breakdown Table (`subject`, `marks`, `exam_status`, `Subject Pass/Fail`)

---

## 3. Required Drill-Down & Interactive Features (4 Interactions)

1. **Class -> Student -> Subject Hierarchy Drill-Down:**
   - Build a hierarchy `Class Name -> Student Name -> Subject` on the Marks Bar/Column chart.
   - Clicking **Drill Down** on `CS-A` reveals all 13 students in `CS-A`; drilling into a student reveals their 5 subject scores.
2. **Subject -> Class -> Student Drill-Down:**
   - Build a hierarchy `Subject -> Class Name -> Student Name` on the Subject-wise Average Marks chart.
   - Users can inspect `Mathematics` (lowest average at `63.36`), drill into `CS-A` vs `CS-B`, and see which students scored low or were absent.
3. **Grade -> Result Status -> Student Drill-Down:**
   - On the Grade Distribution visual (`Grade -> Student Name`), clicking a grade (e.g., `F`) both cross-filters the dashboard AND allows drilling down to inspect the 5 failing students (`STU108`, `STU111`, `STU112`, `STU119`, `STU124`).
4. **Right-Click Student Drillthrough (`Page 3: Student Report Card`):**
   - From **Top 10 Students**, **Low-Attendance Student List**, or **Attendance vs Academic Performance** scatter plot, right-click any student -> `Drill through` -> `Student Report Card` to view their individual subject marks and attendance breakdown.
