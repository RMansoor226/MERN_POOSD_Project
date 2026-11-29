import { useRef, useState } from 'react';
import { Link, NavLink } from 'react-router-dom';
import { useAuth } from '../AuthContext.jsx';
import { APP_NAME } from '../brand.js';
import LineField from './LineField.jsx';
import ThemeToggle from './ThemeToggle.jsx';

const NAV = [
  { to: '/home', label: 'Home' },
  { to: '/catalog', label: 'Course Catalog' },
  { to: '/classes', label: 'Class Search' },
  { to: '/programs', label: 'Programs' },
];

function AccountMenu({ onSignOut }) {
  const [open, setOpen] = useState(false);
  const trigger = useRef(null);

  function handleKeyDown(event) {
    if (event.key === 'Escape' && open) {
      event.stopPropagation();
      setOpen(false);
      trigger.current.focus();
    }
  }

  return (
    <div
      className="account-menu"
      onBlur={(event) => {
        if (!event.currentTarget.contains(event.relatedTarget)) setOpen(false);
      }}
      onKeyDown={handleKeyDown}
    >
      <button
        ref={trigger}
        type="button"
        className="btn-secondary account-menu-toggle"
        aria-expanded={open}
        aria-controls="account-menu-panel"
        onClick={() => setOpen((current) => !current)}
      >
        Account <span aria-hidden="true" />
      </button>
      <div className="account-menu-panel" id="account-menu-panel" hidden={!open}>
        <Link to="/account" onClick={() => setOpen(false)}>Edit profile</Link>
        <button type="button" onClick={onSignOut}>Log Out</button>
      </div>
    </div>
  );
}

// Shared shell for logged-in pages.
export default function AppLayout({ children }) {
  const { session, signOut } = useAuth();

  return (
    <div className="app">
      <header className={session.role === 'student' ? 'topbar topbar-student' : 'topbar'}>
        <span className="brand">{APP_NAME}</span>
        <nav className="topnav" aria-label="Main">
          {[...NAV, ...(session.role === 'admin' ? [{ to: '/admin', label: 'Admin' }] : [])].map((item) => (
            <NavLink key={item.to} to={item.to}>
              {item.label}
            </NavLink>
          ))}
        </nav>
        <div className="topbar-right">
          <ThemeToggle />
          <span className="role-badge">{session.role}</span>
          {session.role === 'student' ? (
            <AccountMenu onSignOut={signOut} />
          ) : (
            <button type="button" className="btn-secondary" onClick={signOut}>
              Log Out
            </button>
          )}
        </div>
      </header>
      <div className="app-backdrop" aria-hidden="true">
        <LineField />
      </div>
      <main className="content">{children}</main>
    </div>
  );
}
