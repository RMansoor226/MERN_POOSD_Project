import { useRef, useState } from 'react';
import * as api from '../api.js';
import { useAuth } from '../AuthContext.jsx';
import { useApi } from '../hooks/useApi.js';
import { formatDate, registrationStatus, seatInfo } from '../format.js';

const ACTIVE = ['enrolled', 'waitlisted'];
const idOf = (value) => String(value?._id ?? value);
const courseTerm = ({ courseId, termId }) => `${idOf(courseId)}:${idOf(termId)}`;

// What a student can do with one section row.
function RegisterCell({ section, term, mine, sameCourse, busy, disabled, onRegister }) {
  if (mine?.status === 'enrolled') return <span className="status-badge status-open">Enrolled</span>;
  if (mine?.status === 'waitlisted') {
    return <span className="status-badge status-waitlist">Waitlisted #{mine.waitlistPosition}</span>;
  }
  if (mine?.status === 'completed') return <span className="hint">Completed ({mine.grade})</span>;
  // the API allows one section of a course per term
  if (sameCourse) {
    return (
      <span className="hint">
        {sameCourse.status === 'enrolled' ? 'Registered' : 'Waitlisted'} in {sameCourse.sectionId?.sectionNumber}
      </span>
    );
  }
  if (section.status !== 'open') return <span className="hint">Not open</span>;

  if (term) {
    const reg = registrationStatus(term);
    if (reg.state === 'upcoming') return <span className="hint">Opens {formatDate(term.registrationOpens)}</span>;
    if (reg.state === 'closed') return <span className="hint">Registration closed</span>;
  }

  const { canRegister, canJoinWaitlist } = seatInfo(section);
  if (!canRegister && !canJoinWaitlist) return <span className="hint">Full</span>;

  const label = canRegister ? 'Register' : 'Join waitlist';
  const pendingLabel = canRegister ? 'Registering…' : 'Joining waitlist…';
  const code = section.courseId?.code ?? 'course';
  return (
    <button
      type="button"
      className={canRegister ? 'btn-small' : 'btn-secondary btn-small'}
      onClick={() => onRegister(section)}
      disabled={busy || disabled}
      aria-label={`${busy ? pendingLabel : label} for ${code} section ${section.sectionNumber}`}
    >
      {busy ? pendingLabel : label}
    </button>
  );
}

/*
 * Registration for pages that list sections (class search, course detail).
 * Returns:
 *   action(section, term, disabled)  section action (undefined for non-students)
 *   feedback(section)                result or refusal for that section only
 * onChanged() runs after a successful registration so the page can refresh seat counts.
 */
export function useRegistration(onChanged) {
  const { session, signOut } = useAuth();
  const isStudent = session.role === 'student';
  const mine = useApi(isStudent ? (token) => api.getAllEnrollments({}, token) : null, [isStudent]);
  const inFlight = useRef(false);
  const [busyId, setBusyId] = useState(null);
  const [flash, setFlash] = useState(null);
  const [accepted, setAccepted] = useState(null);

  // Reflect successful requests while the enrollment list catches up.
  const recent = accepted && (mine.data === accepted.previousList || mine.status === 'error') ? accepted.records : [];
  const bySection = new Map((mine.data ?? []).map((e) => [idOf(e.sectionId), e]));
  for (const record of recent) bySection.set(idOf(record.sectionId), record);
  const byCourseTerm = new Map();
  for (const record of bySection.values()) {
    if (ACTIVE.includes(record.status)) byCourseTerm.set(courseTerm(record), record);
  }

  const register = async (section) => {
    if (inFlight.current) return;
    inFlight.current = true;
    const label = `${section.courseId?.code ?? 'this course'} section ${section.sectionNumber}`;
    setBusyId(section._id);
    setFlash(null);
    try {
      const result = await api.registerForSection(section._id, session.token);
      const record = {
        sectionId: section,
        courseId: section.courseId,
        termId: section.termId,
        status: result.status,
        waitlistPosition: result.waitlistPosition,
      };
      setAccepted({ previousList: mine.data, records: [...recent, record] });
      setFlash({
        sectionId: section._id,
        kind: 'success',
        text:
          result.status === 'enrolled'
            ? `You're registered for ${label}.`
            : `You're #${result.waitlistPosition} on the waitlist for ${label}. You'll be enrolled automatically when a seat becomes available to you.`,
        warnings: result.warnings ?? [],
      });
      mine.reload();
      onChanged?.();
    } catch (err) {
      if (err.status === 401) return signOut();
      const verb = seatInfo(section).canJoinWaitlist ? 'join the waitlist' : 'register';
      setFlash({
        sectionId: section._id,
        kind: 'error',
        text: `Couldn't ${verb} for ${label}: ${err.message}`,
        detail: err.details?.prereqs,
      });
    } finally {
      inFlight.current = false;
      setBusyId(null);
    }
  };

  const action = isStudent
    ? (section, term, disabled = false) => (
        <RegisterCell
          section={section}
          term={term}
          mine={bySection.get(idOf(section))}
          sameCourse={byCourseTerm.get(courseTerm(section))}
          busy={busyId === section._id}
          disabled={disabled || busyId !== null}
          onRegister={register}
        />
      )
    : undefined;

  const feedback = (section) => flash?.sectionId === section._id ? (
    <div className={`alert ${flash.kind === 'success' ? 'alert-success' : 'alert-error'}`} role={flash.kind === 'success' ? 'status' : 'alert'}>
      <p>{flash.text}</p>
      {flash.detail && <p>{flash.detail.replace(/\.?$/, '.')}</p>}
      {flash.warnings?.map((w) => (
        <p key={w} className="hint">
          Note: {w.replace(/\.?$/, '.')}
        </p>
      ))}
    </div>
  ) : null;

  return { action, feedback };
}
