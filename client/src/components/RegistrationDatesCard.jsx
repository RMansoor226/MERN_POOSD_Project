import { Link } from 'react-router-dom';
import { formatDate, plural } from '../format.js';
import LoadError from './LoadError.jsx';

const MAX_TERMS = 4;

export default function RegistrationDatesCard({ terms, windows }) {
  const relevant = windows.slice(0, MAX_TERMS);

  return (
    <section className="card" aria-labelledby="registration-heading">
      <h2 id="registration-heading">Registration Dates</h2>

      {terms.status === 'loading' && <p className="hint">Loading terms…</p>}
      {terms.status === 'error' && <LoadError message={terms.error} onRetry={terms.reload} />}

      {terms.status === 'ready' && relevant.length === 0 && (
        <p className="hint">No registration periods are open or scheduled right now.</p>
      )}

      {relevant.length > 0 && (
        <ul className="reg-list">
          {relevant.map(({ term, status }) => (
            <li key={term._id} className={`reg-item reg-${status.state}`}>
              <div className="reg-head">
                <span className="reg-term">{term.name}</span>
                {status.state === 'open' ? (
                  <span className="status-badge status-open">Open now</span>
                ) : (
                  <span className="status-badge status-waitlist">Upcoming</span>
                )}
              </div>
              <p className="hint">
                {formatDate(term.registrationOpens)} – {formatDate(term.registrationCloses)}
              </p>
              <p className="reg-countdown">
                {status.state === 'open'
                  ? status.days === 0
                    ? 'Closes today'
                    : `Closes in ${plural(status.days, 'day')}`
                  : `Opens in ${plural(status.days, 'day')}`}
              </p>
              <Link to={`/classes?term=${term._id}`}>Browse {term.name} classes →</Link>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
