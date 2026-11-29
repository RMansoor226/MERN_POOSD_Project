import { beforeEach, describe, expect, it, vi } from 'vitest';
import { screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import * as api from '../api.js';
import { formatDate } from '../format.js';
import { renderApp, SESSION } from '../test/renderApp.jsx';

vi.mock('../api.js', () => ({
  getAllEnrollments: vi.fn().mockResolvedValue([]),
  getProgram: vi.fn().mockRejectedValue(Object.assign(new Error('Program not found'), { status: 404 })),
  getTerms: vi.fn().mockResolvedValue([]),
  login: vi.fn(),
  register: vi.fn(),
  getUser: vi.fn(),
  // GET /api/programs does not exist on the backend yet
  getPrograms: vi.fn().mockRejectedValue(Object.assign(new Error('Route not found'), { status: 404 })),
  updateDeclarations: vi.fn(),
}));

// Shape of GET /api/users/:id (password is stripped by the backend)
const USER = {
  _id: 'abc123',
  firstName: 'Ada',
  lastName: 'Lovelace',
  login: 'ada',
  email: 'ada@example.com',
  role: 'student',
  declarations: [
    { programId: '65a000000000000000000001', catalogYear: 2025, declaredAt: '2026-01-15T00:00:00.000Z' },
    { programId: '65a000000000000000000002', catalogYear: 2024, declaredAt: '2026-02-20T00:00:00.000Z' },
  ],
  createdAt: '2026-01-10T00:00:00.000Z',
  updatedAt: '2026-02-20T00:00:00.000Z',
};

function renderHome(role = 'student') {
  localStorage.setItem('auth', JSON.stringify({ ...SESSION, role }));
  return renderApp('/home');
}

beforeEach(() => {
  vi.clearAllMocks();
  api.getUser.mockResolvedValue(USER);
  api.getTerms.mockResolvedValue([]);
});

describe('Student home page', () => {
  it('greets the student immediately from the login session', () => {
    const pending = new Promise(() => {});
    api.getUser.mockReturnValueOnce(pending);
    api.getAllEnrollments.mockReturnValueOnce(pending);
    api.getTerms.mockReturnValueOnce(pending);
    renderHome();

    expect(screen.getByRole('heading', { name: 'Welcome, Ada Lovelace' })).toBeInTheDocument();
    expect(screen.getByRole('status')).toHaveTextContent(/loading your programs/i);
    expect(screen.getByRole('link', { name: 'Find classes' })).toHaveAttribute('href', '/classes');
  });

  it('requests the user record for declared programs', async () => {
    renderHome();

    await screen.findByRole('heading', { name: 'Declared Programs' });
    expect(api.getUser).toHaveBeenCalledWith('abc123', 'fake.jwt.token');
  });

  it('leads with the schedule and keeps related cards together in reading order', async () => {
    renderHome();

    await screen.findByRole('heading', { name: 'Declared Programs' });
    const main = within(screen.getByRole('main'));
    expect(main.getAllByRole('heading', { level: 2 }).map((heading) => heading.textContent)).toEqual([
      'My Schedule', 'Waitlists', 'Degree Progress', 'Declared Programs', 'Registration Dates',
    ]);
    const schedule = main.getByRole('region', { name: 'My Schedule' });
    expect(within(schedule).getByRole('link', { name: 'Find classes' })).toHaveAttribute('href', '/classes');
    expect(main.queryByText('ada@example.com')).not.toBeInTheDocument();
  });

  it('opens the Account menu by keyboard and restores focus on Escape', async () => {
    renderHome();

    await screen.findByRole('heading', { name: 'Declared Programs' });
    const account = screen.getByRole('button', { name: 'Account' });
    expect(account).toHaveAttribute('aria-expanded', 'false');
    expect(screen.queryByRole('link', { name: 'Edit profile' })).not.toBeInTheDocument();

    account.focus();
    await userEvent.keyboard('{Enter}');
    expect(account).toHaveAttribute('aria-expanded', 'true');
    await userEvent.tab();
    expect(screen.getByRole('link', { name: 'Edit profile' })).toHaveFocus();
    await userEvent.keyboard('{Escape}');
    expect(account).toHaveFocus();
    expect(account).toHaveAttribute('aria-expanded', 'false');
  });

  it('lists each declared program with its catalog year', async () => {
    renderHome();

    const card = (await screen.findByRole('heading', { name: 'Declared Programs' })).closest('section');
    expect(card.querySelectorAll('li')).toHaveLength(2);
    expect(card).toHaveTextContent('Catalog 2025');
    expect(card).toHaveTextContent('Catalog 2024');
  });

  it('shows a message when no programs are declared', async () => {
    api.getUser.mockResolvedValue({ ...USER, declarations: [] });
    renderHome();

    expect(await screen.findByText(/have not declared a major or minor/i)).toBeInTheDocument();
  });

  it('shows the schedule, waitlist and degree progress cards with no placeholders left', async () => {
    renderHome();

    await screen.findByRole('heading', { name: 'Degree Progress' });
    for (const title of ['My Schedule', 'Waitlists', 'Degree Progress']) {
      expect(screen.getByRole('heading', { name: title })).toBeInTheDocument();
    }
    expect(screen.queryByText(/waiting on backend/i)).toBeNull();
    expect(await screen.findByText(/not registered for any classes/i)).toBeInTheDocument();
  });

  describe('Registration Dates card', () => {
    const DAY = 24 * 60 * 60 * 1000;
    const iso = (days) => new Date(Date.now() + days * DAY).toISOString();
    const term = (id, name, opens, closes) => ({
      _id: id,
      name,
      startDate: iso(closes + 5),
      endDate: iso(closes + 100),
      registrationOpens: iso(opens),
      registrationCloses: iso(closes),
    });
    const card = async () =>
      (await screen.findByRole('heading', { name: 'Registration Dates' })).closest('section');

    it('lists open and upcoming windows, soonest first, and hides closed ones', async () => {
      api.getTerms.mockResolvedValue([
        term('fall', 'Fall 2027', 30.5, 90),
        term('spring', 'Spring 2027', -10, 9.5),
        term('old', 'Spring 2026', -400, -300),
      ]);
      renderHome();
      const c = await card();

      const items = await within(c).findAllByRole('listitem');
      expect(items).toHaveLength(2);
      expect(items[0]).toHaveTextContent('Spring 2027');
      expect(items[0]).toHaveTextContent('Open now');
      expect(items[0]).toHaveTextContent('Closes in 10 days');
      expect(within(items[0]).getByRole('link', { name: /Browse Spring 2027 classes/ })).toHaveAttribute(
        'href',
        '/classes?term=spring'
      );
      expect(items[1]).toHaveTextContent('Fall 2027');
      expect(items[1]).toHaveTextContent('Upcoming');
      expect(items[1]).toHaveTextContent('Opens in 31 days');
      expect(c).not.toHaveTextContent('Spring 2026');
    });

    it('says so when nothing is open or scheduled', async () => {
      api.getTerms.mockResolvedValue([term('old', 'Spring 2026', -400, -300)]);
      renderHome();
      const c = await card();

      expect(await within(c).findByText(/no registration periods are open or scheduled/i)).toBeInTheDocument();
      expect(screen.getByRole('link', { name: 'Find classes' })).toHaveAttribute('href', '/classes');
    });

    it('features the closest active deadline and links Class Search to that term', async () => {
      const closingSoon = term('summer', 'Summer 2027', -3, 3);
      api.getTerms.mockResolvedValue([
        term('spring', 'Spring 2027', -10, 9),
        term('fall', 'Fall 2027', 1, 90),
        closingSoon,
      ]);
      renderHome();

      const schedule = within(screen.getByRole('region', { name: 'My Schedule' }));
      const deadline = await schedule.findByText('Summer 2027 registration');
      expect(deadline.closest('p')).toHaveTextContent(`Closes ${formatDate(closingSoon.registrationCloses)}`);
      expect(schedule.getByRole('link', { name: 'Find classes' })).toHaveAttribute('href', '/classes?term=summer');
      expect(api.getTerms).toHaveBeenCalledTimes(1);
    });

    it('shows the next opening and its deadline when registration is upcoming', async () => {
      const next = term('fall', 'Fall 2027', 8, 60);
      api.getTerms.mockResolvedValue([term('later', 'Spring 2028', 90, 120), next]);
      renderHome();

      const schedule = within(screen.getByRole('region', { name: 'My Schedule' }));
      const deadline = await schedule.findByText('Fall 2027 registration');
      expect(deadline.closest('p')).toHaveTextContent(`Opens ${formatDate(next.registrationOpens)}`);
      expect(deadline.closest('p')).toHaveTextContent(`Closes ${formatDate(next.registrationCloses)}`);
      expect(schedule.getByRole('link', { name: 'Find classes' })).toHaveAttribute('href', '/classes?term=fall');
    });

    it('shows an error with a retry button', async () => {
      api.getTerms.mockRejectedValueOnce(new Error('Cannot reach the server.'));
      renderHome();
      const c = await card();

      expect(await within(c).findByRole('alert')).toHaveTextContent('Cannot reach the server.');
      await userEvent.click(within(c).getByRole('button', { name: 'Try again' }));
      expect(await within(c).findByText(/no registration periods/i)).toBeInTheDocument();
    });
  });

  it('keeps the schedule visible when program information fails and can retry', async () => {
    api.getUser.mockRejectedValueOnce(new Error('Cannot reach the server. Please try again.'));
    renderHome();

    expect(await screen.findByRole('alert')).toHaveTextContent(/cannot reach the server/i);
    expect(screen.getByRole('region', { name: 'My Schedule' })).toBeInTheDocument();

    await userEvent.click(screen.getByRole('button', { name: 'Try again' }));

    expect(await screen.findByRole('heading', { name: 'Declared Programs' })).toBeInTheDocument();
    expect(api.getUser).toHaveBeenCalledTimes(2);
    expect(screen.queryByRole('alert')).not.toBeInTheDocument();
  });

  it('logs the user out and returns to login when the token is rejected (401)', async () => {
    api.getUser.mockRejectedValue(Object.assign(new Error('Invalid or expired token'), { status: 401 }));
    renderHome();

    expect(await screen.findByRole('heading', { name: 'Log In' })).toBeInTheDocument();
    expect(localStorage.getItem('auth')).toBeNull();
  });

  it('logs out from the Account menu', async () => {
    renderHome();
    await screen.findByRole('heading', { name: 'Declared Programs' });

    await userEvent.click(screen.getByRole('button', { name: 'Account' }));
    await userEvent.click(screen.getByRole('button', { name: 'Log Out' }));

    expect(screen.getByRole('heading', { name: 'Log In' })).toBeInTheDocument();
    expect(localStorage.getItem('auth')).toBeNull();
  });
});
