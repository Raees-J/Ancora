'use client';

import { useEffect, useState } from 'react';
import api from '@/lib/api';

export default function ReportsPage() {
  const [stats, setStats] = useState({
    todayRevenue: 0,
    weekRevenue: 0,
    monthRevenue: 0,
    totalTransactions: 0,
    avgTransactionValue: 0,
  });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchReports();
  }, []);

  const fetchReports = async () => {
    try {
      const today = new Date();
      today.setHours(0, 0, 0, 0);

      const weekAgo = new Date();
      weekAgo.setDate(weekAgo.getDate() - 7);
      weekAgo.setHours(0, 0, 0, 0);

      const monthAgo = new Date();
      monthAgo.setMonth(monthAgo.getMonth() - 1);
      monthAgo.setHours(0, 0, 0, 0);

      const [todayRes, weekRes, monthRes] = await Promise.all([
        api.get('/transactions', { params: { startDate: today.toISOString(), limit: 1000 } }),
        api.get('/transactions', { params: { startDate: weekAgo.toISOString(), limit: 1000 } }),
        api.get('/transactions', { params: { startDate: monthAgo.toISOString(), limit: 1000 } }),
      ]);

      const todayTxns = todayRes.data.transactions || [];
      const weekTxns = weekRes.data.transactions || [];
      const monthTxns = monthRes.data.transactions || [];

      const todayRevenue = todayTxns
        .filter((t: any) => t.status === 'completed')
        .reduce((sum: number, t: any) => sum + t.totalAmount, 0);

      const weekRevenue = weekTxns
        .filter((t: any) => t.status === 'completed')
        .reduce((sum: number, t: any) => sum + t.totalAmount, 0);

      const monthRevenue = monthTxns
        .filter((t: any) => t.status === 'completed')
        .reduce((sum: number, t: any) => sum + t.totalAmount, 0);

      const avgValue = todayTxns.length > 0 ? todayRevenue / todayTxns.length : 0;

      setStats({
        todayRevenue,
        weekRevenue,
        monthRevenue,
        totalTransactions: monthTxns.length,
        avgTransactionValue: avgValue,
      });
    } catch (error) {
      console.error('Failed to fetch reports:', error);
    } finally {
      setLoading(false);
    }
  };

  const StatCard = ({ 
    title, 
    value, 
    subtitle, 
    color 
  }: { 
    title: string; 
    value: string; 
    subtitle?: string; 
    color: string;
  }) => (
    <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-200">
      <h3 className="text-gray-500 text-sm font-medium mb-2">{title}</h3>
      <p className={`text-3xl font-bold ${color}`}>{value}</p>
      {subtitle && <p className="text-gray-400 text-sm mt-2">{subtitle}</p>}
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
        <h1 className="text-3xl font-bold text-gray-800">Reports</h1>
        <p className="text-gray-500 mt-2">Financial analytics and insights</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 mb-8">
        <StatCard
          title="Today's Revenue"
          value={`$${stats.todayRevenue.toFixed(2)}`}
          color="text-green-600"
        />
        <StatCard
          title="This Week"
          value={`$${stats.weekRevenue.toFixed(2)}`}
          subtitle="Last 7 days"
          color="text-blue-600"
        />
        <StatCard
          title="This Month"
          value={`$${stats.monthRevenue.toFixed(2)}`}
          subtitle="Last 30 days"
          color="text-purple-600"
        />
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-200">
          <h3 className="text-lg font-bold text-gray-800 mb-4">Transaction Metrics</h3>
          <div className="space-y-4">
            <div className="flex justify-between items-center">
              <span className="text-gray-600">Total Transactions (Month)</span>
              <span className="font-bold text-xl">{stats.totalTransactions}</span>
            </div>
            <div className="flex justify-between items-center">
              <span className="text-gray-600">Average Transaction Value</span>
              <span className="font-bold text-xl">${stats.avgTransactionValue.toFixed(2)}</span>
            </div>
          </div>
        </div>

        <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-200">
          <h3 className="text-lg font-bold text-gray-800 mb-4">Quick Actions</h3>
          <div className="space-y-3">
            <button className="w-full p-3 bg-primary hover:bg-purple-600 text-white rounded-lg transition font-medium">
              Export Monthly Report
            </button>
            <button className="w-full p-3 bg-green-600 hover:bg-green-700 text-white rounded-lg transition font-medium">
              Download Transactions CSV
            </button>
            <button className="w-full p-3 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition font-medium">
              Generate Tax Report
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
