'use client';

import { createContext, useContext, useState, useEffect, ReactNode } from 'react';
import { useRouter } from 'next/navigation';

interface Employee {
  id: string;
  name: string;
  role: 'staff' | 'manager' | 'admin';
  isClockedIn: boolean;
  locationId: string;
}

interface AuthContextType {
  employee: Employee | null;
  token: string | null;
  logout: () => void;
  isAdmin: boolean;
  isManager: boolean;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function AuthProvider({ children }: { children: ReactNode }) {
  const router = useRouter();
  const [employee, setEmployee] = useState<Employee | null>(null);
  const [token, setToken] = useState<string | null>(null);

  useEffect(() => {
    // Load from localStorage
    const storedToken = localStorage.getItem('token');
    const storedEmployee = localStorage.getItem('employee');

    if (storedToken && storedEmployee) {
      setToken(storedToken);
      setEmployee(JSON.parse(storedEmployee));
    }
  }, []);

  const logout = () => {
    localStorage.removeItem('token');
    localStorage.removeItem('employee');
    setToken(null);
    setEmployee(null);
    router.push('/');
  };

  const isAdmin = employee?.role === 'admin';
  const isManager = employee?.role === 'manager' || employee?.role === 'admin';

  return (
    <AuthContext.Provider value={{ employee, token, logout, isAdmin, isManager }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
}
