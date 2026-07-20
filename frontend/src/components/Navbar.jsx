import { useLocation } from 'react-router-dom';
import { useAuth } from '../redux/authStore';

const pageNames = {
  '/dashboard': 'Dashboard',
  '/patients': 'Patient monitoring',
  '/water-quality': 'Water quality',
  '/prediction': 'Risk prediction',
  '/reports': 'Reports centre',
  '/hospitals': 'Hospital directory',
  '/villages': 'Village monitoring',
  '/users': 'User management',
};

export default function Navbar({ onMenuClick }) {
  const { pathname } = useLocation();
  const { user, logout } = useAuth();
  const today = new Intl.DateTimeFormat('en-IN', {
    weekday: 'short', month: 'short', day: 'numeric', year: 'numeric',
  }).format(new Date());
  const initials = (user?.name || 'HydroWatch User').split(' ').filter(Boolean).slice(0, 2).map((part) => part[0]).join('').toUpperCase();

  return (
    <header className="navbar">
      <div className="navbar-title">
        <button className="menu-button" type="button" onClick={onMenuClick} aria-label="Open navigation"><span /> <span /> <span /></button>
        <div><p className="eyebrow">HydroWatch / {pageNames[pathname] || 'Workspace'}</p><h1>{pageNames[pathname] || 'Workspace'}</h1></div>
      </div>
      <div className="navbar-actions">
        <span className="date-stamp">{today}</span>
        <button className="notification-button" type="button" aria-label="12 active alerts"><span aria-hidden="true">!</span><b>12</b></button>
        <div className="user-menu">
          <span className="avatar" aria-hidden="true">{initials}</span>
          <div className="user-menu-copy"><strong>{user?.name || 'HydroWatch User'}</strong><small>{user?.role || 'District Officer'}</small></div>
          <button type="button" className="logout-button" onClick={logout}>Sign out</button>
        </div>
      </div>
    </header>
  );
}
