import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ancora/models/employee.dart';
import 'package:ancora/services/isar_service.dart';

/// Current authenticated employee state
class AuthState {
  final Employee? employee;
  final bool isAuthenticated;
  final String? error;
  
  const AuthState({
    this.employee,
    this.isAuthenticated = false,
    this.error,
  });
  
  const AuthState.unauthenticated() : this();
  
  AuthState.authenticated(Employee employee)
      : this(employee: employee, isAuthenticated: true);
  
  AuthState.error(String message)
      : this(error: message);
}

/// Authentication state notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final IsarService _isarService;
  
  AuthNotifier(this._isarService) : super(const AuthState.unauthenticated());
  
  /// Login with name and PIN
  Future<bool> login(String name, String pin) async {
    try {
      // Query employee from Isar database by name and PIN
      final employee = await _isarService.getEmployeeByNameAndPin(name.trim(), pin);
      
      if (employee != null && employee.isActive) {
        state = AuthState.authenticated(employee);
        return true;
      }
      
      state = AuthState.error('Invalid name or PIN');
      return false;
    } catch (e) {
      state = AuthState.error('Login failed: ${e.toString()}');
      return false;
    }
  }
  
  /// Logout
  void logout() {
    state = const AuthState.unauthenticated();
  }
  
  /// Clock in
  Future<void> clockIn() async {
    if (state.employee == null) return;
    
    try {
      final employee = state.employee!;
      employee.isClockedIn = true;
      employee.lastClockIn = DateTime.now();
      
      // Update in database
      await _isarService.updateEmployee(employee);
      
      state = AuthState.authenticated(employee);
    } catch (e) {
      state = AuthState.error('Clock in failed: ${e.toString()}');
    }
  }
  
  /// Clock out
  Future<void> clockOut() async {
    if (state.employee == null || !state.employee!.isClockedIn) return;
    
    try {
      final employee = state.employee!;
      final clockInTime = employee.lastClockIn;
      
      if (clockInTime != null) {
        final duration = DateTime.now().difference(clockInTime);
        employee.totalHours += duration.inMinutes / 60.0;
      }
      
      employee.isClockedIn = false;
      employee.lastClockOut = DateTime.now();
      
      // Update in database
      await _isarService.updateEmployee(employee);
      
      state = AuthState.authenticated(employee);
    } catch (e) {
      state = AuthState.error('Clock out failed: ${e.toString()}');
    }
  }
  
  /// Check if current user has permission
  bool hasPermission(FeaturePermission permission) {
    final employee = state.employee;
    if (employee == null) return false;
    
    switch (permission) {
      // Staff permissions
      case FeaturePermission.takeOrders:
      case FeaturePermission.processPayments:
      case FeaturePermission.holdRecallOrders:
      case FeaturePermission.printReceipt:
      case FeaturePermission.clockInOut:
        return true; // All roles have these
      
      // Manager permissions
      case FeaturePermission.voidTransaction:
      case FeaturePermission.refundTransaction:
      case FeaturePermission.applyDiscount:
      case FeaturePermission.openCashDrawer:
      case FeaturePermission.viewReports:
      case FeaturePermission.manageOfflineQueue:
        return employee.isManager;
      
      // Admin permissions
      case FeaturePermission.hardwareSetup:
      case FeaturePermission.employeeManagement:
      case FeaturePermission.menuEditor:
      case FeaturePermission.systemSettings:
        return employee.isAdmin;
    }
  }
  
  /// Request manager override for protected actions
  Future<bool> requestManagerOverride(String name, String pin) async {
    try {
      // Query employee from database
      final employee = await _isarService.getEmployeeByNameAndPin(name.trim(), pin);
      
      // Check if employee exists, is active, and is a manager or admin
      if (employee != null && employee.isActive && employee.isManager) {
        return true;
      }
      
      return false;
    } catch (e) {
      return false;
    }
  }
}

/// Auth provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(IsarService());
});
