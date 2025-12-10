/// Sales report data model
class SalesReport {
  final DateTime startDate;
  final DateTime endDate;
  final double totalSales;
  final int transactionCount;
  final double averageTransaction;
  final List<CategorySales> categoryBreakdown;
  final List<HourlySales> hourlySales;
  final List<TopSellingItem> topItems;
  
  SalesReport({
    required this.startDate,
    required this.endDate,
    required this.totalSales,
    required this.transactionCount,
    required this.averageTransaction,
    required this.categoryBreakdown,
    required this.hourlySales,
    required this.topItems,
  });
  
  /// Calculate growth percentage compared to previous period
  double calculateGrowth(double previousPeriodSales) {
    if (previousPeriodSales == 0) return 0;
    return ((totalSales - previousPeriodSales) / previousPeriodSales) * 100;
  }
}

/// Sales breakdown by category
class CategorySales {
  final String category;
  final double amount;
  final int itemCount;
  final double percentage;
  
  CategorySales({
    required this.category,
    required this.amount,
    required this.itemCount,
    required this.percentage,
  });
}

/// Hourly sales data for time-based analysis
class HourlySales {
  final int hour;
  final double amount;
  final int transactions;
  
  HourlySales({
    required this.hour,
    required this.amount,
    required this.transactions,
  });
  
  String get hourLabel => '${hour.toString().padLeft(2, '0')}:00';
}

/// Top selling item statistics
class TopSellingItem {
  final String name;
  final int quantitySold;
  final double revenue;
  final String category;
  
  TopSellingItem({
    required this.name,
    required this.quantitySold,
    required this.revenue,
    required this.category,
  });
}

/// Report period enum
enum ReportPeriod {
  today,
  yesterday,
  thisWeek,
  lastWeek,
  thisMonth,
  lastMonth,
  custom,
}

extension ReportPeriodExtension on ReportPeriod {
  String get label {
    switch (this) {
      case ReportPeriod.today:
        return 'Today';
      case ReportPeriod.yesterday:
        return 'Yesterday';
      case ReportPeriod.thisWeek:
        return 'This Week';
      case ReportPeriod.lastWeek:
        return 'Last Week';
      case ReportPeriod.thisMonth:
        return 'This Month';
      case ReportPeriod.lastMonth:
        return 'Last Month';
      case ReportPeriod.custom:
        return 'Custom Range';
    }
  }
  
  /// Get date range for the period
  DateRange getDateRange() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    switch (this) {
      case ReportPeriod.today:
        return DateRange(
          start: today,
          end: today.add(const Duration(days: 1)),
        );
        
      case ReportPeriod.yesterday:
        final yesterday = today.subtract(const Duration(days: 1));
        return DateRange(
          start: yesterday,
          end: today,
        );
        
      case ReportPeriod.thisWeek:
        final weekStart = today.subtract(Duration(days: today.weekday - 1));
        return DateRange(
          start: weekStart,
          end: today.add(const Duration(days: 1)),
        );
        
      case ReportPeriod.lastWeek:
        final lastWeekEnd = today.subtract(Duration(days: today.weekday));
        final lastWeekStart = lastWeekEnd.subtract(const Duration(days: 7));
        return DateRange(
          start: lastWeekStart,
          end: lastWeekEnd,
        );
        
      case ReportPeriod.thisMonth:
        final monthStart = DateTime(now.year, now.month, 1);
        return DateRange(
          start: monthStart,
          end: today.add(const Duration(days: 1)),
        );
        
      case ReportPeriod.lastMonth:
        final lastMonthStart = DateTime(now.year, now.month - 1, 1);
        final lastMonthEnd = DateTime(now.year, now.month, 1);
        return DateRange(
          start: lastMonthStart,
          end: lastMonthEnd,
        );
        
      case ReportPeriod.custom:
        return DateRange(
          start: today,
          end: today.add(const Duration(days: 1)),
        );
    }
  }
}

/// Date range for reports
class DateRange {
  final DateTime start;
  final DateTime end;
  
  DateRange({
    required this.start,
    required this.end,
  });
  
  Duration get duration => end.difference(start);
  
  int get days => duration.inDays;
}
