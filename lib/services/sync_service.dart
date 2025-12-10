import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:ancora/models/transaction.dart';
import 'package:ancora/models/menu_item.dart';
import 'package:ancora/services/isar_service.dart';

/// Cloud sync service for uploading local transactions and syncing menu items
/// Handles conflict resolution and automatic retry logic
class SyncService {
  final IsarService _isarService;
  final Connectivity _connectivity = Connectivity();
  
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _syncTimer;
  bool _isSyncing = false;
  
  // Simulated cloud endpoints (replace with real API in production)
  static const String _cloudApiUrl = 'https://api.yourdomain.com';
  
  SyncService(this._isarService);
  
  /// Start automatic background sync
  /// Checks connectivity and syncs every 5 minutes when online
  void startAutoSync() {
    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        final isConnected = results.any((result) => 
          result != ConnectivityResult.none
        );
        
        if (isConnected && !_isSyncing) {
          syncAll();
        }
      },
    );
    
    // Periodic sync every 5 minutes
    _syncTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => syncAll(),
    );
  }
  
  /// Stop automatic sync
  void stopAutoSync() {
    _connectivitySubscription?.cancel();
    _syncTimer?.cancel();
  }
  
  /// Check if device has internet connectivity
  Future<bool> isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }
  
  /// Sync all unsynced data (transactions and menu items)
  Future<SyncResult> syncAll() async {
    if (_isSyncing) {
      return SyncResult(
        success: false,
        message: 'Sync already in progress',
      );
    }
    
    if (!await isOnline()) {
      return SyncResult(
        success: false,
        message: 'No internet connection',
      );
    }
    
    _isSyncing = true;
    
    try {
      // Sync transactions first
      final txnResult = await syncTransactions();
      
      // Then sync menu items
      final menuResult = await syncMenuItems();
      
      return SyncResult(
        success: txnResult.success && menuResult.success,
        message: 'Synced ${txnResult.itemsSynced} transactions, ${menuResult.itemsSynced} menu items',
        transactionsSynced: txnResult.itemsSynced,
        menuItemsSynced: menuResult.itemsSynced,
      );
    } catch (e) {
      return SyncResult(
        success: false,
        message: 'Sync failed: $e',
      );
    } finally {
      _isSyncing = false;
    }
  }
  
  /// Sync unsynced transactions to the cloud
  Future<SyncResult> syncTransactions() async {
    final unsyncedTxns = await _isarService.getUnsyncedTransactions();
    
    if (unsyncedTxns.isEmpty) {
      return SyncResult(
        success: true,
        message: 'No transactions to sync',
        itemsSynced: 0,
      );
    }
    
    final syncedIds = <int>[];
    final conflicts = <TransactionConflict>[];
    
    for (final txn in unsyncedTxns) {
      try {
        // Simulate cloud upload (replace with real API call)
        final cloudResult = await _uploadTransactionToCloud(txn);
        
        if (cloudResult.success) {
          syncedIds.add(txn.id);
        } else if (cloudResult.hasConflict) {
          conflicts.add(TransactionConflict(
            localTransaction: txn,
            cloudTransaction: cloudResult.cloudTransaction,
            resolution: ConflictResolution.useLocal, // Default strategy
          ));
        }
      } catch (e) {
        // Log error but continue with other transactions
        print('Failed to sync transaction ${txn.externalId}: $e');
      }
    }
    
    // Mark synced transactions
    if (syncedIds.isNotEmpty) {
      await _isarService.markTransactionsAsSynced(syncedIds);
    }
    
    // Handle conflicts (for now, just log them)
    for (final conflict in conflicts) {
      await _resolveTransactionConflict(conflict);
    }
    
    return SyncResult(
      success: true,
      message: 'Synced ${syncedIds.length} transactions',
      itemsSynced: syncedIds.length,
      conflicts: conflicts.length,
    );
  }
  
  /// Sync menu items (download updates from cloud)
  Future<SyncResult> syncMenuItems() async {
    try {
      // Simulate fetching menu updates from cloud
      final cloudMenuItems = await _fetchMenuItemsFromCloud();
      
      int updated = 0;
      for (final cloudItem in cloudMenuItems) {
        // Check if item exists locally
        final localItems = await _isarService.getAllMenuItems();
        final existingItem = localItems.where(
          (item) => item.name == cloudItem.name && item.category == cloudItem.category,
        ).firstOrNull;
        
        if (existingItem != null) {
          // Update existing item if cloud version is newer
          if (cloudItem.price != existingItem.price) {
            existingItem.price = cloudItem.price;
            existingItem.description = cloudItem.description;
            existingItem.isSynced = true;
            await _isarService.updateMenuItem(existingItem);
            updated++;
          }
        } else {
          // Add new item from cloud
          cloudItem.isSynced = true;
          await _isarService.saveMenuItem(cloudItem);
          updated++;
        }
      }
      
      return SyncResult(
        success: true,
        message: 'Menu items synced',
        itemsSynced: updated,
      );
    } catch (e) {
      return SyncResult(
        success: false,
        message: 'Failed to sync menu items: $e',
      );
    }
  }
  
  /// Upload a transaction to the cloud (simulated)
  /// In production, replace with actual HTTP request
  Future<CloudUploadResult> _uploadTransactionToCloud(Transaction txn) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Simulate successful upload
    // In production, this would be an HTTP POST request
    return CloudUploadResult(
      success: true,
      hasConflict: false,
    );
  }
  
  /// Fetch menu items from cloud (simulated)
  /// In production, replace with actual HTTP request
  Future<List<MenuItem>> _fetchMenuItemsFromCloud() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));
    
    // In production, this would be an HTTP GET request
    // For now, return empty list (no updates from cloud)
    return [];
  }
  
  /// Resolve transaction conflict using configured strategy
  Future<void> _resolveTransactionConflict(TransactionConflict conflict) async {
    switch (conflict.resolution) {
      case ConflictResolution.useLocal:
        // Keep local version, re-upload to cloud
        final result = await _uploadTransactionToCloud(conflict.localTransaction);
        if (result.success) {
          await _isarService.markTransactionsAsSynced([conflict.localTransaction.id]);
        }
        break;
        
      case ConflictResolution.useCloud:
        // Accept cloud version, update local
        // In a real system, you'd update the local transaction here
        await _isarService.markTransactionsAsSynced([conflict.localTransaction.id]);
        break;
        
      case ConflictResolution.merge:
        // Custom merge logic based on business rules
        // For transactions, typically you'd keep local and add cloud as separate transaction
        await _isarService.markTransactionsAsSynced([conflict.localTransaction.id]);
        break;
    }
  }
  
  /// Dispose resources
  void dispose() {
    stopAutoSync();
  }
}

/// Result of a sync operation
class SyncResult {
  final bool success;
  final String message;
  final int itemsSynced;
  final int transactionsSynced;
  final int menuItemsSynced;
  final int conflicts;
  
  SyncResult({
    required this.success,
    required this.message,
    this.itemsSynced = 0,
    this.transactionsSynced = 0,
    this.menuItemsSynced = 0,
    this.conflicts = 0,
  });
}

/// Result of uploading to cloud
class CloudUploadResult {
  final bool success;
  final bool hasConflict;
  final Transaction? cloudTransaction;
  
  CloudUploadResult({
    required this.success,
    required this.hasConflict,
    this.cloudTransaction,
  });
}

/// Represents a conflict between local and cloud data
class TransactionConflict {
  final Transaction localTransaction;
  final Transaction? cloudTransaction;
  final ConflictResolution resolution;
  
  TransactionConflict({
    required this.localTransaction,
    this.cloudTransaction,
    required this.resolution,
  });
}

/// Conflict resolution strategies
enum ConflictResolution {
  useLocal,  // Keep local version
  useCloud,  // Accept cloud version
  merge,     // Merge both versions
}
