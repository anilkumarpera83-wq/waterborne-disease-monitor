import StatusBadge from './StatusBadge';

export default function AlertCard({ alert, compact = false, onView }) {
  return (
    <article className={`alert-card ${compact ? 'alert-card-compact' : ''}`}>
      <div className="alert-card-main">
        <div className={`alert-signal severity-${alert.severity.toLowerCase()}`} aria-hidden="true">!</div>
        <div>
          <div className="alert-heading"><h3>{alert.title}</h3><StatusBadge value={alert.severity} /></div>
          <p>{alert.location}</p>
          <small>{alert.metric} <span aria-hidden="true">/</span> {alert.time}</small>
        </div>
      </div>
      {onView && <button type="button" className="text-button" onClick={() => onView(alert)}>Review</button>}
    </article>
  );
}
