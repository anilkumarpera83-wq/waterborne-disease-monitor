export const dashboardOverview = {
  metrics: [
    { label: 'Active alerts', value: '12', change: '+3 today', tone: 'danger', icon: '!', detail: '3 need immediate action' },
    { label: 'Water samples', value: '1,248', change: '+18.4%', tone: 'primary', icon: '~', detail: 'Compared with last month' },
    { label: 'At-risk patients', value: '86', change: '-9.5%', tone: 'warning', icon: '+', detail: 'Across 18 monitored villages' },
    { label: 'Safe sources', value: '73%', change: '+4.2%', tone: 'success', icon: '✓', detail: 'Of 97 tested sources' },
  ],
  trend: [42, 58, 51, 67, 62, 47, 39, 52, 44, 34, 29, 36],
  diseaseTrend: [18, 24, 21, 31, 28, 19, 16],
};

export const alerts = [
  { id: 'ALT-2048', title: 'High contamination detected', location: 'Kothapally borewell', time: '12 minutes ago', severity: 'Critical', metric: 'E. coli: 18 CFU/100ml' },
  { id: 'ALT-2047', title: 'Diarrhoea cases above threshold', location: 'Narsapur village', time: '38 minutes ago', severity: 'High', metric: '14 cases in 24 hours' },
  { id: 'ALT-2041', title: 'Turbidity requires retest', location: 'Kammarpally tank', time: '2 hours ago', severity: 'Medium', metric: '7.8 NTU observed' },
  { id: 'ALT-2039', title: 'Chlorine level is low', location: 'Mallapur pipeline', time: '4 hours ago', severity: 'Low', metric: '0.12 mg/L residual' },
];

export const patients = [
  { id: 'PT-1001', name: 'Anitha Reddy', age: 28, village: 'Narsapur', disease: 'Acute diarrhoea', status: 'Monitoring', updated: '20 Jul, 09:20' },
  { id: 'PT-1002', name: 'Ramesh Kumar', age: 42, village: 'Kothapally', disease: 'Typhoid', status: 'Treatment', updated: '20 Jul, 08:42' },
  { id: 'PT-1003', name: 'Sana Begum', age: 8, village: 'Mallapur', disease: 'Gastroenteritis', status: 'Recovered', updated: '19 Jul, 16:05' },
  { id: 'PT-1004', name: 'Venkatesh Rao', age: 61, village: 'Kammarpally', disease: 'Cholera suspected', status: 'Critical', updated: '19 Jul, 12:30' },
  { id: 'PT-1005', name: 'Lalitha Devi', age: 35, village: 'Narsapur', disease: 'Acute diarrhoea', status: 'Monitoring', updated: '18 Jul, 17:15' },
  { id: 'PT-1006', name: 'Akhil Sharma', age: 14, village: 'Pochampally', disease: 'Typhoid', status: 'Treatment', updated: '18 Jul, 11:42' },
];

export const waterSamples = [
  { id: 'WQ-6842', source: 'Community borewell', village: 'Kothapally', ph: 6.7, turbidity: 7.8, tds: 612, ecoli: 18, collected: '20 Jul, 09:12', status: 'Unsafe' },
  { id: 'WQ-6841', source: 'Overhead tank', village: 'Narsapur', ph: 7.2, turbidity: 1.4, tds: 342, ecoli: 0, collected: '20 Jul, 08:36', status: 'Safe' },
  { id: 'WQ-6840', source: 'Hand pump', village: 'Mallapur', ph: 7.1, turbidity: 3.1, tds: 487, ecoli: 2, collected: '19 Jul, 15:40', status: 'Needs review' },
  { id: 'WQ-6839', source: 'School RO plant', village: 'Kammarpally', ph: 7.5, turbidity: 0.6, tds: 121, ecoli: 0, collected: '19 Jul, 13:25', status: 'Safe' },
  { id: 'WQ-6838', source: 'Open well', village: 'Pochampally', ph: 6.3, turbidity: 9.4, tds: 702, ecoli: 26, collected: '19 Jul, 10:10', status: 'Unsafe' },
];

export const villages = [
  { name: 'Narsapur', mandal: 'Medak', population: '4,820', sources: 12, safety: 82, patients: 14, status: 'Watch' },
  { name: 'Kothapally', mandal: 'Medak', population: '3,760', sources: 8, safety: 48, patients: 21, status: 'Critical' },
  { name: 'Mallapur', mandal: 'Narsapur', population: '2,940', sources: 7, safety: 71, patients: 8, status: 'Watch' },
  { name: 'Kammarpally', mandal: 'Narsapur', population: '5,120', sources: 14, safety: 93, patients: 4, status: 'Stable' },
  { name: 'Pochampally', mandal: 'Toopran', population: '4,220', sources: 10, safety: 57, patients: 16, status: 'Critical' },
];

export const hospitals = [
  { name: 'District Government Hospital', town: 'Medak', beds: 180, available: 42, contact: '+91 8452 230 111', distance: '6.4 km', status: 'Available' },
  { name: 'Community Health Centre', town: 'Narsapur', beds: 60, available: 9, contact: '+91 8458 240 036', distance: '10.8 km', status: 'Limited' },
  { name: 'Primary Health Centre', town: 'Kothapally', beds: 24, available: 3, contact: '+91 8452 230 426', distance: '2.1 km', status: 'Limited' },
  { name: 'Area Hospital', town: 'Toopran', beds: 110, available: 38, contact: '+91 8454 221 527', distance: '19.3 km', status: 'Available' },
];

export const users = [
  { name: 'Dr. Kavya Nair', email: 'kavya.nair@hydrowatch.in', role: 'District Officer', location: 'Medak', status: 'Active' },
  { name: 'Ravi Teja', email: 'ravi.teja@hydrowatch.in', role: 'Field Worker', location: 'Narsapur', status: 'Active' },
  { name: 'Sushma Reddy', email: 'sushma.reddy@hydrowatch.in', role: 'Lab Technician', location: 'Medak', status: 'Active' },
  { name: 'M. Raghav', email: 'raghav@hydrowatch.in', role: 'Hospital Staff', location: 'Kothapally', status: 'Invited' },
];
