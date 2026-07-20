import { alerts, hospitals, patients, users, villages, waterSamples } from '../data/mockData';

const pause = () => new Promise((resolve) => setTimeout(resolve, 250));

export async function getPatients() { await pause(); return patients; }
export async function getWaterSamples() { await pause(); return waterSamples; }
export async function getAlerts() { await pause(); return alerts; }
export async function getVillages() { await pause(); return villages; }
export async function getHospitals() { await pause(); return hospitals; }
export async function getUsers() { await pause(); return users; }
