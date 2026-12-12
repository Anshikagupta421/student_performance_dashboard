// Student Performance & Attendance Live Dashboard
// Loads cleaned CSV datasets directly when served via VS Code Live Server (Go Live)

const SUBJECT_PASS_MARK = 35;
const GRADE_ORDER = ["A+", "A", "B+", "B", "C", "D", "F"];
const GRADE_COLORS = {
  "A+": "#0f766e",
  "A": "#14b8a6",
  "B+": "#2563eb",
  "B": "#60a5fa",
  "C": "#d97706",
  "D": "#f59e0b",
  "F": "#dc2626",
};

const state = {
  students: [],
  marks: [],
  filters: {
    className: "All",
    subject: "All",
    studentId: "All",
    studentName: "All",
    grade: "All",
    attendance: "All",
    search: "",
  },
  sort: {
    key: "overall_rank",
    asc: true,
  },
  activeTab: "overview",
};

function parseCSV(text) {
  const lines = text.trim().split(/\r?\n/);
  const headers = lines[0].split(",").map((h) => h.trim());
  return lines.slice(1).filter(Boolean).map((line) => {
    const values = line.split(",").map((v) => v.trim());
    const obj = {};
    headers.forEach((h, i) => {
      const val = values[i] ?? "";
      if (val !== "" && !Number.isNaN(Number(val)) && !h.includes("id") && !h.includes("name")) {
        obj[h] = Number(val);
      } else {
        obj[h] = val;
      }
    });
    return obj;
  });
}

async function loadDatasets() {
  const [perfRes, marksRes] = await Promise.all([
    fetch("./data/cleaned_student_performance.csv"),
    fetch("./data/cleaned_marks.csv"),
  ]);
  if (!perfRes.ok || !marksRes.ok) {
    throw new Error("Unable to load cleaned CSV files. Please run via VS Code Live Server (Go Live).");
  }
  const [perfText, marksText] = await Promise.all([perfRes.text(), marksRes.text()]);
  state.students = parseCSV(perfText);
  state.marks = parseCSV(marksText);
}

function populateStudentFilters() {
  const idSelect = document.getElementById("filter-student-id");
  const nameSelect = document.getElementById("filter-student-name");
  const pool =
    state.filters.className === "All"
      ? state.students
      : state.students.filter((s) => s.class_name === state.filters.className);

  const byId = [...pool].sort((a, b) => a.student_id.localeCompare(b.student_id));
  const byName = [...pool].sort((a, b) => a.student_name.localeCompare(b.student_name));

  idSelect.innerHTML =
    `<option value="All">All Student IDs</option>` +
    byId.map((s) => `<option value="${s.student_id}">${s.student_id}</option>`).join("");
  nameSelect.innerHTML =
    `<option value="All">All Students</option>` +
    byName.map((s) => `<option value="${s.student_name}">${s.student_name}</option>`).join("");

  if (!byId.some((s) => s.student_id === state.filters.studentId)) {
    state.filters.studentId = "All";
  }
  if (!byName.some((s) => s.student_name === state.filters.studentName)) {
    state.filters.studentName = "All";
  }
  idSelect.value = state.filters.studentId;
  nameSelect.value = state.filters.studentName;
}

function getFilteredStudents() {
  const { className, studentId, studentName, grade, attendance, search } = state.filters;
  const q = search.trim().toLowerCase();

  return state.students.filter((s) => {
    if (className !== "All" && s.class_name !== className) return false;
    if (studentId !== "All" && s.student_id !== studentId) return false;
    if (studentName !== "All" && s.student_name !== studentName) return false;
    if (grade !== "All" && s.grade !== grade) return false;
    if (attendance !== "All" && s.attendance_status !== attendance) return false;
    if (
      q &&
      !s.student_name.toLowerCase().includes(q) &&
      !s.student_id.toLowerCase().includes(q)
    ) {
      return false;
    }
    return true;
  });
}

function getFilteredSubjectMarks(filteredIds) {
  const { subject } = state.filters;
  return state.marks.filter((m) => {
    if (!filteredIds.has(m.student_id)) return false;
    if (subject !== "All" && m.subject !== subject) return false;
    return true;
  });
}

