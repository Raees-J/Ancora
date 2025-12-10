import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ancora/models/sales_report.dart';
import 'package:ancora/providers/report_provider.dart';

/// Reports Dashboard Screen
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPeriod = ref.watch(selectedReportPeriodProvider);
    final reportAsync = ref.watch(salesReportProvider(selectedPeriod));
    final dashboardStatsAsync = ref.watch(dashboardStatsProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Reports'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Period selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: DropdownButton<ReportPeriod>(
              value: selectedPeriod,
              underline: const SizedBox(),
              dropdownColor: Theme.of(context).colorScheme.surface,
              items: ReportPeriod.values.map((period) {
                return DropdownMenuItem(
                  value: period,
                  child: Text(
                    period.label,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }).toList(),
              onChanged: (period) {
                if (period != null) {
                  ref.read(selectedReportPeriodProvider.notifier).state = period;
                }
              },
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          // Left Panel - Summary Cards
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.grey[100],
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Stats',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Dashboard stats cards
                  dashboardStatsAsync.when(
                    data: (stats) => Column(
                      children: [
                        _buildStatCard(
                          context,
                          'Today\'s Sales',
                          '\$${stats.todaySales.toStringAsFixed(2)}',
                          stats.growthPercentage,
                          Icons.attach_money,
                          Colors.green,
                        ),
                        const SizedBox(height: 12),
                        _buildStatCard(
                          context,
                          'Transactions',
                          stats.todayTransactions.toString(),
                          null,
                          Icons.receipt,
                          Colors.blue,
                        ),
                        const SizedBox(height: 12),
                        _buildStatCard(
                          context,
                          'Average Order',
                          '\$${stats.averageToday.toStringAsFixed(2)}',
                          null,
                          Icons.shopping_cart,
                          Colors.orange,
                        ),
                      ],
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const Text('Failed to load stats'),
                  ),
                ],
              ),
            ),
          ),
          
          const VerticalDivider(width: 1, thickness: 1),
          
          // Right Panel - Detailed Report
          Expanded(
            flex: 2,
            child: reportAsync.when(
              data: (report) => _buildReportDetails(context, report),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Text('Error loading report: $error'),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    double? growthPercentage,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (growthPercentage != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    growthPercentage >= 0
                        ? Icons.trending_up
                        : Icons.trending_down,
                    size: 16,
                    color: growthPercentage >= 0 ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${growthPercentage.toStringAsFixed(1)}% vs yesterday',
                    style: TextStyle(
                      fontSize: 12,
                      color: growthPercentage >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildReportDetails(BuildContext context, SalesReport report) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Report Header
          Text(
            'Report Overview',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            '${report.startDate.toString().split(' ')[0]} - ${report.endDate.toString().split(' ')[0]}',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          
          // Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total Sales',
                  '\$${report.totalSales.toStringAsFixed(2)}',
                  Icons.payments,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  'Transactions',
                  report.transactionCount.toString(),
                  Icons.receipt_long,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  'Avg. Transaction',
                  '\$${report.averageTransaction.toStringAsFixed(2)}',
                  Icons.analytics,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Category Breakdown
          Text(
            'Sales by Category',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (report.categoryBreakdown.isEmpty)
            const Text('No sales data available')
          else
            ...report.categoryBreakdown.map((category) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildCategoryBar(context, category, report.totalSales),
              );
            }),
          
          const SizedBox(height: 32),
          
          // Top Selling Items
          Text(
            'Top Selling Items',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (report.topItems.isEmpty)
            const Text('No items sold')
          else
            Card(
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Item')),
                  DataColumn(label: Text('Qty Sold')),
                  DataColumn(label: Text('Revenue')),
                  DataColumn(label: Text('Category')),
                ],
                rows: report.topItems.take(10).map((item) {
                  return DataRow(cells: [
                    DataCell(Text(item.name)),
                    DataCell(Text(item.quantitySold.toString())),
                    DataCell(Text('\$${item.revenue.toStringAsFixed(2)}')),
                    DataCell(Text(item.category)),
                  ]);
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
  
  Widget _buildSummaryCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Colors.blue),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCategoryBar(
    BuildContext context,
    CategorySales category,
    double totalSales,
  ) {
    final percentage = category.percentage;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              category.category,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              '\$${category.amount.toStringAsFixed(2)} (${percentage.toStringAsFixed(1)}%)',
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 8,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(
              _getCategoryColor(category.category),
            ),
          ),
        ),
      ],
    );
  }
  
  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'entrees':
        return Colors.red;
      case 'sides':
        return Colors.orange;
      case 'drinks':
        return Colors.blue;
      case 'desserts':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
