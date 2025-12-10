import 'package:ancora/models/sales_report.dart';
import 'package:ancora/models/transaction.dart';
import 'package:ancora/services/isar_service.dart';

/// Service for generating sales reports and analytics
class ReportService {
  final IsarService _isarService;
  
  ReportService(this._isarService);
  
  /// Generate a sales report for the specified period
  Future<SalesReport> generateReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    // Fetch all transactions in the date range
    final transactions = await _isarService.getTransactionsByDateRange(
      startDate,
      endDate,
    );
    
    if (transactions.isEmpty) {
      return SalesReport(
        startDate: startDate,
        endDate: endDate,
        totalSales: 0,
        transactionCount: 0,
        averageTransaction: 0,
        categoryBreakdown: [],
        hourlySales: [],
        topItems: [],
      );
    }
    
    // Calculate total sales
    final totalSales = transactions.fold<double>(
      0,
      (sum, txn) => sum + txn.totalAmount,
    );
    
    // Calculate average transaction
    final averageTransaction = totalSales / transactions.length;
    
    // Generate category breakdown
    final categoryBreakdown = _calculateCategoryBreakdown(transactions, totalSales);
    
    // Generate hourly sales
    final hourlySales = _calculateHourlySales(transactions);
    
    // Calculate top selling items
    final topItems = _calculateTopSellingItems(transactions);
    
    return SalesReport(
      startDate: startDate,
      endDate: endDate,
      totalSales: totalSales,
      transactionCount: transactions.length,
      averageTransaction: averageTransaction,
      categoryBreakdown: categoryBreakdown,
      hourlySales: hourlySales,
      topItems: topItems,
    );
  }
  
  /// Calculate sales breakdown by category
  List<CategorySales> _calculateCategoryBreakdown(
    List<Transaction> transactions,
    double totalSales,
  ) {
    final categoryMap = <String, _CategoryData>{};
    
    for (final txn in transactions) {
      for (final item in txn.lineItems) {
        // Extract category from product name (simplified)
        // In production, you'd fetch the actual category from MenuItem
        final category = _inferCategory(item.productName);
        
        if (!categoryMap.containsKey(category)) {
          categoryMap[category] = _CategoryData();
        }
        
        categoryMap[category]!.amount += item.subtotal;
        categoryMap[category]!.itemCount += item.quantity;
      }
    }
    
    return categoryMap.entries.map((entry) {
      final percentage = (entry.value.amount / totalSales) * 100;
      return CategorySales(
        category: entry.key,
        amount: entry.value.amount,
        itemCount: entry.value.itemCount,
        percentage: percentage,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }
  
  /// Calculate hourly sales distribution
  List<HourlySales> _calculateHourlySales(List<Transaction> transactions) {
    final hourlyMap = <int, _HourlyData>{};
    
    // Initialize all hours
    for (int hour = 0; hour < 24; hour++) {
      hourlyMap[hour] = _HourlyData();
    }
    
    // Aggregate by hour
    for (final txn in transactions) {
      final hour = txn.timestamp.hour;
      hourlyMap[hour]!.amount += txn.totalAmount;
      hourlyMap[hour]!.transactions++;
    }
    
    return hourlyMap.entries.map((entry) {
      return HourlySales(
        hour: entry.key,
        amount: entry.value.amount,
        transactions: entry.value.transactions,
      );
    }).toList()
      ..sort((a, b) => a.hour.compareTo(b.hour));
  }
  
  /// Calculate top selling items
  List<TopSellingItem> _calculateTopSellingItems(List<Transaction> transactions) {
    final itemMap = <String, _ItemData>{};
    
    for (final txn in transactions) {
      for (final item in txn.lineItems) {
        if (!itemMap.containsKey(item.productName)) {
          itemMap[item.productName] = _ItemData(
            category: _inferCategory(item.productName),
          );
        }
        
        itemMap[item.productName]!.quantitySold += item.quantity;
        itemMap[item.productName]!.revenue += item.subtotal;
      }
    }
    
    return itemMap.entries.map((entry) {
      return TopSellingItem(
        name: entry.key,
        quantitySold: entry.value.quantitySold,
        revenue: entry.value.revenue,
        category: entry.value.category,
      );
    }).toList()
      ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold))
      ..take(10); // Top 10 items
  }
  
  /// Infer category from product name (simplified)
  /// In production, this would query the MenuItem table
  String _inferCategory(String productName) {
    final lower = productName.toLowerCase();
    
    if (lower.contains('burger') || lower.contains('pizza')) {
      return 'Entrees';
    } else if (lower.contains('fries') || lower.contains('salad')) {
      return 'Sides';
    } else if (lower.contains('soda') || lower.contains('drink')) {
      return 'Drinks';
    } else if (lower.contains('ice cream') || lower.contains('cake')) {
      return 'Desserts';
    }
    
    return 'Other';
  }
  
  /// Get quick stats for dashboard
  Future<DashboardStats> getDashboardStats() async {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    
    // Today's transactions
    final todayTxns = await _isarService.getTransactionsByDateRange(
      todayStart,
      todayEnd,
    );
    
    // Yesterday's transactions for comparison
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));
    final yesterdayTxns = await _isarService.getTransactionsByDateRange(
      yesterdayStart,
      todayStart,
    );
    
    // Calculate totals
    final todaySales = todayTxns.fold<double>(0, (sum, txn) => sum + txn.totalAmount);
    final yesterdaySales = yesterdayTxns.fold<double>(0, (sum, txn) => sum + txn.totalAmount);
    
    // Calculate growth
    final growth = yesterdaySales > 0
        ? ((todaySales - yesterdaySales) / yesterdaySales) * 100
        : 0.0;
    
    return DashboardStats(
      todaySales: todaySales,
      todayTransactions: todayTxns.length,
      yesterdaySales: yesterdaySales,
      yesterdayTransactions: yesterdayTxns.length,
      growthPercentage: growth,
    );
  }
}

/// Helper class for category data aggregation
class _CategoryData {
  double amount = 0;
  int itemCount = 0;
}

/// Helper class for hourly data aggregation
class _HourlyData {
  double amount = 0;
  int transactions = 0;
}

/// Helper class for item data aggregation
class _ItemData {
  int quantitySold = 0;
  double revenue = 0;
  final String category;
  
  _ItemData({required this.category});
}

/// Dashboard quick stats
class DashboardStats {
  final double todaySales;
  final int todayTransactions;
  final double yesterdaySales;
  final int yesterdayTransactions;
  final double growthPercentage;
  
  DashboardStats({
    required this.todaySales,
    required this.todayTransactions,
    required this.yesterdaySales,
    required this.yesterdayTransactions,
    required this.growthPercentage,
  });
  
  double get averageToday => todayTransactions > 0
      ? todaySales / todayTransactions
      : 0;
}
