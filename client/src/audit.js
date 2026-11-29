// Degree audit: how a student's enrollments line up with a program's requirements.
// Mirrors the backend's grade rules (api/utils/enrollmentRules.js).

import { matchesFilter } from './format.js';

const POINTS = {
  A: 4, 'A-': 3.7, 'B+': 3.3, B: 3, 'B-': 2.7, 'C+': 2.3, C: 2, 'C-': 1.7, 'D+': 1.3, D: 1, 'D-': 0.7, F: 0,
};
export const isPassing = (grade) => (POINTS[grade] ?? 0) > 0;

// "COP3502L" -> { subject: 'COP', number: '3502L' } (enrollments only carry the course code)
export function splitCode(code = '') {
  const m = String(code).match(/^([A-Za-z]+)(.*)$/);
  return m ? { subject: m[1].toUpperCase(), number: m[2] } : { subject: '', number: String(code) };
}

const sumCredits = (courses) => [...courses].reduce((sum, c) => sum + (c.credits ?? 0), 0);

export function summarizeEnrollments(enrollments) {
  const passed = new Map();
  const taking = new Map();
  for (const e of enrollments) {
    const course = e.courseId;
    if (!course?._id) continue;
    if (e.status === 'completed' && isPassing(e.grade)) passed.set(String(course._id), course);
    if (e.status === 'enrolled') taking.set(String(course._id), course);
  }
  return { passed, taking, earnedCredits: sumCredits(passed.values()) };
}

export function auditProgram(program, { passed, taking }, courseInfo = {}) {
  const programCourses = new Map();
  const completed = [...passed].sort(([, a], [, b]) => a.code.localeCompare(b.code));
  const active = [...taking].filter(([id]) => !passed.has(id));

  const requirements = (program.requirements ?? []).map((req) => {
    const ids = new Set((req.courseIds ?? []).map(String));
    const filter = req.filter;
    const all = req.rule === 'all';
    const byCredits = req.rule === 'minCredits';
    const target = all ? ids.size : byCredits ? req.credits : req.n;
    const needsCourses = all && target === 0;
    const qualifies = ([id, course]) => {
      if (ids.has(id)) return true;
      if (all || !(filter?.subject || filter?.minLevel != null || filter?.attribute)) return false;
      return matchesFilter({ ...splitCode(course.code), attributes: courseInfo[id]?.attributes }, filter);
    };

    const counted = [];
    let applied = 0;
    // Use catalog order so the same record produces the same result across reloads.
    for (const entry of completed.filter(qualifies)) {
      if (applied >= target) break;
      const [id, course] = entry;
      const contribution = byCredits ? course.credits ?? 0 : 1;
      if (contribution <= 0) continue;
      applied += contribution;
      counted.push(course);
      programCourses.set(id, course);
    }

    const done = Math.min(applied, target);
    const inProgress = active.filter(qualifies).map(([, course]) => course);
    return {
      id: req._id,
      name: req.name,
      target,
      done,
      inProgress: Math.min(byCredits ? sumCredits(inProgress) : inProgress.length, target - done),
      complete: !needsCourses && done >= target,
      needsCourses,
      unit: byCredits ? 'credits' : 'courses',
      counted,
    };
  });

  return {
    requirements,
    programCredits: sumCredits(programCourses.values()),
    completeCount: requirements.filter((r) => r.complete).length,
  };
}
