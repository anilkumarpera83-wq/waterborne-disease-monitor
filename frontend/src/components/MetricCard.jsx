export default function MetricCard({ metric }) {
  return (
    <article className={`metric-card metric-${metric.tone || 'primary'}`}>
      <div className="metric-card-top"><span>{metric.label}</span><span className="metric-icon" aria-hidden="true">{metric.icon || '+'}</span></div>
      <strong className="metric-value">{metric.value}</strong>
      <div className="metric-card-bottom"><b>{metric.change}</b><small>{metric.detail}</small></div>
    </article>
  );
}
