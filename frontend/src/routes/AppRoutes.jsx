import { Navigate, Route, Routes, useLocation } from 'react-router-dom';
import { useAuth } from '../redux/authStore';
import AppShell from '../components/AppShell';
import Dashboard from '../pages/Dashboard';
import Hospitals from '../pages/Hospitals';
import Login from '../pages/Login';
import Patients from '../pages/Patients';
import Prediction from '../pages/Prediction';
import Register from '../pages/Register';
import Reports from '../pages/Reports';
import Users from '../pages/Users';
import Villages from '../pages/Villages';
import WaterQuality from '../pages/WaterQuality';

function RequireAuth({ children }) {
  const { isAuthenticated } = useAuth();
  const location = useLocation();
  return isAuthenticated ? children : <Navigate to="/login" replace state={{ from: location }} />;
}

function GuestOnly({ children }) {
  const { isAuthenticated } = useAuth();
  return isAuthenticated ? <Navigate to="/dashboard" replace /> : children;
}

export default function AppRoutes() {
  return (
    <Routes>
      <Route path="/login" element={<GuestOnly><Login /></GuestOnly>} />
      <Route path="/register" element={<GuestOnly><Register /></GuestOnly>} />
      <Route element={<RequireAuth><AppShell /></RequireAuth>}>
        <Route path="/dashboard" element={<Dashboard />} />
        <Route path="/patients" element={<Patients />} />
        <Route path="/water-quality" element={<WaterQuality />} />
        <Route path="/prediction" element={<Prediction />} />
        <Route path="/reports" element={<Reports />} />
        <Route path="/hospitals" element={<Hospitals />} />
        <Route path="/villages" element={<Villages />} />
        <Route path="/users" element={<Users />} />
      </Route>
      <Route path="/" element={<Navigate to="/dashboard" replace />} />
      <Route path="*" element={<Navigate to="/dashboard" replace />} />
    </Routes>
  );
}
