import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ancora/models/transaction.dart';
import 'package:ancora/models/menu_item.dart';
import 'package:ancora/models/employee.dart';

/// Global Isar instance - accessible throughout the app
late Isar isar;

/// Initialize the Isar database
/// Must be called before runApp() in main.dart
Future<void> initializeIsar() async {
  final dir = await getApplicationDocumentsDirectory();
  
  isar = await Isar.open(
    [
      TransactionSchema,
      MenuItemSchema,
      EmployeeSchema,
    ],
    directory: dir.path,
    inspector: true, // Enable Isar Inspector for debugging
  );
}

/// Service class for Isar database operations
/// Provides methods for CRUD operations and sync management
class IsarService {
  /// Save a new transaction to the local database
  /// Always sets isSynced to false for new transactions
  Future<void> saveNewTransaction(Transaction txn) async {
    await isar.writeTxn(() async {
      // Ensure the transaction is marked as unsynced
      txn.isSynced = false;
      await isar.transactions.put(txn);
    });
  }
  
  /// Get all transactions that haven't been synced to the cloud
  /// Used by the background sync service
  Future<List<Transaction>> getUnsyncedTransactions() async {
    return await isar.transactions
        .filter()
        .isSyncedEqualTo(false)
        .findAll();
  }
  
  /// Mark transactions as synced after successful cloud upload
  /// Takes a list of local IDs
  Future<void> markTransactionsAsSynced(List<int> ids) async {
    await isar.writeTxn(() async {
      for (final id in ids) {
        final txn = await isar.transactions.get(id);
        if (txn != null) {
          txn.isSynced = true;
          await isar.transactions.put(txn);
        }
      }
    });
  }
  
  /// Get all menu items
  /// Used by the menu provider to load the full menu
  Future<List<MenuItem>> getAllMenuItems() async {
    return await isar.menuItems.where().findAll();
  }
  
  /// Save a new menu item to the local database
  /// Always sets isSynced to false for new items
  Future<void> saveMenuItem(MenuItem item) async {
    await isar.writeTxn(() async {
      item.isSynced = false;
      await isar.menuItems.put(item);
    });
  }
  
  /// Get all transactions (for reporting)
  Future<List<Transaction>> getAllTransactions() async {
    return await isar.transactions.where().findAll();
  }
  
  /// Get transactions within a date range (for reporting)
  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    return await isar.transactions
        .filter()
        .timestampBetween(start, end)
        .findAll();
  }
  
  /// Delete a menu item
  Future<void> deleteMenuItem(int id) async {
    await isar.writeTxn(() async {
      await isar.menuItems.delete(id);
    });
  }
  
  /// Update a menu item
  Future<void> updateMenuItem(MenuItem item) async {
    await isar.writeTxn(() async {
      await isar.menuItems.put(item);
    });
  }
  
  // ==================== Employee Methods ====================
  
  /// Get employee by name and PIN for authentication
  Future<Employee?> getEmployeeByNameAndPin(String name, String pin) async {
    return await isar.employees
        .filter()
        .nameEqualTo(name, caseSensitive: false)
        .and()
        .pinEqualTo(pin)
        .findFirst();
  }
  
  /// Get all employees
  Future<List<Employee>> getAllEmployees() async {
    return await isar.employees.where().findAll();
  }
  
  /// Get active employees only
  Future<List<Employee>> getActiveEmployees() async {
    return await isar.employees
        .filter()
        .isActiveEqualTo(true)
        .findAll();
  }
  
  /// Save a new employee
  Future<void> saveEmployee(Employee employee) async {
    await isar.writeTxn(() async {
      await isar.employees.put(employee);
    });
  }
  
  /// Update an existing employee
  Future<void> updateEmployee(Employee employee) async {
    await isar.writeTxn(() async {
      await isar.employees.put(employee);
    });
  }
  
  /// Delete an employee (soft delete by marking inactive)
  Future<void> deactivateEmployee(int id) async {
    await isar.writeTxn(() async {
      final employee = await isar.employees.get(id);
      if (employee != null) {
        employee.isActive = false;
        await isar.employees.put(employee);
      }
    });
  }
  
  /// Seed initial demo employees if database is empty
  Future<void> seedDemoEmployees() async {
    final count = await isar.employees.count();
    if (count > 0) return; // Already seeded
    
    await isar.writeTxn(() async {
      // Admin account
      await isar.employees.put(Employee.create(
        name: 'Admin',
        pin: '0000',
        role: 'admin',
      ));
      
      // Manager accounts
      await isar.employees.put(Employee.create(
        name: 'Manager',
        pin: '1234',
        role: 'manager',
      ));
      
      await isar.employees.put(Employee.create(
        name: 'Sarah',
        pin: '2222',
        role: 'manager',
      ));
      
      // Staff accounts
      await isar.employees.put(Employee.create(
        name: 'Staff',
        pin: '5678',
        role: 'staff',
      ));
      
      await isar.employees.put(Employee.create(
        name: 'John',
        pin: '1111',
        role: 'staff',
      ));
    });
  }
}