function getDisplayScore(student, filteredMarksMap) {
  if (state.filters.subject === "All") {
    return {
      scoreLabel: `${student.percentage.toFixed(1)}%`,
      scoreValue: student.percentage,
      marksText: `${student.total_marks}/${student.max_marks}`,
      status: student.result_status,
    };
  }
  const subjMark = filteredMarksMap.get(student.student_id);
  const val = subjMark ? subjMark.marks : 0;
  return {
    scoreLabel: `${val}/100`,
    scoreValue: val,
    marksText: `${val}/100`,
    status: val >= SUBJECT_PASS_MARK ? "Pass" : "Fail",
  };
}

function showTooltip(event, html) {
  const tip = document.getElementById("chart-tooltip");
  tip.innerHTML = html;
  tip.hidden = false;
  const pad = 14;
  const left = Math.min(window.innerWidth - 270, event.clientX + pad);
  const top = Math.min(window.innerHeight - 90, event.clientY + pad);
  tip.style.left = `${Math.max(8, left)}px`;
  tip.style.top = `${Math.max(8, top)}px`;
}

function hideTooltip() {
  document.getElementById("chart-tooltip").hidden = true;
}

function renderKPIs(filtered, filteredMarks) {
  const count = filtered.length;
  const avgMarks = count
    ? state.filters.subject === "All"
      ? filtered.reduce((acc, s) => acc + s.percentage, 0) / count
      : filteredMarks.reduce((acc, m) => acc + m.marks, 0) / Math.max(1, filteredMarks.length)
    : 0;
  const avgAtt = count ? filtered.reduce((acc, s) => acc + s.attendance_percentage, 0) / count : 0;
  const passed =
    state.filters.subject === "All"
      ? filtered.filter((s) => s.result_status === "Pass").length
      : filteredMarks.filter((m) => m.marks >= SUBJECT_PASS_MARK).length;
  const failed = count - passed;
  const passPct = count ? (passed / count) * 100 : 0;
  const lowAtt = filtered.filter((s) => s.attendance_percentage < 75).length;

  document.getElementById("kpi-total").textContent = count;
  document.getElementById("kpi-avg-marks").textContent = `${avgMarks.toFixed(2)}%`;
  document.getElementById("kpi-avg-marks-sub").textContent =
    state.filters.subject === "All" ? "Overall percentage" : `${state.filters.subject} avg`;
  document.getElementById("kpi-avg-att").textContent = `${avgAtt.toFixed(2)}%`;
  document.getElementById("kpi-pass-pct").textContent = `${passPct.toFixed(2)}%`;
  document.getElementById("kpi-pass-sub").textContent = `${passed} of ${count} passed`;
  document.getElementById("kpi-failed").textContent = failed;
  document.getElementById("kpi-low-att").textContent = lowAtt;

  const activeParts = [];
  if (state.filters.className !== "All") activeParts.push(`Class: ${state.filters.className}`);
  if (state.filters.subject !== "All") activeParts.push(`Subject: ${state.filters.subject}`);
  if (state.filters.studentId !== "All") activeParts.push(`ID: ${state.filters.studentId}`);
  if (state.filters.studentName !== "All") activeParts.push(`Name: ${state.filters.studentName}`);
  if (state.filters.grade !== "All") activeParts.push(`Grade: ${state.filters.grade}`);
  if (state.filters.attendance !== "All") activeParts.push(`Attendance: ${state.filters.attendance}`);
  if (state.filters.search.trim()) activeParts.push(`Search: "${state.filters.search.trim()}"`);

  document.getElementById("filter-summary").textContent = activeParts.length
    ? `Showing ${count} of ${state.students.length} students (${activeParts.join(" · ")})`
    : `Showing all ${count} students across CS-A and CS-B`;
}

