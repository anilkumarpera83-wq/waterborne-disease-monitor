import { Outlet } from 'react-router-dom';
import { useState } from 'react';
import Footer from './Footer';
import Navbar from './Navbar';
import Sidebar from './Sidebar';

export default function AppShell() {
  const [sidebarOpen, setSidebarOpen] = useState(false);

  return (
    <div className="app-shell">
      <Sidebar isOpen={sidebarOpen} onClose={() => setSidebarOpen(false)} />
      <section className="app-panel">
        <Navbar onMenuClick={() => setSidebarOpen((open) => !open)} />
        <main className="page-content">
          <Outlet />
        </main>
        <Footer />
      </section>
    </div>
  );
}
