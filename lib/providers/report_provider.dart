import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ancora/models/sales_report.dart';
import 'package:ancora/services/report_service.dart';
import 'package:ancora/services/isar_service.dart';
import 'package:ancora/providers/menu_provider.dart';

/// Provider for the ReportService instance
final reportServiceProvider = Provider<ReportService>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return ReportService(isarService);
});

/// Provider for dashboard stats
final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final reportService = ref.watch(reportServiceProvider);
  return await reportService.getDashboardStats();
});

/// Provider for sales report
final salesReportProvider = FutureProvider.family<SalesReport, ReportPeriod>(
  (ref, period) async {
    final reportService = ref.watch(reportServiceProvider);
    final dateRange = period.getDateRange();
    
    return await reportService.generateReport(
      startDate: dateRange.start,
      endDate: dateRange.end,
    );
  },
);

/// Provider for custom date range report
final customReportProvider = FutureProvider.family<SalesReport, DateRange>(
  (ref, dateRange) async {
    final reportService = ref.watch(reportServiceProvider);
    
    return await reportService.generateReport(
      startDate: dateRange.start,
      endDate: dateRange.end,
    );
  },
);

/// Provider for selected report period
final selectedReportPeriodProvider = StateProvider<ReportPeriod>((ref) {
  return ReportPeriod.today;
});
