import { useAuth } from '../AuthContext.jsx';
import { useCurrentUser } from '../hooks/useCurrentUser.js';
import * as api from '../api.js';
import { useApi } from '../hooks/useApi.js';
import { registrationStatus } from '../format.js';
import { DegreeProgressCard, MyScheduleCard, WaitlistsCard } from '../components/EnrollmentCards.jsx';
import LoadError from '../components/LoadError.jsx';
import ProgramsCard from '../components/ProgramsCard.jsx';
import RegistrationDatesCard from '../components/RegistrationDatesCard.jsx';

export default function StudentHome() {
  const { session } = useAuth();
  const { status, user, error, reload, setUser } = useCurrentUser();
  const name = [session.firstName, session.lastName].filter(Boolean).join(' ') || 'there';
  // one request feeds the schedule, waitlist and degree progress cards
  const enrollments = useApi((token) => api.getAllEnrollments({}, token), []);
  const terms = useApi((token) => api.getTerms(token), []);
  const now = new Date();
  const registrationWindows = (terms.data ?? [])
    .map((term) => ({ term, status: registrationStatus(term, now) }))
    .filter(({ status }) => status.state !== 'closed')
    .sort((a, b) => {
      if (a.status.state !== b.status.state) return a.status.state === 'open' ? -1 : 1;
      const date = a.status.state === 'open' ? 'registrationCloses' : 'registrationOpens';
      return Date.parse(a.term[date]) - Date.parse(b.term[date]);
    });

  return (
    <>
      <h1>Welcome, {name}</h1>

      <div className="student-dashboard">
        <div className="dashboard-row">
          <MyScheduleCard
            enrollments={enrollments}
            onChanged={enrollments.reload}
            registrationWindow={registrationWindows[0]}
          />
          <WaitlistsCard enrollments={enrollments} onChanged={enrollments.reload} />
        </div>
        {status === 'loading' && <p role="status">Loading your programs…</p>}
        {status === 'error' && <LoadError message={error} onRetry={reload} />}
        {status === 'ready' && (
          <div className="dashboard-row">
            <DegreeProgressCard user={user} enrollments={enrollments} />
            <ProgramsCard user={user} onUserUpdated={setUser} />
          </div>
        )}
        <RegistrationDatesCard terms={terms} windows={registrationWindows} />
      </div>
    </>
  );
}
