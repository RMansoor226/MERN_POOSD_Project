import { Link, useLocation } from 'react-router-dom';
import AppLayout from '../components/AppLayout.jsx';
import LoadError from '../components/LoadError.jsx';
import ProfileCard from '../components/ProfileCard.jsx';
import { useCurrentUser } from '../hooks/useCurrentUser.js';

export default function StudentAccount() {
  const { status, user, error, reload, setUser } = useCurrentUser();
  const { key } = useLocation();

  return (
    <AppLayout>
      <div className="student-account">
        <p className="breadcrumb"><Link to="/home">← Back to Home</Link></p>
        <h1>Account</h1>
        {status === 'loading' && <p role="status">Loading your profile…</p>}
        {status === 'error' && <LoadError message={error} onRetry={reload} />}
        {status === 'ready' && <ProfileCard key={key} user={user} onUserUpdated={setUser} startInEditMode />}
      </div>
    </AppLayout>
  );
}
