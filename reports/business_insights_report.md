# Business Insights & Academic Analytics Report

## 1. Executive Summary

An integrated analysis of **25 students** (`125` subject-level exam records across `5` subjects and `2` classes: `CS-A` and `CS-B`) reveals strong overall academic standing paired with concentrated attendance and subject-level risks:

- **Total Students:** `25` (`13` in `CS-A`, `12` in `CS-B`)
- **Overall Average Score:** `65.88%`
- **Overall Average Attendance:** `79.64%`
- **Pass Rate:** `80.00%` (`20` Pass / `5` Fail)
- **Low-Attendance Alerts (`< 75%`):** `6` students (`24.0%` of the cohort)

---

## 2. Key Findings

### A. Strong Positive Link Between Attendance & Academic Performance
- Across the 24 students with complete attendance logs, attendance percentage and academic percentage show a strong positive correlation (`r = 0.8193`; `r = 0.5540` when including `STU122`, whose missing attendance record was flagged at `0.00%`).
- **4 out of 5 failing students** (`STU119` at `50.00%`, `STU111` at `60.00%`, `STU124` at `64.44%`, and `STU108` at `66.67%`) fall below the `75%` attendance threshold.
- Every student who scored **Grade `A` or `A+`** (`8` students) maintained **`>= 87.78%`** attendance.

### B. Class Comparison (`CS-A` vs `CS-B`)
| Metric | `CS-A` (13 Students) | `CS-B` (12 Students) |
| :--- | :---: | :---: |
| **Average Percentage** | `66.85%` | `64.83%` |
| **Average Attendance** | `83.85%` | `75.09%` |
| **Passed Students** | `10` (`76.92%`) | `10` (`83.33%`) |
| **Low-Attendance Students** | `2` | `4` |
| **Class Topper** | `STU101` Aarav Sharma (`93.60%`) | `STU117` Rahul Chatterjee (`92.00%`) |

- `CS-A` leads slightly in average score (`+2.02` percentage points) and substantially in average attendance (`+8.76` percentage points).
- `CS-B` has twice as many low-attendance students (`4` vs `2`), driven in part by `STU122` (missing attendance record) and `STU119` (`50.00%` attendance).

### C. Subject-Wise Performance & Bottlenecks
| Subject | Average Marks | Min | Max | Exam Absences |
| :--- | :---: | :---: | :---: | :---: |
| **Data Visualization** | `68.68` | `38` | `100` | `0` |
| **Database Management** | `67.92` | `35` | `93` | `0` |
| **Python Programming** | `65.48` | `0` | `96` | `1` |
| **Statistics** | `63.96` | `0` | `94` | `1` |
| **Mathematics** | `63.36` | `0` | `95` | `1` |

- **Mathematics (`63.36`)** and **Statistics (`63.96`)** are the lowest-scoring subjects and account for critical failures.
- Notably, `STU108` scored `55.20%` overall (`66`–`72` across four subjects) yet failed due to missing the `Statistics` exam (`0`), while `STU112` scored `41.00%` overall yet failed due to scoring `32` (`< 35`) in `Mathematics`.

### D. Top Performers & Grade Distribution
- **Grade Distribution:** `A+` (`2`), `A` (`6`), `B+` (`5`), `B` (`2`), `C` (`3`), `D` (`2`), `F` (`5`). Nearly one-third (`32%`) of the cohort achieved `A` or `A+`.
- **Top 5 Overall:**
  1. `STU101` Aarav Sharma (`CS-A`) — `93.60%` (`A+`)
  2. `STU117` Rahul Chatterjee (`CS-B`) — `92.00%` (`A+`)
  3. `STU125` Pranav Kulkarni (`CS-B`) — `89.00%` (`A`)
  4. `STU102` Priya Patel & `STU103` Rohan Verma (`CS-A`, tied) — `87.00%` (`A`)

---

## 3. Actionable Recommendations

1. **Early Attendance Intervention:** Issue automated mid-term alerts to students trending below `75%` attendance (`STU119`, `STU111`, `STU124`, `STU108`, `STU114`), especially in `CS-B`.
2. **Audit Missing Attendance Records:** Verify and backfill the missing attendance register for `STU122` (Riya Sen), who scored `59.00%` academically (`C`) despite having no logged attendance entries.
3. **Targeted Remedial Clinics:** Schedule extra problem-solving workshops in **Mathematics** and **Statistics**, and provide supplementary exam counselling for single-subject fail cases (`STU108` and `STU112`).
4. **Automate Data Validation at Entry:** Enforce database `CHECK` constraints (`marks BETWEEN 0 AND 100`, `present_days + absent_days = total_working_days`) at source to prevent out-of-range entries (`106`, `-5`, `95/90` days) observed in raw spreadsheets.