function renderGradeChart(filtered) {
  const container = document.getElementById("chart-grades");
  const counts = Object.fromEntries(GRADE_ORDER.map((g) => [g, 0]));
  filtered.forEach((s) => {
    if (counts[s.grade] !== undefined) counts[s.grade] += 1;
  });

  const maxCount = Math.max(1, ...Object.values(counts));
  const w = 480;
  const h = 240;
  const padL = 34;
  const padB = 34;
  const padT = 22;
  const plotH = h - padB - padT;
  const barW = 42;
  const gap = 18;

  const bars = GRADE_ORDER.map((grade, idx) => {
    const val = counts[grade];
    const barH = (val / maxCount) * plotH;
    const x = padL + idx * (barW + gap) + 12;
    const y = padT + plotH - barH;
    const active = state.filters.grade === grade ? 'stroke="#0f172a" stroke-width="2.5"' : "";
    return `
      <g class="svg-clickable" data-grade="${grade}">
        <rect x="${x}" y="${y}" width="${barW}" height="${Math.max(2, barH)}" rx="6" fill="${GRADE_COLORS[grade]}" ${active}></rect>
        <text x="${x + barW / 2}" y="${y - 6}" text-anchor="middle" font-size="12" font-weight="700" fill="#1e293b">${val}</text>
        <text x="${x + barW / 2}" y="${h - 12}" text-anchor="middle" font-size="12" font-weight="700" fill="#334155">${grade}</text>
      </g>
    `;
  }).join("");

  container.innerHTML = `
    <svg viewBox="0 0 ${w} ${h}" aria-label="Grade Distribution Bar Chart">
      <line x1="${padL}" y1="${padT + plotH}" x2="${w - 10}" y2="${padT + plotH}" stroke="#cbd5e1" stroke-width="1.5"/>
      ${bars}
    </svg>
  `;

  container.querySelectorAll("[data-grade]").forEach((el) => {
    el.addEventListener("click", () => {
      const g = el.dataset.grade;
      state.filters.grade = state.filters.grade === g ? "All" : g;
      document.getElementById("filter-grade").value = state.filters.grade;
      renderAll();
    });
  });
}

function renderPassFailDonut(filtered, filteredMarks) {
  const container = document.getElementById("chart-pass-fail");
  const total = filtered.length;
  const passCount =
    state.filters.subject === "All"
      ? filtered.filter((s) => s.result_status === "Pass").length
      : filteredMarks.filter((m) => m.marks >= SUBJECT_PASS_MARK).length;
  const failCount = total - passCount;
  const passPct = total ? (passCount / total) * 100 : 0;

  const r = 68;
  const c = 2 * Math.PI * r;
  const passArc = (passPct / 100) * c;
  const failArc = c - passArc;

  container.innerHTML = `
    <svg viewBox="0 0 380 230" aria-label="Pass vs Fail Donut Chart">
      <g transform="translate(115, 115)">
        <circle r="${r}" fill="none" stroke="#fee2e2" stroke-width="24"></circle>
        <circle r="${r}" fill="none" stroke="#dc2626" stroke-width="24"
          stroke-dasharray="${failArc} ${c}" stroke-dashoffset="${-passArc}" transform="rotate(-90)"></circle>
        <circle r="${r}" fill="none" stroke="#0f766e" stroke-width="24"
          stroke-dasharray="${passArc} ${c}" transform="rotate(-90)"></circle>
        <text y="-4" text-anchor="middle" font-size="22" font-weight="800" fill="#162d4c">${passPct.toFixed(1)}%</text>
        <text y="16" text-anchor="middle" font-size="11" font-weight="700" fill="#475569">PASS RATE</text>
      </g>
      <g transform="translate(220, 82)">
        <rect x="0" y="0" width="14" height="14" rx="3" fill="#0f766e"></rect>
        <text x="22" y="12" font-size="13" font-weight="700" fill="#0f172a">Pass: ${passCount}</text>
        <rect x="0" y="34" width="14" height="14" rx="3" fill="#dc2626"></rect>
        <text x="22" y="46" font-size="13" font-weight="700" fill="#0f172a">Fail: ${failCount}</text>
        <text x="0" y="82" font-size="11.5" fill="#475569">Rule: Avg ≥ 40% &amp; Min Subject ≥ 35</text>
      </g>
    </svg>
  `;
}

