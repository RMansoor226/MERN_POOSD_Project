import { Fragment } from 'react';
import { Link } from 'react-router-dom';
import {
  dayNames,
  formatLocation,
  formatMeetingTime,
  instructorName,
  MODALITY_LABELS,
  seatInfo,
} from '../format.js';

const STATUS_CLASS = {
  Open: 'status-open',
  Waitlist: 'status-waitlist',
  Full: 'status-full',
  Closed: 'status-full',
  Cancelled: 'status-cancelled',
};

function Meetings({ meetings }) {
  if (!meetings?.length) return <span className="hint">TBA</span>;
  return meetings.map((m, i) => (
    <div key={i}>
      <abbr title={dayNames(m.days)}>{formatMeetingTime(m)}</abbr>
      <div className="hint">{formatLocation(m)}</div>
    </div>
  ));
}

function Availability({ seats }) {
  const unavailable = seats.label === 'Closed' || seats.label === 'Cancelled';
  return (
    <>
      {!unavailable && seats.open > 0 && seats.waitCount > 0
        ? <div>Waitlist gets first access to {seats.open === 1 ? '1 unfilled seat' : `${seats.open} unfilled seats`}</div>
        : <div>{seats.open} of {seats.capacity} {unavailable ? 'unfilled' : 'open'}</div>}
      {seats.waitCap > 0 && <div className="hint">Waitlist {seats.waitCount}/{seats.waitCap}</div>}
    </>
  );
}

function AvailabilityBadge({ label }) {
  return <span className={`status-badge ${STATUS_CLASS[label]}`}>{label === 'Waitlist' ? 'Waitlist available' : label}</span>;
}

// Sections as a table. showCourse adds a Course column (class search); the course
// detail page leaves it off because every row is the same course.
// action(section) adds a last column (Register for students, Roster for instructors).
export default function SectionTable({
  sections, showCourse = false, caption, action, actionLabel = 'Action', feedback, searchLayout = false, stale = false,
}) {
  const columnCount = (searchLayout ? 3 : 7 + Number(showCourse)) + Number(Boolean(action));
  return (
    <div className={searchLayout ? 'table-wrap class-results-table' : 'table-wrap'}>
      <table className="data-table" role="table">
        {caption && <caption className="visually-hidden">{caption}</caption>}
        <thead role="rowgroup">
          <tr role="row">
            {searchLayout ? (
              <>
                <th scope="col" role="columnheader">Course</th>
                <th scope="col" role="columnheader">Meetings</th>
                <th scope="col" role="columnheader">Availability</th>
              </>
            ) : (
              <>
                <th scope="col">CRN</th>
                {showCourse && <th scope="col">Course</th>}
                <th scope="col">Sec</th>
                <th scope="col">Meets</th>
                <th scope="col">Instructor</th>
                <th scope="col">Mode</th>
                <th scope="col">Seats</th>
                <th scope="col">Status</th>
              </>
            )}
            {action && <th scope="col" role="columnheader">{actionLabel}</th>}
          </tr>
        </thead>
        <tbody role="rowgroup">
          {sections.map((s) => {
            const seats = seatInfo(s);
            const course = s.courseId;
            const courseCode = course?._id && !stale
              ? <Link to={`/catalog/${course._id}`}>{course.code}</Link>
              : (course?.code ?? '—');
            const instructor = s.instructorIds?.length ? s.instructorIds.map(instructorName).join(', ') : 'Staff';
            const mode = MODALITY_LABELS[s.modality] ?? s.modality ?? '—';
            const message = feedback?.(s);
            return (
              <Fragment key={s._id}>
                <tr role="row" className={message ? 'section-with-feedback' : undefined}>
                  {searchLayout ? (
                    <>
                      <td role="cell" className="class-result-course">
                        <div className="class-result-code">{courseCode}</div>
                        {course?.title && <div>{course.title}</div>}
                        <div className="hint">Section {s.sectionNumber} · CRN {s.crn}</div>
                      </td>
                      <td role="cell" className="class-result-meetings">
                        <Meetings meetings={s.meetings} />
                        <div className="hint">{mode} · {instructor}</div>
                      </td>
                      <td role="cell" className="class-result-availability">
                        <AvailabilityBadge label={seats.label} />
                        <div className="class-result-seats"><Availability seats={seats} /></div>
                      </td>
                    </>
                  ) : (
                    <>
                      <td>{s.crn}</td>
                      {showCourse && (
                        <td>
                          {courseCode}
                          {course?.title && <div className="hint">{course.title}</div>}
                        </td>
                      )}
                      <td>{s.sectionNumber}</td>
                      <td><Meetings meetings={s.meetings} /></td>
                      <td>{s.instructorIds?.length ? instructor : <span className="hint">{instructor}</span>}</td>
                      <td>{mode}</td>
                      <td><Availability seats={seats} /></td>
                      <td><AvailabilityBadge label={seats.label} /></td>
                    </>
                  )}
                  {action && <td role="cell" className="action-cell">{action(s)}</td>}
                </tr>
                {message && (
                  <tr role="row" className="section-feedback">
                    <td role="cell" colSpan={columnCount}>{message}</td>
                  </tr>
                )}
              </Fragment>
            );
          })}
        </tbody>
      </table>
    </div>
  );
}
