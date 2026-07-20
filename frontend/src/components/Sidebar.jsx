import { NavLink } from 'react-router-dom';

const primaryLinks = [
  ['▦', 'Dashboard', '/dashboard'],
  ['♙', 'Patients', '/patients'],
  ['≋', 'Water quality', '/water-quality'],
  ['◈', 'Prediction', '/prediction'],
  ['▤', 'Reports', '/reports'],
];

const managementLinks = [
  ['✚', 'Hospitals', '/hospitals'],
  ['⌖', 'Villages', '/villages'],
  ['♧', 'Users', '/users'],
];

function NavigationGroup({ title, links, onNavigate }) {
  return (
    <div className="nav-group">
      <p className="nav-label">{title}</p>
      {links.map(([icon, label, path]) => (
        <NavLink key={path} to={path} className="nav-link" onClick={onNavigate}>
          <span className="nav-icon" aria-hidden="true">{icon}</span>
          <span>{label}</span>
        </NavLink>
      ))}
    </div>
  );
}

export default function Sidebar({ isOpen, onClose }) {
  return (
    <>
      <button className={`sidebar-backdrop ${isOpen ? 'is-visible' : ''}`} onClick={onClose} aria-label="Close menu" />
      <aside className={`sidebar ${isOpen ? 'is-open' : ''}`}>
        <div className="brand-row">
          <div className="brand-mark" aria-hidden="true"><span>⌁</span></div>
          <div><strong>HydroWatch</strong><small>Health intelligence</small></div>
          <button className="sidebar-close" onClick={onClose} aria-label="Close menu">×</button>
        </div>
        <nav aria-label="Main navigation">
          <NavigationGroup title="Monitor" links={primaryLinks} onNavigate={onClose} />
          <NavigationGroup title="Manage" links={managementLinks} onNavigate={onClose} />
        </nav>
        <div className="sidebar-note">
          <span className="live-dot" />
          <div><strong>System online</strong><small>Last sync: just now</small></div>
        </div>
      </aside>
    </>
  );
}
