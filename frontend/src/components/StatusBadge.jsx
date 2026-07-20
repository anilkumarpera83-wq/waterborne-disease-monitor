const normalise = (value) => String(value || '').toLowerCase().replace(/\s+/g, '-');

export default function StatusBadge({ value }) {
  return <span className={`status-badge status-${normalise(value)}`}>{value}</span>;
}