function renderSubjectChart(filteredIds) {
  const container = document.getElementById("chart-subjects");
  const allSubjMarks = state.marks.filter((m) => filteredIds.has(m.student_id));
  const bySubject = new Map();

  allSubjMarks.forEach((m) => {
    if (!bySubject.has(m.subject)) bySubject.set(m.subject, []);
    bySubject.get(m.subject).push(m.marks);
  });

  const rows = [...bySubject.entries()]
    .map(([subject, list]) => ({
      subject,
      avg: list.reduce((a, b) => a + b, 0) / list.length,
    }))
    .sort((a, b) => b.avg - a.avg);

  const w = 480;
  const h = 235;
  const left = 155;
  const maxBarW = 255;

  const content = rows
    .map((row, idx) => {
      const y = 20 + idx * 42;
      const barW = (row.avg / 100) * maxBarW;
      const isSelected = state.filters.subject === row.subject;
      const fill = isSelected ? "#0f766e" : "#234572";
      return `
        <g class="svg-clickable" data-subject="${row.subject}">
          <text x="${left - 10}" y="${y + 16}" text-anchor="end" font-size="12" font-weight="600" fill="#1e293b">${row.subject}</text>
          <rect x="${left}" y="${y + 2}" width="${maxBarW}" height="20" rx="6" fill="#e2e8f0"></rect>
          <rect x="${left}" y="${y + 2}" width="${barW}" height="20" rx="6" fill="${fill}"></rect>
          <text x="${left + barW + 8}" y="${y + 16}" font-size="12" font-weight="700" fill="#0f172a">${row.avg.toFixed(2)}</text>
        </g>
      `;
    })
    .join("");

  container.innerHTML = `<svg viewBox="0 0 ${w} ${h}" aria-label="Subject Average Marks">${content}</svg>`;

  container.querySelectorAll("[data-subject]").forEach((el) => {
    el.addEventListener("click", () => {
      const subj = el.dataset.subject;
      state.filters.subject = state.filters.subject === subj ? "All" : subj;
      document.getElementById("filter-subject").value = state.filters.subject;
      renderAll();
    });
  });
}

function renderTop10Chart(filtered, filteredMarksMap) {
  const container = document.getElementById("chart-top10");
  const sorted = [...filtered]
    .map((s) => ({ s, disp: getDisplayScore(s, filteredMarksMap) }))
    .sort((a, b) => b.disp.scoreValue - a.disp.scoreValue || a.s.student_id.localeCompare(b.s.student_id))
    .slice(0, 10);

  const w = 520;
  const h = Math.max(120, sorted.length * 32 + 24);
  const left = 165;
  const maxW = 260;

  const bars = sorted
    .map(({ s, disp }, idx) => {
      const y = 12 + idx * 32;
      const barW = (disp.scoreValue / 100) * maxW;
      const fill = s.overall_rank <= 2 ? "#0f766e" : "#2563eb";
      return `
        <g class="svg-clickable" data-student-id="${s.student_id}">
          <text x="10" y="${y + 15}" font-size="11.5" font-weight="700" fill="#475569">#${s.overall_rank}</text>
          <text x="40" y="${y + 15}" font-size="12" font-weight="600" fill="#0f172a">${s.student_name} (${s.class_name})</text>
          <rect x="${left}" y="${y + 2}" width="${maxW}" height="18" rx="5" fill="#e2e8f0"></rect>
          <rect x="${left}" y="${y + 2}" width="${barW}" height="18" rx="5" fill="${fill}"></rect>
          <text x="${left + maxW + 8}" y="${y + 15}" font-size="12" font-weight="700" fill="#0f172a">${disp.scoreLabel}</text>
        </g>
      `;
    })
    .join("");

  container.innerHTML = `<svg viewBox="0 0 ${w} ${h}" aria-label="Top 10 Students">${bars}</svg>`;
  attachStudentDialogTriggers(container);
}

