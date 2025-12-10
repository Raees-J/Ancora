'use client';

import { useEffect, useState } from 'react';
import api from '@/lib/api';

export default function DashboardPage() {
  const [stats, setStats] = useState({
    totalTransactions: 0,
    totalRevenue: 0,
    activeEmployees: 0,
    todayTransactions: 0,
  });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchStats();
  }, []);

  const fetchStats = async () => {
    try {
      const today = new Date();
      today.setHours(0, 0, 0, 0);

      const [transactionsRes, employeesRes] = await Promise.all([
        api.get('/transactions', {
          params: {
            startDate: today.toISOString(),
            limit: 1000,
          },
        }),
        api.get('/employees', {
          params: { isActive: true },
        }),
      ]);

      const transactions = transactionsRes.data.transactions || [];
      const totalRevenue = transactions
        .filter((t: any) => t.status === 'completed')
        .reduce((sum: number, t: any) => sum + t.totalAmount, 0);

      setStats({
        totalTransactions: transactions.length,
        totalRevenue,
        activeEmployees: employeesRes.data.length,
        todayTransactions: transactions.length,
      });
    } catch (error) {
      console.error('Failed to fetch stats:', error);
    } finally {
      setLoading(false);
    }
  };

  const StatCard = ({ title, value, color }: { title: string; value: string | number; color: string }) => (
    <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-200">
      <h3 className="text-gray-500 text-sm font-medium mb-2">{title}</h3>
      <p className={`text-3xl font-bold ${color}`}>{value}</p>
    </div>
  );

  if (loading) {
    return (
      <div className="p-8">
        <div className="text-lg">Loading...</div>
      </div>
    );
  }

  return (
    <div className="p-8">
      <div className="mb-8">
        <h1 className="text-3xl font-bold text-gray-800">Dashboard</h1>
        <p className="text-gray-500 mt-2">Overview of your POS system</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <StatCard
          title="Today's Transactions"
          value={stats.todayTransactions}
          color="text-primary"
        />
        <StatCard
          title="Today's Revenue"
          value={`$${stats.totalRevenue.toFixed(2)}`}
          color="text-green-600"
        />
        <StatCard
          title="Active Employees"
          value={stats.activeEmployees}
          color="text-blue-600"
        />
        <StatCard
          title="Total Orders"
          value={stats.totalTransactions}
          color="text-purple-600"
        />
      </div>

      <div className="mt-8 bg-white p-6 rounded-xl shadow-sm border border-gray-200">
        <h2 className="text-xl font-bold text-gray-800 mb-4">Quick Actions</h2>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <a
            href="/dashboard/employees"
            className="p-4 border-2 border-primary rounded-lg hover:bg-primary hover:text-white transition text-center font-semibold"
          >
            Manage Employees
          </a>
          <a
            href="/dashboard/transactions"
            className="p-4 border-2 border-green-600 rounded-lg hover:bg-green-600 hover:text-white transition text-center font-semibold"
          >
            View Transactions
          </a>
          <a
            href="/dashboard/reports"
            className="p-4 border-2 border-blue-600 rounded-lg hover:bg-blue-600 hover:text-white transition text-center font-semibold"
          >
            Generate Reports
          </a>
        </div>
      </div>
    </div>
  );
}
