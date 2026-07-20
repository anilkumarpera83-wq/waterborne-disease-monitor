import { dashboardOverview } from '../data/mockData';

export async function getDashboardOverview() {
  await new Promise((resolve) => setTimeout(resolve, 350));
  return dashboardOverview;
}