function renderStudentMarksChart(filtered, filteredMarksMap) {
  const container = document.getElementById("chart-student-marks");
  if (!filtered.length) {
    container.innerHTML = `<p class="card-hint">No students match the selected filters.</p>`;
    return;
  }

  const ordered = [...filtered].sort((a, b) => a.student_id.localeCompare(b.student_id));
  const w = Math.max(760, ordered.length * 38 + 60);
  const h = 270;
  const padL = 38;
  const padT = 24;
  const padB = 74;
  const plotH = h - padT - padB;
  const step = (w - padL - 20) / ordered.length;
  const barW = Math.min(26, step * 0.68);

  const passLineY = padT + plotH * (1 - (state.filters.subject === "All" ? 40 : 35) / 100);

  const bars = ordered
    .map((s, idx) => {
      const disp = getDisplayScore(s, filteredMarksMap);
      const barH = (disp.scoreValue / 100) * plotH;
      const x = padL + idx * step + (step - barW) / 2;
      const y = padT + plotH - barH;
      const fill = disp.status === "Pass" ? "#1d4ed8" : "#dc2626";
      const shortName = s.student_name.split(" ")[0];

      return `
        <g class="svg-clickable" data-student-id="${s.student_id}"
           data-tip="<strong>${s.student_name}</strong> (${s.student_id}, ${s.class_name})<br>Score: ${disp.marksText} (${disp.scoreLabel})<br>Grade: ${s.grade} · ${disp.status}">
          <rect x="${x}" y="${y}" width="${barW}" height="${Math.max(2, barH)}" rx="4" fill="${fill}"></rect>
          <text x="${x + barW / 2}" y="${y - 5}" text-anchor="middle" font-size="10" font-weight="700" fill="#1e293b">${Math.round(disp.scoreValue)}</text>
          <text x="${x + barW / 2}" y="${padT + plotH + 14}" text-anchor="end" transform="rotate(-40 ${x + barW / 2} ${padT + plotH + 14})" font-size="10.5" fill="#334155">${shortName}</text>
        </g>
      `;
    })
    .join("");

  container.innerHTML = `
    <svg viewBox="0 0 ${w} ${h}" style="min-inline-size:${w}px" aria-label="Student-wise Marks">
      <line x1="${padL}" y1="${padT + plotH}" x2="${w - 12}" y2="${padT + plotH}" stroke="#cbd5e1" stroke-width="1.5"/>
      <line x1="${padL}" y1="${passLineY}" x2="${w - 12}" y2="${passLineY}" stroke="#d97706" stroke-dasharray="5 4" stroke-width="1.5"/>
      ${bars}
    </svg>
  `;

  attachTooltipEvents(container);
  attachStudentDialogTriggers(container);
}

function renderScatterPlot(filtered) {
  const container = document.getElementById("chart-scatter");
  const w = 520;
  const h = 300;
  const padL = 46;
  const padR = 20;
  const padT = 20;
  const padB = 42;
  const plotW = w - padL - padR;
  const plotH = h - padT - padB;

  const toX = (att) => padL + (att / 100) * plotW;
  const toY = (pct) => padT + plotH - (pct / 100) * plotH;

  const x75 = toX(75);
  const y40 = toY(40);

  const dots = filtered
    .map((s) => {
      const cx = toX(s.attendance_percentage);
      const cy = toY(s.percentage);
      const fill = s.result_status === "Pass" ? "#0f766e" : "#dc2626";
      return `
        <circle class="svg-clickable" data-student-id="${s.student_id}"
          cx="${cx}" cy="${cy}" r="6.5" fill="${fill}" fill-opacity="0.88" stroke="#ffffff" stroke-width="1.5"
          data-tip="<strong>${s.student_name}</strong> (${s.class_name})<br>Attendance: ${s.attendance_percentage.toFixed(2)}%<br>Academic: ${s.percentage.toFixed(2)}% (${s.grade}, ${s.result_status})">
        </circle>
      `;
    })
    .join("");

  container.innerHTML = `
    <svg viewBox="0 0 ${w} ${h}" aria-label="Attendance vs Academic Performance Scatter Plot">
      <rect x="${padL}" y="${padT}" width="${plotW}" height="${plotH}" fill="#f8fafc" stroke="#e2e8f0"></rect>
      <line x1="${x75}" y1="${padT}" x2="${x75}" y2="${padT + plotH}" stroke="#b45309" stroke-dasharray="5 4" stroke-width="1.5"></line>
      <line x1="${padL}" y1="${y40}" x2="${padL + plotW}" y2="${y40}" stroke="#dc2626" stroke-dasharray="5 4" stroke-width="1.5"></line>
      <text x="${x75 + 4}" y="${padT + 14}" font-size="10.5" font-weight="700" fill="#b45309">75% Min Attendance</text>
      <text x="${padL + 6}" y="${y40 - 5}" font-size="10.5" font-weight="700" fill="#dc2626">40% Pass Line</text>
      <text x="${padL + plotW / 2}" y="${h - 8}" text-anchor="middle" font-size="11.5" font-weight="700" fill="#334155">Attendance Percentage (%)</text>
      <text x="14" y="${padT + plotH / 2}" text-anchor="middle" transform="rotate(-90 14 ${padT + plotH / 2})" font-size="11.5" font-weight="700" fill="#334155">Academic Percentage (%)</text>
      ${dots}
    </svg>
  `;

  attachTooltipEvents(container);
  attachStudentDialogTriggers(container);
}

