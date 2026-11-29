import { APP_NAME } from '../brand.js';
import LineField from './LineField.jsx';
import ThemeToggle from './ThemeToggle.jsx';

export default function AuthBrand() {
  return (
    <>
      <div className="auth-backdrop" aria-hidden="true">
        <LineField />
      </div>
      <header className="auth-brand">
        <p className="brand">{APP_NAME}</p>
        <ThemeToggle />
      </header>
    </>
  );
}
