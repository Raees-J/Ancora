import 'package:isar/isar.dart';

part 'employee.g.dart';

/// Employee/User model for authentication and role-based access
@collection
class Employee {
  Id id = Isar.autoIncrement;
  
  /// Employee name (indexed for name+PIN lookups)
  @Index()
  late String name;
  
  /// 4-digit PIN for login (combined with name for authentication)
  @Index()
  late String pin;
  
  /// Role: staff, manager, admin
  late String role;
  
  /// Employee status
  late bool isActive;
  
  /// Current clock-in status
  late bool isClockedIn;
  
  /// Last clock-in time
  DateTime? lastClockIn;
  
  /// Last clock-out time
  DateTime? lastClockOut;
  
  /// Total hours worked (accumulated)
  late double totalHours;
  
  /// Created timestamp
  late DateTime createdAt;
  
  /// Default constructor
  Employee();
  
  /// Named constructor
  Employee.create({
    required this.name,
    required this.pin,
    required this.role,
    this.isActive = true,
    this.isClockedIn = false,
    this.lastClockIn,
    this.lastClockOut,
    this.totalHours = 0.0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
  
  /// Check if employee has manager/admin privileges
  bool get isManager => role == 'manager' || role == 'admin';
  
  /// Check if employee can access admin features
  bool get isAdmin => role == 'admin';
}

/// Permission levels enum
enum PermissionLevel {
  staff,    // Basic cashier/server access
  manager,  // Supervisor access
  admin,    // Full system access
}

/// Features that require specific permissions
enum FeaturePermission {
  // Staff permissions
  takeOrders,
  processPayments,
  holdRecallOrders,
  printReceipt,
  clockInOut,
  
  // Manager permissions
  voidTransaction,
  refundTransaction,
  applyDiscount,
  openCashDrawer,
  viewReports,
  manageOfflineQueue,
  
  // Admin permissions
  hardwareSetup,
  employeeManagement,
  menuEditor,
  systemSettings,
}