function renderAttendanceList(filtered) {
  const container = document.getElementById("attendance-bars");
  const sorted = [...filtered].sort((a, b) => b.attendance_percentage - a.attendance_percentage);
  container.innerHTML = sorted
    .map((s) => {
      const color = s.attendance_percentage < 75 ? "#d97706" : "#0f766e";
      return `
        <div class="att-row" data-student-id="${s.student_id}" title="Click for student report card">
          <span><strong>${s.student_name}</strong></span>
          <div class="att-track">
            <div class="att-fill" style="width:${s.attendance_percentage}%; background:${color};"></div>
            <div class="att-threshold" title="75% Threshold"></div>
          </div>
          <span class="num"><strong>${s.attendance_percentage.toFixed(1)}%</strong></span>
        </div>
      `;
    })
    .join("");

  attachStudentDialogTriggers(container);
}

function renderLowAttendanceTable(filtered) {
  const tbody = document.getElementById("low-att-tbody");
  const lowRows = filtered
    .filter((s) => s.attendance_percentage < 75)
    .sort((a, b) => a.attendance_percentage - b.attendance_percentage);

  if (!lowRows.length) {
    tbody.innerHTML = `<tr><td colspan="7">No low-attendance students in current filter.</td></tr>`;
    return;
  }

  tbody.innerHTML = lowRows
    .map(
      (s) => `
      <tr data-student-id="${s.student_id}">
        <th>${s.student_id}</th>
        <td>${s.student_name}</td>
        <td>${s.class_name}</td>
        <td class="num">${s.present_days} / ${s.total_working_days}</td>
        <td class="num"><strong>${s.attendance_percentage.toFixed(2)}%</strong></td>
        <td class="num">${s.percentage.toFixed(2)}% (${s.grade})</td>
        <td>
          <span class="badge ${s.result_status === "Pass" ? "badge-pass" : "badge-fail"}">${s.result_status}</span>
          ${s.attendance_note !== "Complete" ? `<span class="badge badge-low">${s.attendance_note}</span>` : ""}
        </td>
      </tr>
    `
    )
    .join("");

  attachStudentDialogTriggers(tbody);
}

function renderFullTable(filtered) {
  const tbody = document.getElementById("full-table-tbody");
  const { key, asc } = state.sort;
  const rows = [...filtered].sort((a, b) => {
    const va = a[key];
    const vb = b[key];
    if (typeof va === "number" && typeof vb === "number") {
      return asc ? va - vb : vb - va;
    }
    return asc ? String(va).localeCompare(String(vb)) : String(vb).localeCompare(String(va));
  });

  tbody.innerHTML = rows
    .map((s) => {
      const topperBadge = s.class_rank === 1 ? `<span class="badge badge-topper">Class Topper</span>` : "";
      const absentBadge = s.absent_exams > 0 ? `<span class="badge badge-fail">${s.absent_exams} Exam Absent</span>` : "";
      return `
        <tr data-student-id="${s.student_id}">
          <td class="num"><strong>#${s.overall_rank}</strong></td>
          <td class="num">#${s.class_rank}</td>
          <th>${s.student_id}</th>
          <td>${s.student_name} ${topperBadge} ${absentBadge}</td>
          <td>${s.class_name}</td>
          <td class="num">${s.total_marks} / ${s.max_marks}</td>
          <td class="num"><strong>${s.percentage.toFixed(2)}%</strong></td>
          <td><span class="badge badge-neutral">${s.grade}</span></td>
          <td><span class="badge ${s.result_status === "Pass" ? "badge-pass" : "badge-fail"}">${s.result_status}</span></td>
          <td class="num">${s.attendance_percentage.toFixed(2)}%</td>
          <td><span class="badge ${s.attendance_status === "Good Attendance" ? "badge-pass" : "badge-low"}">${s.attendance_status}</span></td>
        </tr>
      `;
    })
    .join("");

  attachStudentDialogTriggers(tbody);
}

