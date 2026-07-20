const pause = (ms = 450) => new Promise((resolve) => setTimeout(resolve, ms));

export async function loginUser({ email, password }) {
  await pause();
  if (!email || !password) throw new Error('Enter your email and password.');

  const displayName = email.split('@')[0]
    .split(/[._-]/)
    .filter(Boolean)
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(' ');

  return {
    accessToken: `demo-${Date.now()}`,
    user: {
      name: displayName || 'HydroWatch User',
      email,
      role: email.includes('admin') ? 'Administrator' : 'District Officer',
    },
  };
}

export async function registerUser({ name, email, password }) {
  await pause();
  if (!name || !email || !password) throw new Error('Complete all required fields.');
  return { message: 'Your HydroWatch account is ready. You can now sign in.' };
}