function renderClassComparison() {
  const container = document.getElementById("class-compare-cards");
  const classes = ["CS-A", "CS-B"];
  container.innerHTML = classes
    .map((cls) => {
      const list = state.students.filter((s) => s.class_name === cls);
      const avgPct = list.reduce((a, b) => a + b.percentage, 0) / list.length;
      const avgAtt = list.reduce((a, b) => a + b.attendance_percentage, 0) / list.length;
      const passCnt = list.filter((s) => s.result_status === "Pass").length;
      const lowCnt = list.filter((s) => s.attendance_status === "Low Attendance").length;
      const topper = list.find((s) => s.class_rank === 1);
      return `
        <div class="card">
          <div class="card-header">
            <h2>Class ${cls} Summary (${list.length} Students)</h2>
            <span class="badge badge-topper">Topper: ${topper ? topper.student_name : "-"} (${topper ? topper.percentage : 0}%)</span>
          </div>
          <div class="dialog-stats">
            <div class="mini-stat"><span>Avg Percentage</span><strong>${avgPct.toFixed(2)}%</strong></div>
            <div class="mini-stat"><span>Avg Attendance</span><strong>${avgAtt.toFixed(2)}%</strong></div>
            <div class="mini-stat"><span>Pass Rate</span><strong>${((passCnt / list.length) * 100).toFixed(2)}% (${passCnt}/${list.length})</strong></div>
            <div class="mini-stat"><span>Low Attendance</span><strong>${lowCnt} students</strong></div>
          </div>
        </div>
      `;
    })
    .join("");
}

function openStudentDialog(studentId) {
  const student = state.students.find((s) => s.student_id === studentId);
  if (!student) return;

  const subjRows = state.marks.filter((m) => m.student_id === studentId);
  const dialog = document.getElementById("student-dialog");
  document.getElementById("dialog-student-title").textContent = `${student.student_name} (${student.student_id}) — ${student.class_name}`;

  document.getElementById("dialog-stats").innerHTML = `
    <div class="mini-stat"><span>Overall Rank</span><strong>#${student.overall_rank} (Class #${student.class_rank})</strong></div>
    <div class="mini-stat"><span>Total Marks</span><strong>${student.total_marks} / ${student.max_marks} (${student.percentage.toFixed(2)}%)</strong></div>
    <div class="mini-stat"><span>Grade / Result</span><strong>${student.grade} · ${student.result_status}</strong></div>
    <div class="mini-stat"><span>Attendance</span><strong>${student.present_days}/${student.total_working_days} (${student.attendance_percentage.toFixed(2)}%)</strong></div>
  `;

  document.getElementById("dialog-note").innerHTML =
    `<span class="badge ${student.attendance_status === "Good Attendance" ? "badge-pass" : "badge-low"}">${student.attendance_status}</span> ` +
    `<span class="badge badge-neutral">Attendance Note: ${student.attendance_note}</span>` +
    (student.absent_exams > 0 ? ` <span class="badge badge-fail">${student.absent_exams} Exam Absence(s)</span>` : "");

  document.getElementById("dialog-subject-bars").innerHTML = subjRows
    .map((m) => {
      const color = m.exam_status === "Absent" || m.marks < 35 ? "#dc2626" : "#2563eb";
      const statusTag = m.exam_status === "Absent" ? "Absent (0)" : `${m.marks}/100`;
      return `
        <div class="subj-bar-row">
          <span><strong>${m.subject}</strong></span>
          <div class="att-track">
            <div class="att-fill" style="width:${m.marks}%; background:${color};"></div>
          </div>
          <span class="num"><strong>${statusTag}</strong></span>
        </div>
      `;
    })
    .join("");

  dialog.showModal();
}

function attachStudentDialogTriggers(root) {
  root.querySelectorAll("[data-student-id]").forEach((el) => {
    el.addEventListener("click", () => openStudentDialog(el.dataset.studentId));
  });
}

function attachTooltipEvents(root) {
  root.querySelectorAll("[data-tip]").forEach((el) => {
    el.addEventListener("mousemove", (e) => showTooltip(e, el.dataset.tip));
    el.addEventListener("mouseleave", hideTooltip);
  });
}

function renderAll() {
  const filtered = getFilteredStudents();
  const filteredIds = new Set(filtered.map((s) => s.student_id));
  const filteredMarks = getFilteredSubjectMarks(filteredIds);
  const filteredMarksMap = new Map(filteredMarks.map((m) => [m.student_id, m]));

  renderKPIs(filtered, filteredMarks);
  renderGradeChart(filtered);
  renderPassFailDonut(filtered, filteredMarks);
  renderSubjectChart(filteredIds);
  renderTop10Chart(filtered, filteredMarksMap);
  renderStudentMarksChart(filtered, filteredMarksMap);
  renderScatterPlot(filtered);
  renderAttendanceList(filtered);
  renderLowAttendanceTable(filtered);
  renderFullTable(filtered);
}

function wireControls() {
  document.getElementById("filter-class").addEventListener("change", (e) => {
    state.filters.className = e.target.value;
    populateStudentFilters();
    renderAll();
  });
  document.getElementById("filter-subject").addEventListener("change", (e) => {
    state.filters.subject = e.target.value;
    renderAll();
  });
  document.getElementById("filter-student-id").addEventListener("change", (e) => {
    state.filters.studentId = e.target.value;
    renderAll();
  });
  document.getElementById("filter-student-name").addEventListener("change", (e) => {
    state.filters.studentName = e.target.value;
    renderAll();
  });
  document.getElementById("filter-grade").addEventListener("change", (e) => {
    state.filters.grade = e.target.value;
    renderAll();
  });
  document.getElementById("filter-attendance").addEventListener("change", (e) => {
    state.filters.attendance = e.target.value;
    renderAll();
  });
  document.getElementById("filter-search").addEventListener("input", (e) => {
    state.filters.search = e.target.value;
    renderAll();
  });

  document.getElementById("reset-filters").addEventListener("click", () => {
    state.filters = {
      className: "All",
      subject: "All",
      studentId: "All",
      studentName: "All",
      grade: "All",
      attendance: "All",
      search: "",
    };
    document.getElementById("filter-class").value = "All";
    document.getElementById("filter-subject").value = "All";
    populateStudentFilters();
    document.getElementById("filter-grade").value = "All";
    document.getElementById("filter-attendance").value = "All";
    document.getElementById("filter-search").value = "";
    renderAll();
  });

  document.querySelectorAll(".tab-btn").forEach((btn) => {
    btn.addEventListener("click", () => {
      const target = btn.dataset.tab;
      state.activeTab = target;
      document.querySelectorAll(".tab-btn").forEach((b) => {
        b.setAttribute("aria-selected", String(b.dataset.tab === target));
      });
      document.querySelectorAll(".tab-panel").forEach((panel) => {
        panel.hidden = panel.id !== `tab-${target}`;
      });
    });
  });

  document.querySelectorAll("th[data-sort]").forEach((th) => {
    th.addEventListener("click", () => {
      const key = th.dataset.sort;
      if (state.sort.key === key) {
        state.sort.asc = !state.sort.asc;
      } else {
        state.sort.key = key;
        state.sort.asc = true;
      }
      renderFullTable(getFilteredStudents());
    });
  });

  // Fallback light dismiss for browsers without closedby="any"
  const dialog = document.getElementById("student-dialog");
  if (!("closedBy" in HTMLDialogElement.prototype)) {
    const outside = (e) => {
      const r = dialog.getBoundingClientRect();
      return e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom;
    };
    let pressedOutside = false;
    dialog.addEventListener("pointerdown", (e) => {
      pressedOutside = outside(e);
    });
    dialog.addEventListener("pointerup", (e) => {
      if (pressedOutside && outside(e)) dialog.close();
    });
  }
}

(async function init() {
  try {
    await loadDatasets();
    populateStudentFilters();
    wireControls();
    renderClassComparison();
    renderAll();
  } catch (err) {
    document.getElementById("error-banner").hidden = false;
    document.getElementById("error-banner").textContent = err.message;
  }
})();
